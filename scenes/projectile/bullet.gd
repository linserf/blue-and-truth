extends Area2D
var direction:Vector2
var speed :int = 700
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position +=direction*speed*delta

func setup(pos:Vector2,dir:Vector2):
	position = pos
	direction = dir
	var ang = Vector2(1,0).angle_to(dir)
	$".".rotate(ang)
	if dir.x >0:
		$".".scale.x =1
	else:
		$".".scale.x =-1
	



func _on_body_entered(body: Node2D) -> void:
	if body.name != "Crino":
		if "is_shot" in body:
			body.is_shot(Globle.shoot_type.shoot)
		queue_free()
