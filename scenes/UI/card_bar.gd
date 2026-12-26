extends Control

@onready var Icicle_Machine_Gun : Texture2D = load("res://assets/graphics/spellcard/card200.png")
@onready var Frost_Columns : Texture2D = load("res://assets/graphics/spellcard/card201.png")
@onready var Cold_Sprinkler : Texture2D = load("res://assets/graphics/spellcard/card202.png")
@onready var Super_Ice_Kick : Texture2D = load("res://assets/graphics/spellcard/card203.png")
@onready var Perfect_Freeze : Texture2D = load("res://assets/graphics/spellcard/card204.png")
@onready var Fairy_Spin : Texture2D = load("res://assets/graphics/spellcard/card205.png")
@onready var Ice_Tornado : Texture2D = load("res://assets/graphics/spellcard/card206.png")
@onready var Sword_Freezer : Texture2D = load("res://assets/graphics/spellcard/card207.png")
@onready var Great_Crusher : Texture2D = load("res://assets/graphics/spellcard/card208.png")
@onready var Freeze_Atmosphere : Texture2D = load("res://assets/graphics/spellcard/card210.png")
@onready var Insta_Freeze_Beam : Texture2D = load("res://assets/graphics/spellcard/card213.png")


var spellcard_list = []
var spellcard_cost = [2,4,3,3,5,2,4,3,5,3,3]

@onready var card1 = $TextureProgressBar
@onready var card2 = $TextureProgressBar2
@onready var card3 = $TextureProgressBar3
@onready var card4 = $TextureProgressBar4
@onready var card5 = $TextureProgressBar5


var card_list : Array[TextureProgressBar]
var choose_spellcard_list : Array[int] =[-1,-1,-1,-1,-1]

var progress : int = 0
var current_card
var can_cost_card :int =0




# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	card_list.push_back(card1)
	card_list.push_back(card2)
	card_list.push_back(card3)
	card_list.push_back(card4)
	card_list.push_back(card5)

	spellcard_list = [Icicle_Machine_Gun,Frost_Columns,Cold_Sprinkler,Super_Ice_Kick,Perfect_Freeze,Fairy_Spin,Ice_Tornado,Sword_Freezer,Great_Crusher,Freeze_Atmosphere,Insta_Freeze_Beam]
	for card in card_list:
		card.value = 0
	for choose in choose_spellcard_list:
		choose = -1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#if Input.is_action_just_pressed("attack"):
	#	change_proggress(20)
	#if Input.is_action_just_pressed("spellcard"):
	#	cost_card()
	update_progress()
	
func choose_card():
	return randi_range(0,len(spellcard_list)-1)

func update_progress():
	if(progress !=500):
		@warning_ignore("integer_division")
		var full_card = progress / 100
		var last_card = progress % 100
		can_cost_card = full_card
		for i in range(0,full_card):
			card_list[i].value = 100
			if choose_spellcard_list[i] == -1:
				choose_spellcard_list[i] = choose_card()
				update_visual(i)
		card_list[full_card].value = last_card
		for i in range(full_card+1,len(card_list)):
			card_list[i].value = 0
	else:
		can_cost_card = 5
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
	else:
		card_list[index].get_child(0).visible = false
		
		
func get_card():
	return choose_spellcard_list[0]

func check_cost():
	var cost = spellcard_cost[choose_spellcard_list[0]]
	if cost > can_cost_card:
		return false
	else:
		return true
	
	
func cost_card():
	if choose_spellcard_list[0] != -1:
		var cost = spellcard_cost[choose_spellcard_list[0]]
		if check_cost():
			progress -= cost*100
			for i in range(0, len(choose_spellcard_list)):
				if i < cost:
					choose_spellcard_list[i] = choose_spellcard_list[i+cost] if i+cost < 5 else -1
				else:
					choose_spellcard_list[i] = -1
			update_progress()
			for i in range(0, len(choose_spellcard_list)):
				update_visual(i)
				
			
			
