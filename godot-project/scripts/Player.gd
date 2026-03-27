extends CharacterBody2D

# =============================================================
# Player.gd — プレイヤー（主人公）の制御スクリプト
#
# 2Dプラットフォーマー操作。Tabでヒロインと操作切替。
# =============================================================

const SPEED = 200.0
const JUMP_VELOCITY = -350.0
const GRAVITY = 980.0

var params: Dictionary = {}
var is_walking: bool = false
var walk_phase: float = 0.0
var visual_height_cm: float = 160.0
var dir: int = 1  # 1=右向き, -1=左向き
var shirt_color: String = "#5b8cbf"
var pants_color: String = "#3a3a5a"

var is_active: bool = true  # 操作中かどうか

@onready var drawer: Node2D = $CharacterDrawer
@onready var collision_shape: CollisionShape2D = $CollisionShape

func _ready() -> void:
	params = Global.protagonist_params.duplicate()
	visual_height_cm = params["height"]
	_update_collision_shape()

func _physics_process(delta: float) -> void:
	# 重力
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if is_active:
		# ジャンプ
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY

		# 左右移動
		var input_dir = Input.get_axis("move_left", "move_right")
		if input_dir != 0:
			velocity.x = input_dir * SPEED
			dir = 1 if input_dir > 0 else -1
			is_walking = true
			walk_phase += delta * 8.0
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED * 0.2)
			is_walking = false

		# キャラクター切替
		if Input.is_action_just_pressed("switch_character"):
			_switch_to_heroine()

		# インタラクト
		if Input.is_action_just_pressed("interact"):
			_try_interact()
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * 0.2)
		is_walking = false

	move_and_slide()
	drawer.queue_redraw()

func _update_collision_shape() -> void:
	if collision_shape and collision_shape.shape is RectangleShape2D:
		var h_px = visual_height_cm * Global.CM_TO_PX
		collision_shape.shape.size = Vector2(30, h_px)
		collision_shape.position = Vector2(0, -h_px / 2.0)

func _switch_to_heroine() -> void:
	is_active = false
	Global.active_character = "heroine"
	var heroine = get_parent().get_node_or_null("Heroine")
	if heroine:
		heroine.is_active = true

func _try_interact() -> void:
	# インタラクション範囲内のオブジェクトを検出
	var interact_area = get_node_or_null("InteractArea")
	if interact_area and interact_area is Area2D:
		for body in interact_area.get_overlapping_bodies():
			if body.has_method("on_interact"):
				body.on_interact(self)
		for area in interact_area.get_overlapping_areas():
			if area.has_method("on_interact"):
				area.on_interact(self)
