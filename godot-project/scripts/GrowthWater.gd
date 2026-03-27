extends Area2D

# =============================================================
# GrowthWater.gd — 成長水アイテム
#
# ヒロインがインタラクトすると確認ダイアログを表示し、
# 飲むと身長が不可逆的に増加する。
# =============================================================

@export var water_size: Global.WaterSize = Global.WaterSize.NORMAL

var consumed: bool = false

func _ready() -> void:
	_update_visual()

func _update_visual() -> void:
	# 瓶のサイズに応じた見た目（仮: 色付き矩形で表現）
	queue_redraw()

func _draw() -> void:
	if consumed:
		return

	var info = Global.WATER_GROWTH[water_size]
	var bottle_height: float
	var bottle_width: float
	var color: Color

	match water_size:
		Global.WaterSize.SMALL:
			bottle_height = 20.0
			bottle_width = 10.0
			color = Color("#7ec8e3")  # 薄い水色
		Global.WaterSize.NORMAL:
			bottle_height = 35.0
			bottle_width = 14.0
			color = Color("#4a90d9")  # 青
		Global.WaterSize.LARGE:
			bottle_height = 50.0
			bottle_width = 20.0
			color = Color("#2e5cb8")  # 濃い青

	# 瓶の本体
	var rect = Rect2(-bottle_width / 2, -bottle_height, bottle_width, bottle_height)
	draw_rect(rect, color)

	# 瓶の口
	var neck_w = bottle_width * 0.5
	var neck_h = bottle_height * 0.15
	draw_rect(Rect2(-neck_w / 2, -bottle_height - neck_h, neck_w, neck_h), color.lightened(0.2))

	# ラベル（成長量の目安を表示）
	var label_text = "+%d~%dcm" % [int(info["min"]), int(info["max"])]
	draw_string(ThemeDB.fallback_font, Vector2(-bottle_width / 2, -bottle_height / 2 + 4), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)

func on_interact(interactor: Node) -> void:
	if consumed:
		return

	# ヒロインのみが飲める
	if not interactor.is_in_group("heroine"):
		return

	# 確認ダイアログを表示
	var ui = get_tree().get_first_node_in_group("game_ui")
	if ui and ui.has_method("show_growth_dialog"):
		var info = Global.WATER_GROWTH[water_size]
		ui.show_growth_dialog(self, water_size, info)

func consume() -> float:
	if consumed:
		return 0.0
	consumed = true
	var amount = Global.drink_growth_water(water_size)
	queue_redraw()

	# 消費アニメーション（簡易: フェードアウト）
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)

	return amount
