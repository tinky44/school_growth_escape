class_name CharacterPoseCalculator
extends RefCounted

# =============================================================
# CharacterPoseCalculator.gd — ポーズ計算エンジン
#
# 身長・姿勢に基づいて各パーツの座標を計算する。
# tall_life_simulator から移植・簡素化。
# =============================================================

const WALK_AMP_DEG := 12.0
const CROUCH_BINARY_STEPS := 15

static func calculate_pose_data(m: Dictionary, p: float, is_walking: bool, walk_phase: float, visual_height_cm: float = -1.0) -> Dictionary:
	if visual_height_cm < 0:
		visual_height_cm = float(m.get("height", 170.0))

	var leg_l_angle = 0.0
	var leg_r_angle = 0.0
	var arm_l_angle = 0.0
	var arm_r_angle = 0.0
	var knee_l = 0.1
	var knee_r = 0.1
	var waist_angle = 0.0

	var walk_amp = WALK_AMP_DEG if is_walking else 0.0
	leg_l_angle = walk_amp * sin(walk_phase)
	leg_r_angle = walk_amp * sin(walk_phase + PI)
	arm_l_angle = -walk_amp * 0.6 * sin(walk_phase)
	arm_r_angle = -walk_amp * 0.6 * sin(walk_phase + PI)

	var y_crotch = -float(m["leg"]) * p
	var head_h = float(m["head"]) * p
	var navel_l = (float(m["arm"]) * 0.40) * p
	var chest_l = (float(m["arm"]) * 0.60) * p
	var thigh_l = (float(m["leg"]) * 0.55) * p
	var shin_l = (float(m["leg"]) * 0.45) * p

	# しゃがみ判定
	var is_crouching = visual_height_cm < float(m["height"]) - 0.1
	if is_crouching:
		var crouch_data = _analyze_crouch_height(visual_height_cm, m, p)
		var l_fac: float = float(crouch_data.get("l_fac", 0.0))
		waist_angle = float(crouch_data.get("waist_angle", 0.0))

		knee_l = PI * 0.7 * l_fac
		knee_r = knee_l
		var base_leg = -100.0 * l_fac
		leg_l_angle = base_leg + walk_amp * sin(walk_phase)
		leg_r_angle = base_leg + walk_amp * sin(walk_phase + PI)

		var arm_drop = waist_angle / 1.3
		var base_arm = -45.0 * arm_drop
		arm_l_angle = base_arm - walk_amp * 0.4 * sin(walk_phase)
		arm_r_angle = base_arm - walk_amp * 0.4 * sin(walk_phase + PI)

		var base_leg_rad = base_leg * PI / 180.0
		var dy_base = thigh_l * cos(base_leg_rad) + shin_l * cos(base_leg_rad + knee_l)
		y_crotch = -dy_base

	# 座標計算
	var cx = 0.0
	var cy = y_crotch

	var navel_ang = waist_angle * 0.5
	var navel_x = cx + navel_l * sin(navel_ang)
	var navel_y = cy - navel_l * cos(navel_ang)

	var sx = navel_x + chest_l * sin(waist_angle)
	var sy = navel_y - chest_l * cos(waist_angle)

	var neck_len = float(m["neck"]) * p
	var nx = sx + 2.0 * neck_len * sin(waist_angle)
	var ny = sy - 2.0 * neck_len * cos(waist_angle)

	var hx = nx + (head_h / 2.0) * sin(waist_angle)
	var hy = ny - (head_h / 2.0) * cos(waist_angle)

	return {
		"leg_l_angle": leg_l_angle,
		"leg_r_angle": leg_r_angle,
		"arm_l_angle": arm_l_angle,
		"arm_r_angle": arm_r_angle,
		"knee_l": knee_l,
		"knee_r": knee_r,
		"waist_angle": waist_angle,
		"y_crotch": y_crotch,
		"head_h": head_h,
		"navel_l": navel_l,
		"chest_l": chest_l,
		"thigh_l": thigh_l,
		"shin_l": shin_l,
		"cx": cx, "cy": cy,
		"navel_x": navel_x, "navel_y": navel_y,
		"sx": sx, "sy": sy,
		"nx": nx, "ny": ny,
		"hx": hx, "hy": hy,
		"is_crouching": is_crouching,
	}

# ─── しゃがみ計算（二分探索） ────────────────────────────────

static func _get_crouch_params(t: float) -> Dictionary:
	var MAX_W = 1.3
	var KNEE_START = 0.7 / 1.3
	var w = 0.0
	var l = 0.0
	if t <= KNEE_START:
		w = t * MAX_W
	elif t <= 1.0:
		w = t * MAX_W
		l = ((t - KNEE_START) / (1.0 - KNEE_START)) * 0.4
	else:
		w = MAX_W
		l = 0.4 + (t - 1.0) * 0.6
	return {"w": w, "l": l}

static func _eval_crouch_height(t: float, p: float, th: float, sh: float, wl: float, cl: float, hh: float, m: Dictionary) -> float:
	var params = _get_crouch_params(t)
	var w = params["w"]
	var l = params["l"]

	var knee = PI * 0.7 * l
	var base_leg = -100.0 * l * PI / 180
	var dy = th * cos(base_leg) + sh * cos(base_leg + knee)
	var crotch_y = (th + sh) - dy

	var tor_h = wl * cos(w * 0.5) + cl * cos(w)
	var neck_h = (float(m["neck"]) * p * 2.0) * cos(w)
	var hd_radius = hh * 0.5 * cos(w * 0.5)

	return (th + sh) - crotch_y + tor_h + neck_h + hd_radius

static func _solve_crouch_t(target_px: float, p: float, thigh_l: float, shin_l: float, navel_l: float, chest_l: float, head_h: float, m: Dictionary) -> float:
	var min_t = 0.0
	var max_t = 2.0
	for _i in range(CROUCH_BINARY_STEPS):
		var mid_t = (min_t + max_t) / 2.0
		var hp = _eval_crouch_height(mid_t, p, thigh_l, shin_l, navel_l, chest_l, head_h, m)
		if hp > target_px:
			min_t = mid_t
		else:
			max_t = mid_t
	return (min_t + max_t) / 2.0

static func _analyze_crouch_height(visual_height_cm: float, m: Dictionary, p: float) -> Dictionary:
	if m.is_empty():
		return {"is_crouching": false, "t": 0.0, "waist_angle": 0.0, "l_fac": 0.0}

	var body_height = float(m.get("height", 0.0))
	if visual_height_cm >= body_height - 0.1:
		return {"is_crouching": false, "t": 0.0, "waist_angle": 0.0, "l_fac": 0.0}

	var thigh_l = float(m["leg"]) * 0.55 * p
	var shin_l = float(m["leg"]) * 0.45 * p
	var navel_l = float(m["arm"]) * 0.40 * p
	var chest_l = float(m["arm"]) * 0.60 * p
	var head_h = float(m["head"]) * p
	var target_px = visual_height_cm * p
	var best_t = _solve_crouch_t(target_px, p, thigh_l, shin_l, navel_l, chest_l, head_h, m)
	var crouch_params = _get_crouch_params(best_t)

	return {
		"is_crouching": true,
		"t": best_t,
		"waist_angle": float(crouch_params["w"]),
		"l_fac": float(crouch_params["l"]),
	}
