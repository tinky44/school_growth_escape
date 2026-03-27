class_name DrawContext
extends RefCounted

# =============================================================
# DrawContext.gd — 描画に必要な情報をまとめるコンテキストオブジェクト
#
# 過去作 tall_life_simulator の DrawContext パターンを継承。
# 描画関数に10個以上の引数を渡す代わりに、このオブジェクト1つを渡す。
# =============================================================

var canvas: CanvasItem

# 身体計測値 (Global.get_body_measurements()の結果)
var m: Dictionary = {}

# ポーズ計算結果
var d: Dictionary = {}

# スケール
var p: float = 2.0  # CM_TO_PX

# 色
var skin_color: Color = Color("#ffe4c4")
var skin_dark: Color = Color("#d9c0a5")
var shirt_color: Color = Color("#ab82a8")
var pants_color: Color = Color("#3a5f8a")

# サイズ
var shoulder_w: float = 0.0
var hip_w: float = 0.0
var thigh_w: float = 0.0
var shin_w: float = 0.0
var arm_w: float = 0.0
var neck_w: float = 0.0
var head_r: float = 0.0

# 向き
var facing: String = "side"  # "side" or "front"
var flip: bool = false
