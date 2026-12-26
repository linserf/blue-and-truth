extends CharacterBody2D


var direction_x :float
var speed:int = 200
var flshstep_speed = 700
var face : int = 1
var jump_length: int = 500
var is_hitwall: bool = false
var crush: bool = false
var health: int = 100
var mana: float = 100


var mana_recover_timer:float

enum AttackSPhase { NONE, START, MIDDLE, END }
var attack_s_phase : AttackSPhase = AttackSPhase.NONE
var attack_s_timer : float = 0.0

@export var last_action : Globle.action = Globle.action.idle
@export var is_flashstep:bool = false
@export var can_break :bool = true
@export var is_hover :bool = false
@export var is_done:bool = false

@export var move:bool = true

signal shot(pos,dir,shoot_type)
signal fire()

@onready var animation_tree: AnimationTree = $Animation/AnimationTree
@onready var move_state_machine = animation_tree.get("parameters/MoveStateMachine/playback")
@onready var action_state_machine = animation_tree.get("parameters/ActionStateMachine/playback")
@onready var attack_areas: Dictionary = {
	Globle.attack_area_e.attackG1: $Node2D/AttackArea/attackG1,
	Globle.attack_area_e.attackG2: $Node2D/AttackArea/attackG2,
	Globle.attack_area_e.attackG3: $Node2D/AttackArea/attackG3,
	Globle.attack_area_e.attackW : $Node2D/AttackArea/attackW,
	Globle.attack_area_e.attackS: $Node2D/AttackArea/attackS,
}
@onready var attack_s_start_length: float = $Animation/AnimationPlayer.get_animation("attackS_Start").length
@onready var attack_s_end_length: float = $Animation/AnimationPlayer.get_animation("attackS_end").length

func _ready() -> void:
	add_to_group(Globle.CRINO_GROUP)
	health = 100
	mana = 100
	mana_recover_timer =0
	$"../CanvasLayer/PlayerInfoBar".update_hp(health)
	$"../CanvasLayer/PlayerInfoBar".update_mp(mana)
	for attack_type in attack_areas:
		var area: Area2D = attack_areas[attack_type]
		area.add_to_group(Globle.ATTACK_AREA_GROUP)
		area.set_meta("attack_type", attack_type)

func _physics_process(delta: float) -> void:
	if not crush:
		if not is_hover :
			apply_gravity(delta)
		else:
			velocity.y = 0
		get_input()
		$Node2D.scale.x = face
		if ! is_flashstep:
			velocity.x = direction_x*speed
		else:
			velocity.x = face*flshstep_speed
	move_and_slide()
	_update_attack_s(delta)
	anime()
	mana_recover(delta)
	if last_action == Globle.action.jump and is_on_floor():
		animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
	if is_flashstep and is_hitwall:
		is_flashstep = false
		animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
	
	
	
func apply_gravity(delta):
	velocity.y += get_gravity().y * delta
	
func get_input():

	if (is_on_floor() or (can_break and not is_on_floor())) and move :
		direction_x = Input.get_axis("left","right")
	else:
		direction_x = 0
	if(direction_x>0):
		face = 1
	if(direction_x<0):
		face = -1
	if(Input.is_action_just_pressed("jump"))&&is_on_floor():
		last_action = Globle.action.jump
		velocity.y += -jump_length
		action_state_machine.travel("jump")
		animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	if (Input.is_action_just_pressed("flashstep") and not is_hitwall and can_break and mana >=10):
		consume_mana(10)
		last_action = Globle.action.flshstep
		is_flashstep = true
		action_state_machine.travel("flashstep" )
		animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	if Input.is_action_just_pressed("attack") and can_break:
		if(Input.is_action_pressed("W")):
			action_state_machine.travel("attackW")
			animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		elif(Input.is_action_pressed("S") and not is_on_floor()):
			_start_attack_s()
		else :
			if(last_action == Globle.action.attackG1):
				action_state_machine.travel("attackG2")
				animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

			elif(last_action == Globle.action.attackG2):
				action_state_machine.travel("attackG3")
				animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

			else:
				action_state_machine.travel("attackG1")
				animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	if Input.is_action_just_pressed("shoot") and can_break and mana >=10 :
		if (Input.is_action_pressed("W")):
			action_state_machine.travel("shootW")
			animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		elif(Input.is_action_pressed("S") and is_on_floor()):
			action_state_machine.travel("shootS")
			animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		else:
			last_action = Globle.action.shoot
			if(not is_on_floor() and Input.is_action_pressed("S")):
				action_state_machine.travel("shoot_air")
			else:
				action_state_machine.travel("shoot")
			animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	if Input.is_action_just_pressed("spellcard") and mana >=20 and $"../CanvasLayer/CardBar".check_cost():
		cast_spellcard()
		
	
		
	
	
func anime():
	if(direction_x !=0):
		move_state_machine.travel("Walk")
	else:
		move_state_machine.travel("Idle")
	
		



func _on_hitwall_area_body_entered(body: Node2D) -> void:
	if(body != $"."):
		is_hitwall = true
func _on_hitwall_area_body_exited(body: Node2D) -> void:
	if(body != $"."):
		is_hitwall = false
	
func is_hit():
	Globle.is_hit = true
	Globle.attack_hit_id += 1
	
func hit_end():
	Globle.is_hit = false
	Globle.enable_attack_area = Globle.attack_area_e.idle
	
func shoot():
	consume_mana(10)
	shot.emit(Vector2($".".position.x+(17*face),$".".position.y),Vector2(1*face,0),Globle.shoot_type.shoot)

func shoot_air():
	consume_mana(10)
	shot.emit(Vector2($".".position.x+(17*face),$".".position.y),Vector2(1*face,0.7),Globle.shoot_type.shoot_air)

func shootW_start():
	consume_mana(10)
	shot.emit(Vector2($".".position.x,$".".position.y-30),Vector2(face,0),Globle.shoot_type.shootW)

func shootW_fire():
	fire.emit()
func shootS():
	consume_mana(10)
	shot.emit(Vector2($".".position.x+5*face,$".".position.y+26),Vector2(0,0),Globle.shoot_type.shootS)

func choos_attack_area():
	Globle.is_hit = false
	var attack_type := Globle.attack_area_e.idle
	match last_action:
		Globle.action.attackG1:
			attack_type = Globle.attack_area_e.attackG1
		Globle.action.attackG2:
			attack_type = Globle.attack_area_e.attackG2
		Globle.action.attackG3:
			attack_type = Globle.attack_area_e.attackG3
		Globle.action.attackS_Start:
			attack_type = Globle.attack_area_e.attackS
		Globle.action.attackS_middle:
			attack_type = Globle.attack_area_e.attackS
		Globle.action.attackS_end:
			attack_type = Globle.attack_area_e.attackS
		Globle.action.attackW:
			attack_type = Globle.attack_area_e.attackW
	Globle.enable_attack_area = attack_type

func attackW_move_start():
	velocity = Vector2(500 *face,-500)
	crush = true
func attackW_move_end():
	velocity = Vector2(0,0)
	crush = false

func _start_attack_s() -> void:
	attack_s_phase = AttackSPhase.START
	attack_s_timer = 0.0
	last_action = Globle.action.attackS_Start
	hit_end()
	is_hover = true
	velocity.y = 0.0
	can_break = false
	action_state_machine.travel("attackS_Start")
	animation_tree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

func _update_attack_s(delta: float) -> void:
	match attack_s_phase:
		AttackSPhase.START:
			attack_s_timer += delta
			if action_state_machine.get_current_node() == &"attackS_middle":
				_enter_attack_s_middle()
			elif attack_s_timer >= attack_s_start_length:
				action_state_machine.travel("attackS_middle")
		AttackSPhase.MIDDLE:
			if is_on_floor():
				_enter_attack_s_end()
		AttackSPhase.END:
			attack_s_timer += delta
			if attack_s_timer >= attack_s_end_length:
				_finish_attack_s()

func _enter_attack_s_middle() -> void:
	crush = true
	velocity = Vector2(500*face,500)
	attack_s_phase = AttackSPhase.MIDDLE
	attack_s_timer = 0.0
	last_action = Globle.action.attackS_middle
	is_hover = false
	choos_attack_area()
	is_hit()

func _enter_attack_s_end() -> void:
	crush = false
	velocity = Vector2(0,0)
	attack_s_phase = AttackSPhase.END
	attack_s_timer = 0.0
	last_action = Globle.action.attackS_end
	hit_end()
	velocity.y = 0.0
	action_state_machine.travel("attackS_end")

func _finish_attack_s() -> void:
	attack_s_phase = AttackSPhase.NONE
	attack_s_timer = 0.0
	last_action = Globle.action.idle
	is_hover = false
	can_break = true
	
func take_damage(amount: int) -> void:
	health = maxi(health - amount, 0)
	var info_bar := get_node_or_null("../CanvasLayer/PlayerInfoBar")
	if info_bar:
		info_bar.update_hp(health)


func update_health(delta):
	health = min(health+delta,100)
	$"../CanvasLayer/PlayerInfoBar".update_hp(health)
	
func update_mana(delta):
	mana = min(mana+delta,100)
	$"../CanvasLayer/PlayerInfoBar".update_mp(mana)

func consume_mana(consumption):
	update_mana(-consumption)
	mana_recover_timer = 0.5
	

func mana_recover(delta):
	mana_recover_timer -= delta
	if mana_recover_timer <=0:
		update_mana(50*delta)
		
func cast_spellcard():
	var card = $"../CanvasLayer/CardBar".get_card()
	$"../CanvasLayer/CardBar".cost_card()
	consume_mana(20)
	match card:
		0:
			print("Icicle_Machine_Gun")
		1:
			print("Frost_Columns")
		2:
			print("Cold_Sprinkler")
		3:
			print("Super_Ice_Kick")
		4:
			print("Perfect_Freeze")
		5:
			print("Fairy_Spin")
		6:
			print("Ice_Tornado")
		7:
			print("Sword_Freezer")
		8:
			print("Great_Crusher")
		9:
			print("Freeze_Atmosphere")	
		10:
			print("Insta_Freeze_Beam")
