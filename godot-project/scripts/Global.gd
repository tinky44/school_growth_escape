extends Node

# =============================================================
# Global.gd — ゲーム全体の状態管理シングルトン
#
# 身長管理・成長水システム・キャラクターパラメータを一元管理する。
# =============================================================

signal height_changed(old_height: float, new_height: float)
signal growth_water_consumed(amount_cm: float)

const CM_TO_PX: float = 2.0

# ─── キャラクターパラメータ ──────────────────────────────────
# 主人公（固定身長）
var protagonist_params: Dictionary = {
	"height": 160.0,
	"ratio": 7.0,       # 頭身
	"leg_ratio": 47.0,  # 脚の割合(%)
}

# ヒロイン（成長する）
var heroine_params: Dictionary = {
	"height": 170.0,
	"ratio": 6.5,       # 頭身（成長に応じて変化）
	"leg_ratio": 46.0,  # 脚の割合(%)（成長に応じて変化）
}

# ─── 成長水システム ─────────────────────────────────────────
enum WaterSize { SMALL, NORMAL, LARGE }

const WATER_GROWTH: Dictionary = {
	WaterSize.SMALL:  {"min": 3.0, "max": 5.0, "label": "少量瓶"},
	WaterSize.NORMAL: {"min": 8.0, "max": 12.0, "label": "通常瓶"},
	WaterSize.LARGE:  {"min": 20.0, "max": 30.0, "label": "大瓶"},
}

# 成長履歴
var growth_history: Array = []  # [{height, amount, stage}]

# ─── ゲーム状態 ──────────────────────────────────────────────
var current_stage_id: String = "s01"
var active_character: String = "protagonist"  # "protagonist" or "heroine"

# ─── 身体計測値の計算 ─────────────────────────────────────────

## 身長からプロポーション（頭身・脚比率）を自動計算する
## 170cm=6.5頭身 → 200cm=8頭身 → 230cm=10頭身
static func calc_ratio_from_height(height_cm: float) -> float:
	return clampf(6.5 + (height_cm - 170.0) / 20.0, 5.0, 12.0)

## 身長から脚比率を計算（背が伸びるほど脚が長くなる）
static func calc_leg_ratio_from_height(height_cm: float) -> float:
	return clampf(46.0 + (height_cm - 170.0) * 0.1, 44.0, 55.0)

## 身体計測値をDictionaryで返す（描画システムが使う）
static func get_body_measurements(params: Dictionary) -> Dictionary:
	var height = float(params.get("height", 170.0))
	var ratio = float(params.get("ratio", 7.0))
	var leg_ratio = float(params.get("leg_ratio", 46.0))

	var head = height / ratio
	var leg = height * leg_ratio / 100.0
	var arm = height - leg - head  # 胴体部分（頭と脚を引いた残り）
	var shoulder = clampf(head * 1.2 + (height - 160.0) * 0.05, 25.0, 50.0)
	var neck = head * 0.22

	return {
		"height": height,
		"head": head,
		"arm": arm,       # 胴体長（股→肩）
		"leg": leg,
		"shoulder": shoulder,
		"ratio": ratio,
		"legRatio": leg_ratio,
		"neck": neck,
	}

# ─── 成長水を飲む ────────────────────────────────────────────

## 成長水を飲ませる。成長量を返す。
func drink_growth_water(size: WaterSize) -> float:
	var info = WATER_GROWTH[size]
	var amount = randf_range(info["min"], info["max"])
	amount = snappedf(amount, 0.1)  # 0.1cm単位に丸め

	var old_height = heroine_params["height"]
	heroine_params["height"] += amount

	# プロポーション自動更新
	heroine_params["ratio"] = calc_ratio_from_height(heroine_params["height"])
	heroine_params["leg_ratio"] = calc_leg_ratio_from_height(heroine_params["height"])

	# 履歴記録
	growth_history.append({
		"height": heroine_params["height"],
		"amount": amount,
		"stage": current_stage_id,
	})

	height_changed.emit(old_height, heroine_params["height"])
	growth_water_consumed.emit(amount)
	return amount

## 感情トリガーによる自然成長（小さめ）
func emotional_growth(amount_cm: float) -> void:
	var clamped = clampf(amount_cm, 2.0, 5.0)
	var old_height = heroine_params["height"]
	heroine_params["height"] += clamped
	heroine_params["ratio"] = calc_ratio_from_height(heroine_params["height"])
	heroine_params["leg_ratio"] = calc_leg_ratio_from_height(heroine_params["height"])

	growth_history.append({
		"height": heroine_params["height"],
		"amount": clamped,
		"stage": current_stage_id,
	})

	height_changed.emit(old_height, heroine_params["height"])

# ─── 身長判定ヘルパー ────────────────────────────────────────

## ヒロインが指定の高さ(cm)に届くか
func heroine_can_reach(height_cm: float) -> bool:
	# 腕を伸ばした高さ ≈ 身長 × 1.25
	return heroine_params["height"] * 1.25 >= height_cm

## ヒロインが指定の高さ(cm)の通路を通れるか
func heroine_can_pass(doorway_height_cm: float) -> bool:
	return heroine_params["height"] <= doorway_height_cm

## ヒロインの現在の身長帯を返す（セリフ分岐等に使用）
func get_heroine_height_tier() -> String:
	var h = heroine_params["height"]
	if h <= 180.0:
		return "curious"     # 好奇心
	elif h <= 200.0:
		return "surprised"   # 驚き・戸惑い
	elif h <= 220.0:
		return "accepting"   # 受容・頼もしさ
	else:
		return "serene"      # 静けさ

# ─── セーブ・ロード ──────────────────────────────────────────

func get_save_data() -> Dictionary:
	return {
		"heroine_params": heroine_params.duplicate(),
		"protagonist_params": protagonist_params.duplicate(),
		"growth_history": growth_history.duplicate(),
		"current_stage_id": current_stage_id,
	}

func load_save_data(data: Dictionary) -> void:
	heroine_params = data.get("heroine_params", heroine_params)
	protagonist_params = data.get("protagonist_params", protagonist_params)
	growth_history = data.get("growth_history", [])
	current_stage_id = data.get("current_stage_id", "s01")
