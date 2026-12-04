extends Area2D

@export var base_speed: float = 140.0
@export var seagull_textures: Array[Texture2D] = []

@onready var sprite: Sprite2D = $Sprite2D

var actual_speed: float = 140.0
var move_dir: Vector2 = Vector2.LEFT
var is_homing: bool = false
var bob_offset: float = 0.0
var bob_speed: float = 6.0

func _ready():
	body_entered.connect(_on_body_entered)
	
	if seagull_textures.size() > 0:
		var idx = randi() % seagull_textures.size()
		sprite.texture = seagull_textures[idx]
		
		if idx == 0:
			# Yavaş martı: Doğduğu anda Hezarfen'in o anki konumuna kilitlenir
			is_homing = true
			actual_speed = base_speed * 0.85
			var player = get_parent().get_node_or_null("Player")
			if player:
				move_dir = (player.global_position - global_position).normalized()
				# Martıyı uçuş yönüne doğru hafifçe döndür (sola baktığı için PI çıkarıyoruz)
				rotation = clamp(move_dir.angle() - PI, -0.5, 0.5)
		else:
			# Hızlı martı: Yatay düzlemde hızla ilerler
			is_homing = false
			actual_speed = base_speed * 1.55
			move_dir = Vector2.LEFT
			bob_speed = 8.5
	
	bob_offset = randf() * TAU

func _process(delta):
	position += move_dir * actual_speed * delta
	
	# Sadece yatay uçan hızlı martıya hafif dalga hareketi ver
	if not is_homing:
		position.y += sin((Time.get_ticks_msec() * 0.001 * bob_speed) + bob_offset) * 20.0 * delta
	
	# Ekranın solundan veya alt/üst sınırından çıktıysa skor ver ve sil
	if position.x < -30 or position.y < -40 or position.y > 310:
		get_parent().add_avoided_score()
		queue_free()

func _on_body_entered(body):
	if body.name == "Player":
		body.die()
