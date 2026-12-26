extends CharacterBody2D

signal hit_received(attack_type: Globle.attack_area_e)
signal attack_landed(target: Node2D)

enum State { IDLE, PATROL, CHASE, ATTACK, HIT}

var health:int =100

var hit_recover_timer : float

var last_action
var last_vel

@export_group("Movement")
@export var move_speed: float = 60.0
@export var chase_speed: float = 90.0
## 巡逻时随机选择一次动作（左、右、原地不动）后保持的时间范围（秒）。
@export var decision_time_range: Vector2 = Vector2(1.0, 3.0)
@export var jump_velocity: float = -330.0
## 两次起跳尝试的最小间隔，避免贴着矮障碍时每帧都起跳。
@export var jump_cooldown: float = 0.45

@export_group("Attack")
## 两次攻击开始之间的间隔（秒），决定攻击频率。
@export var attack_interval: float = 1.2
## 从挥击开始到命中判定的前摇（秒）。
@export var attack_windup: float = 0.25
@export var attack_duration: float = 0.5
@export var attack_damage: int = 10

@onready var hit_detector: Area2D = $Visual/Area2D
@onready var sprite: Sprite2D = $Visual/Sprite2D
@onready var search_player_area: Area2D = $SearchPlayerArea
@onready var attack_area: Area2D = $AttackArea

var is_walking: bool
var last_hit_attack: Globle.attack_area_e = Globle.attack_area_e.idle
var _last_hit_id: int = 0

var state: State = State.IDLE
var facing: int = 1
var _player: Node2D = null
var _player_in_search_area: bool = false
var _player_in_attack_area: bool = false
var _patrol_direction: int = 0
var _move_direction: int = 0
var _decision_timer: float = 0.0
var _jump_cooldown: float = 0.0
var _attack_cooldown: float = 0.0
var _attack_timer: float = 0.0
var _attack_hit_applied: bool = false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	search_player_area.body_entered.connect(_on_search_player_area_body_entered)
	search_player_area.body_exited.connect(_on_search_player_area_body_exited)
	attack_area.body_entered.connect(_on_attack_area_body_entered)
	attack_area.body_exited.connect(_on_attack_area_body_exited)
	health = 100
	hit_recover_timer = 0

func _physics_process(delta: float) -> void:
	_attack_cooldown = maxf(_attack_cooldown - delta, 0.0)
	_jump_cooldown = maxf(_jump_cooldown - delta, 0.0)
	if not is_on_floor():
		velocity.y += get_gravity().y * delta

	_update_state(delta)
	move_and_slide()

	# move_and_slide 会把撞墙方向的速度清零，所以用本帧期望的移动方向来判断是否被障碍挡住。
	if _move_direction != 0 and is_on_floor() and _jump_cooldown <= 0.0 and _is_blocked_by_obstacle():
		_jump()
	is_walking = _move_direction != 0 and is_on_floor()
	_check_attack_hit()
	
	if health <=0:
		queue_free()
	
		



func _update_state(delta: float) -> void:
	_move_direction = 0
	match state:
		State.IDLE, State.PATROL:
			_update_patrol(delta)
		State.CHASE:
			_update_chase()
		State.ATTACK:
			_update_attack(delta)
		State.HIT:
			_update_hit(delta)


# ---------- 巡逻：左右移动 / 原地不动 ----------

func _update_patrol(delta: float) -> void:
	_decision_timer -= delta
	if _decision_timer <= 0.0:
		_choose_patrol_action()
	_move_direction = _patrol_direction
	velocity.x = _patrol_direction * move_speed


func _choose_patrol_action() -> void:
	# randi_range(-1, 1)：-1 向左，0 原地不动，1 向右，三者等概率。
	_patrol_direction = _rng.randi_range(-1, 1)
	state = State.PATROL if _patrol_direction != 0 else State.IDLE
	if _patrol_direction != 0:
		facing = _patrol_direction
	var low := maxf(minf(decision_time_range.x, decision_time_range.y), 0.01)
	var high := maxf(decision_time_range.x, decision_time_range.y)
	_decision_timer = _rng.randf_range(low, high)


func _enter_patrol() -> void:
	state = State.IDLE
	_player = null
	_patrol_direction = 0
	_move_direction = 0
	_decision_timer = 0.0
	velocity.x = 0.0


# ---------- 追击：朝向 Crino 左右移动 ----------

func _update_chase() -> void:
	if not is_instance_valid(_player):
		_player_in_search_area = false
		_player_in_attack_area = false
		_enter_patrol()
		return
	var dx: float = _player.global_position.x - global_position.x
	if absf(dx) > 1.0:
		_move_direction = 1 if dx > 0.0 else -1
		facing = _move_direction
		velocity.x = _move_direction * chase_speed
	else:
		velocity.x = 0.0
	if _player_in_attack_area and _attack_cooldown <= 0.0:
		_start_attack()


# ---------- 攻击：进入 AttackArea 后按间隔出手 ----------

func _start_attack() -> void:
	state = State.ATTACK
	_attack_timer = 0.0
	_attack_hit_applied = false
	_attack_cooldown = maxf(attack_interval, 0.01)
	velocity.x = 0.0


func _update_attack(delta: float) -> void:
	velocity.x = 0.0
	_attack_timer += delta
	var duration := maxf(attack_duration, 0.01)
	if not _attack_hit_applied and _attack_timer >= minf(attack_windup, duration):
		_attack_hit_applied = true
		_try_deal_damage()
	if _attack_timer >= duration:
		_finish_attack()


func _finish_attack() -> void:
	_attack_timer = 0.0
	if _player_in_search_area and is_instance_valid(_player):
		state = State.CHASE
	else:
		_enter_patrol()


func _try_deal_damage() -> void:
	# 前摇结束时 Crino 仍在 AttackArea 内才算命中，离开攻击范围即可躲开。
	if not _player_in_attack_area or not is_instance_valid(_player):
		return
	if _player.has_method("take_damage"):
		_player.take_damage(attack_damage)
		attack_landed.emit(_player)


# ---------- 区域感知 ----------

func _is_player(body: Node) -> bool:
	return body.is_in_group(Globle.CRINO_GROUP)


func _on_search_player_area_body_entered(body: Node2D) -> void:
	if not _is_player(body):
		return
	_player_in_search_area = true
	_player = body
	if state != State.ATTACK:
		state = State.CHASE


func _on_search_player_area_body_exited(body: Node2D) -> void:
	if not _is_player(body):
		return
	_player_in_search_area = false
	_player_in_attack_area = false
	if state != State.ATTACK:
		_enter_patrol()


func _on_attack_area_body_entered(body: Node2D) -> void:
	if _is_player(body):
		_player_in_attack_area = true


func _on_attack_area_body_exited(body: Node2D) -> void:
	if _is_player(body):
		_player_in_attack_area = false


# ---------- 越障跳跃 ----------

func _is_blocked_by_obstacle() -> bool:
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		# 只关心逆着移动方向的墙面；地面法线竖直，不会触发跳跃。
		if collision.get_normal().x * _move_direction > -0.5:
			continue
		var collider := collision.get_collider()
		if collider is Node and _is_player(collider):
			continue
		return true
	return false


func _jump() -> void:
	velocity.y = jump_velocity
	_jump_cooldown = jump_cooldown


# ---------- 受击（原有逻辑） ----------

func enter_hit(hit_or_shoot:int,type:int):
	if(state != State.HIT):
		last_action = state
	state = State.HIT
	velocity.x = 0
	if(hit_or_shoot==0):
		print("hit",type)
		hit_recover_timer = 1
	else:
		print("shoot",type)
		hit_recover_timer = 1
		
func _update_hit(delta):
	hit_recover_timer -= delta
	if hit_recover_timer<=0:
		match last_action:
			State.PATROL:
				_enter_patrol()
			State.CHASE:
				state = State.CHASE
			State.ATTACK:
				_start_attack()
			State.IDLE:
				state = State.IDLE







func _check_attack_hit() -> void:
	if not Globle.is_hit or Globle.attack_hit_id == _last_hit_id:
		return
	for area in hit_detector.get_overlapping_areas():
		if not area.is_in_group(Globle.ATTACK_AREA_GROUP):
			continue
		var attack_type: int = area.get_meta("attack_type", Globle.attack_area_e.idle)
		if attack_type != Globle.enable_attack_area:
			continue
		_last_hit_id = Globle.attack_hit_id
		_on_attack_hit(attack_type)
		return

func _on_attack_hit(attack_type: Globle.attack_area_e) -> void:
	last_hit_attack = attack_type
	hit_received.emit(attack_type)
	

func is_shot(shoot_type:Globle.shoot_type):
	health -= 20
	$"../CanvasLayer/CardBar".change_proggress(50)
	enter_hit(1,shoot_type)


func _on_hit_received(_attack_type: int) -> void:
	health -= 20
	$"../CanvasLayer/CardBar".change_proggress(50)
	enter_hit(0,_attack_type)
	
