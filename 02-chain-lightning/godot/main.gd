extends Node2D
# 02 連鎖閃電：閃電在三個目標之間循環連鎖跳躍
# 調這幾個數字就能改節奏：
const CHAIN_TIME := 0.7   # 每次跳躍間隔（秒）
const JUMP_COUNT := 3     # 每次連鎖跳幾個目標
const BOLT_SCALE := 1.0   # 閃電大小

var targets: Array[Vector2] = [Vector2(200, 220), Vector2(640, 300), Vector2(420, 480)]
var timer := 0.0
var jump := 0
var bolts: Array[Line2D] = []

func _ready() -> void:
	# 三個目標光點
	for pos in targets:
		var glow := Sprite2D.new()
		glow.texture = load("res://assets/glow.png")
		glow.hframes = 4
		glow.vframes = 4
		glow.position = pos
		glow.scale = Vector2(0.6, 0.6)
		add_child(glow)

func _process(delta: float) -> void:
	timer += delta
	if timer >= CHAIN_TIME:
		timer = 0.0
		jump = (jump + 1) % JUMP_COUNT
		_fire_chain()

func _fire_chain() -> void:
	for b in bolts:
		b.queue_free()
	bolts.clear()
	# 從第一個目標開始，依序連到下一個
	for i in range(JUMP_COUNT):
		var a: Vector2 = targets[i % targets.size()]
		var c: Vector2 = targets[(i + 1) % targets.size()]
		var line := Line2D.new()
		line.width = 5.0 * BOLT_SCALE
		line.default_color = Color(0.75, 0.9, 1.0)
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		var pts := PackedVector2Array()
		var segs := 10
		for s in range(segs + 1):
			var t := float(s) / segs
			var p := a.lerp(c, t)
			p += Vector2(randf_range(-22, 22), randf_range(-14, 14))
			pts.append(p)
		line.points = pts
		add_child(line)
		bolts.append(line)
