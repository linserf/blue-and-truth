extends Node2D
var bullet_scene :PackedScene = preload("res://scenes/projectile/bullet.tscn")
var bulletW_scene :PackedScene = preload("res://scenes/projectile/bulletW.tscn")
var bulletS_scene:PackedScene = preload("res://scenes/projectile/bullet_s.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.


func _on_crino_shot(pos: Vector2, dir: Vector2,shoot_type:Globle.shoot_type) -> void:
	if shoot_type == Globle.shoot_type.shoot or shoot_type == Globle.shoot_type.shoot_air:
		var dirList = [dir,dir.rotated(randf_range(PI/96,PI/24)),dir.rotated(randf_range(-PI/24,-PI/96))]
		for i in dirList:
				var bullet = bullet_scene.instantiate() as Area2D
				$Bullets.add_child(bullet)
				bullet.setup(pos,i)
	if shoot_type == Globle.shoot_type.shootW:
		var bulletW = bulletW_scene.instantiate() as RigidBody2D
		$BulletsW.add_child(bulletW)
		bulletW.setup(pos,dir)
	if shoot_type == Globle.shoot_type.shootS:
		var bulletS = bulletS_scene.instantiate() as Area2D
		$BulletsS.add_child(bulletS)
		bulletS.setup(pos)
		


func _on_crino_fire() -> void:
	var bw=$BulletsW.get_children() 
	for i in bw:
		if i.freeze == true  :
			i.fire()
	
