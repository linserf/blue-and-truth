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

var spellcard_list = []


@onready var card1 = $TextureProgressBar
@onready var card2 = $TextureProgressBar2
@onready var card3 = $TextureProgressBar3
@onready var card4 = $TextureProgressBar4
@onready var card5 = $TextureProgressBar5


var card_list : Array[TextureProgressBar]
var choose_spellcard_list : Array[int] =[-1,-1,-1,-1,-1]

var progress : int = 0
var current_card




# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	card_list.push_back(card1)
	card_list.push_back(card2)
	card_list.push_back(card3)
	card_list.push_back(card4)
	card_list.push_back(card5)
	spellcard_list.push_back(Icicle_Machine_Gun)
	spellcard_list.push_back(Frost_Columns)
	spellcard_list.push_back(Cold_Sprinkler)
	spellcard_list.push_back(Perfect_Freeze)
	spellcard_list.push_back(Fairy_Spin)
	spellcard_list.push_back(Ice_Tornado)
	spellcard_list.push_back(Sword_Freezer)
	spellcard_list.push_back(Great_Crusher)
	spellcard_list.push_back(Freeze_Atmosphere)
	spellcard_list.push_back(Insta_Freeze_Beam)
	
	for card in card_list:
		card.value = 0
	for choose in choose_spellcard_list:
		choose = -1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	update_progress()
	
func choose_card():
	return randi_range(0,len(card_list))

func update_progress():
	if(progress !=500):
		@warning_ignore("integer_division")
		var full_card = progress / 100
		var last_card = progress % 100
		for i in range(0,full_card):
			card_list[i].value = 100
			if choose_spellcard_list[i] == -1:
				choose_spellcard_list[i] = choose_card()
				update_visual(i)
		card_list[full_card].value = last_card
	else:
		for card in card_list:
			card.value = 100
			if choose_spellcard_list[4] == -1:
				choose_spellcard_list[4] = choose_card()
				update_visual(4)

func change_proggress(value):
	progress = min(progress+value,500)
	
func update_visual(index):
	if choose_spellcard_list[index] != -1:
		card_list[index].get_child(0).texture = spellcard_list[choose_spellcard_list[index]]
		card_list[index].get_child(0).visible = true
	
