extends CharacterBody2D

signal died

@export var base_flap_force: float = -230.0
@export var base_gravity: float = 520.0

@onready var body_sprite: Sprite2D = $BodySprite
@onready var wing_sprite: Sprite2D = $WingSprite
@onready var wing_particles: GPUParticles2D = $WingParticles

var flap_force: float = -230.0
var gravity: float = 520.0
var is_dead: bool = false
var tailwind_timer: float = 0.0

var wing_textures = {
	"classic": preload("res://assets/sprites/wing_classic.png"),
	"motor": preload("res://assets/sprites/wing_motor.png"),
	"phoenix": preload("res://assets/sprites/wing_phoenix.png")
}

func _ready():
	apply_wing_customization()

func apply_wing_customization():
	if wing_textures.has(GameManager.wing_style):
		wing_sprite.texture = wing_textures[GameManager.wing_style]
	
	# Kanat türüne göre fiziksel oynanış farkları
	match GameManager.wing_style:
		"classic":
			flap_force = base_flap_force
			gravity = base_gravity
		"motor":
			flap_force = base_flap_force * 1.22 # Daha güçlü tırmanış
			gravity = base_gravity
		"phoenix":
			flap_force = base_flap_force * 1.08
			gravity = base_gravity * 0.80 # Çok daha hafif süzülüş
	
	if GameManager.particle_effect == "none":
		wing_particles.emitting = false
	else:
		wing_particles.emitting = true
		var mat = wing_particles.process_material as ParticleProcessMaterial
		match GameManager.particle_effect:
			"wind":
				wing_particles.modulate = Color(0.9, 0.98, 1.0, 0.95)
				if mat: mat.scale_min = 3.0; mat.scale_max = 5.0
			"sparks":
				wing_particles.modulate = Color(1.0, 0.35, 0.05, 1.0)
				if mat: mat.scale_min = 4.0; mat.scale_max = 6.5
			"gold_dust":
				wing_particles.modulate = Color(1.0, 0.85, 0.1, 1.0)
				if mat: mat.scale_min = 3.5; mat.scale_max = 6.0

func activate_tailwind(duration: float = 2.5):
	tailwind_timer = duration
	modulate = Color(0.6, 1.0, 1.0, 1.0) # Rüzgar kalkanı parlaması

func _physics_process(delta):
	if is_dead:
		return
	
	if tailwind_timer > 0.0:
		tailwind_timer -= delta
		if tailwind_timer <= 0.0:
			modulate = Color.WHITE
	
	velocity.y += gravity * delta
	
	if Input.is_action_just_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		velocity.y = flap_force
		wing_sprite.rotation_degrees = -28
		MusicManager.play_sfx("flap")
	else:
		wing_sprite.rotation_degrees = lerp(wing_sprite.rotation_degrees, 18.0, 8.0 * delta)
	
	rotation_degrees = clamp(velocity.y * 0.08, -22.0, 32.0)
	move_and_slide()
	
	if position.y < 10:
		position.y = 10
		velocity.y = 0
	elif position.y > 260:
		die(true) # Yere/denize çakılma her zaman öldürür

func die(force_kill: bool = false):
	if is_dead:
		return
	# Arka rüzgar (Tailwind) aktifse martı veya taş çarpmasını savuştur!
	if tailwind_timer > 0.0 and not force_kill:
		return
	
	is_dead = true
	wing_particles.emitting = false
	MusicManager.play_sfx("crash")
	emit_signal("died")
