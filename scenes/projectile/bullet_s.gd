extends Area2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Visual.visible = false



func _on_body_entered(body: Node2D) -> void:
	if "is_shot" in body:
		body.is_shot(Globle.shoot_type.shootS)
		$Visual.visible = true
		$GPUParticles2D.restart()
		$GPUParticles2D.emitting = false
		$fadeTimer2.start()

func setup(pos:Vector2):
	position = pos
	$fadeTimer1.start()


func _on_timer_timeout() -> void:
	queue_free()


func _on_fade_timer_2_timeout() -> void:
	queue_free()
