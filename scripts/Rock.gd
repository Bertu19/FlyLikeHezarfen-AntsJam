extends Area2D

var velocity: Vector2 = Vector2(-90, -240)
var speed_mult: float = 1.0
const GRAVITY: float = 260.0

func _ready():
	body_entered.connect(_on_body_entered)
	# Zorluk çarpanına göre daha hızlı ve yüksekten fırlatılan taşlar
	velocity.x = randf_range(-130.0, -60.0) * speed_mult
	velocity.y = randf_range(-275.0, -200.0) * min(speed_mult, 1.35)

func _process(delta):
	velocity.y += (GRAVITY * speed_mult) * delta
	position += velocity * delta
	rotation -= 5.0 * speed_mult * delta
	
	if position.y > 300:
		queue_free()

func _on_body_entered(body):
	if body.name == "Player":
		body.die()
