extends Node2D

# =============================================================
# MainScene.gd — メインシーンの初期化とステージ管理
#
# 成長水の配置、カメラ追従、ステージギミックの管理を行う。
# =============================================================

const GrowthWaterScene = preload("res://scenes/GrowthWater.tscn")

@onready var camera: Camera2D = $Camera2D
@onready var player: CharacterBody2D = $Player
@onready var heroine: CharacterBody2D = $Heroine

func _ready() -> void:
	# S-01 テスト用: 成長水を配置
	_spawn_growth_water(Vector2(700, 510), Global.WaterSize.SMALL)
	_spawn_growth_water(Vector2(900, 510), Global.WaterSize.SMALL)
	_spawn_growth_water(Vector2(1100, 510), Global.WaterSize.NORMAL)

func _process(_delta: float) -> void:
	# カメラを操作中のキャラクターに追従
	var target: Node2D
	if Global.active_character == "protagonist":
		target = player
	else:
		target = heroine

	if target:
		camera.global_position = camera.global_position.lerp(target.global_position + Vector2(0, -200), 0.05)

func _spawn_growth_water(pos: Vector2, size: Global.WaterSize) -> void:
	var water = GrowthWaterScene.instantiate()
	water.position = pos
	water.water_size = size
	add_child(water)
