class_name WeatherOverlay
extends Node2D

var sim: IslandSimulation
var cam: Camera2D
var anim_time: float = 0.0

var _light_rect: ColorRect
var _light_mat: ShaderMaterial


func _ready() -> void:
	_build_lighting_shader()


func _build_lighting_shader() -> void:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type canvas_item;

uniform vec4 ambient_tint = vec4(0.05, 0.09, 0.22, 0.0);
uniform vec4 warm_tint = vec4(1.0, 0.56, 0.20, 0.0);
uniform float danger_pulse = 0.0;
uniform float aspect = 1.6;
uniform int light_count = 0;
uniform vec2 light_pos[14];
uniform float light_rad[14];
uniform float light_str[14];

void fragment() {
	vec2 uv = UV;
	float cut = 0.0;
	float warm_glow = 0.0;

	for (int i = 0; i < 14; i++) {
		if (i >= light_count) break;
		vec2 d = (uv - light_pos[i]) * vec2(aspect, 1.0);
		float dist = length(d);
		float r = max(0.01, light_rad[i]);
		float f = clamp(1.0 - dist / r, 0.0, 1.0);
		float smooth_f = f * f * (3.0 - 2.0 * f);
		cut = max(cut, smooth_f * light_str[i]);
		warm_glow = max(warm_glow, smooth_f * light_str[i] * 0.35);
	}

	// Darken ambient outside warm firelight sanctuaries
	float dark_a = ambient_tint.a * (1.0 - cut * 0.88);
	vec3 col = ambient_tint.rgb;

	// Blend sunset warmth or cozy firelight amber tint
	float sunset_a = warm_tint.a;
	vec3 out_col = mix(col, warm_tint.rgb, clamp(sunset_a * 2.0, 0.0, 1.0));
	float out_a = max(dark_a, sunset_a);

	// Soft golden firelight warmth boost inside camp radius at night/typhoon
	if (ambient_tint.a > 0.12 && warm_glow > 0.01) {
		out_col = mix(out_col, vec3(1.0, 0.72, 0.28), warm_glow * 0.75);
	}

	// Organic edge danger heartbeat when HP or Sanity < 30%
	if (danger_pulse > 0.01) {
		vec2 c = (uv - vec2(0.5)) * 2.0;
		float edge = smoothstep(0.55, 1.35, length(c));
		out_col = mix(out_col, vec3(0.72, 0.08, 0.12), edge * danger_pulse);
		out_a = max(out_a, edge * danger_pulse * 0.55);
	}

	COLOR = vec4(out_col, clamp(out_a, 0.0, 0.82));
}
"""
	_light_mat = ShaderMaterial.new()
	_light_mat.shader = sh
	_light_rect = ColorRect.new()
	_light_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_light_rect.material = _light_mat
	_light_rect.z_index = -1
	add_child(_light_rect)


func _world_to_screen_uv(world_25d: Vector2, vp: Vector2) -> Vector2:
	if cam == null or vp.x <= 1.0 or vp.y <= 1.0:
		return Vector2(0.5, 0.5)
	var rel: Vector2 = (world_25d - cam.position) * cam.zoom + vp * 0.5
	return Vector2(rel.x / vp.x, rel.y / vp.y)


func _process(delta: float) -> void:
	anim_time += delta
	_update_lighting_uniforms()
	queue_redraw()


func _update_lighting_uniforms() -> void:
	if sim == null or _light_rect == null or _light_mat == null:
		return
	var vp: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(1440.0, 900.0)
	_light_rect.size = vp
	_light_mat.set_shader_parameter("aspect", vp.x / maxf(1.0, vp.y))

	var is_typhoon: bool = sim.weather == "Typhoon"
	var elev: float = sim.sun_elev_norm()

	# Smooth Day -> Golden Sunset -> Luminous Indigo Night darkness + Typhoon storm tint
	var amb_col: Color = Color(0.04, 0.08, 0.22, 0.0)
	var warm_col: Color = Color(1.0, 0.54, 0.20, 0.0)
	if is_typhoon:
		amb_col = Color(0.04, 0.11, 0.19, 0.42)
	elif sim.is_night():
		var deep: float = 0.68 if (sim.hour >= 20.5 or sim.hour < 4.5) else 0.56
		amb_col = Color(0.03, 0.07, 0.19, deep)
	elif sim.hour >= 16.5 and sim.hour < 19.0:
		var t: float = clampf((sim.hour - 16.5) / 2.5, 0.0, 1.0)
		amb_col = Color(0.08, 0.09, 0.24, t * 0.34)
		warm_col = Color(1.0, 0.52, 0.18, sin(t * PI) * 0.24)
	elif sim.weather == "Rain":
		amb_col = Color(0.09, 0.16, 0.24, 0.18)
	elif elev < 0.35:
		warm_col = Color(1.0, 0.62, 0.28, (0.35 - elev) * 0.36)

	_light_mat.set_shader_parameter("ambient_tint", amb_col)
	_light_mat.set_shader_parameter("warm_tint", warm_col)

	var hp: float = float(sim.vitals.get("hp", 100.0))
	var san: float = float(sim.vitals.get("san", 100.0))
	var low: float = 0.0 if sim.cozy_mode else maxf(clampf((32.0 - hp) / 32.0, 0.0, 1.0), clampf((25.0 - san) / 25.0, 0.0, 1.0) * 0.7)
	var pulse: float = low * (0.55 + 0.45 * sin(anim_time * 4.5)) if low > 0.01 else 0.0
	_light_mat.set_shader_parameter("danger_pulse", pulse)

	# Collect all active light emitters inside viewport, sort nearest to camera center, keep up to 13 (+ player halo = 14)
	var cands: Array = []
	var zoom_f: float = cam.zoom.x if cam != null else 1.0
	var flicker: float = 1.0 + sin(anim_time * 7.5) * 0.045 + cos(anim_time * 13.0) * 0.025
	var center_uv: Vector2 = Vector2(0.5, 0.5)

	for b in sim.buildings:
		var bt: String = b["type"]
		var p2: Vector2 = Vector2.ZERO
		var lrad: float = 0.0
		var lstr: float = 0.0
		if bt == "Campfire" and bool(b["is_lit"]):
			p2 = TerrainData.world_to_25d(float(b["x"]), float(b["y"]) + 0.5, float(b["z"]))
			lrad = 0.32 * zoom_f * flicker
			lstr = 1.0
		elif bt == "WatchTower":
			p2 = TerrainData.world_to_25d(float(b["x"]), float(b["y"]) + 3.4, float(b["z"]))
			lrad = 0.38 * zoom_f
			lstr = 1.0
		elif bt == "HarborLantern":
			p2 = TerrainData.world_to_25d(float(b["x"]), float(b["y"]) + 1.8, float(b["z"]))
			lrad = 0.29 * zoom_f * flicker
			lstr = 0.96
		elif bt == "ArchipelagoMonument":
			p2 = TerrainData.world_to_25d(float(b["x"]), float(b["y"]) + 4.0, float(b["z"]))
			lrad = 0.42 * zoom_f
			lstr = 1.0
		elif bt == "CargoWarehouse":
			p2 = TerrainData.world_to_25d(float(b["x"]), float(b["y"]) + 1.1, float(b["z"]))
			lrad = 0.26 * zoom_f
			lstr = 0.88
		elif bt == "CrewBarracks":
			p2 = TerrainData.world_to_25d(float(b["x"]) + 0.4, float(b["y"]) + 1.0, float(b["z"]))
			lrad = 0.28 * zoom_f
			lstr = 0.90
		elif bt == "SeafoodKitchen":
			p2 = TerrainData.world_to_25d(float(b["x"]), float(b["y"]) + 0.9, float(b["z"]))
			lrad = 0.26 * zoom_f * flicker
			lstr = 0.92
		elif bt == "TeaStove":
			p2 = TerrainData.world_to_25d(float(b["x"]), float(b["y"]) + 0.5, float(b["z"]))
			lrad = 0.24 * zoom_f * flicker
			lstr = 0.92
		elif bt == "SignalBeacon" and bool(b["is_lit"]):
			p2 = TerrainData.world_to_25d(float(b["x"]), float(b["y"]) + 2.5, float(b["z"]))
			lrad = 0.44 * zoom_f * flicker
			lstr = 1.0
		elif bt == "TimberHut":
			p2 = TerrainData.world_to_25d(float(b["x"]) + 0.5, float(b["y"]) + 0.8, float(b["z"]))
			lrad = 0.24 * zoom_f
			lstr = 0.85
		if lstr > 0.0:
			var uvb: Vector2 = _world_to_screen_uv(p2, vp)
			if uvb.x >= -0.35 and uvb.x <= 1.35 and uvb.y >= -0.35 and uvb.y <= 1.35:
				cands.append({"uv": uvb, "rad": lrad, "str": lstr, "dist_sq": uvb.distance_squared_to(center_uv)})

	for op in ItemDatabase.OUTPOSTS:
		if bool(sim.outposts.get(String(op["id"]), false)):
			var ox: float = float(op["x"])
			var oz: float = float(op["z"])
			var p2op: Vector2 = TerrainData.world_to_25d(ox, TerrainData.sample_height(ox, oz) + 2.0, oz)
			var uvo: Vector2 = _world_to_screen_uv(p2op, vp)
			if uvo.x >= -0.35 and uvo.x <= 1.35 and uvo.y >= -0.35 and uvo.y <= 1.35:
				cands.append({"uv": uvo, "rad": 0.26 * zoom_f, "str": 0.90, "dist_sq": uvo.distance_squared_to(center_uv)})

	cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["dist_sq"]) < float(b["dist_sq"])
	)

	var l_pos: PackedVector2Array = PackedVector2Array()
	var l_rad: PackedFloat32Array = PackedFloat32Array()
	var l_str: PackedFloat32Array = PackedFloat32Array()
	for ci in range(mini(13, cands.size())):
		var item: Dictionary = cands[ci]
		l_pos.append(item["uv"])
		l_rad.append(float(item["rad"]))
		l_str.append(float(item["str"]))

	# Subtle player vision halo so night is thrilling without being pitch-black frustrating
	var py: float = maxf(TerrainData.sample_height(sim.player_pos.x, sim.player_pos.y), sim.tide_height)
	var pp2: Vector2 = TerrainData.world_to_25d(sim.player_pos.x, py + 0.8, sim.player_pos.y)
	l_pos.append(_world_to_screen_uv(pp2, vp))
	l_rad.append((0.24 if sim.cozy_mode else 0.18) * zoom_f)
	l_str.append(0.68 if sim.cozy_mode else 0.55)

	var cnt: int = l_pos.size()
	while l_pos.size() < 14:
		l_pos.append(Vector2(-10.0, -10.0))
		l_rad.append(0.01)
		l_str.append(0.0)

	_light_mat.set_shader_parameter("light_count", cnt)
	_light_mat.set_shader_parameter("light_pos", l_pos)
	_light_mat.set_shader_parameter("light_rad", l_rad)
	_light_mat.set_shader_parameter("light_str", l_str)


func _draw() -> void:
	if sim == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	var w: float = vp.x
	var h: float = vp.y
	var is_typhoon: bool = sim.weather == "Typhoon"
	var elev: float = sim.sun_elev_norm()

	# 1. Golden sunbeams & sunlit pollen motes during sunny/sunset daytime
	if not is_typhoon and not sim.is_night() and sim.weather != "Rain":
		var sun_tint: Color = Color(1.0, 0.88, 0.58, 0.08) if elev >= 0.35 else Color(1.0, 0.60, 0.26, 0.14)
		for i in range(4):
			var bx: float = float(i) * 330.0 - 80.0 + sin(anim_time * 0.35 + float(i)) * 20.0
			var bw: float = 135.0 + float(i % 2) * 55.0
			var pts: PackedVector2Array = PackedVector2Array([
				Vector2(bx, 0.0), Vector2(bx + bw, 0.0),
				Vector2(bx + bw + 340.0, h * 0.78), Vector2(bx + 340.0, h * 0.78),
			])
			var cols: PackedColorArray = PackedColorArray([
				sun_tint, sun_tint,
				Color(sun_tint.r, sun_tint.g, sun_tint.b, 0.0),
				Color(sun_tint.r, sun_tint.g, sun_tint.b, 0.0),
			])
			draw_polygon(pts, cols)

		for m in range(24):
			var mx: float = fmod(float(m) * 137.5 + anim_time * (14.0 + float(m % 5) * 4.0), w)
			var my: float = fmod(float(m) * 89.3 + sin(anim_time * 0.9 + float(m)) * 24.0, h)
			var ma: float = 0.22 + 0.18 * sin(anim_time * 2.2 + float(m))
			draw_circle(Vector2(mx, my), 1.8 + float(m % 3) * 0.7, Color(1.0, 0.96, 0.78, ma))

		# Soft gliding coastal cloud shadows drifting across the sunlit island
		for ci in range(3):
			var cx: float = fmod(float(ci) * 560.0 + anim_time * (22.0 + float(ci) * 6.0), w + 520.0) - 260.0
			var cy: float = 190.0 + float(ci) * 235.0 + sin(anim_time * 0.18 + float(ci) * 2.1) * 32.0
			var rx: float = 210.0 + float(ci % 2) * 55.0
			var ry: float = 82.0 + float(ci % 2) * 18.0
			var cpts: PackedVector2Array = PackedVector2Array()
			cpts.resize(24)
			for si in range(24):
				var sa: float = (float(si) / 24.0) * TAU
				cpts[si] = Vector2(cx + cos(sa) * rx, cy + sin(sa) * ry)
			draw_colored_polygon(cpts, Color(0.08, 0.16, 0.24, 0.042))

	# 1b. Luminous Star-Tide bioluminescence sparkles during calm starry nights
	if not is_typhoon and sim.is_night() and (sim.star_tide_unlocked or sim.cozy_mode):
		var star_n: int = 38 if sim.star_tide_unlocked else 18
		for st in range(star_n):
			var sx: float = fmod(float(st) * 163.7 + sin(anim_time * 0.28 + float(st)) * 18.0, w)
			var sy: float = fmod(float(st) * 107.3 + cos(anim_time * 0.34 + float(st) * 1.4) * 16.0, h)
			var pulse_st: float = 0.25 + 0.75 * (0.5 + 0.5 * sin(anim_time * 2.4 + float(st) * 1.9))
			var col_st: Color = Color(0.42, 0.96, 0.96, pulse_st * 0.24) if (st % 3 != 0) else Color(1.0, 0.92, 0.62, pulse_st * 0.20)
			draw_circle(Vector2(sx, sy), 6.5, col_st)
			draw_circle(Vector2(sx, sy), 2.1, Color(col_st.r, col_st.g, col_st.b, minf(0.92, pulse_st * 0.85)))

	# 1c. Seasonal ambient particles (Spring petals / Summer dusk fireflies / Autumn leaves / Winter snow)
	if not is_typhoon and sim.rain_intensity <= 0.12:
		var season_id: String = CalendarFestivalSystem.get_season_id(sim.day)
		if season_id == "Spring" and not sim.is_night():
			for sp_i in range(14):
				var px: float = fmod(float(sp_i) * 183.4 + anim_time * (26.0 + float(sp_i % 4) * 7.0), w + 60.0) - 30.0
				var py: float = fmod(float(sp_i) * 97.1 + anim_time * (22.0 + float(sp_i % 3) * 6.0) + sin(anim_time * 1.8 + float(sp_i)) * 18.0, h + 40.0) - 20.0
				var rot_p: float = anim_time * 2.2 + float(sp_i) * 0.9
				var dp: Vector2 = Vector2(cos(rot_p), sin(rot_p))
				var np: Vector2 = Vector2(-dp.y, dp.x)
				var pcol: Color = Color(1.0, 0.82, 0.88, 0.62) if (sp_i % 2 == 0) else Color(0.99, 0.90, 0.92, 0.54)
				draw_colored_polygon(PackedVector2Array([
					Vector2(px, py) - dp * 5.2, Vector2(px, py) + np * 2.6,
					Vector2(px, py) + dp * 5.2, Vector2(px, py) - np * 2.6,
				]), pcol)
		elif season_id == "Summer" and (sim.hour >= 17.5 or sim.is_night()):
			for ff_i in range(16):
				var fx: float = fmod(float(ff_i) * 149.3 + sin(anim_time * 0.65 + float(ff_i) * 1.7) * 42.0, w)
				var fy: float = fmod(float(ff_i) * 113.7 + cos(anim_time * 0.55 + float(ff_i) * 2.1) * 32.0, h)
				var glow: float = 0.25 + 0.75 * (0.5 + 0.5 * sin(anim_time * 3.1 + float(ff_i) * 2.3))
				draw_circle(Vector2(fx, fy), 6.2, Color(0.96, 1.0, 0.45, glow * 0.22))
				draw_circle(Vector2(fx, fy), 2.0, Color(1.0, 0.98, 0.66, glow * 0.88))
		elif season_id == "Autumn" and not sim.is_night():
			for al_i in range(14):
				var ax: float = fmod(float(al_i) * 171.9 + anim_time * (34.0 + float(al_i % 4) * 9.0), w + 60.0) - 30.0
				var ay: float = fmod(float(al_i) * 103.5 + anim_time * (28.0 + float(al_i % 3) * 7.0) + sin(anim_time * 2.1 + float(al_i)) * 20.0, h + 40.0) - 20.0
				var rot_a: float = anim_time * 2.6 + float(al_i) * 1.2
				var da: Vector2 = Vector2(cos(rot_a), sin(rot_a))
				var na: Vector2 = Vector2(-da.y, da.x)
				var acol: Color = Color(0.90, 0.56, 0.22, 0.66) if (al_i % 2 == 0) else Color(0.84, 0.36, 0.18, 0.58)
				draw_colored_polygon(PackedVector2Array([
					Vector2(ax, ay) - da * 6.5, Vector2(ax, ay) + na * 3.0,
					Vector2(ax, ay) + da * 6.5, Vector2(ax, ay) - na * 3.0,
				]), acol)
		elif season_id == "Winter":
			for sn_i in range(22):
				var snx: float = fmod(float(sn_i) * 131.7 + anim_time * (14.0 + float(sn_i % 3) * 5.0) + sin(anim_time * 1.1 + float(sn_i)) * 18.0, w + 40.0) - 20.0
				var sny: float = fmod(float(sn_i) * 89.3 + anim_time * (32.0 + float(sn_i % 4) * 8.0), h + 40.0) - 20.0
				draw_circle(Vector2(snx, sny), 2.0 + float(sn_i % 3) * 0.85, Color(0.96, 0.98, 1.0, 0.62))

	# 2. Multi-layer diagonal pouring rain streaks + ground splash ripples
	if sim.rain_intensity > 0.05:
		var count: int = int(sim.rain_intensity * (340.0 if is_typhoon else 130.0))
		var wind_x: float = -30.0 if is_typhoon else -9.0
		var len_y: float = 48.0 if is_typhoon else 26.0
		var sx: float = 1040.0 if is_typhoon else 440.0
		var sy: float = 1520.0 if is_typhoon else 900.0
		for i in range(count):
			var fg: bool = (i % 4 == 0)
			var rx: float = fmod(float(i) * 97.3 + anim_time * sx * (1.2 if fg else 0.85), w + 180.0) - 90.0
			var ry: float = fmod(float(i) * 151.7 + anim_time * sy * (1.2 if fg else 0.85), h + 140.0) - 70.0
			var col: Color = Color(0.88, 0.95, 1.0, (0.58 if fg else 0.32) if is_typhoon else 0.36)
			draw_line(Vector2(rx, ry), Vector2(rx + wind_x * (1.15 if fg else 0.85), ry + len_y * (1.15 if fg else 0.85)), col, 1.8 if fg else 1.1, true)

		var splash_n: int = 34 if is_typhoon else 14
		for s_idx in range(splash_n):
			var phase: float = fmod(anim_time * 2.2 + float(s_idx) * 0.31, 1.0)
			var sxp: float = fmod(float(s_idx) * 213.7 + floor(anim_time * 2.2 + float(s_idx) * 0.31) * 71.0, w - 120.0) + 60.0
			var syp: float = fmod(float(s_idx) * 149.1 + floor(anim_time * 2.2 + float(s_idx) * 0.31) * 53.0, h - 180.0) + 80.0
			var r_sp: float = 3.0 + phase * 11.0
			var a_sp: float = (1.0 - phase) * 0.40
			draw_arc(Vector2(sxp, syp), r_sp, 0.0, TAU, 16, Color(0.84, 0.94, 1.0, a_sp), 1.3, true)

		# Wind-whipped tropical leaves tearing across the storm during Typhoon!
		if is_typhoon:
			for lf in range(12):
				var lx: float = w - fmod(float(lf) * 193.0 + anim_time * (520.0 + float(lf % 4) * 90.0), w + 120.0) + 60.0
				var ly: float = fmod(float(lf) * 117.0 + anim_time * (210.0 + float(lf % 3) * 45.0) + sin(anim_time * 6.0 + float(lf)) * 28.0, h)
				var rot: float = anim_time * 7.5 + float(lf) * 1.4
				var c_lf: Color = Color(0.24, 0.56, 0.22, 0.72) if (lf % 2 == 0) else Color(0.46, 0.66, 0.25, 0.65)
				var d: Vector2 = Vector2(cos(rot), sin(rot))
				var n: Vector2 = Vector2(-d.y, d.x)
				draw_colored_polygon(PackedVector2Array([
					Vector2(lx, ly) - d * 9.0, Vector2(lx, ly) + n * 3.8,
					Vector2(lx, ly) + d * 9.0, Vector2(lx, ly) - n * 3.8
				]), c_lf)

	# 3. Soft cinematic edge vignette
	var edge: float = 175.0 if is_typhoon else 95.0
	var vig_a: float = 0.42 if is_typhoon else 0.12
	var dark: Color = Color(0.03, 0.06, 0.10, vig_a)
	var zero: Color = Color(0.03, 0.06, 0.10, 0.0)
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, edge), Vector2(0, edge)]), PackedColorArray([dark, dark, zero, zero]))
	draw_polygon(PackedVector2Array([Vector2(0, h - edge), Vector2(w, h - edge), Vector2(w, h), Vector2(0, h)]), PackedColorArray([zero, zero, dark, dark]))
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(edge, 0), Vector2(edge, h), Vector2(0, h)]), PackedColorArray([dark, zero, zero, dark]))
	draw_polygon(PackedVector2Array([Vector2(w - edge, 0), Vector2(w, 0), Vector2(w, h), Vector2(w - edge, h)]), PackedColorArray([zero, dark, dark, zero]))
