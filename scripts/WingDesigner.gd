extends Control

@onready var gold_label: Label = find_child("GoldLabel", true, false)
@onready var fly_again_button: Button = find_child("FlyAgainButton", true, false)

var wing_items = [
	{"id": "classic", "price": 0, "card_name": "WingCard1"},
	{"id": "motor", "price": 50, "card_name": "WingCard2"},
	{"id": "phoenix", "price": 150, "card_name": "WingCard3"}
]

var particle_items = [
	{"id": "wind", "price": 30, "card_name": "PartCard1"},
	{"id": "sparks", "price": 80, "card_name": "PartCard2"},
	{"id": "gold_dust", "price": 150, "card_name": "PartCard3"}
]

func _ready():
	MusicManager.play_menu_music()
	
	if fly_again_button:
		fly_again_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/Game.tscn"))
	
	for item in wing_items:
		var card = find_child(item["card_name"], true, false)
		if card:
			var btn: Button = card.get_node("ActionBtn")
			btn.pressed.connect(_on_wing_btn_pressed.bind(item["id"], item["price"]))
	
	for item in particle_items:
		var card = find_child(item["card_name"], true, false)
		if card:
			var btn: Button = card.get_node("ActionBtn")
			btn.pressed.connect(_on_particle_btn_pressed.bind(item["id"], item["price"]))
	
	update_shop_ui()

func _on_wing_btn_pressed(id: String, price: int):
	if id in GameManager.unlocked_wings:
		GameManager.wing_style = id
	elif GameManager.gold >= price:
		GameManager.gold -= price
		GameManager.unlocked_wings.append(id)
		GameManager.wing_style = id
	update_shop_ui()

func _on_particle_btn_pressed(id: String, price: int):
	if id in GameManager.unlocked_particles:
		if GameManager.particle_effect == id:
			GameManager.particle_effect = "none"
		else:
			GameManager.particle_effect = id
	elif GameManager.gold >= price:
		GameManager.gold -= price
		GameManager.unlocked_particles.append(id)
		GameManager.particle_effect = id
	update_shop_ui()

func update_shop_ui():
	if gold_label:
		gold_label.text = "Akce: " + str(GameManager.gold)
	
	for item in wing_items:
		var card = find_child(item["card_name"], true, false)
		if not card:
			continue
		var btn: Button = card.get_node("ActionBtn")
		var id = item["id"]
		var price = item["price"]
		
		if GameManager.wing_style == id:
			btn.text = "EQUIPPED"
			btn.disabled = true
		elif id in GameManager.unlocked_wings:
			btn.text = "EQUIP"
			btn.disabled = false
		else:
			btn.text = str(price) + " Akce"
			btn.disabled = (GameManager.gold < price)
	
	for item in particle_items:
		var card = find_child(item["card_name"], true, false)
		if not card:
			continue
		var btn: Button = card.get_node("ActionBtn")
		var id = item["id"]
		var price = item["price"]
		
		if GameManager.particle_effect == id:
			btn.text = "ACTIVE"
			btn.disabled = false
		elif id in GameManager.unlocked_particles:
			btn.text = "EQUIP"
			btn.disabled = false
		else:
			btn.text = str(price) + " Akce"
			btn.disabled = (GameManager.gold < price)
			
	GameManager.save_game()
