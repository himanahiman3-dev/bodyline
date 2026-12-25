class_name Mats
extends RefCounted
## Материалы и процедурные 2K-текстуры (2048x2048) с normal-map.
## Все текстуры генерируются при запуске игры, внешних файлов не нужно.

static var cache := {}
static var st := {"total": 0, "done": 0, "inited": false}


static func _track(t: Texture2D) -> void:
	st.total += 1
	var fired := [false]
	t.changed.connect(func():
		if not fired[0]:
			fired[0] = true
			st.done += 1)


static func _noise(key: String, seed_: int, freq: float, offs: PackedFloat32Array, cols: PackedColorArray, constant := false, octaves := 4) -> void:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.seed = seed_
	n.frequency = freq
	n.fractal_octaves = octaves
	var t := NoiseTexture2D.new()
	t.width = 2048
	t.height = 2048
	t.seamless = true
	t.noise = n
	var g := Gradient.new()
	g.offsets = offs
	g.colors = cols
	if constant:
		g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	t.color_ramp = g
	_track(t)
	cache[key] = t


static func _normal(key: String, seed_: int, freq: float, bump: float, octaves := 5) -> void:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.seed = seed_
	n.frequency = freq
	n.fractal_octaves = octaves
	var t := NoiseTexture2D.new()
	t.width = 2048
	t.height = 2048
	t.seamless = true
	t.noise = n
	t.as_normal_map = true
	t.bump_strength = bump
	_track(t)
	cache[key] = t


static func _rect_wrap(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	var s := img.get_width()
	if x + w <= s:
		img.fill_rect(Rect2i(x, y, w, h), c)
	else:
		img.fill_rect(Rect2i(x, y, s - x, h), c)
		img.fill_rect(Rect2i(0, y, x + w - s, h), c)


static func _bricks() -> void:
	var S := 2048
	var rows := 64
	var cols := 16
	var bw := S / cols
	var bh := S / rows
	var alb := Image.create(S, S, false, Image.FORMAT_RGB8)
	alb.fill(Color(0.58, 0.56, 0.52))
	var hgt := Image.create(S, S, false, Image.FORMAT_RGB8)
	hgt.fill(Color(0.1, 0.1, 0.1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for r in rows:
		var off: int = bw / 2 if r % 2 == 1 else 0
		for c in cols:
			var x := c * bw + off
			var tone := rng.randf_range(0.7, 1.15)
			var col := Color(0.52 * tone, 0.2 * tone, 0.13 * tone)
			col = col.lerp(Color(0.5, 0.35, 0.25), rng.randf() * 0.25)
			var y := r * bh + 3
			_rect_wrap(alb, x + 3, y, bw - 6, bh - 6, col)
			var hv := rng.randf_range(0.65, 0.9)
			_rect_wrap(hgt, x + 3, y, bw - 6, bh - 6, Color(hv, hv, hv))
			for k in 3:
				var cx := x + rng.randi_range(6, bw - 20)
				var cy := y + rng.randi_range(2, bh - 10)
				var cw := rng.randi_range(3, 12)
				var ch := rng.randi_range(2, 5)
				var dark := rng.randf() < 0.6
				var cc := col * (0.65 if dark else 1.25)
				cc.a = 1.0
				_rect_wrap(alb, cx, cy, cw, ch, cc)
				var hh := hv * (0.8 if dark else 1.05)
				_rect_wrap(hgt, cx, cy, cw, ch, Color(hh, hh, hh))
	alb.generate_mipmaps()
	hgt.bump_map_to_normal_map(6.0)
	hgt.generate_mipmaps()
	cache["t_brick"] = ImageTexture.create_from_image(alb)
	cache["t_brick_n"] = ImageTexture.create_from_image(hgt)


static func init() -> void:
	if st.inited:
		return
	st.inited = true
	_noise("t_ground", 3, 0.0035,
		PackedFloat32Array([0.0, 0.35, 0.6, 1.0]),
		PackedColorArray([Color(0.2, 0.26, 0.1), Color(0.3, 0.34, 0.14), Color(0.42, 0.37, 0.2), Color(0.35, 0.28, 0.16)]), false, 5)
	_normal("t_ground_n", 4, 0.02, 5.0)
	_noise("t_asphalt", 5, 0.03,
		PackedFloat32Array([0.0, 0.5, 1.0]),
		PackedColorArray([Color(0.1, 0.1, 0.11), Color(0.17, 0.17, 0.18), Color(0.24, 0.24, 0.25)]), false, 5)
	_noise("t_concrete", 6, 0.006,
		PackedFloat32Array([0.0, 0.5, 1.0]),
		PackedColorArray([Color(0.55, 0.55, 0.53), Color(0.72, 0.72, 0.7), Color(0.85, 0.84, 0.82)]), false, 5)
	_normal("t_concrete_n", 7, 0.03, 3.0)
	_noise("t_wood", 8, 0.004,
		PackedFloat32Array([0.0, 0.5, 1.0]),
		PackedColorArray([Color(0.28, 0.17, 0.08), Color(0.42, 0.27, 0.13), Color(0.5, 0.34, 0.18)]), false, 4)
	_noise("t_camo0", 9, 0.0035,
		PackedFloat32Array([0.0, 0.38, 0.62]),
		PackedColorArray([Color(0.06, 0.08, 0.13), Color(0.13, 0.17, 0.25), Color(0.04, 0.05, 0.08)]), true, 3)
	_noise("t_camo1", 10, 0.0035,
		PackedFloat32Array([0.0, 0.38, 0.62]),
		PackedColorArray([Color(0.36, 0.31, 0.2), Color(0.25, 0.29, 0.17), Color(0.15, 0.14, 0.09)]), true, 3)
	_bricks()


static func loading_progress() -> float:
	return float(st.done) / maxf(1.0, float(st.total))


static func is_ready() -> bool:
	return st.inited and st.done >= st.total


static func _tri(key: String, alb: Texture2D, nrm: Texture2D, tint: Color, scale: float, rough: float, metal: float) -> StandardMaterial3D:
	if cache.has(key):
		return cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = alb
	m.albedo_color = tint
	if nrm != null:
		m.normal_enabled = true
		m.normal_texture = nrm
		m.normal_scale = 1.0
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(scale, scale, scale)
	m.roughness = rough
	m.metallic = metal
	cache[key] = m
	return m



static func _pbr(key: String, asset: String, tint: Color, scale: float, rough: float, metal: float, fallback_alb: Texture2D, fallback_nrm: Texture2D) -> StandardMaterial3D:
	if cache.has(key):
		return cache[key]
	var base := "res://assets/textures/%s/%s_2K-JPG_" % [asset, asset]
	var color_path := base + "Color.jpg"
	if not ResourceLoader.exists(color_path):
		return _tri(key, fallback_alb, fallback_nrm, tint, scale, rough, metal)
	var alb := load(color_path) as Texture2D
	if alb == null:
		return _tri(key, fallback_alb, fallback_nrm, tint, scale, rough, metal)
	var nrm := load(base + "NormalGL.jpg") as Texture2D
	var rgh := load(base + "Roughness.jpg") as Texture2D
	var m := StandardMaterial3D.new()
	m.albedo_texture = alb
	m.albedo_color = tint
	if nrm != null:
		m.normal_enabled = true
		m.normal_texture = nrm
		m.normal_scale = 1.0
	if rgh != null:
		m.roughness_texture = rgh
	m.roughness = rough
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(scale, scale, scale)
	cache[key] = m
	return m


## Материалы окружения с триплanarным наложением 2K-текстур.
static func env(kind: String, tint := Color.WHITE) -> StandardMaterial3D:
	init()
	var key := "env_%s_%s" % [kind, tint.to_html()]
	match kind:
		"ground":
			return _tri(key, cache.t_ground, cache.t_ground_n, tint, 0.12, 0.95, 0.0)
		"asphalt":
			return _pbr(key, "Asphalt010", tint, 0.2, 0.85, 0.0, cache.t_asphalt, cache.t_concrete_n)
		"brick":
			return _pbr(key, "Bricks002", tint, 0.25, 0.85, 0.0, cache.t_brick, cache.t_brick_n)
		"wood":
			return _pbr(key, "Wood002", tint, 0.6, 0.7, 0.0, cache.t_wood, cache.t_concrete_n)
		"metal":
			return _pbr(key, "CorrugatedSteel006B", tint, 0.3, 0.45, 0.6, cache.t_concrete, cache.t_concrete_n)
		_:
			return _pbr(key, "Concrete046", tint, 0.25, 0.9, 0.0, cache.t_concrete, cache.t_concrete_n)


static func uniform(team: int) -> StandardMaterial3D:
	init()
	var key := "uniform_%d" % team
	if cache.has(key):
		return cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = cache["t_camo%d" % team]
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(1.0, 1.0, 1.0)
	m.roughness = 0.95
	cache[key] = m
	return m


static func flat(c: Color, rough := 0.7, metal := 0.0, emissive := false) -> StandardMaterial3D:
	var key := "flat_%s_%s_%s_%s" % [c.to_html(), rough, metal, emissive]
	if cache.has(key):
		return cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emissive:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 3.0
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cache[key] = m
	return m
