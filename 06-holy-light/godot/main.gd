extends Node2D
# 06 聖光治癒：地上法陣亮起，金色光柱沖天，光點和羽毛般的粒子往上飄，光環往外擴散，循環播放
# 調這幾個數字就能改節奏：
const CYCLE_TIME := 2.4    # 一次完整循環（秒）
const CIRCLE_SCALE := 3.2  # 法陣大小
const PILLAR_DELAY := 0.25 # 法陣亮起後，多久光柱沖天（秒）

var time := 0.0
var circle: Sprite2D
var pillar: Sprite2D
var sparkles: Sprite2D
var ring: Sprite2D

func _make(path: String, pos: Vector2, s: float) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = load(path)
	sp.hframes = 4
	sp.vframes = 4
	sp.position = pos
	sp.scale = Vector2(s, s)
	add_child(sp)
	return sp

func _ready() -> void:
	# 深色背景，金光才看得清楚
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.04)
	bg.size = Vector2(1280, 720)
	bg.position = Vector2(-320, -160)
	add_child(bg)

	ring = _make("res://assets/ring.png", Vector2(320, 380), 4.0)
	circle = _make("res://assets/circle.png", Vector2(320, 380), CIRCLE_SCALE)
	pillar = _make("res://assets/pillar.png", Vector2(320, 300), 2.6)
	sparkles = _make("res://assets/sparkles.png", Vector2(320, 300), 3.0)

func _process(delta: float) -> void:
	time += delta
	var t := fmod(time, CYCLE_TIME)
	# 法陣 16 格長大亮起，播完停在最後一格
	circle.frame = mini(15, int(t / 1.2 * 16.0))
	# 光柱晚一點沖天
	if t >= PILLAR_DELAY:
		pillar.visible = true
		pillar.frame = mini(15, int((t - PILLAR_DELAY) / 1.2 * 16.0))
	else:
		pillar.visible = false
	# 光點一直往上飄
	sparkles.frame = int(fmod(time * 10.0, 16.0))
	# 光環呼吸、往外擴
	var pulse := 0.85 + 0.15 * sin(time * 3.0)
	ring.scale = Vector2(4.0 * pulse, 4.0 * pulse)
	ring.frame = int(fmod(time * 8.0, 16.0))
