extends Node3D
## 07 毒霧爆發 v2 PROMPT（2026-12-19）：提示詞驅動新做，只做 07，不動 01–06。
## 提示詞（prompt）：
## "Anime hand-drawn poison fog burst, Mika Mobile style, green-purple-black high
##  contrast, isometric 2.5D, two-handed mage charging a swirling green-purple poison
##  orb between both palms, a big glowing rune circle drawing itself on the ground,
##  poison projectile bursts outward into a spreading fog cloud, toxic bubbles and
##  skull-green motes drift, a lingering poison pool stays glowing on the ground,
##  dummy target staggers and turns sickly green"
## 技能：maneki-vfx（JSON 寫特效 → 編譯成 GLSL，Godot addon，MIT）。
## v2 只修兩處（2026-12-20，Lee 批准）：1.5 秒殘留毒霧尖刺→柔霧主導；0.8 秒爆發中心偏白→去白。
##   規格：vfx/poison_fog.vfx.json（1.8 秒整段：詠唱 0.4s＋毒球飛行 0.22s＋毒霧爆發＋殘留），
##   validate 零錯誤、零警告，render 過 contact sheet。
##   舞台沿用 06 v2（等角相機、法師、木樁假人、法陣、視差層），改綠紫毒色調；
##   假人是被毒霧命中的木樁靶：命中後 0.62–1.10 秒踉蹌後仰、全身轉病態綠，毒池留在腳下。
## 時間軸（循環 1.8 秒）：0.00-0.40 詠唱（法陣＋雙手聚毒光）、0.40 毒球發射、
##   0.40-0.62 毒球飛行（貝茲弧線＋綠色拖尾）、0.62 毒霧爆發（手繪毒爆＋毒霧雲＋毒氣環）、
##   0.62-1.10 毒霧擴散、1.10-1.80 殘留毒霧＋地面毒池（招牌，靜幀也必須一眼看見）。
## effekseer-vfx-skill：Linux 只能作者模式、不能建置，本次未用它建置；blender-skills vfx-fx：
##   烤 flipbook 的混合流程已讀過，本次未用 Blender 烤片（毒霧本體是 KanaWorks 手繪）。
## 授權：maneki-vfx MIT；舞台程式碼 MIT；毒池／毒霧／毒球三張 512x512 4x4 flipbook 是本專案
##   自繪（PIL），MIT。注意：詠唱／毒球／毒爆／毒霧雲／毒氣環本體用 KanaWorks 手繪
##   flipbook（poison_charge_01／poison_projectile_01／poison_impact_01／poison_impact_03／
##   poison_aura_01），須署名 VFX: KanaWorks_AI (@KanaWorks_AI)，且不可當素材包再發佈——
##   五張原圖只在 godot-v1/textures/（本機），不進公開倉庫，推 GitHub 時改下載連結作法，
##   跟 01 v9／02 v2／06 v2 一樣。

const LOOP := 1.8
const CAST := 0.40
const LAUNCH := 0.40
const HIT := 0.62
const SPREAD_END := 1.10
const HAND_POS := Vector3(-6.9, 1.4, 1.0)
const TARGET_POS := Vector3(6.65, 0, -0.4)
const TARGET_CHEST := Vector3(6.65, 1.15, -0.4)
const DEPTH_BG := -12.0
const DEPTH_FG_SPARKS := 3.0
const DEPTH_FG_SMOKE := 4.5
const POISON := Color(0.49, 1.0, 0.24)
const PURPLE := Color(0.61, 0.30, 1.0)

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
var target_circle_outer: MeshInstance3D
var target_circle_outer_mat: ShaderMaterial
var target_circle_inner: MeshInstance3D
var target_circle_inner_mat: StandardMaterial3D
var ground_reflect: MeshInstance3D
var ground_reflect_mat: StandardMaterial3D
var ground_mark: MeshInstance3D
var ground_mark_mat: StandardMaterial3D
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
var target: Node3D
var target_x0 := 6.65
var target_wood_mat: StandardMaterial3D
var target_wood_dark_mat: StandardMaterial3D
var target_straw_mat: StandardMaterial3D
var poison_fx: Vfx.Player3D
var spawned_poison := false

func _ready() -> void:
	for n in ["glow", "smoke", "sparks", "circle_inner_v8", "ground_glow", "pillar_tex", "poison_pool"]:
		tex[n] = ImageTexture.create_from_image(Image.load_from_file("res://textures/%s.png" % n))
	tex["rune_circle"] = ImageTexture.create_from_image(Image.load_from_file("res://textures/rune_circle.png"))
	_world()
	_build_parallax_layers()
	_build_circle()
	_build_target_circle()
	_build_caster()
	_build_target()
	_reset_cycle()

func _reset_cycle() -> void:
	# 上一圈的 Maneki player 若還在（粒子晚發晚死，最長可拖到 1.8s 之後），直接清掉。
	if poison_fx != null and is_instance_valid(poison_fx):
		poison_fx.queue_free()
	poison_fx = null
	t = 0.0
	spawned_poison = false
	if caster != null:
		caster.rotation.z = 0.0
		arm_r.rotation.z = 0.15
		arm_l.rotation.z = 0.10
		arm_l.rotation.x = 0.0
	if target != null:
		target.rotation.z = 0.0
		target.position.x = target_x0
		_sicken(0.0)
	circle_outer.visible = true
	circle_inner.visible = true
	charge_glow.visible = true
	target_circle_outer.visible = true
	target_circle_inner.visible = true
	ground_reflect.visible = false
	ground_mark.visible = false
	pillar.visible = false

func _spawn_poison() -> void:
	poison_fx = Vfx.spawn("res://vfx/poison_fog.vfx.json", self, Vector3.ZERO)
	if poison_fx == null:
		push_error("v1: poison spawn failed")

func _process(delta: float) -> void:
	t += delta
	if t >= LOOP:
		t -= LOOP
		_reset_cycle()
	# 相機：01 v7 等角固定看整條施放線（法師 -7.9 → 盟友 +6.65），高 8、遠 13、俯角約 30 度，視差橫移保留。
	var phase := TAU * t / LOOP
	var sway_x := 0.8 * sin(phase)
	var sway_y := 0.4 * sin(phase + 0.6)
	var sway_z := 0.5 * sin(phase)
	if cam != null:
		cam.position = Vector3(-0.9 + sway_x, 8.0 + sway_y, 13.0 + sway_z)
		cam.look_at(Vector3(-0.9 - sway_x * 0.3, 0.9, 0))
	# Maneki 整段每循環 spawn 一次。
	if not spawned_poison:
		spawned_poison = true
		_spawn_poison()
	# 法師腳下法陣：詠唱期逐格亮＋旋轉，發射後留 0.30 殘光到治癒，治癒後淡出（01 v5 做法）。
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
			var pk := (t - 0.28) / 0.12
			pillar.visible = true
			pillar.scale = Vector3(1, 0.1 + 0.9 * pk, 1)
			pillar_mat.albedo_color = Color(0.49, 1.0, 0.24, 0.5 * pk)
	elif t < HIT:
		var fk: float = clamp((t - CAST) / 0.45, 0.0, 1.0)
		var ca := lerpf(1.0, 0.30, fk)
		circle_outer_mat.set_shader_parameter("alpha", ca)
		circle_inner_mat.albedo_color = Color(1, 1, 1, ca)
		charge_glow_mat.albedo_color = Color(1, 1, 1, 0.5 * ca)
		var pk2: float = clamp((t - CAST) / 0.15, 0.0, 1.0)
		pillar_mat.albedo_color = Color(0.49, 1.0, 0.24, 0.5 * (1.0 - pk2))
		if pk2 >= 1.0:
			pillar.visible = false
	else:
		var ck: float = clamp((t - HIT) / 0.65, 0.0, 1.0)
		var ca2 := 0.30 * (1.0 - ck)
		circle_outer_mat.set_shader_parameter("alpha", ca2)
		circle_inner_mat.albedo_color = Color(1, 1, 1, ca2)
		charge_glow_mat.albedo_color = Color(1, 1, 1, 0.5 * ca2)
		if ck >= 1.0:
			circle_outer.visible = false
			circle_inner.visible = false
			charge_glow.visible = false
	# 木樁靶腳下法陣：毒球飛行時逐格亮起，命中後維持，1.10 後淡到 0.15 留到循環結束。
	if t < LAUNCH:
		target_circle_outer_mat.set_shader_parameter("alpha", 0.0)
		target_circle_inner_mat.albedo_color = Color(1, 1, 1, 0.0)
	elif t < 0.92:
		var ak := (t - LAUNCH) / 0.52
		target_circle_outer_mat.set_shader_parameter("frame", ak * 15.0)
		target_circle_outer_mat.set_shader_parameter("alpha", _smooth(0.0, 0.15, t - LAUNCH))
		target_circle_outer.rotation.y = (t - LAUNCH) * 1.5
		target_circle_inner_mat.albedo_color = Color(1, 1, 1, _smooth(0.15, 0.30, t - LAUNCH))
		target_circle_inner.rotation.y = -(t - LAUNCH) * 2.2
	elif t < SPREAD_END:
		target_circle_outer_mat.set_shader_parameter("alpha", 1.0)
		target_circle_inner_mat.albedo_color = Color(1, 1, 1, 1.0)
	else:
		var ak2: float = clamp((t - SPREAD_END) / 0.7, 0.0, 1.0)
		var aa := lerpf(1.0, 0.15, ak2)
		target_circle_outer_mat.set_shader_parameter("alpha", aa)
		target_circle_inner_mat.albedo_color = Color(1, 1, 1, aa)
	# 地面反光：毒球飛行時在中點，命中後留在木樁靶腳下淡出。
	if t >= LAUNCH and t < HIT:
		ground_reflect.visible = true
		ground_reflect.position = Vector3(-0.12, 0.025, 0.3)
		ground_reflect_mat.albedo_color = Color(1, 1, 1, 0.28)
	elif t >= HIT:
		var rk: float = clamp((t - HIT) / 0.65, 0.0, 1.0)
		ground_reflect.visible = rk < 1.0
		ground_reflect.position = Vector3(TARGET_POS.x, 0.025, TARGET_POS.z)
		var rs: float = 1.0 + 0.6 * rk
		ground_reflect.scale = Vector3(rs, 1, rs)
		ground_reflect_mat.albedo_color = Color(1, 1, 1, 0.55 * (1.0 - rk))
	# 盟友腳下治癒印記：命中後出現，擴大淡到 0.15 留到循環結束。
	if t >= HIT:
		# 地面毒池（招牌）：命中後出現，擴到滿版，透明度 0.9 -> 0.8 留到循環結束，靜幀也一眼看見。
		var mk: float = clamp((t - HIT) / 0.48, 0.0, 1.0)
		ground_mark.visible = true
		var ms: float = 0.7 + 0.5 * mk
		ground_mark.scale = Vector3(ms, 1, ms)
		ground_mark_mat.albedo_color = Color(1, 1, 1, lerpf(0.9, 0.8, mk))
	# 法師雙手：詠唱抬到胸前合攏聚毒光，發射期前指，收尾放下。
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
		elif t < SPREAD_END:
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
	# 木樁靶：開場站直，毒霧命中後 0.62–1.10 秒踉蹌後仰（+0.22 弧度、後退 0.30），
	# 全身轉病態綠，中毒狀態留到循環結束（不恢復）。
	if target != null:
		if t < HIT:
			target.rotation.z = 0.0
			target.position.x = target_x0
		elif t < SPREAD_END:
			var hk := _smooth(0.62, 1.10, t)
			target.rotation.z = 0.22 * hk
			target.position.x = target_x0 + 0.30 * hk
			_sicken(hk)
		else:
			target.rotation.z = 0.22
			target.position.x = target_x0 + 0.30
			_sicken(1.0)
	# 視差層跟隨施法重心（只跟 x）：詠唱在手，治癒後在盟友。
	if fg_sparks_anchor != null:
		var bx := HAND_POS.x if t < LAUNCH else TARGET_POS.x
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


func _flat_additive_mat(texture: Texture2D, alpha: float, tint := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = texture
	m.albedo_color = Color(tint.r, tint.g, tint.b, alpha)
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return m


func _flat_mix_mat(texture: Texture2D, col: Color) -> StandardMaterial3D:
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


func _build_parallax_layers() -> void:
	# A 遠景背景 z=-12：5 團遠方綠紫毒光＋ 2 片暗煙剪影
	var bg := Node3D.new()
	add_child(bg)
	var orb_x := [-12.0, -6.0, 0.0, 6.0, 12.0]
	var orb_y := [3.2, 4.6, 2.6, 4.2, 3.0]
	var orb_s := [9.0, 7.0, 10.0, 7.5, 8.0]
	var orb_a := [0.18, 0.22, 0.16, 0.20, 0.18]
	for i in range(5):
		var o := _quad(Vector2(orb_s[i], orb_s[i]),
			_flat_additive_mat(tex["glow"], orb_a[i], POISON if i % 2 == 0 else PURPLE),
			Vector3(orb_x[i], orb_y[i], DEPTH_BG))
		bg.add_child(o)
	for sx in [-8.0, 8.0]:
		var sil := _quad(Vector2(13.0, 7.0),
			_flat_mix_mat(tex["smoke"], Color(0.10, 0.09, 0.11, 0.32)),
			Vector3(sx, 3.4, DEPTH_BG))
		bg.add_child(sil)
	# A/B 之間的中遠景光暈：z=-4，跟著施法重心 x 跑
	bg_halo = _quad(Vector2(9.0, 9.0),
		_flat_additive_mat(tex["glow"], 0.16, POISON), Vector3(HAND_POS.x, 1.2, -4.0))
	add_child(bg_halo)
	# D 近景綠色毒星散射 z=+3：發射器錨點跟著施法重心 x 跑
	fg_sparks_anchor = Node3D.new()
	fg_sparks_anchor.position = Vector3(HAND_POS.x, 1.2, DEPTH_FG_SPARKS)
	add_child(fg_sparks_anchor)
	fg_sparks = _emitter({"rate": 40.0, "life": 0.9, "life_rand": 0.3, "s_min": 0.35, "s_max": 0.85,
		"shrink": 0.3, "dir": Vector3(-0.6, 0.3, 0), "spread": 60.0, "v_min": 0.5, "v_max": 1.5,
		"gravity": Vector3(0, -0.5, 0), "drag": 0.3, "tex": "sparks", "anim": 0.0,
		"anim_off_min": 0.0, "anim_off_max": 1.0, "a0": 1.0, "a1": 0.0, "col": Color(0.49, 1.0, 0.24)})
	fg_sparks_anchor.add_child(fg_sparks)
	# E 前景煙霧 z=+4.5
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


func _circle_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform sampler2D tex : source_color;
uniform float frame = 0.0;
uniform float alpha = 0.0;
uniform vec3 tint = vec3(0.49, 1.0, 0.24);
void fragment() {
	float f = clamp(floor(frame), 0.0, 15.0);
	vec2 cell = vec2(mod(f, 4.0), 3.0 - floor(f / 4.0));
	vec2 uv2 = (UV + cell) / 4.0;
	vec4 c = texture(tex, uv2);
	ALBEDO = c.rgb * c.a * alpha * tint;
	ALPHA = 1.0;
}
"""
	return sh


func _build_circle() -> void:
	var cx := Vector3(HAND_POS.x, 0, 0)
	# L1 法師腳下魔法陣外環：rune_circle flipbook（16 格），shader 逐格播；金色調
	circle_outer = MeshInstance3D.new()
	var pm1 := PlaneMesh.new(); pm1.size = Vector2(6.4, 6.4)
	circle_outer.mesh = pm1
	circle_outer.position = cx + Vector3(0, 0.03, 0)
	circle_outer_mat = ShaderMaterial.new()
	circle_outer_mat.shader = _circle_shader()
	circle_outer_mat.set_shader_parameter("tex", tex["rune_circle"])
	circle_outer.material_override = circle_outer_mat
	add_child(circle_outer)
	# L2 法師腳下魔法陣內環：circle_inner_v8，逆時針轉，綠色調
	circle_inner = MeshInstance3D.new()
	var pm2 := PlaneMesh.new(); pm2.size = Vector2(4.0, 4.0)
	circle_inner.mesh = pm2
	circle_inner.position = cx + Vector3(0, 0.05, 0)
	circle_inner_mat = _flat_additive_mat(tex["circle_inner_v8"], 0.0, POISON)
	circle_inner.material_override = circle_inner_mat
	add_child(circle_inner)
	# L3 詠唱期地面光池
	charge_glow = MeshInstance3D.new()
	var pm3 := PlaneMesh.new(); pm3.size = Vector2(5.0, 3.2)
	charge_glow.mesh = pm3
	charge_glow.position = cx + Vector3(0, 0.02, 0)
	charge_glow_mat = _flat_additive_mat(tex["ground_glow"], 0.0, POISON)
	charge_glow.material_override = charge_glow_mat
	add_child(charge_glow)
	# L4 光柱：詠唱末 0.28-0.42 秒沖天，綠色（聚能 climax）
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
	pillar_mat.albedo_color = Color(1.0, 0.75, 0.25, 0.0)
	pillar_mat.disable_fog = true
	pillar_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	pillar.material_override = pillar_mat
	pillar.visible = false
	add_child(pillar)
	# 地面反光：射線時在中點，命中後留在盟友腳下淡出
	ground_reflect = MeshInstance3D.new()
	var pm4 := PlaneMesh.new(); pm4.size = Vector2(3.4, 1.8)
	ground_reflect.mesh = pm4
	ground_reflect.position = cx + Vector3(0, 0.025, 0)
	ground_reflect_mat = _flat_additive_mat(tex["ground_glow"], 0.0, POISON)
	ground_reflect.material_override = ground_reflect_mat
	add_child(ground_reflect)


func _build_target_circle() -> void:
	var cx := Vector3(TARGET_POS.x, 0, TARGET_POS.z)
	# 木樁靶腳下魔法陣外環：同款 rune_circle，毒球飛行時亮起；綠色調
	target_circle_outer = MeshInstance3D.new()
	var pm1 := PlaneMesh.new(); pm1.size = Vector2(6.4, 6.4)
	target_circle_outer.mesh = pm1
	target_circle_outer.position = cx + Vector3(0, 0.03, 0)
	target_circle_outer_mat = ShaderMaterial.new()
	target_circle_outer_mat.shader = _circle_shader()
	target_circle_outer_mat.set_shader_parameter("tex", tex["rune_circle"])
	target_circle_outer.material_override = target_circle_outer_mat
	add_child(target_circle_outer)
	# 盟友腳下魔法陣內環：circle_inner_v8，逆時針轉
	target_circle_inner = MeshInstance3D.new()
	var pm2 := PlaneMesh.new(); pm2.size = Vector2(4.0, 4.0)
	target_circle_inner.mesh = pm2
	target_circle_inner.position = cx + Vector3(0, 0.05, 0)
	target_circle_inner_mat = _flat_additive_mat(tex["circle_inner_v8"], 0.0, POISON)
	target_circle_inner.material_override = target_circle_inner_mat
	add_child(target_circle_inner)
	# 木樁靶腳下毒池：命中後出現，留到循環結束
	ground_mark = MeshInstance3D.new()
	var pmm := PlaneMesh.new(); pmm.size = Vector2(7.5, 4.6)
	ground_mark.mesh = pmm
	ground_mark.position = Vector3(TARGET_POS.x, 0.03, TARGET_POS.z)
	ground_mark_mat = _flat_additive_mat(tex["poison_pool"], 0.0, Color.WHITE)
	ground_mark.material_override = ground_mark_mat
	ground_mark.visible = false
	add_child(ground_mark)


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
	# 法師剪影：01 v8 同款幾何體，飾邊改紫色（毒霧主題），藍圍巾＋棕髮不變。
	caster = Node3D.new()
	caster.position = Vector3(-7.9, 0, 0.6)
	add_child(caster)
	var robe_col := Color8(46, 38, 84)
	var dark_col := Color8(16, 14, 28)
	var trim_col := Color8(178, 102, 255)
	var skin_col := Color8(232, 190, 150)
	caster.add_child(_part(_cyl(0.34, 0.78, 1.6), _solid(robe_col), Vector3(0, 0.8, 0)))
	caster.add_child(_part(_cyl(0.80, 0.82, 0.08, 20), _solid(trim_col), Vector3(0, 0.06, 0)))
	caster.add_child(_part(_cyl(0.36, 0.38, 0.08, 20), _solid(trim_col), Vector3(0, 1.05, 0)))
	var sh := SphereMesh.new(); sh.radius = 0.30; sh.height = 0.60
	caster.add_child(_part(sh, _solid(robe_col), Vector3(0, 1.62, 0), Vector3(1.25, 0.7, 1.0)))
	var head := SphereMesh.new(); head.radius = 0.24; head.height = 0.48
	caster.add_child(_part(head, _solid(dark_col), Vector3(0.0, 1.95, 0)))
	var hood := _cyl(0.02, 0.38, 0.55, 20)
	caster.add_child(_part(hood, _solid(dark_col), Vector3(0.06, 2.08, 0)))
	var brim := _cyl(0.32, 0.36, 0.08, 20)
	caster.add_child(_part(brim, _solid(dark_col), Vector3(0.06, 1.88, 0)))
	var scarf_col := Color8(38, 110, 220)
	caster.add_child(_part(_cyl(0.30, 0.34, 0.16, 20), _solid(scarf_col), Vector3(0.02, 1.72, 0)))
	var tail := BoxMesh.new(); tail.size = Vector3(0.10, 0.55, 0.22)
	caster.add_child(_part(tail, _solid(scarf_col), Vector3(0.28, 1.45, 0.05)))
	var hair := SphereMesh.new(); hair.radius = 0.20; hair.height = 0.40
	caster.add_child(_part(hair, _solid(Color8(110, 62, 30)), Vector3(0.10, 2.02, 0), Vector3(1.0, 0.6, 1.0)))
	var eye := SphereMesh.new(); eye.radius = 0.035; eye.height = 0.07
	caster.add_child(_part(eye, _solid(trim_col), Vector3(0.20, 1.98, 0.09)))
	caster.add_child(_part(eye, _solid(trim_col), Vector3(0.20, 1.98, -0.09)))
	arm_r = Node3D.new()
	arm_r.position = Vector3(0.12, 1.58, 0.58)
	caster.add_child(arm_r)
	arm_r.add_child(_part(_cyl(0.10, 0.09, 0.85), _solid(Color8(96, 78, 150)), Vector3(0, -0.42, 0)))
	arm_r.add_child(_part(_cyl(0.11, 0.11, 0.08, 16), _solid(trim_col), Vector3(0, -0.80, 0)))
	var hand := SphereMesh.new(); hand.radius = 0.14; hand.height = 0.28
	arm_r.add_child(_part(hand, _solid(skin_col), Vector3(0, -0.88, 0)))
	var hg_mat := _flat_additive_mat(tex["glow"], 0.95, POISON)
	hg_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	hg_mat.uv1_scale = Vector3(0.25, 0.25, 1.0)
	hg_mat.uv1_offset = Vector3(0.0, 0.75, 0.0)
	var hg := QuadMesh.new(); hg.size = Vector2(1.1, 1.1)
	hand_glow = _part(hg, hg_mat, Vector3(0, -0.95, 0.18))
	arm_r.add_child(hand_glow)
	arm_l = Node3D.new()
	arm_l.position = Vector3(0.30, 1.52, -0.48)
	caster.add_child(arm_l)
	arm_l.add_child(_part(_cyl(0.09, 0.08, 0.85), _solid(Color8(120, 100, 170)), Vector3(0, -0.42, 0)))
	arm_l.add_child(_part(_cyl(0.10, 0.10, 0.08, 16), _solid(trim_col), Vector3(0, -0.80, 0)))
	arm_l.add_child(_part(hand, _solid(skin_col), Vector3(0, -0.88, 0)))
	var hg_l_mat := _flat_additive_mat(tex["glow"], 0.95, POISON)
	hg_l_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	hg_l_mat.uv1_scale = Vector3(0.25, 0.25, 1.0)
	hg_l_mat.uv1_offset = Vector3(0.0, 0.75, 0.0)
	var hg_l := QuadMesh.new(); hg_l.size = Vector2(1.1, 1.1)
	hand_glow_l = _part(hg_l, hg_l_mat, Vector3(0, -0.95, 0.18))
	arm_l.add_child(hand_glow_l)


func _build_target() -> void:
	# 木樁靶（綠色靶心＝中毒標記）：站在命中點，面向 -X（朝法師），胸口高 1.15。
	# 命中後踉蹌後仰、全身轉病態綠（_sicken 插值三張材質）。
	target = Node3D.new()
	target.position = Vector3(TARGET_POS.x, 0, TARGET_POS.z)
	add_child(target)
	var wood := Color8(122, 84, 48)
	var wood_dark := Color8(84, 56, 30)
	var straw := Color8(214, 178, 92)
	target_wood_dark_mat = _solid(wood_dark)
	target_wood_mat = _solid(wood)
	target_straw_mat = _solid(straw)
	target.add_child(_part(_cyl(0.55, 0.60, 0.18, 20), target_wood_dark_mat, Vector3(0, 0.09, 0)))
	target.add_child(_part(_cyl(0.22, 0.26, 2.0, 16), target_wood_mat, Vector3(0, 1.1, 0)))
	var bar := BoxMesh.new(); bar.size = Vector3(0.18, 0.18, 1.30)
	target.add_child(_part(bar, target_wood_dark_mat, Vector3(0, 1.55, 0)))
	var head := SphereMesh.new(); head.radius = 0.30; head.height = 0.60
	target.add_child(_part(head, target_straw_mat, Vector3(0, 2.25, 0)))
	var ring := TorusMesh.new(); ring.inner_radius = 0.16; ring.outer_radius = 0.26
	var ring_mi := _part(ring, _solid(Color8(80, 200, 90)), Vector3(-0.28, 1.15, 0))
	ring_mi.rotation = Vector3(0, PI / 2.0, 0)
	target.add_child(ring_mi)


func _sicken(k: float) -> void:
	# 中毒變色：木頭轉暗綠、稻草頭轉病態黃綠。k=0 原色，k=1 全中毒。
	if target_wood_mat == null:
		return
	target_wood_mat.albedo_color = Color8(122, 84, 48).lerp(Color8(96, 150, 58), k)
	target_wood_dark_mat.albedo_color = Color8(84, 56, 30).lerp(Color8(62, 110, 44), k)
	target_straw_mat.albedo_color = Color8(214, 178, 92).lerp(Color8(150, 205, 80), k)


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
