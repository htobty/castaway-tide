class_name IslandTerrainView
extends Node2D

const MAP_PPM: float = 3.0 # 3.0 px/m 32-bit float heightmap covering 4-island archipelago

var sim: IslandSimulation
var show_flood_ring: bool = false
var anim_time: float = 0.0

var _ocean_sprite: Sprite2D
var _ocean_mat: ShaderMaterial
var _island_sprite: Sprite2D
var _island_mat: ShaderMaterial
var _flood_ring_pts: PackedVector2Array = PackedVector2Array()


func setup(simulation: IslandSimulation) -> void:
	sim = simulation
	_build_ocean_shader()
	_build_island_textures_and_shader()
	_build_flood_ring()


func _build_ocean_shader() -> void:
	var white_img: Image = Image.create(2, 2, false, Image.FORMAT_RGBA8)
	white_img.fill(Color.WHITE)
	var white_tex: ImageTexture = ImageTexture.create_from_image(white_img)

	var oshader: Shader = Shader.new()
	oshader.code = """
shader_type canvas_item;

uniform float time_sec = 0.0;
uniform float is_typhoon = 0.0;
uniform float is_night = 0.0;
uniform float wind_str = 0.25;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = p * 2.03 + vec2(13.7, 7.3);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 wuv = UV * vec2(22.0, 16.0);
	float spd = 0.30 + wind_str * 0.65;
	float n1 = fbm(wuv + vec2(time_sec * spd * 0.42, -time_sec * spd * 0.18));
	float n2 = fbm(wuv * 1.6 + vec2(-time_sec * spd * 0.30, time_sec * spd * 0.35));
	float swell = sin(wuv.x * 1.8 + wuv.y * 2.6 + n1 * 4.5 + time_sec * (1.2 + wind_str * 1.4));
	float ripple = sin(wuv.x * 4.2 - wuv.y * 5.8 + n2 * 5.0 - time_sec * 1.6);

	vec3 deep_day = vec3(0.05, 0.35, 0.54);
	vec3 mid_day = vec3(0.09, 0.52, 0.68);
	vec3 bright_day = vec3(0.15, 0.68, 0.78);

	vec3 deep_storm = vec3(0.04, 0.17, 0.25);
	vec3 mid_storm = vec3(0.08, 0.27, 0.36);
	vec3 bright_storm = vec3(0.14, 0.38, 0.47);

	vec3 deep_c = mix(deep_day, deep_storm, is_typhoon);
	vec3 mid_c = mix(mid_day, mid_storm, is_typhoon);
	vec3 brt_c = mix(bright_day, bright_storm, is_typhoon);

	float depth_grad = smoothstep(0.0, 1.0, UV.y * 0.72 + n1 * 0.28);
	vec3 col = mix(deep_c, mid_c, depth_grad);
	col = mix(col, brt_c, smoothstep(0.45, 0.80, n2) * 0.36);

	// Silky painterly sunlit wave crests (smooth curved ribbons, zero grid blocks)
	float crest = smoothstep(0.76, 0.98, swell * 0.5 + 0.5) * smoothstep(0.42, 0.72, n2);
	float shimmer = smoothstep(0.86, 0.99, ripple * 0.5 + 0.5) * smoothstep(0.50, 0.76, n1);
	vec3 glint_col = mix(vec3(0.84, 0.97, 1.0), vec3(0.70, 0.82, 0.90), is_typhoon);
	col = mix(col, glint_col, crest * (0.28 + is_typhoon * 0.14) + shimmer * 0.16 * (1.0 - is_typhoon * 0.6));

	col = mix(col, col * vec3(0.38, 0.52, 0.74), is_night);
	COLOR = vec4(col, 1.0);
}
"""
	_ocean_mat = ShaderMaterial.new()
	_ocean_mat.shader = oshader
	_ocean_sprite = Sprite2D.new()
	_ocean_sprite.name = "OceanBackdrop"
	_ocean_sprite.texture = white_tex
	_ocean_sprite.centered = false
	_ocean_sprite.material = _ocean_mat
	_ocean_sprite.position = Vector2(-240.0 * TerrainData.PPU, -230.0 * TerrainData.PPU * TerrainData.OBLIQUE_Y)
	_ocean_sprite.scale = Vector2(480.0 * TerrainData.PPU * 0.5, 460.0 * TerrainData.PPU * TerrainData.OBLIQUE_Y * 0.5)
	_ocean_sprite.z_index = 0
	add_child(_ocean_sprite)


func _build_island_textures_and_shader() -> void:
	var map_w: int = int(round((TerrainData.WORLD_MAX_X - TerrainData.WORLD_MIN_X) * MAP_PPM))
	var map_h: int = int(round((TerrainData.WORLD_MAX_Z - TerrainData.WORLD_MIN_Z) * MAP_PPM))

	var heights: PackedFloat32Array = PackedFloat32Array()
	heights.resize(map_w * map_h)

	var albedo_bytes: PackedByteArray = PackedByteArray()
	albedo_bytes.resize(map_w * map_h * 4)

	for py in range(map_h):
		var vz: float = float(py) / float(map_h - 1)
		var wz: float = lerpf(TerrainData.WORLD_MAX_Z, TerrainData.WORLD_MIN_Z, vz)
		for px in range(map_w):
			var vx: float = float(px) / float(map_w - 1)
			var wx: float = lerpf(TerrainData.WORLD_MIN_X, TerrainData.WORLD_MAX_X, vx)
			var idx: int = py * map_w + px
			var h: float = TerrainData.sample_height(wx, wz)
			heights[idx] = h

			var c: Color = TerrainData.smooth_biome_color(wx, wz, h)
			# Subtle volcanic cliff-terrace darkening
			var contour: float = 1.0
			if h > 2.35:
				var band: float = absf(h * 0.85 - round(h * 0.85))
				if band < 0.055:
					contour = lerpf(0.86, 1.0, band / 0.055)

			var p4: int = idx * 4
			albedo_bytes[p4] = int(clampf(c.r * contour * 255.0, 0.0, 255.0))
			albedo_bytes[p4 + 1] = int(clampf(c.g * contour * 255.0, 0.0, 255.0))
			albedo_bytes[p4 + 2] = int(clampf(c.b * contour * 255.0, 0.0, 255.0))
			albedo_bytes[p4 + 3] = 255

	# Smoothed NW golden sunlight hillshading stored in albedo.a
	var raw_shade: PackedFloat32Array = PackedFloat32Array()
	raw_shade.resize(map_w * map_h)
	for py in range(map_h):
		var y_u: int = maxi(0, py - 2)
		var y_d: int = mini(map_h - 1, py + 2)
		for px in range(map_w):
			var x_l: int = maxi(0, px - 2)
			var x_r: int = mini(map_w - 1, px + 2)
			var dhdx: float = (heights[py * map_w + x_r] - heights[py * map_w + x_l]) * 1.25
			var dhdz: float = (heights[y_u * map_w + px] - heights[y_d * map_w + px]) * 1.25
			var n: Vector3 = Vector3(-dhdx, 1.0, -dhdz).normalized()
			var dot: float = clampf(n.dot(Vector3(-0.52, 0.76, 0.39)), 0.0, 1.0)
			raw_shade[py * map_w + px] = lerpf(0.78, 1.12, dot)

	for py in range(map_h):
		for px in range(map_w):
			var acc: float = 0.0
			var cnt: float = 0.0
			for dy in range(-1, 2):
				var ny: int = py + dy
				if ny < 0 or ny >= map_h:
					continue
				for dx in range(-1, 2):
					var nx: int = px + dx
					if nx < 0 or nx >= map_w:
						continue
					acc += raw_shade[ny * map_w + nx]
					cnt += 1.0
			var sh: float = acc / cnt
			var p4: int = (py * map_w + px) * 4
			albedo_bytes[p4 + 3] = int(clampf((sh - 0.5) * 255.0, 0.0, 255.0))

	var data_img: Image = Image.create_from_data(map_w, map_h, false, Image.FORMAT_RF, heights.to_byte_array())
	var albedo_img: Image = Image.create_from_data(map_w, map_h, false, Image.FORMAT_RGBA8, albedo_bytes)
	var albedo_tex: ImageTexture = ImageTexture.create_from_image(albedo_img)
	var data_tex: ImageTexture = ImageTexture.create_from_image(data_img)

	var shader: Shader = Shader.new()
	shader.code = """
shader_type canvas_item;

uniform sampler2D height_data : filter_linear, repeat_disable;
uniform vec2 world_size = vec2(222.0, 204.0);
uniform float tide_height = 0.0;
uniform float time_sec = 0.0;
uniform float is_typhoon = 0.0;
uniform float is_sunset = 0.0;
uniform vec3 season_tint = vec3(1.0, 1.0, 1.0);
uniform float season_sat = 1.0;

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = p * 2.04 + vec2(11.3, 5.7);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	float h = texture(height_data, UV).r;
	float rel = h - tide_height;
	if (rel < -1.15) {
		COLOR = vec4(0.0);
	} else {
	vec4 alb = texture(TEXTURE, UV);
	float sh = alb.a + 0.5;
	vec2 world_p = UV * world_size;

	// Painterly multi-scale micro-texture (skipped completely for deep ocean pixels!)
	float coarse = fbm(world_p * 0.28);
	float fine = fbm(world_p * 1.45);
	float grain = vnoise(world_p * 5.2);

	// Gently moving sunlit cloud-dapple shadows across land
	float cloud = fbm(world_p * 0.045 + vec2(time_sec * 0.06, time_sec * 0.03));
	float dapple = mix(0.92, 1.06, smoothstep(0.35, 0.72, cloud));

	if (rel < 0.0) {
		// Crystal turquoise tropical lagoon + animated sunlit underwater caustics!
		float dep = clamp(-rel / 1.15, 0.0, 1.0);
		float sand_vis = pow(1.0 - dep, 1.4);

		float c1 = sin(world_p.x * 2.6 + time_sec * 1.4 + fine * 3.5);
		float c2 = cos(world_p.y * 2.9 - time_sec * 1.2 + coarse * 3.8);
		float caustic = pow(clamp(1.0 - abs(c1 + c2) * 0.55, 0.0, 1.0), 3.0);

		vec3 lagoon_day = mix(vec3(0.11, 0.64, 0.74), vec3(0.24, 0.84, 0.84), sand_vis);
		vec3 lagoon_storm = mix(vec3(0.07, 0.28, 0.37), vec3(0.14, 0.44, 0.52), sand_vis);
		vec3 water_col = mix(lagoon_day, lagoon_storm, is_typhoon);
		vec3 sand_under = vec3(0.92, 0.84, 0.58) * (0.9 + fine * 0.2);

		vec3 col = mix(water_col, sand_under, sand_vis * 0.56);
		col += vec3(0.58, 0.96, 1.0) * caustic * sand_vis * 0.28 * (1.0 - is_typhoon * 0.75);

		// Secondary softer broken lacy surf foam drifting in shallow lagoon
		float wave_phase = fract(-rel * 3.2 - time_sec * 0.34 + coarse * 0.85 + fine * 0.18);
		float break_mask = smoothstep(0.34, 0.68, coarse * 0.55 + fine * 0.55);
		float outer_foam = smoothstep(0.10, 0.0, abs(wave_phase - 0.18)) * smoothstep(-0.66, -0.06, rel) * break_mask;
		col = mix(col, vec3(0.92, 0.98, 0.99), outer_foam * 0.50);

		float alpha = smoothstep(1.0, 0.08, dep);
		COLOR = vec4(col, alpha * 0.96);
	} else {
		// Base painterly biome shading
		vec3 base_c = alb.rgb;

		// Sand dune ripples + sunlit coral sand flecks on beach & sandbar
		float is_sand = smoothstep(1.15, 0.72, h);
		float ripple = sin(world_p.x * 2.1 + world_p.y * 1.4 + coarse * 3.0) * 0.035;
		base_c += vec3(0.05, 0.04, 0.02) * (fine - 0.5) * is_sand + ripple * is_sand;

		// Lush painterly grass brushstrokes & warm wildflower/clover mottling on greenery
		float is_grass = smoothstep(0.75, 1.15, h) * smoothstep(2.95, 2.30, h);
		vec3 grass_warm = vec3(0.58, 0.76, 0.30);
		vec3 grass_deep = vec3(0.18, 0.44, 0.21);
		base_c = mix(base_c, grass_warm, smoothstep(0.55, 0.80, coarse) * is_grass * 0.38);
		base_c = mix(base_c, grass_deep, smoothstep(0.22, 0.46, 1.0 - fine) * is_grass * 0.30);
		base_c += (grain - 0.5) * 0.045 * is_grass;

		// Craggy volcanic basalt texture on highland peak
		float is_rock = smoothstep(2.45, 3.25, h);
		float crack = smoothstep(0.58, 0.78, abs(fine - 0.5) * 2.0);
		base_c = mix(base_c, base_c * 0.72, crack * is_rock * 0.45);
		base_c += (grain - 0.5) * 0.07 * is_rock;

		// Apply directional hillshade + cloud dapple + golden sunlight warmth + seasonal palette
		vec3 lit = base_c * sh * mix(dapple, 0.95, is_typhoon);
		float luma = dot(lit, vec3(0.299, 0.587, 0.114));
		lit = mix(vec3(luma), lit, season_sat) * season_tint;
		lit *= mix(vec3(1.03, 1.01, 0.96), vec3(0.84, 0.90, 0.95), is_typhoon);
		lit = mix(lit, lit * vec3(1.12, 0.96, 0.82), is_sunset * 0.55);

		// Wet glossy shoreline sandband (0.15 .. 0.44m above tide)
		float wet_t = 1.0 - smoothstep(0.12, 0.44, rel);
		lit = mix(lit, lit * vec3(0.78, 0.76, 0.72), wet_t * 0.85);
		// Subtle wet sand sheen
		lit += vec3(0.12, 0.16, 0.18) * wet_t * smoothstep(0.55, 0.82, fine) * (1.0 - is_typhoon * 0.5);

		// Lacy organic shoreline breaking surf foam hugging the waterline
		float wash = sin(time_sec * 2.1 + world_p.x * 0.42 + world_p.y * 0.35) * 0.032;
		float foam_edge = rel + wash - (fine - 0.5) * 0.085;
		float main_foam = smoothstep(0.15, 0.0, clamp(foam_edge, 0.0, 0.15));
		float lace_foam = smoothstep(0.24, 0.06, clamp(foam_edge, 0.0, 0.24)) * smoothstep(0.45, 0.75, fine);
		float total_foam = clamp(main_foam * 0.92 + lace_foam * 0.55, 0.0, 1.0);
		vec3 foam_col = mix(vec3(0.97, 0.99, 1.0), vec3(0.82, 0.89, 0.94), is_typhoon * 0.5);
		lit = mix(lit, foam_col, total_foam);

		COLOR = vec4(lit, 1.0);
	}
	}
}
"""
	_island_mat = ShaderMaterial.new()
	_island_mat.shader = shader
	_island_mat.set_shader_parameter("height_data", data_tex)
	_island_mat.set_shader_parameter("world_size", Vector2(TerrainData.WORLD_MAX_X - TerrainData.WORLD_MIN_X, TerrainData.WORLD_MAX_Z - TerrainData.WORLD_MIN_Z))
	_island_mat.set_shader_parameter("tide_height", 0.0)
	_island_mat.set_shader_parameter("time_sec", 0.0)
	_island_mat.set_shader_parameter("is_typhoon", 0.0)
	_island_mat.set_shader_parameter("is_sunset", 0.0)
	_island_mat.set_shader_parameter("season_tint", Vector3(1.0, 1.0, 1.0))
	_island_mat.set_shader_parameter("season_sat", 1.0)

	_island_sprite = Sprite2D.new()
	_island_sprite.name = "IslandTerrainSprite"
	_island_sprite.texture = albedo_tex
	_island_sprite.centered = false
	_island_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_island_sprite.material = _island_mat
	_island_sprite.position = Vector2(
		TerrainData.WORLD_MIN_X * TerrainData.PPU,
		-TerrainData.WORLD_MAX_Z * TerrainData.PPU * TerrainData.OBLIQUE_Y
	)
	_island_sprite.scale = Vector2(
		TerrainData.PPU / MAP_PPM,
		(TerrainData.PPU * TerrainData.OBLIQUE_Y) / MAP_PPM
	)
	_island_sprite.z_index = 2
	add_child(_island_sprite)


func _build_flood_ring() -> void:
	_flood_ring_pts.clear()
	const SEGS: int = 160
	for i in range(SEGS):
		var ang: float = (float(i) / float(SEGS)) * TAU
		var rad: float = 24.0
		var step: float = 40.0
		while step >= 12.0:
			if TerrainData.sample_height(cos(ang) * step, sin(ang) * step) >= IslandSimulation.HIGH_TIDE_FLOOD_LINE:
				rad = step
				break
			step -= 0.5
		_flood_ring_pts.append(TerrainData.world_to_25d(cos(ang) * rad, 0.0, sin(ang) * rad))


func _process(delta: float) -> void:
	anim_time += delta
	if sim != null:
		var typh: float = 1.0 if sim.weather == "Typhoon" else 0.0
		var night: float = 1.0 if sim.is_night() else 0.0
		var sunset: float = clampf((0.40 - sim.sun_elev_norm()) / 0.40, 0.0, 1.0) if not sim.is_night() else 0.0
		var svis: Dictionary = CalendarFestivalSystem.get_season_visual(sim.day)
		var scol: Color = svis.get("tint", Color.WHITE)
		var ssat: float = float(svis.get("sat", 1.0))
		if _ocean_mat != null:
			_ocean_mat.set_shader_parameter("time_sec", anim_time)
			_ocean_mat.set_shader_parameter("is_typhoon", typh)
			_ocean_mat.set_shader_parameter("is_night", night)
			_ocean_mat.set_shader_parameter("wind_str", sim.wind_strength)
		if _island_mat != null:
			_island_mat.set_shader_parameter("tide_height", sim.tide_height)
			_island_mat.set_shader_parameter("time_sec", anim_time)
			_island_mat.set_shader_parameter("is_typhoon", typh)
			_island_mat.set_shader_parameter("is_sunset", sunset)
			_island_mat.set_shader_parameter("season_tint", Vector3(scol.r, scol.g, scol.b))
			_island_mat.set_shader_parameter("season_sat", ssat)


func draw_surface_overlay(target: Node2D) -> void:
	if sim == null:
		return
	if show_flood_ring and _flood_ring_pts.size() > 2:
		var glow_cyan: Color = Color(0.18, 0.95, 1.0, 0.28)
		var crisp_cyan: Color = Color(0.32, 0.98, 1.0, 0.96)
		var count: int = _flood_ring_pts.size()
		for i in range(count):
			if i % 2 == 1:
				continue
			var p0: Vector2 = _flood_ring_pts[i]
			var p1: Vector2 = _flood_ring_pts[(i + 1) % count]
			target.draw_line(p0, p1, glow_cyan, 9.0, true)
			target.draw_line(p0, p1, crisp_cyan, 3.2, true)

	# Watercolor sea-fog mist veils & dotted arc boundaries over locked outer sea sectors
	for sid in TerrainData.SEA_SECTOR_ORDER:
		if String(sid) == "home_bay" or sim.is_sector_unlocked(String(sid)):
			continue
		var sec: Dictionary = TerrainData.SEA_SECTORS[sid]
		var sc: Vector2 = sec["center"]
		var srad: float = float(sec["radius"])
		var cp: Vector2 = TerrainData.world_to_25d(sc.x, 0.0, sc.y)
		var rx: float = srad * TerrainData.PPU
		var ry: float = srad * TerrainData.PPU * TerrainData.OBLIQUE_Y
		# Soft multi-puff watercolor mist blanket over the island sector
		var puff_offsets: Array = [
			Vector2(0.0, 0.0), Vector2(-0.34, -0.18), Vector2(0.32, -0.22),
			Vector2(-0.28, 0.25), Vector2(0.30, 0.20),
		]
		for k in range(puff_offsets.size()):
			var po: Vector2 = puff_offsets[k]
			var drift: Vector2 = Vector2(sin(anim_time * 0.28 + float(k) * 1.3) * 18.0, cos(anim_time * 0.22 + float(k) * 1.7) * 10.0)
			var p_center: Vector2 = cp + Vector2(po.x * rx, po.y * ry) + drift
			var p_r: float = rx * (0.48 - float(k % 2) * 0.08)
			var mpts: PackedVector2Array = PackedVector2Array()
			mpts.resize(20)
			for mi in range(20):
				var ma: float = (float(mi) / 20.0) * TAU
				mpts[mi] = p_center + Vector2(cos(ma) * p_r, sin(ma) * p_r * TerrainData.OBLIQUE_Y)
			target.draw_colored_polygon(mpts, Color(0.92, 0.94, 0.93, 0.26))
		# Subtle dotted ivory chart boundary arc
		var segs: int = 48
		for si in range(0, segs, 2):
			var a0: float = (float(si) / float(segs)) * TAU
			var a1: float = (float(si + 1) / float(segs)) * TAU
			var b0: Vector2 = cp + Vector2(cos(a0) * rx, sin(a0) * ry)
			var b1: Vector2 = cp + Vector2(cos(a1) * rx, sin(a1) * ry)
			target.draw_line(b0, b1, Color(0.96, 0.94, 0.86, 0.56), 2.4, true)
