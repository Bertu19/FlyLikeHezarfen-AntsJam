extends Area2D

var speed: float = 110.0

func _ready():
	body_entered.connect(_on_body_entered)

func _process(delta):
	position.x -= speed * delta
	if position.x < -30:
		queue_free()

func _on_body_entered(body):
	if body.name == "Player" and body.has_method("activate_tailwind"):
		body.activate_tailwind(2.5)
		MusicManager.play_sfx("wind")
		queue_free()
