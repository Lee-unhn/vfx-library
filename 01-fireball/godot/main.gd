extends Node3D
## 01 烈焰火球 v9 PROMPT（2026-12-14）：提示詞驅動重做，只動 01。
## 提示詞（prompt）：
## "Anime hand-drawn fireball, Mika Mobile Fireball VFX Breakdown style, orange-yellow-black
##  high contrast, isometric 2.5D, two-handed mage charging a teardrop fireball with tongues
##  between both palms, big glowing rune circle drawing itself on the ground, flaming ring
##  around the fireball, scorch mark left on the ground, heat distortion shimmer,
##  flight 0.7s, impact burst with 90 sparks, shockwave ring and embers"
## 技能：maneki-vfx（JSON 寫特效 → 編譯成 GLSL，Godot addon，MIT）。
##   規格：vfx/fireball_charge.vfx.json（詠唱 0.4s）、vfx/fireball_flight.vfx.json（飛行 0.7s）、
##         vfx/fireball_impact.vfx.json（命中 0.7s），三個都 validate 零錯誤、零警告，render 過 contact sheet。
##   底稿：combat/magic_missile_3d（飛行＋命中）、magic/summoning_circle_3d（法陣聚能）。
## 舞台沿用 v8：等角 2.5D 相機、法師（雙手托火球、藍圍巾、棕髮）、木樁假人、v8 魔法陣、
## 遠景／近景視差層。v8 的火球本體／拖尾／爆炸／火焰環／焦痕程式層全部停用，改由 Maneki 規格擔任。
## 時間軸不變：0.00-0.40 詠唱、0.40 發射、0.40-1.10 飛行、1.10 命中、1.10-1.80 散射。
## effekseer-vfx-skill：Linux 只能作者模式、不能建置，本次未用它建置；blender-skills vfx-fx：
##   烤 flipbook 的混合流程已讀過，本次火球本體改由 maneki JSON 驅動，未用 Blender 烤片。
## 授權：maneki-vfx MIT；舞台程式碼 MIT。注意：v9 飛行與命中本體仍用 KanaWorks 手繪
##   flipbook（vfx JSON 的 flipbook 節點接 res://textures/sakuga_projectile.png、
##   sakuga_impact.png），詠唱聚能是 maneki 程式 shader。KanaWorks 素材須署名
##   VFX: KanaWorks_AI (@KanaWorks_AI)，且不可當素材包再發佈——三張原圖不進
##   本倉庫，見 README 的下載說明。法陣貼圖是 v8 自繪，無授權問題。

const SPEED := 19.0
const FLIGHT := 0.7
const LOOP := 1.8
const CAST := 0.40
const LAUNCH := 0.40
const HIT := 1.10
const START := Vector3(-6.65, 1.15, 1.0)
const HIT_POS := Vector3(6.65, 1.15, 1.0)
const DEPTH_BG := -12.0
const DEPTH_FG_SPARKS := 3.0
const DEPTH_FG_SMOKE := 4.5

const Vfx = preload("res://addons/maneki_vfx/maneki_vfx.gd")

var tex := {}
var cam: Camera3D
var t := 0.0
var circle_outer: MeshInstance3D
var circle_outer_mat: ShaderMaterial
var circle_inner: MeshInstance3D
var circle_inner_mat: StandardMaterial3D
var charge_glow: MeshInstance3D
var charge_glow_mat: StandardMaterial3D
var ground_reflect: MeshInstance3D
var ground_reflect_mat: StandardMaterial3D
var pillar: MeshInstance3D
var pillar_mat: StandardMaterial3D
var bg_halo: MeshInstance3D
var fg_sparks_anchor: Node3D
var fg_sparks: GPUParticles3D
var caster: Node3D
var arm_r: Node3D
var arm_l: Node3D
var hand_glow: MeshInstance3D
var hand_glow_l: MeshInstance3D
var dummy: Node3D
var dummy_x0 := 6.65
var charge_fx: Vfx.Player3D
var flight_fx: Vfx.Player3D
var impact_fx: Vfx.Player3D
var spawned_charge := false
var spawned_flight := false
var spawned_impact := false

func _ready() -> void:
	for n in ["glow", "smoke", "sparks", "circle_inner_v8", "ground_glow", "pillar_tex"]:
		tex[n] = ImageTexture.create_from_image(Image.load_from_file("res://textures/%s.png" % n))
	var rc := Image.load_from_file("res://textures/rune_circle.png")
	tex["rune_circle"] = ImageTexture.create_from_image(rc)
	_world()
	_build_parallax_layers()
	_build_circle()
	_build_caster()
	_build_dummy()
	_reset_cycle()

func _reset_cycle() -> void:
	# 上一圈的 Maneki player 若還在（粒子晚發晚死，最長可拖到 1.8s 之後），直接清掉，
	# 否則上一圈的火花會殘留在下一圈開頭。
	for fx in [charge_fx, flight_fx, impact_fx]:
		if fx != null and is_instance_valid(fx):
			fx.queue_free()
	charge_fx = null
	flight_fx = null
	impact_fx = null
	t = 0.0
	spawned_charge = false
	spawned_flight = false
	spawned_impact = false
	if caster != null:
		caster.rotation.z = 0.0
		arm_r.rotation.z = 0.15
		arm_l.rotation.z = 0.10
		arm_l.rotation.x = 0.0
	if dummy != null:
		dummy.rotation.z = 0.0
		dummy.position.x = dummy_x0
	circle_outer.visible = true
	circle_inner.visible = true
	charge_glow.visible = true
	ground_reflect.visible = false
	pillar.visible = false

func _spawn_charge() -> void:
	charge_fx = Vfx.spawn("res://vfx/fireball_charge.vfx.json", self, Vector3.ZERO)
	if charge_fx == null:
		push_error("v9: charge spawn failed")

func _spawn_flight() -> void:
	flight_fx = Vfx.spawn("res://vfx/fireball_flight.vfx.json", self, Vector3.ZERO)
	if flight_fx == null:
		push_error("v9: flight spawn failed")

func _spawn_impact() -> void:
	impact_fx = Vfx.spawn("res://vfx/fireball_impact.vfx.json", self, Vector3.ZERO)
	if impact_fx == null:
		push_error("v9: impact spawn failed")

func _process(delta: float) -> void:
	t += delta
	if t >= LOOP:
		t -= LOOP
		_reset_cycle()
	# 相機：v7 等角固定看整條施放線（法師 -7.9 → 假人 +6.65），高 8、遠 13、俯角約 30 度，視差橫移保留。
	var phase := TAU * t / LOOP
	var sway_x := 0.8 * sin(phase)
	var sway_y := 0.4 * sin(phase + 0.6)
	var sway_z := 0.5 * sin(phase)
	if cam != null:
		cam.position = Vector3(-0.9 + sway_x, 8.0 + sway_y, 13.0 + sway_z)
		cam.look_at(Vector3(-0.9 - sway_x * 0.3, 0.9, 0))
	# Maneki 三段按時間軸觸發（每循環一次）。
	if not spawned_charge:
		spawned_charge = true
		_spawn_charge()
	if t >= LAUNCH and not spawned_flight:
		spawned_flight = true
		_spawn_flight()
	if t >= HIT and not spawned_impact:
		spawned_impact = true
		_spawn_impact()
	# 法陣：詠唱期逐格亮＋旋轉，發射後留 0.30 殘光到命中，命中後淡出（v5 做法）。
	if t < CAST:
		var k := t / CAST
		circle_outer_mat.set_shader_parameter("frame", k * 15.0)
		circle_outer_mat.set_shader_parameter("alpha", _smooth(0.0, 0.08, t))
		circle_outer.rotation.y = t * 1.5
		var ia := _smooth(0.08, 0.25, t)
		circle_inner_mat.albedo_color = Color(1, 1, 1, ia)
		circle_inner.rotation.y = -t * 2.2
		charge_glow_mat.albedo_color = Color(1, 1, 1, 0.5 * clamp(t / 0.3, 0.0, 1.0))
		if t > 0.28:
			var pk := (t - 0.28) / 0.14
			pillar.visible = true
			pillar.scale = Vector3(1, 0.1 + 0.9 * pk, 1)
			pillar_mat.albedo_color = Color(1, 0.55, 0.2, 0.5 * pk)
	elif t < HIT:
		var fk: float = clamp((t - LAUNCH) / 0.45, 0.0, 1.0)
		var ca := lerpf(1.0, 0.30, fk)
		circle_outer_mat.set_shader_parameter("alpha", ca)
		circle_inner_mat.albedo_color = Color(1, 1, 1, ca)
		charge_glow_mat.albedo_color = Color(1, 1, 1, 0.5 * ca)
		var pk2: float = clamp((t - LAUNCH) / 0.15, 0.0, 1.0)
		pillar_mat.albedo_color = Color(1, 0.55, 0.2, 0.5 * (1.0 - pk2))
		if pk2 >= 1.0:
			pillar.visible = false
	else:
		var ck: float = clamp((t - HIT) / 0.7, 0.0, 1.0)
		var ca2 := 0.30 * (1.0 - ck)
		circle_outer_mat.set_shader_parameter("alpha", ca2)
		circle_inner_mat.albedo_color = Color(1, 1, 1, ca2)
		charge_glow_mat.albedo_color = Color(1, 1, 1, 0.5 * ca2)
		if ck >= 1.0:
			circle_outer.visible = false
			circle_inner.visible = false
			charge_glow.visible = false
	# 地面反光：飛行時跟著火球 x，命中後留在命中點淡出（maneki 沒有地面反光，舞台補）。
	if t >= LAUNCH and t < HIT:
		ground_reflect.visible = true
		ground_reflect.position = Vector3(-6.65 + SPEED * (t - LAUNCH), 0.025, 0)
		ground_reflect_mat.albedo_color = Color(1, 1, 1, 0.28)
	elif t >= HIT:
		var rk: float = clamp((t - HIT) / 0.7, 0.0, 1.0)
		ground_reflect.visible = rk < 1.0
		ground_reflect.position = Vector3(6.65, 0.025, 0)
		var rs: float = 1.0 + 0.6 * rk
		ground_reflect.scale = Vector3(rs, 1, rs)
		ground_reflect_mat.albedo_color = Color(1, 1, 1, 0.55 * (1.0 - rk))
	# 法師雙手托火球（v8 動作）：詠唱抬到胸前合攏，飛行前指，命中後放下。
	if caster != null:
		if t < CAST:
			var ck2 := _smooth(0.0, 0.35, t)
			arm_r.rotation.z = lerpf(0.15, 1.50, ck2)
			arm_l.rotation.z = lerpf(0.10, 1.02, ck2)
			arm_l.rotation.x = lerpf(0.0, 0.30, ck2)
			caster.rotation.z = lerpf(0.0, -0.07, ck2)
			hand_glow.visible = true
			hand_glow.scale = Vector3.ONE * (0.8 + 1.0 * ck2)
			hand_glow_l.visible = true
			hand_glow_l.scale = Vector3.ONE * (0.8 + 1.0 * ck2)
		elif t < HIT:
			var lk := _smooth(0.40, 0.55, t)
			arm_r.rotation.z = lerpf(1.50, 1.25, lk)
			arm_l.rotation.z = lerpf(1.02, 0.85, lk)
			arm_l.rotation.x = lerpf(0.30, 0.22, lk)
			caster.rotation.z = lerpf(-0.07, -0.12, lk)
			hand_glow.visible = false
			hand_glow_l.visible = false
		else:
			var rk3 := _smooth(1.10, 1.45, t)
			arm_r.rotation.z = lerpf(1.25, 0.15, rk3)
			arm_l.rotation.z = lerpf(0.85, 0.10, rk3)
			arm_l.rotation.x = lerpf(0.22, 0.0, rk3)
			caster.rotation.z = lerpf(-0.12, 0.0, rk3)
			hand_glow.visible = false
			hand_glow_l.visible = false
	# 假人：命中瞬間向後傾倒，0.7 秒內回正。
	if dummy != null and t >= HIT:
		var dt := t - HIT
		var rk2 := _smooth(0.15, 0.70, dt)
		dummy.rotation.z = -0.45 * (1.0 - rk2)
		dummy.position.x = dummy_x0 + 0.22 * (1.0 - rk2)
	# 視差層跟隨火球 x（只跟 x）。
	if fg_sparks_anchor != null:
		var bx: float = -6.65 + SPEED * clamp(t - LAUNCH, 0.0, FLIGHT) if t >= LAUNCH else -6.65
		fg_sparks_anchor.position = Vector3(bx, 1.2, DEPTH_FG_SPARKS)
		bg_halo.position = Vector3(bx, 1.2, -4.0)


func _world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color8(7, 8, 13)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.35, 0.37, 0.48)
	e.ambient_light_energy = 0.6
	e.fog_enabled = true
	e.fog_light_color = Color8(11, 14, 22)
	e.fog_density = 0.026
	env.environment = e
	add_child(env)
	cam = Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(60, 60)
	ground.mesh = pm
	var gm := StandardMaterial3D.new(); gm.albedo_color = Color8(20, 18, 24); gm.roughness = 1.0
	ground.material_override = gm
	add_child(ground)



func _flat_additive_mat(texture: Texture2D, alpha: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = texture
	m.albedo_color = Color(1, 1, 1, alpha)
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return m



func _flat_mix_mat(texture: Texture2D, col: Color) -> StandardMaterial3D:
	# 一般混色（非加法）：給暗煙剪影 / 前景煙團用，黑底不會發光，只擋光
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	m.albedo_texture = texture
	m.albedo_color = col
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return m



func _quad(size: Vector2, mat: Material, pos: Vector3) -> MeshInstance3D:
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new(); qm.size = size
	q.mesh = qm
	q.material_override = mat
	q.position = pos
	return q


# v4 2.5D 切面：A 遠景背景 / D 近景火星 / E 前景煙霧。B（地面法陣）與 C（火球本體）是 v3 原物，
# 只改 C 的 z（START.z = +1.0）。所有新圖層都用現成貼圖（glow / smoke / sparks），無新貼圖、無 AI 圖。

func _build_parallax_layers() -> void:
	# --- A 遠景背景 z=-12：5 團遠方火光（暗、慢）＋ 2 片暗煙剪影 ---
	var bg := Node3D.new()
	add_child(bg)
	var orb_x := [-12.0, -6.0, 0.0, 6.0, 12.0]
	var orb_y := [3.2, 4.6, 2.6, 4.2, 3.0]
	var orb_s := [9.0, 7.0, 10.0, 7.5, 8.0]
	var orb_a := [0.18, 0.22, 0.16, 0.20, 0.18]
	for i in range(5):
		var o := _quad(Vector2(orb_s[i], orb_s[i]),
			_flat_additive_mat(tex["glow"], orb_a[i]),
			Vector3(orb_x[i], orb_y[i], DEPTH_BG))
		bg.add_child(o)
	for sx in [-8.0, 8.0]:
		var sil := _quad(Vector2(13.0, 7.0),
			_flat_mix_mat(tex["smoke"], Color(0.10, 0.09, 0.11, 0.32)),
			Vector3(sx, 3.4, DEPTH_BG))
		bg.add_child(sil)
	# A/B 之間的中遠景光暈：z=-4，跟著火球 x 跑（_process 末更新），命中點也有殘光感；v5 加大加亮
	bg_halo = _quad(Vector2(9.0, 9.0),
		_flat_additive_mat(tex["glow"], 0.16), Vector3(START.x, 1.2, -4.0))
	add_child(bg_halo)
	# --- D 近景火星散射 z=+3：發射器錨點跟著火球 x 跑，火星又大又近、橫移最明顯；v5 速率 30→55、顆粒加大 ---
	fg_sparks_anchor = Node3D.new()
	fg_sparks_anchor.position = Vector3(START.x, 1.2, DEPTH_FG_SPARKS)
	add_child(fg_sparks_anchor)
	fg_sparks = _emitter({"rate": 55.0, "life": 0.9, "life_rand": 0.3, "s_min": 0.35, "s_max": 0.85,
		"shrink": 0.3, "dir": Vector3(-0.6, 0.3, 0), "spread": 60.0, "v_min": 0.5, "v_max": 1.5,
		"gravity": Vector3(0, -0.5, 0), "drag": 0.3, "tex": "sparks", "anim": 0.0,
		"anim_off_min": 0.0, "anim_off_max": 1.0, "a0": 1.0, "a1": 0.0, "col": Color(1, 0.65, 0.25)})
	fg_sparks_anchor.add_child(fg_sparks)
	# --- E 前景煙霧 z=+4.5：上/下緣各幾團大煙，鏡頭跟著火球走時它們快速掃過畫面邊緣；v5 加大加濃 ---
	var fg := Node3D.new()
	add_child(fg)
	var smoke_top := [[-6.0, 4.1, 4.2, 2.6, 0.30], [0.5, 4.5, 4.6, 2.8, 0.28], [6.5, 3.9, 4.0, 2.5, 0.30]]
	for s in smoke_top:
		fg.add_child(_quad(Vector2(s[2], s[3]),
			_flat_mix_mat(tex["smoke"], Color(0.12, 0.11, 0.12, s[4])),
			Vector3(s[0], s[1], DEPTH_FG_SMOKE)))
	var smoke_bot := [[-3.0, 0.25, 3.6, 1.9, 0.26], [3.5, 0.15, 3.4, 1.8, 0.26]]
	for s in smoke_bot:
		fg.add_child(_quad(Vector2(s[2], s[3]),
			_flat_mix_mat(tex["smoke"], Color(0.12, 0.11, 0.12, s[4])),
			Vector3(s[0], s[1], DEPTH_FG_SMOKE)))



func _build_circle() -> void:
	var cx := Vector3(START.x, 0, 0)
	# L1 魔法陣外環：rune_circle flipbook（16 格 = 符文逐個亮），shader 逐格播；v5 由 4.6 放大到 6.4
	circle_outer = MeshInstance3D.new()
	var pm1 := PlaneMesh.new(); pm1.size = Vector2(6.4, 6.4)
	circle_outer.mesh = pm1
	circle_outer.position = cx + Vector3(0, 0.03, 0)
	circle_outer_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform sampler2D tex : source_color;
uniform float frame = 0.0;
uniform float alpha = 0.0;
void fragment() {
	float f = clamp(floor(frame), 0.0, 15.0);
	vec2 cell = vec2(mod(f, 4.0), 3.0 - floor(f / 4.0));
	vec2 uv2 = (UV + cell) / 4.0;
	vec4 c = texture(tex, uv2);
	ALBEDO = c.rgb * c.a * alpha;
	ALPHA = 1.0;
}
"""
	circle_outer_mat.shader = sh
	circle_outer_mat.set_shader_parameter("tex", tex["rune_circle"])
	circle_outer.material_override = circle_outer_mat
	add_child(circle_outer)
	# L2 魔法陣內環：v8 改用 Krita 畫的 circle_inner_v8（三角＋內圈＋12 符文刻度更銳利），逆時針轉；v5 由 3.0 放大到 4.0
	circle_inner = MeshInstance3D.new()
	var pm2 := PlaneMesh.new(); pm2.size = Vector2(4.0, 4.0)
	circle_inner.mesh = pm2
	circle_inner.position = cx + Vector3(0, 0.05, 0)
	circle_inner_mat = _flat_additive_mat(tex["circle_inner_v8"], 0.0)
	circle_inner.material_override = circle_inner_mat
	add_child(circle_inner)
	# L3 詠唱期地面光池；v5 由 3.8x2.4 放大到 5.0x3.2
	charge_glow = MeshInstance3D.new()
	var pm3 := PlaneMesh.new(); pm3.size = Vector2(5.0, 3.2)
	charge_glow.mesh = pm3
	charge_glow.position = cx + Vector3(0, 0.02, 0)
	charge_glow_mat = _flat_additive_mat(tex["ground_glow"], 0.0)
	charge_glow.material_override = charge_glow_mat
	add_child(charge_glow)
	# L4 光柱：發射前 0.28-0.42 秒沖天
	pillar = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.32; cyl.bottom_radius = 0.62; cyl.height = 6.0; cyl.radial_segments = 24
	pillar.mesh = cyl
	pillar.position = cx + Vector3(0, 3.0, 0)
	pillar_mat = StandardMaterial3D.new()
	pillar_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pillar_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pillar_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pillar_mat.albedo_texture = tex["pillar_tex"]
	pillar_mat.albedo_color = Color(1, 0.55, 0.2, 0.0)
	pillar_mat.disable_fog = true
	pillar_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	pillar.material_override = pillar_mat
	pillar.visible = false
	add_child(pillar)
	# L13 地面反光：飛行時跟著火球，命中後留在命中點淡出
	ground_reflect = MeshInstance3D.new()
	var pm4 := PlaneMesh.new(); pm4.size = Vector2(3.4, 1.8)
	ground_reflect.mesh = pm4
	ground_reflect.position = cx + Vector3(0, 0.025, 0)
	ground_reflect_mat = _flat_additive_mat(tex["ground_glow"], 0.0)
	ground_reflect.material_override = ground_reflect_mat
	add_child(ground_reflect)



func _emitter(o: Dictionary) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	var life: float = o.get("life", 0.5)
	p.lifetime = life
	p.amount = max(1, int(round(o.get("rate", 10.0) * life))) if not o.has("count") else o["count"]
	p.one_shot = o.get("one_shot", false)
	p.explosiveness = o.get("explosive", 0.0)
	p.local_coords = o.get("local", false)
	p.fixed_fps = 0
	p.visibility_aabb = AABB(Vector3(-20, -5, -20), Vector3(40, 20, 40))
	var m := ParticleProcessMaterial.new()
	m.lifetime_randomness = o.get("life_rand", 0.0)
	if o.get("shape", "sphere") == "ring":
		m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
		m.emission_ring_axis = Vector3.UP
		m.emission_ring_radius = o.get("ring_r", 1.0)
		m.emission_ring_inner_radius = o.get("ring_inner", 0.8)
		m.emission_ring_height = o.get("ring_h", 0.0)
	else:
		m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		m.emission_sphere_radius = o.get("radius", 0.05)
	m.direction = o.get("dir", Vector3.UP)
	m.spread = o.get("spread", 180.0)
	m.initial_velocity_min = o.get("v_min", 0.0)
	m.initial_velocity_max = o.get("v_max", 0.0)
	m.gravity = o.get("gravity", Vector3.ZERO)
	m.damping_min = o.get("drag", 0.0)
	m.damping_max = o.get("drag", 0.0)
	m.scale_min = o.get("s_min", 1.0)
	m.scale_max = o.get("s_max", 1.0)
	m.scale_curve = _shrink(o.get("shrink", 1.0))
	m.color_ramp = _fade(o.get("a0", 1.0), o.get("a1", 0.0))
	m.angle_min = -180.0; m.angle_max = 180.0
	m.angular_velocity_min = o.get("spin_min", 0.0)
	m.angular_velocity_max = o.get("spin_max", 0.0)
	m.anim_speed_min = o.get("anim", 1.0); m.anim_speed_max = o.get("anim", 1.0)
	m.anim_offset_min = o.get("anim_off_min", 0.0); m.anim_offset_max = o.get("anim_off_max", 1.0)
	p.process_material = m
	var q := QuadMesh.new(); q.size = Vector2.ONE
	q.material = _mat(o.get("tex", "flame"), o.get("col", Color.WHITE), o.get("additive", true))
	p.draw_pass_1 = q
	return p



func _solid(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.roughness = 1.0
	return m



func _part(mesh: Mesh, mat: Material, pos: Vector3, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	return mi



func _cyl(top_r: float, bot_r: float, h: float, seg := 20) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top_r
	c.bottom_radius = bot_r
	c.height = h
	c.radial_segments = seg
	return c



func _build_caster() -> void:
	# 法師剪影：站在法陣後方（x=-8.4，法陣中心 -6.65），面向 +X（右邊目標）。
	# 全是程式畫的幾何體：深紫法袍＋橘邊＋兜帽，臉是暗影（無臉孔、無 AI 圖）。
	# z=+0.6 略朝鏡頭，不擋火球（火球 z=+1.0、x 從 -6.65 起飛）。
	caster = Node3D.new()
	caster.position = Vector3(-7.9, 0, 0.6)
	add_child(caster)
	var robe_col := Color8(46, 38, 84)
	var dark_col := Color8(16, 14, 28)
	var trim_col := Color8(255, 140, 40)
	var skin_col := Color8(232, 190, 150)
	# 法袍：下寬上窄的圓錐袍，y 0.8；袍底橘邊一圈
	caster.add_child(_part(_cyl(0.34, 0.78, 1.6), _solid(robe_col), Vector3(0, 0.8, 0)))
	caster.add_child(_part(_cyl(0.80, 0.82, 0.08, 20), _solid(trim_col), Vector3(0, 0.06, 0)))
	# 腰帶＋胸前橘邊
	caster.add_child(_part(_cyl(0.36, 0.38, 0.08, 20), _solid(trim_col), Vector3(0, 1.05, 0)))
	# 肩膀
	var sh := SphereMesh.new(); sh.radius = 0.30; sh.height = 0.60
	caster.add_child(_part(sh, _solid(robe_col), Vector3(0, 1.62, 0), Vector3(1.25, 0.7, 1.0)))
	# 頭＋兜帽：頭是膚色小球，兜帽是深色錐＋帽簷，臉朝 +X（右），臉部留暗影
	# 臉是兜帽下的暗影（不露膚色球，上一版膚色球從兜帽前緣露出來像顆蛋）
	var head := SphereMesh.new(); head.radius = 0.24; head.height = 0.48
	caster.add_child(_part(head, _solid(dark_col), Vector3(0.0, 1.95, 0)))
	var hood := _cyl(0.02, 0.38, 0.55, 20)
	caster.add_child(_part(hood, _solid(dark_col), Vector3(0.06, 2.08, 0)))
	var brim := _cyl(0.32, 0.36, 0.08, 20)
	caster.add_child(_part(brim, _solid(dark_col), Vector3(0.06, 1.88, 0)))
	# v7 MIKA Agate：藍色圍巾（脖子一圈＋胸前垂下的尾巴，施法時會飄）＋棕色頭髮（兜帽下前緣一撮）
	var scarf_col := Color8(38, 110, 220)
	caster.add_child(_part(_cyl(0.30, 0.34, 0.16, 20), _solid(scarf_col), Vector3(0.02, 1.72, 0)))
	var tail := BoxMesh.new(); tail.size = Vector3(0.10, 0.55, 0.22)
	caster.add_child(_part(tail, _solid(scarf_col), Vector3(0.28, 1.45, 0.05)))
	var hair := SphereMesh.new(); hair.radius = 0.20; hair.height = 0.40
	caster.add_child(_part(hair, _solid(Color8(110, 62, 30)), Vector3(0.10, 2.02, 0), Vector3(1.0, 0.6, 1.0)))
	# 兜帽下兩顆橘色眼睛光點，讓臉的方向一眼看見（朝右＝朝目標）
	var eye := SphereMesh.new(); eye.radius = 0.035; eye.height = 0.07
	caster.add_child(_part(eye, _solid(trim_col), Vector3(0.20, 1.98, 0.09)))
	caster.add_child(_part(eye, _solid(trim_col), Vector3(0.20, 1.98, -0.09)))
	# 右臂（施法手，朝鏡頭側 z+）：v8 z 由 0.40 推到 0.58，離左臂更遠，等角看不再疊在一起
	arm_r = Node3D.new()
	arm_r.position = Vector3(0.12, 1.58, 0.58)
	caster.add_child(arm_r)
	# 袖子用淺紫（比法袍亮兩階），手腕一圈橘袖口——上一版袖子跟法袍同色，整條手臂看不見
	arm_r.add_child(_part(_cyl(0.10, 0.09, 0.85), _solid(Color8(96, 78, 150)), Vector3(0, -0.42, 0)))
	arm_r.add_child(_part(_cyl(0.11, 0.11, 0.08, 16), _solid(trim_col), Vector3(0, -0.80, 0)))
	var hand := SphereMesh.new(); hand.radius = 0.14; hand.height = 0.28
	arm_r.add_child(_part(hand, _solid(skin_col), Vector3(0, -0.88, 0)))
	hand_glow = _part(_cyl(0.20, 0.20, 0.02, 16), _flat_additive_mat(tex["glow"], 0.9), Vector3(0, -0.92, 0))
	# 手心光球改成朝鏡頭的圓盤太扁，改用球體光暈
	hand_glow.queue_free()
	# 手心光球：billboard 光暈圓盤。上一版失敗原因：圓盤跟手掌球同一個 z，
	# 亮部正中心剛好被不透明的手掌球擋住，只剩暗邊緣，所以看不見。
	# 修法：圓盤往鏡頭方向移 +0.18（蓋在手掌前面），uv 縮到單格（glow 是 4x4 sheet，
	# 整張貼會變 16 個小點），尺寸 1.1。
	var hg_mat := _flat_additive_mat(tex["glow"], 0.95)
	hg_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	hg_mat.uv1_scale = Vector3(0.25, 0.25, 1.0)
	hg_mat.uv1_offset = Vector3(0.0, 0.75, 0.0)
	var hg := QuadMesh.new(); hg.size = Vector2(1.1, 1.1)
	hand_glow = _part(hg, hg_mat, Vector3(0, -0.95, 0.18))
	arm_r.add_child(hand_glow)
	# 左臂（輔助手，背鏡頭側 z-）：v8 位置由 (0.22, 1.52, 0.15) 改到 (0.30, 1.52, -0.48)，前後拉開 1.06；
	# 袖子由法袍同色改亮紫 (120,100,170)，再加橘袖口＋左手手心光球，兩臂在等角畫面裡各自分得開。
	arm_l = Node3D.new()
	arm_l.position = Vector3(0.30, 1.52, -0.48)
	caster.add_child(arm_l)
	arm_l.add_child(_part(_cyl(0.09, 0.08, 0.85), _solid(Color8(120, 100, 170)), Vector3(0, -0.42, 0)))
	arm_l.add_child(_part(_cyl(0.10, 0.10, 0.08, 16), _solid(trim_col), Vector3(0, -0.80, 0)))
	arm_l.add_child(_part(hand, _solid(skin_col), Vector3(0, -0.88, 0)))
	var hg_l_mat := _flat_additive_mat(tex["glow"], 0.95)
	hg_l_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	hg_l_mat.uv1_scale = Vector3(0.25, 0.25, 1.0)
	hg_l_mat.uv1_offset = Vector3(0.0, 0.75, 0.0)
	var hg_l := QuadMesh.new(); hg_l.size = Vector2(1.1, 1.1)
	hand_glow_l = _part(hg_l, hg_l_mat, Vector3(0, -0.95, 0.18))
	arm_l.add_child(hand_glow_l)



func _build_dummy() -> void:
	# 木樁假人（目標）：站在命中點 x=+6.65，稻草頭＋木樁身＋十字橫木＋底座，面向 -X（朝法師）。
	# 火球命中點 y=1.15 正好是胸口高度。
	dummy = Node3D.new()
	dummy.position = Vector3(dummy_x0, 0, 0)
	add_child(dummy)
	var wood := Color8(122, 84, 48)
	var wood_dark := Color8(84, 56, 30)
	var straw := Color8(214, 178, 92)
	# 底座＋樁身
	dummy.add_child(_part(_cyl(0.55, 0.60, 0.18, 20), _solid(wood_dark), Vector3(0, 0.09, 0)))
	dummy.add_child(_part(_cyl(0.22, 0.26, 2.0, 16), _solid(wood), Vector3(0, 1.1, 0)))
	# 十字橫木（手臂）
	var bar := BoxMesh.new(); bar.size = Vector3(0.18, 0.18, 1.30)
	dummy.add_child(_part(bar, _solid(wood_dark), Vector3(0, 1.55, 0)))
	# 稻草頭＋紅色靶心圈（讓命中點一眼看見）
	var head := SphereMesh.new(); head.radius = 0.30; head.height = 0.60
	dummy.add_child(_part(head, _solid(straw), Vector3(0, 2.25, 0)))
	var ring := TorusMesh.new(); ring.inner_radius = 0.16; ring.outer_radius = 0.26
	var ring_mi := _part(ring, _solid(Color8(220, 50, 40)), Vector3(-0.28, 1.15, 0))
	ring_mi.rotation = Vector3(0, PI / 2.0, 0)
	dummy.add_child(ring_mi)



func _smooth(a: float, b: float, x: float) -> float:
	var k: float = clamp((x - a) / (b - a), 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)


func _mat(name: String, col: Color, additive := true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.disable_fog = true
	m.particles_anim_h_frames = 4
	m.particles_anim_v_frames = 4
	m.particles_anim_loop = true
	m.albedo_texture = tex[name]
	m.albedo_color = col
	m.vertex_color_use_as_albedo = true
	m.no_depth_test = false
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return m



func _fade(a0: float, a1: float) -> GradientTexture1D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, a0))
	g.set_color(1, Color(1, 1, 1, a1))
	var gt := GradientTexture1D.new(); gt.gradient = g
	return gt



func _shrink(ratio: float) -> CurveTexture:
	var c := Curve.new()
	c.max_value = max(1.0, ratio)
	c.add_point(Vector2(0, 1)); c.add_point(Vector2(1, ratio))
	var ct := CurveTexture.new(); ct.curve = c
	return ct


