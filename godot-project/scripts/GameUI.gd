extends CanvasLayer

# =============================================================
# GameUI.gd — ゲームUI管理
#
# 身長メーター、成長水の確認ダイアログ、セリフ表示を管理する。
# =============================================================

@onready var height_label: Label = $HeightPanel/HeightLabel
@onready var height_bar: ProgressBar = $HeightPanel/HeightBar
@onready var dialog_panel: PanelContainer = $DialogPanel
@onready var dialog_text: RichTextLabel = $DialogPanel/VBox/DialogText
@onready var dialog_buttons: HBoxContainer = $DialogPanel/VBox/Buttons
@onready var drink_button: Button = $DialogPanel/VBox/Buttons/DrinkButton
@onready var skip_button: Button = $DialogPanel/VBox/Buttons/SkipButton
@onready var speech_panel: PanelContainer = $SpeechPanel
@onready var speech_label: RichTextLabel = $SpeechPanel/SpeechLabel

var _pending_water: Node = null
var _pending_water_size: int = -1

func _ready() -> void:
	add_to_group("game_ui")
	dialog_panel.visible = false
	speech_panel.visible = false
	drink_button.pressed.connect(_on_drink_pressed)
	skip_button.pressed.connect(_on_skip_pressed)
	Global.height_changed.connect(_on_height_changed)
	_update_height_display()

func _process(_delta: float) -> void:
	_update_height_display()

func _update_height_display() -> void:
	var h = Global.heroine_params["height"]
	height_label.text = "ヒロイン身長: %.1fcm" % h
	height_bar.min_value = 150.0
	height_bar.max_value = 300.0
	height_bar.value = h

# ─── 成長水ダイアログ ────────────────────────────────────────

func show_growth_dialog(water_node: Node, water_size: int, info: Dictionary) -> void:
	_pending_water = water_node
	_pending_water_size = water_size

	dialog_text.text = "[center]成長水（%s）\n[b]+%.0f〜%.0fcm[/b] 成長します\n\n飲みますか？[/center]" % [
		info["label"], info["min"], info["max"]
	]
	drink_button.text = "飲む（+%d〜%dcm）" % [int(info["min"]), int(info["max"])]
	skip_button.text = "やめておく"

	dialog_panel.visible = true
	get_tree().paused = true

func _on_drink_pressed() -> void:
	get_tree().paused = false
	dialog_panel.visible = false

	if _pending_water and _pending_water.has_method("consume"):
		var amount = _pending_water.consume()
		_show_growth_speech(amount)

	_pending_water = null

func _on_skip_pressed() -> void:
	get_tree().paused = false
	dialog_panel.visible = false
	_pending_water = null

# ─── セリフ表示 ──────────────────────────────────────────────

func _show_growth_speech(amount: float) -> void:
	var tier = Global.get_heroine_height_tier()
	var h = Global.heroine_params["height"]
	var text = _get_growth_line(tier, amount, h)

	speech_label.text = "[center]%s\n[color=gray](+%.1fcm → %.1fcm)[/color][/center]" % [text, amount, h]
	speech_panel.visible = true

	# 3秒後に自動で非表示
	var tween = create_tween()
	tween.tween_interval(3.0)
	tween.tween_callback(func(): speech_panel.visible = false)

func _get_growth_line(tier: String, amount: float, height: float) -> String:
	# 身長帯・状況に応じたセリフ
	match tier:
		"curious":
			if height < 175.0:
				return "「…飲んでみる。どうなるんだろう」"
			else:
				return "「また変わった。おもしろい」"
		"surprised":
			if amount > 15.0:
				return "「…こんなに大きくなるとは思わなかった」"
			else:
				return "「…前より、全部が小さく見える」"
		"accepting":
			return "「あなたのいる場所が、遠くなってきた」"
		"serene":
			return "「ここからだと、あなたがよく見える」"
		_:
			return "「…大きくなった」"

func _on_height_changed(_old: float, _new: float) -> void:
	_update_height_display()

# ─── 汎用セリフ表示 ──────────────────────────────────────────

func show_speech(text: String, duration: float = 2.5) -> void:
	speech_label.text = "[center]%s[/center]" % text
	speech_panel.visible = true
	var tween = create_tween()
	tween.tween_interval(duration)
	tween.tween_callback(func(): speech_panel.visible = false)
