extends Node

var gold: int = 0
var best_distance: int = 0
var wing_style: String = "classic"
var particle_effect: String = "none"

var unlocked_wings: Array[String] = ["classic"]
var unlocked_particles: Array[String] = []

const SAVE_PATH = "user://save.cfg"

func _ready():
	load_game()

func save_game():
	var cfg = ConfigFile.new()
	cfg.set_value("player", "gold", gold)
	cfg.set_value("player", "best_distance", best_distance)
	cfg.set_value("player", "wing_style", wing_style)
	cfg.set_value("player", "particle_effect", particle_effect)
	cfg.set_value("player", "unlocked_wings", unlocked_wings)
	cfg.set_value("player", "unlocked_particles", unlocked_particles)
	cfg.save(SAVE_PATH)

func load_game():
	var cfg = ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		gold = cfg.get_value("player", "gold", 0)
		best_distance = cfg.get_value("player", "best_distance", 0)
		wing_style = cfg.get_value("player", "wing_style", "classic")
		particle_effect = cfg.get_value("player", "particle_effect", "none")
		unlocked_wings = cfg.get_value("player", "unlocked_wings", ["classic"])
		unlocked_particles = cfg.get_value("player", "unlocked_particles", [])
