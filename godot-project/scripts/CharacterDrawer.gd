extends Node2D

# =============================================================
# CharacterDrawer.gd — キャラクター描画オーケストレーター
#
# 親ノードの身体パラメータ・ポーズデータを使って側面ビューを描画する。
# tall_life_simulator の3層アーキテクチャ（オーケストレーション→ビュー→プリミティブ）を簡素化。
# =============================================================

@onready var character = get_parent()

func _draw() -> void:
	var p: float = Global.CM_TO_PX
	var params: Dictionary = character.get("params")
	if params == null or params.is_empty():
		return

	var m = Global.get_body_measurements(params)
	var is_walking: bool = character.get("is_walking") if character.get("is_walking") != null else false
	var walk_phase: float = character.get("walk_phase") if character.get("walk_phase") != null else 0.0
	var visual_h: float = character.get("visual_height_cm") if character.get("visual_height_cm") != null else float(m["height"])
	var dir: int = character.get("dir") if character.get("dir") != null else 1

	var d = CharacterPoseCalculator.calculate_pose_data(m, p, is_walking, walk_phase, visual_h)

	# DrawContextの構築
	var ctx = DrawContext.new()
	ctx.canvas = self
	ctx.m = m
	ctx.p = p
	ctx.d = d
	ctx.skin_color = Color("#ffe4c4")
	ctx.skin_dark = ctx.skin_color.darkened(0.15)
	ctx.shirt_color = Color(character.get("shirt_color")) if character.get("shirt_color") else Color("#ab82a8")
	ctx.pants_color = Color(character.get("pants_color")) if character.get("pants_color") else Color("#3a5f8a")

	var width_scale = 0.35
	ctx.shoulder_w = (float(m.get("shoulder", 35.0))) * p * width_scale
	ctx.hip_w = ctx.shoulder_w * 0.70
	ctx.thigh_w = 9.0 * p
	ctx.shin_w = 6.5 * p
	ctx.arm_w = 5.5 * p
	ctx.neck_w = 4.5 * p
	ctx.head_r = d["head_h"] / 2.0

	# 向きに応じてフリップ
	if dir == -1:
		draw_set_transform(Vector2.ZERO, 0, Vector2(-1, 1))

	_draw_side(ctx)

	if dir == -1:
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _draw_side(ctx: DrawContext) -> void:
	var d = ctx.d
	var p = ctx.p
	var m = ctx.m

	# 足の描画パラメータ
	var foot_h = float(m["height"]) * p / 20.0
	var foot_w = foot_h * 2.2

	# ─── 奥の脚 ───
	var thigh_l = d["thigh_l"]
	var shin_l = d["shin_l"]
	var leg_r_rad = deg_to_rad(d["leg_r_angle"])
	var knee_r = d["knee_r"]

	var hip_r = Vector2(d["cx"] - 3, d["cy"])
	var knee_r_pos = hip_r + Vector2(sin(leg_r_rad), cos(leg_r_rad)) * thigh_l
	var ankle_r = knee_r_pos + Vector2(sin(leg_r_rad + knee_r), cos(leg_r_rad + knee_r)) * (shin_l - foot_h)

	CharacterDrawUtils.draw_limb(ctx.canvas, hip_r, knee_r_pos, ctx.thigh_w, ctx.pants_color.darkened(0.1))
	CharacterDrawUtils.draw_limb(ctx.canvas, knee_r_pos, ankle_r, ctx.shin_w, ctx.skin_dark)
	CharacterDrawUtils.draw_foot_side(ctx.canvas, ankle_r, foot_w * 0.9, foot_h, ctx.skin_dark)

	# ─── 奥の腕 ───
	var arm_r_rad = deg_to_rad(d["arm_r_angle"])
	var shoulder_r = Vector2(d["sx"] - 2, d["sy"])
	var upper_arm_len = d["chest_l"] * 0.9
	var forearm_len = d["chest_l"] * 0.8
	var elbow_r = shoulder_r + Vector2(sin(arm_r_rad), cos(arm_r_rad)) * upper_arm_len
	var hand_r = elbow_r + Vector2(sin(arm_r_rad + 0.3), cos(arm_r_rad + 0.3)) * forearm_len

	CharacterDrawUtils.draw_limb(ctx.canvas, shoulder_r, elbow_r, ctx.arm_w, ctx.shirt_color.darkened(0.1))
	CharacterDrawUtils.draw_limb(ctx.canvas, elbow_r, hand_r, ctx.arm_w * 0.8, ctx.skin_dark)

	# ─── 胴体 ───
	var torso_thickness = ctx.shoulder_w
	var navel_pos = Vector2(d["navel_x"], d["navel_y"])
	var shoulder_pos = Vector2(d["sx"], d["sy"])
	var crotch_pos = Vector2(d["cx"], d["cy"])

	CharacterDrawUtils.draw_trapezoid(ctx.canvas, shoulder_pos, navel_pos, torso_thickness, torso_thickness * 0.85, ctx.shirt_color)
	CharacterDrawUtils.draw_trapezoid(ctx.canvas, navel_pos, crotch_pos, torso_thickness * 0.85, torso_thickness * 0.6, ctx.pants_color)

	# ─── 手前の脚 ───
	var leg_l_rad = deg_to_rad(d["leg_l_angle"])
	var knee_l_val = d["knee_l"]

	var hip_l = Vector2(d["cx"] + 3, d["cy"])
	var knee_l_pos = hip_l + Vector2(sin(leg_l_rad), cos(leg_l_rad)) * thigh_l
	var ankle_l = knee_l_pos + Vector2(sin(leg_l_rad + knee_l_val), cos(leg_l_rad + knee_l_val)) * (shin_l - foot_h)

	CharacterDrawUtils.draw_limb(ctx.canvas, hip_l, knee_l_pos, ctx.thigh_w, ctx.pants_color)
	CharacterDrawUtils.draw_limb(ctx.canvas, knee_l_pos, ankle_l, ctx.shin_w, ctx.skin_color)
	CharacterDrawUtils.draw_foot_side(ctx.canvas, ankle_l, foot_w, foot_h, ctx.skin_color)

	# ─── 手前の腕 ───
	var arm_l_rad = deg_to_rad(d["arm_l_angle"])
	var shoulder_l = Vector2(d["sx"] + 2, d["sy"])
	var elbow_l = shoulder_l + Vector2(sin(arm_l_rad), cos(arm_l_rad)) * upper_arm_len
	var hand_l = elbow_l + Vector2(sin(arm_l_rad + 0.3), cos(arm_l_rad + 0.3)) * forearm_len

	CharacterDrawUtils.draw_limb(ctx.canvas, shoulder_l, elbow_l, ctx.arm_w, ctx.shirt_color)
	CharacterDrawUtils.draw_limb(ctx.canvas, elbow_l, hand_l, ctx.arm_w * 0.8, ctx.skin_color)

	# ─── 首・頭 ───
	var neck_pos = Vector2(d["nx"], d["ny"])
	CharacterDrawUtils.draw_limb(ctx.canvas, shoulder_pos, neck_pos, ctx.neck_w, ctx.skin_color)

	var head_center = Vector2(d["hx"], d["hy"])
	CharacterDrawUtils.draw_ellipse(ctx.canvas, head_center, ctx.head_r, ctx.head_r, ctx.skin_color, d["waist_angle"])

	# 目（簡易）
	var eye_offset = Vector2(ctx.head_r * 0.25, -ctx.head_r * 0.1).rotated(d["waist_angle"])
	ctx.canvas.draw_circle(head_center + eye_offset, ctx.head_r * 0.08, Color.BLACK)
