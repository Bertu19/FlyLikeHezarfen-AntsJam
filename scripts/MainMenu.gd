extends Control

@onready var start_label = $StartLabel

var timer = 0.0

func _ready():
	# Başlangıçta yazıyı görünür yap
	MusicManager.play_menu_music()
	start_label.visible = true

func _process(delta):
	# Yazının yanıp sönme (blink) efekti
	timer += delta * 4
	start_label.modulate.a = abs(sin(timer))
	
	
	if Input.is_action_just_pressed("ui_accept"): # Space veya Enter
		get_tree().change_scene_to_file("res://scenes/Game.tscn")
