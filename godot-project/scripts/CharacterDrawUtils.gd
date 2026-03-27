class_name CharacterDrawUtils
extends RefCounted

# =============================================================
# CharacterDrawUtils.gd — 図形プリミティブの描画ユーティリティ
#
# tall_life_simulator から移植・簡素化。
# CanvasItemへの基本図形描画をまとめる。
# =============================================================

static func draw_ellipse(canvas: CanvasItem, center: Vector2, rx: float, ry: float, color: Color, angle: float = 0.0):
	var points = PackedVector2Array()
	var segs = 32
	for i in range(segs):
		var ang = PI * 2.0 * i / float(segs)
		var px = cos(ang) * rx
		var py = sin(ang) * ry
		var rotated_px = center.x + px * cos(angle) - py * sin(angle)
		var rotated_py = center.y + px * sin(angle) + py * cos(angle)
		points.append(Vector2(rotated_px, rotated_py))
	canvas.draw_polygon(points, PackedColorArray([color]))

static func draw_limb(canvas: CanvasItem, p1: Vector2, p2: Vector2, width: float, color: Color):
	var d = p2 - p1
	if d.length() <= 0.01:
		return
	var n = Vector2(-d.y, d.x).normalized() * (width / 2.0)
	var pts = PackedVector2Array([p1 - n, p1 + n, p2 + n, p2 - n])
	canvas.draw_polygon(pts, PackedColorArray([color]))
	canvas.draw_circle(p1, width / 2.0, color)
	canvas.draw_circle(p2, width / 2.0, color)

static func draw_trapezoid(canvas: CanvasItem, p_top: Vector2, p_bottom: Vector2, top_width: float, bottom_width: float, color: Color):
	var d = p_bottom - p_top
	if d.length() <= 0.01:
		return
	var n = Vector2(-d.y, d.x).normalized()
	var nt = n * (top_width / 2.0)
	var nb = n * (bottom_width / 2.0)
	var pts = PackedVector2Array([p_top - nt, p_top + nt, p_bottom + nb, p_bottom - nb])
	canvas.draw_polygon(pts, PackedColorArray([color]))

static func draw_rect_shape(canvas: CanvasItem, p_top: Vector2, p_bottom: Vector2, width: float, color: Color):
	var d = p_bottom - p_top
	if d.length() <= 0.01:
		return
	var n = Vector2(-d.y, d.x).normalized() * (width / 2.0)
	var pts = PackedVector2Array([p_top - n, p_top + n, p_bottom + n, p_bottom - n])
	canvas.draw_polygon(pts, PackedColorArray([color]))

static func draw_foot_side(canvas: CanvasItem, ankle: Vector2, foot_w: float, foot_h: float, color: Color):
	var pts = PackedVector2Array([
		ankle,
		ankle + Vector2(foot_w * 0.3, 0.0),
		ankle + Vector2(foot_w, foot_h * 0.4),
		ankle + Vector2(foot_w, foot_h * 0.85),
		ankle + Vector2(foot_w * 0.8, foot_h),
		ankle + Vector2(0.0, foot_h),
	])
	canvas.draw_polygon(pts, PackedColorArray([color]))
