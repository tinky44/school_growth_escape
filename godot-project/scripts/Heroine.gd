extends CharacterBody2D

# =============================================================
# Heroine.gd — ヒロインの制御スクリプト
#
# プレイヤーが操作を切り替えると直接操作できる。
# 非操作時はプレイヤーに追従する簡易AI。
# 身長がGlobal.heroine_paramsに連動して変化する。
# =============================================================

const SPEED = 180.0
const JUMP_VELOCITY = -330.0
const GRAVITY = 980.0
const FOLLOW_DISTANCE = 80.0  # 追従時の距離

var params: Dictionary = {}
var is_walking: bool = false
var walk_phase: float = 0.0
var visual_height_cm: float = 170.0
var dir: int = 1
var shirt_color: String = "#ab82a8"
var pants_color: String = "#e5d6ba"

var is_active: bool = false
var ceiling_height_cm: float = 999.0  # 現在の天井高さ

@onready var drawer: Node2D = $CharacterDrawer
@onready var collision_shape: CollisionShape2D = $CollisionShape

func _ready() -> void:
	add_to_group("heroine")
	params = Global.heroine_params
	visual_height_cm = params["height"]
	_update_collision_shape()
	Global.height_changed.connect(_on_height_changed)

func _physics_process(delta: float) -> void:
	# パラメータをGlobalから同期
	params = Global.heroine_params

	# 重力
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if is_active:
		_handle_active_input(delta)
	else:
		_handle_follow_ai(delta)

	# 天井によるvisual_height調整
	var target_h = params["height"]
	if ceiling_height_cm < target_h:
		target_h = ceiling_height_cm - 5.0
	visual_height_cm = lerpf(visual_height_cm, target_h, 15.0 * delta)

	move_and_slide()
	_update_collision_shape()
	drawer.queue_redraw()

func _handle_active_input(delta: float) -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir = Input.get_axis("move_left", "move_right")
	if input_dir != 0:
		velocity.x = input_dir * SPEED
		dir = 1 if input_dir > 0 else -1
		is_walking = true
		walk_phase += delta * 8.0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * 0.2)
		is_walking = false

	if Input.is_action_just_pressed("switch_character"):
		_switch_to_player()

	if Input.is_action_just_pressed("interact"):
		_try_interact()

func _handle_follow_ai(delta: float) -> void:
	var player = get_parent().get_node_or_null("Player")
	if player == null:
		is_walking = false
		velocity.x = move_toward(velocity.x, 0, SPEED * 0.2)
		return

	var dist = player.global_position.x - global_position.x
	if abs(dist) > FOLLOW_DISTANCE:
		var move_dir = sign(dist)
		velocity.x = move_dir * SPEED * 0.8
		dir = 1 if move_dir > 0 else -1
		is_walking = true
		walk_phase += delta * 7.0
		# 追従時のジャンプ（プレイヤーが上にいる場合）
		if player.global_position.y < global_position.y - 50 and is_on_floor():
			velocity.y = JUMP_VELOCITY
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * 0.3)
		is_walking = false
		# プレイヤーの方を向く
		if dist > 10:
			dir = 1
		elif dist < -10:
			dir = -1

func _switch_to_player() -> void:
	is_active = false
	Global.active_character = "protagonist"
	var player = get_parent().get_node_or_null("Player")
	if player:
		player.is_active = true

func _try_interact() -> void:
	var interact_area = get_node_or_null("InteractArea")
	if interact_area and interact_area is Area2D:
		for body in interact_area.get_overlapping_bodies():
			if body.has_method("on_interact"):
				body.on_interact(self)
		for area in interact_area.get_overlapping_areas():
			if area.has_method("on_interact"):
				area.on_interact(self)

func _on_height_changed(old_h: float, new_h: float) -> void:
	# 身長変化時にコリジョンを更新
	_update_collision_shape()

func _update_collision_shape() -> void:
	if collision_shape and collision_shape.shape is RectangleShape2D:
		var h_px = visual_height_cm * Global.CM_TO_PX
		collision_shape.shape.size = Vector2(30, h_px)
		collision_shape.position = Vector2(0, -h_px / 2.0)

## ヒロインが通れるかどうかのチェック（外部から呼ばれる）
func can_pass_through(doorway_height_cm: float) -> bool:
	return Global.heroine_can_pass(doorway_height_cm)

## ヒロインが届くかのチェック
func can_reach(target_height_cm: float) -> bool:
	return Global.heroine_can_reach(target_height_cm)
