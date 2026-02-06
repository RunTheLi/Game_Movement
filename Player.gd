#Player.gd
extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_hitbox: Area2D = $AttackHitbox

@export var max_hp: int = 20
@export var speed: float = 200

var current_hp: int
var is_attacking := false
var last_direction := "down"

func _ready():
	current_hp = max_hp
	add_to_group("Player")
	attack_hitbox.monitoring = false
	attack_hitbox.connect("body_entered", Callable(self, "_on_hitbox_body_entered"))

func pick_item(item_id: String, amount: int):
	print("Picked:", item_id, "x", amount)


func _on_hitbox_body_entered(body):
	if body.is_in_group("Zombie"):
		body.take_damage(1, global_position)

func _physics_process(_delta):
	handle_attack()
	handle_movement()
	move_and_slide()
	update_animation()

#--------------------
# MOVEMENT
#--------------------
func handle_movement():
	if is_attacking:
		velocity = Vector2.ZERO
		return

	var input_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_direction * speed

#--------------------
# ATTACK
#--------------------
func handle_attack():
	if Input.is_action_just_pressed("attack") and not is_attacking:
		is_attacking = true
		velocity = Vector2.ZERO
		
		set_attack_hitbox()
		attack_hitbox.monitoring = true
		
		animated_sprite.play("attack_" + last_direction)

#--------------------
# ANIMATION
#--------------------
func update_animation():
	if is_attacking:
		return

	if velocity == Vector2.ZERO:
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

#--------------------
# HITBOX POSITION
#--------------------
func set_attack_hitbox():
	var offset := Vector2.ZERO

	match last_direction:
		"up": offset = Vector2(0, -16)
		"down": offset = Vector2(0, 16)
		"left": offset = Vector2(-16, 0)
		"right": offset = Vector2(16, 0)

	attack_hitbox.position = offset

#--------------------
# ATTACK END
#--------------------
func _on_animated_sprite_2d_animation_finished():
	if animated_sprite.animation.begins_with("attack"):
		is_attacking = false
		attack_hitbox.monitoring = false
		animated_sprite.play("idle")

#--------------------
# TAKE DEMAGE
#--------------------
func take_damage(amount: int):
	current_hp -= amount
	print("Player HP:", current_hp)
	if current_hp <= 0:
		print("Player is Dead")
		# ตัวอย่าง: ปิดการเคลื่อนที่
		set_process(false)
		animated_sprite.play("Dead")
	
