#ItemDrop.gd
extends Area2D

@export var item_id: String = "coin"
@export var amount: int = 1

@export var magnet_range := 80.0
@export var magnet_speed := 300.0

@export var float_height: float = 12
@export var float_time: float = 0.15
@export	var fall_time: float = 0.2

var player: Node2D = null
var is_magnet := false

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))
	player = get_tree().get_first_node_in_group("Player")
	play_drop_animation()

func _process(delta):
	if not player:
		return

	var distance := global_position.distance_to(player.global_position)

	# 👉 เริ่มดูด
	if distance <= magnet_range:
		is_magnet = true

	# 👉 เคลื่อนเข้าหา Player
	if is_magnet:
		global_position = global_position.move_toward(
			player.global_position,
			magnet_speed * delta
		)

func play_drop_animation():
	var start_pos = global_position
	var up_pos = start_pos + Vector2(0, -float_height)

	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	# ลอยขึ้น
	tween.tween_property(self, "global_position", up_pos, float_time)

	# ตกลง
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(self, "global_position", start_pos, fall_time)
	

func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.pick_item(item_id, amount)
		queue_free()
		print(body.name)

	
		
