extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$VBoxContainer/TextureProgressBar.value = 100
	$VBoxContainer/TextureProgressBar2.value = 100


func update_hp(value:int):
	$VBoxContainer/TextureProgressBar.value = value

func update_mp(value:int):
	$VBoxContainer/TextureProgressBar2.value = value
