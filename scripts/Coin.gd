extends Area2D

var speed: float = 120.0
var start_y: float = 0.0

func _ready():
	start_y = position.y
	body_entered.connect(_on_body_entered)

func _process(delta):
	position.x -= speed * delta
	position.y = start_y + sin(Time.get_ticks_msec() * 0.006) * 6.0
	rotation += 3.0 * delta
	if position.x < -20:
		queue_free()

func _on_body_entered(body):
	if body.name == "Player":
		GameManager.gold += 5
		MusicManager.play_sfx("coin")
		queue_free()
