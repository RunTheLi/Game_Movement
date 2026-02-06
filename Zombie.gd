# Zombie.gd
extends CharacterBody2D

# --------------------
# CONFIG
# --------------------
@export var speed: float = 80
@export var max_hp: int = 3
@export var knockback_force: float = 300

@export var detection_radius: float = 200
@export var attack_range: float = 20
@export var attack_damage: int = 1
@export var attack_cooldown: float = 1.5

@export var drop_scene: PackedScene

# --------------------
# STATE
# --------------------
var current_hp: int
var attack_timer := 0.0
var move_timer := 0.0

var is_attacking := false
var last_direction := "down"

var current_direction: Vector2 = Vector2.ZERO
var knockback_velocity: Vector2 = Vector2.ZERO
var player: Node2D = null

var is_dead := false
# --------------------
# NODES
# --------------------
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hp_bar: ProgressBar = $HPBar/ProgressBar
@onready var raycast: RayCast2D = $RayCast2D
# --------------------
# READY
# --------------------
func _ready():
	
	current_hp = max_hp
	add_to_group("Zombie")

	hp_bar.max_value = max_hp
	hp_bar.value = current_hp
	hp_bar.visible = false

	player = get_tree().get_first_node_in_group("Player")

	# Connect animation finished signal
	animated_sprite.animation_finished.connect(_on_animated_sprite_2d_animation_finished)

# --------------------
# PHYSICS
# --------------------
func _physics_process(delta):
	if current_hp <= 0 or is_dead:
		return

	if attack_timer > 0:
		attack_timer -= delta

	move_timer -= delta

	var direction := get_ai_direction()
	direction = avoid_obstacle(direction)

	velocity = direction * speed + knockback_velocity
	move_and_slide()

	# ✅ เช็คชน "หลังจาก" move_and_slide
	if get_slide_collision_count() > 0:
		current_direction = current_direction.rotated(randf_range(-PI/2, PI/2)).normalized()

	# Smooth knockback decay
	knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, 300 * delta)
	if knockback_velocity.length() < 1:
		knockback_velocity = Vector2.ZERO

	update_animation()

# --------------------
# ATTACK
# --------------------
func attack_player():
	if not player or is_attacking:
		return

	is_attacking = true
	attack_timer = attack_cooldown

	player.take_damage(attack_damage)

	var dir = player.global_position - global_position

	if abs(dir.x) > abs(dir.y):
		if dir.x > 0:
			last_direction = "right"
			animated_sprite.play("attack_right")
		else:
			last_direction = "left"
			animated_sprite.play("attack_left")
	else:
		if dir.y > 0:
			last_direction = "down"
			animated_sprite.play("attack_down")
		else:
			last_direction = "up"
			animated_sprite.play("attack_up")

# --------------------
# ANIMATION
# --------------------
func update_animation():
	if is_attacking:
		return # Don't override attack animation

	if velocity.length() < 1:
		animated_sprite.play("idle")
	else:
		if abs(velocity.x) > abs(velocity.y):
			if velocity.x > 0:
				last_direction = "right"
				animated_sprite.play("walk_right")
			else:
				last_direction = "left"
				animated_sprite.play("walk_left")
		else:
			if velocity.y > 0:
				last_direction = "down"
				animated_sprite.play("walk_down")
			else:
				last_direction = "up"
				animated_sprite.play("walk_up")

func _on_animated_sprite_2d_animation_finished():
	if animated_sprite.animation.begins_with("attack"):
		is_attacking = false
		update_animation() # reset to idle or walk
	
	elif animated_sprite.animation.begins_with("death"):
		spawn_drop()
		queue_free()

# --------------------
# DAMAGE / DEATH
# --------------------
func take_damage(amount: int, from_position: Vector2):
	current_hp -= amount
	hp_bar.visible = true
	hp_bar.value = current_hp

	apply_knockback(from_position)

	if current_hp <= 0:
		die()

func apply_knockback(from_position: Vector2):
	var dir = (global_position - from_position).normalized()
	knockback_velocity = dir * knockback_force

func die():
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO
	set_physics_process(false)

	var death_anim = "death_" + last_direction

	if animated_sprite.sprite_frames.has_animation(death_anim):
		animated_sprite.play(death_anim)
	elif animated_sprite.sprite_frames.has_animation("death"):
		animated_sprite.play("death")
	else:
		# fallback ถ้าไม่มี death animation เลย
		spawn_drop()
		queue_free()


func _add_drop(drop):
	get_parent().add_child(drop)

# --------------------
# AI / MOVEMENT
# --------------------
func get_ai_direction() -> Vector2:
	if player:
		var to_player = player.global_position - global_position
		var distance = to_player.length()

		if distance <= detection_radius:
			current_direction = to_player.normalized()

			if distance <= attack_range and attack_timer <= 0:
				attack_player()

			return current_direction

	# เดินสุ่มเฉพาะตอน "ไม่เห็น Player"
	if move_timer <= 0:
		move_timer = randf_range(1.0, 2.0)
		current_direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()

	return current_direction

func avoid_obstacle(direction: Vector2) -> Vector2:
	if direction == Vector2.ZERO:
		return direction

	raycast.target_position = direction.normalized() * 20
	raycast.force_raycast_update()

	if raycast.is_colliding():
		# หมุนหลบแบบสุ่มซ้าย/ขวา
		var angle := randf_range(0.6, 1.2)
		if randf() < 0.5:
			angle = -angle
		return direction.rotated(angle).normalized()

	return direction
		
func spawn_drop():
	if drop_scene:
		var drop = drop_scene.instantiate()
		drop.global_position = global_position
		get_parent().add_child(drop)
