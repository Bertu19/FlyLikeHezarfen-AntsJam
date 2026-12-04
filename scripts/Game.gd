extends Node2D

@onready var parallax_bg: ParallaxBackground = $ParallaxBackground
@onready var player: CharacterBody2D = $Player
@onready var spawn_timer: Timer = $SpawnTimer

var score_label: Label
var game_over_panel: Control
var stats_label: Label
var retry_btn: Button
var workshop_btn: Button

var seagull_scene = preload("res://scenes/Seagull.tscn")
var rock_scene = preload("res://scenes/Rock.tscn")
var coin_scene = preload("res://scenes/Coin.tscn")
var tailwind_scene = preload("res://scenes/Tailwind.tscn")

var scroll_speed: float = 110.0
var distance: float = 0.0
var avoided_count: int = 0
var score: int = 0
var is_game_over: bool = false
var shake_amount: float = 0.0

func _ready():
	MusicManager.play_game_music()
	_bind_ui_nodes()
	
	if game_over_panel:
		game_over_panel.visible = false
	if player:
		player.died.connect(on_player_died)
	if spawn_timer:
		spawn_timer.timeout.connect(_on_spawn_timer_timeout)
		spawn_timer.wait_time = 1.55
		spawn_timer.start()
	if retry_btn:
		retry_btn.pressed.connect(_on_retry_pressed)
	if workshop_btn:
		workshop_btn.pressed.connect(_on_workshop_pressed)

func _bind_ui_nodes():
	# Düğümler hangi ara kapsayıcının (VBoxContainer vb.) altında olursa olsun otomatik bul
	score_label = find_child("ScoreLabel", true, false) as Label
	game_over_panel = find_child("GameOverPanel", true, false) as Control
	stats_label = find_child("StatsLabel", true, false) as Label
	retry_btn = find_child("RetryButton", true, false) as Button
	workshop_btn = find_child("WorkshopButton", true, false) as Button
	
	# Eğer düğüm isimleri farklı verilmişse türlerine göre yedek eşleştirme yap
	var hud = get_node_or_null("HUD")
	if hud:
		if not game_over_panel:
			for child in hud.find_children("*", "Panel", true, false):
				game_over_panel = child
				break
		if not score_label:
			for lbl in hud.find_children("*", "Label", true, false):
				if not game_over_panel or not game_over_panel.is_ancestor_of(lbl):
					score_label = lbl
					break
		if game_over_panel:
			if not stats_label:
				var panel_labels = game_over_panel.find_children("*", "Label", true, false)
				if panel_labels.size() > 0:
					stats_label = panel_labels[panel_labels.size() - 1]
			var panel_btns = game_over_panel.find_children("*", "Button", true, false)
			if not retry_btn and panel_btns.size() > 0:
				retry_btn = panel_btns[0]
			if not workshop_btn and panel_btns.size() > 1:
				workshop_btn = panel_btns[1]

func _process(delta):
	if shake_amount > 0.0:
		position = Vector2(randf_range(-shake_amount, shake_amount), randf_range(-shake_amount, shake_amount))
		shake_amount = lerp(shake_amount, 0.0, 12.0 * delta)
	else:
		position = Vector2.ZERO

	if is_game_over:
		return
	
	scroll_speed = min(320.0, 110.0 + (distance * 0.45))
	parallax_bg.scroll_offset.x -= scroll_speed * delta
	
	distance += (scroll_speed * 0.1) * delta
	score = int(distance) + (avoided_count * 15)
	if score_label:
		score_label.text = "Distance: %dm  |  Score: %d  |  Akce: %d" % [int(distance), score, GameManager.gold]

func _on_spawn_timer_timeout():
	if is_game_over:
		return
	
	var difficulty_mult = 1.0 + min(distance / 300.0, 1.2)
	
	var spawn_count = 1
	if distance > 80 and randf() < 0.45:
		spawn_count = 2
	if distance > 200 and randf() < 0.35:
		spawn_count = 3
	
	for i in range(spawn_count):
		if randf() < 0.65:
			var seagull = seagull_scene.instantiate()
			seagull.position = Vector2(510 + (i * 35), randf_range(30, 215))
			seagull.base_speed = (scroll_speed + 25.0) * difficulty_mult
			add_child(seagull)
		else:
			var rock = rock_scene.instantiate()
			rock.position = Vector2(randf_range(250, 470) + (i * 25), 275)
			rock.speed_mult = difficulty_mult
			add_child(rock)
	
	if randf() < 0.55:
		var coin = coin_scene.instantiate()
		coin.position = Vector2(510, randf_range(40, 200))
		coin.speed = scroll_speed
		add_child(coin)
	elif randf() < 0.22:
		var tw = tailwind_scene.instantiate()
		tw.position = Vector2(520, randf_range(50, 190))
		tw.speed = scroll_speed * 0.9
		add_child(tw)
	
	spawn_timer.wait_time = max(0.45, 1.55 - (distance * 0.0045))

func add_avoided_score():
	if not is_game_over:
		avoided_count += 1

func on_player_died():
	is_game_over = true
	spawn_timer.stop()
	shake_amount = 8.0
	
	var earned_gold = int(distance / 5.0) + (avoided_count * 2)
	if GameManager.wing_style == "phoenix":
		earned_gold = int(earned_gold * 1.25)
	
	GameManager.gold += earned_gold
	if int(distance) > GameManager.best_distance:
		GameManager.best_distance = int(distance)
	GameManager.save_game()
	
	if stats_label:
		stats_label.text = "Distance: %dm  (Best: %dm)\nSeagulls Dodged: %d\nEarned: +%d Akce  (Total: %d)" % [
			int(distance), GameManager.best_distance, avoided_count, earned_gold, GameManager.gold
		]
	if game_over_panel:
		game_over_panel.visible = true

func _on_retry_pressed():
	get_tree().reload_current_scene()

func _on_workshop_pressed():
	get_tree().change_scene_to_file("res://scenes/WingDesigner.tscn")
