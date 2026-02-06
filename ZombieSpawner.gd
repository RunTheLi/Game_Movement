#ZombieSpawner.gd
extends Node2D

@export var zombie_scene: PackedScene
@export var spawn_radius: float = 300
@export var max_zombies: int = 10
@export var spawn_interval: float = 5.0

@onready var timer: Timer = $Timer

func _ready():
	timer.wait_time = spawn_interval
	timer.timeout.connect(spawn_zombie)
	timer.start()
	
func spawn_zombie():
	var zombies = get_tree().get_nodes_in_group("Zombie")
	if zombies.size() >= max_zombies:
		return
		
	var zombie = zombie_scene.instantiate()
	get_parent().add_child(zombie)
	
	var angle = randf() * TAU
	var offset = Vector2(cos(angle), sin(angle)) * spawn_radius
	zombie.global_position = global_position + offset
