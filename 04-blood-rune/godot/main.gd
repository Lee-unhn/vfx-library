extends Node2D
# 04 血符文：法陣畫出來，符文一個一個亮起來，最後爆開，循環播放
# 調這幾個數字就能改節奏：
const CYCLE_TIME := 2.4   # 一次完整法陣循環（秒）
const RUNE_SCALE := 3.0   # 法陣大小
const BURST_DELAY := 1.6  # 法陣亮完後，多久爆開（秒）

var time := 0.0
var rune: Sprite2D
var energy: Sprite2D
var burst: Sprite2D
var glow: Sprite2D

func _ready() -> void:
	# 深色背景，法陣才看得清楚
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.05)
	bg.size = Vector2(1280, 720)
	bg.position = Vector2(-320, -160)
	add_child(bg)

	# 底下光暈
	glow = Sprite2D.new()
	glow.texture = load("res://assets/glow.png")
	glow.hframes = 4
	glow.vframes = 4
	glow.position = Vector2(320, 360)
	glow.scale = Vector2(4.0, 4.0)
	add_child(glow)

	# 主法陣
	rune = Sprite2D.new()
	rune.texture = load("res://assets/rune.png")
	rune.hframes = 4
	rune.vframes = 4
	rune.position = Vector2(320, 360)
	rune.scale = Vector2(RUNE_SCALE, RUNE_SCALE)
	add_child(rune)

	# 往上飄的紅色能量
	energy = Sprite2D.new()
	energy.texture = load("res://assets/energy.png")
	energy.hframes = 4
	energy.vframes = 4
	energy.position = Vector2(320, 300)
	energy.scale = Vector2(2.4, 2.4)
	add_child(energy)

	# 爆發圈
	burst = Sprite2D.new()
	burst.texture = load("res://assets/burst.png")
	burst.hframes = 4
	burst.vframes = 4
	burst.position = Vector2(320, 360)
	burst.scale = Vector2(3.2, 3.2)
	add_child(burst)

func _process(delta: float) -> void:
	time += delta
	var t := fmod(time, CYCLE_TIME)
	# 法陣格子：16 格，一格一格亮起來
	rune.frame = int(t / CYCLE_TIME * 16.0)
	# 能量一直往上飄，16 格循環
	energy.frame = int(fmod(time * 16.0, 16.0))
	# 光暈呼吸
	var pulse := 0.75 + 0.25 * sin(time * 3.0)
	glow.scale = Vector2(4.0 * pulse, 4.0 * pulse)
	# 法陣亮完後爆開
	if t >= BURST_DELAY:
		burst.visible = true
		burst.frame = int((t - BURST_DELAY) / (CYCLE_TIME - BURST_DELAY) * 16.0)
	else:
		burst.visible = false
