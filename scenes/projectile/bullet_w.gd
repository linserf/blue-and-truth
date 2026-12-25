extends RigidBody2D
var face : float
var timer : float
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer += delta
	if timer >= 0.5 :
		constant_force = Vector2(0,0)

func setup(pos:Vector2,dir:Vector2):
	position = pos
	face = dir.x
	freeze = true
	
	
func fire():
	freeze = false
	add_constant_central_force(Vector2(2000*face,-6000))
	
func _on_body_entered(body: Node) -> void:
	if body.name != "Crino":
		if "is_shot" in body:
			body.is_shot(Globle.shoot_type.shootW)
		queue_free()
