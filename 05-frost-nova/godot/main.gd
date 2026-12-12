extends Node2D
# 05 冰霜新星：一圈冰環炸開往外擴散，冰刺竄起，雪霧散開，循環播放
# 調這幾個數字就能改節奏：
const CYCLE_TIME := 2.4   # 一次完整循環（秒）
const NOVA_SCALE := 3.2   # 冰環大小
const SHARD_DELAY := 0.35 # 冰環炸開後，多久冰刺竄起（秒）

var time := 0.0
var nova: Sprite2D
var shards: Sprite2D
var frost: Sprite2D
var glow: Sprite2D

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
	# 深色背景，冰才看得清楚
	var bg := ColorRect.new()
	bg.color = Color(0.01, 0.03, 0.07)
	bg.size = Vector2(1280, 720)
	bg.position = Vector2(-320, -160)
	add_child(bg)

	glow = _make("res://assets/glow.png", Vector2(320, 360), 4.0)
	nova = _make("res://assets/nova.png", Vector2(320, 380), NOVA_SCALE)
	shards = _make("res://assets/shards.png", Vector2(320, 360), 2.8)
	frost = _make("res://assets/frost.png", Vector2(320, 340), 3.0)

func _process(delta: float) -> void:
	time += delta
	var t := fmod(time, CYCLE_TIME)
	# 冰環 16 格擴散，播完停在最後一格淡出感
	nova.frame = mini(15, int(t / 1.2 * 16.0))
	# 冰刺晚一點竄起
	if t >= SHARD_DELAY:
		shards.visible = true
		shards.frame = mini(15, int((t - SHARD_DELAY) / 1.2 * 16.0))
	else:
		shards.visible = false
	# 雪霧一直散
	frost.frame = int(fmod(time * 10.0, 16.0))
	# 光暈呼吸
	var pulse := 0.8 + 0.2 * sin(time * 3.0)
	glow.scale = Vector2(4.0 * pulse, 4.0 * pulse)
	glow.frame = int(fmod(time * 8.0, 16.0))
