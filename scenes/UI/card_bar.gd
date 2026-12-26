extends Control

@onready var Icicle_Machine_Gun : Texture2D = load("res://assets/graphics/spellcard/card200.png")
@onready var Frost_Columns : Texture2D = load("res://assets/graphics/spellcard/card201.png")
@onready var Cold_Sprinkler : Texture2D = load("res://assets/graphics/spellcard/card203.png")
@onready var Perfect_Freeze : Texture2D = load("res://assets/graphics/spellcard/card204.png")
@onready var Fairy_Spin : Texture2D = load("res://assets/graphics/spellcard/card205.png")
@onready var Ice_Tornado : Texture2D = load("res://assets/graphics/spellcard/card206.png")
@onready var Sword_Freezer : Texture2D = load("res://assets/graphics/spellcard/card207.png")
@onready var Great_Crusher : Texture2D = load("res://assets/graphics/spellcard/card208.png")
@onready var Freeze_Atmosphere : Texture2D = load("res://assets/graphics/spellcard/card210.png")
@onready var Insta_Freeze_Beam : Texture2D = load("res://assets/graphics/spellcard/card213.png")

var card_list = [Icicle_Machine_Gun,Frost_Columns,Cold_Sprinkler,Perfect_Freeze,Fairy_Spin,Ice_Tornado,Sword_Freezer,Great_Crusher,Freeze_Atmosphere,Insta_Freeze_Beam]



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func choos_card():
	return card_list[randi_range(0,len(card_list))]
