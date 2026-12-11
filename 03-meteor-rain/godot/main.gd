extends Node2D
# 03 隕石雨：隕石從天上斜斜掉下來，落地炸出火光和煙
# 調這幾個數字就能改節奏：
const METEOR_COUNT := 10    # 一波掉幾顆
const FALL_SPEED := 520.0   # 掉落速度
const SPAWN_INTERVAL := 0.22 # 每顆間隔（秒）
const GROUND_Y := 560.0     # 地面高度

var spawn_timer := 0.0
var wave_timer := 0.0
var spawned := 0
var meteors: Array = []
var impacts: Array = []

func _ready() -> void:
	# 地面
	var ground := ColorRect.new()
	ground.color = Color(0.06, 0.05, 0.04)
	ground.position = Vector2(0, GROUND_Y)
	ground.size = Vector2(720, 160)
	add_child(ground)

func _process(delta: float) -> void:
	spawn_timer += delta
	wave_timer += delta
	if spawned < METEOR_COUNT and spawn_timer >= SPAWN_INTERVAL:
		spawn_timer = 0.0
		spawned += 1
		_spawn_meteor()
	if wave_timer >= 3.0:
		wave_timer = 0.0
		spawned = 0
	for m in meteors.duplicate():
		var node: Sprite2D = m["node"]
		node.position += Vector2(-70, FALL_SPEED) * delta
		m["age"] += delta
		node.frame = int(m["age"] * 16) % 16
		if node.position.y >= GROUND_Y:
			_impact(node.position)
			node.queue_free()
			meteors.erase(m)
	for im in impacts.duplicate():
		var node: Sprite2D = im["node"]
		im["age"] += delta
		node.frame = int(im["age"] * 16) % 16
		if im["age"] >= 1.0:
			node.queue_free()
			impacts.erase(im)
	# 光暈淡出
	for g in get_children():
		if g is Sprite2D and g.get_meta("fade", false):
			g.modulate.a = max(0.0, g.modulate.a - delta * 1.4)
			if g.modulate.a <= 0.0:
				g.queue_free()

func _spawn_meteor() -> void:
	var s := Sprite2D.new()
	s.texture = load("res://assets/meteor.png")
	s.hframes = 4
	s.vframes = 4
	s.position = Vector2(randf_range(220, 700), -30)
	s.scale = Vector2(1.6, 1.6)
	add_child(s)
	meteors.append({"node": s, "age": 0.0})

func _impact(pos: Vector2) -> void:
	var boom := Sprite2D.new()
	boom.texture = load("res://assets/impact.png")
	boom.hframes = 4
	boom.vframes = 4
	boom.position = Vector2(pos.x, GROUND_Y)
	boom.scale = Vector2(2.2, 2.2)
	add_child(boom)
	impacts.append({"node": boom, "age": 0.0})
	# 落地閃光
	var glow := Sprite2D.new()
	glow.texture = load("res://assets/glow.png")
	glow.hframes = 4
	glow.vframes = 4
	glow.position = Vector2(pos.x, GROUND_Y - 10)
	glow.scale = Vector2(2.0, 2.0)
	glow.set_meta("fade", true)
	add_child(glow)
