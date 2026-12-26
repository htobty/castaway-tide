class_name WorldFXLayer
extends Node2D

var sim: IslandSimulation
var font: Font
var num_font: Font
var current_prompt: Dictionary = {}
var build_mode: bool = false
var demolish_mode: bool = false
var demolish_target_pos: Vector2 = Vector2.INF
var timing_state: Dictionary = {}
var objective_target: Dictionary = {}
var hover_pos: Vector2 = Vector2.INF
var anim_time: float = 0.0

var _popups: Array = [] # {pos: Vector2, tex: Texture2D, text: String, col: Color, age: float, dur: float}
var _particles: Array = [] # {pos: Vector2, vel: Vector2, col: Color, size: float, age: float, dur: float, grav: float}
var _ripples: Array = [] # {pos: Vector2, col: Color, max_r: float, age: float, dur: float}
var _echo_waves: Array = [] # {pos: Vector2, angle: float, has_target: bool, age: float, dur: float}
var _bubbles: Array = [] # {pos: Vector2, text: String, age: float, dur: float}
var _loot_orbs: Array = [] # {start: Vector2, apex: Vector2, tex: Texture2D, age: float}
var _tool_arcs: Array = [] # {pos: Vector2, kind: String, flip: bool, age: float, dur: float}
var _move_marker: Dictionary = {} # {pos: Vector2, age: float}


func setup(simulation: IslandSimulation) -> void:
	sim = simulation
	font = UITheme.get_serif_bold()
	num_font = UITheme.get_num_bold()


func spawn_loot_orb(wx: float, wz: float, item_id: String) -> void:
	var tex: Texture2D = SpriteLibrary.get_item_tex(item_id) if not item_id.is_empty() else null
	if tex == null:
		return
	var wy: float = maxf(TerrainData.sample_height(wx, wz), sim.tide_height if sim != null else 0.0)
	var start: Vector2 = TerrainData.world_to_25d(wx, wy + 0.65, wz)
	var dx: float = randf_range(-44.0, 44.0)
	_loot_orbs.append({
		"start": start,
		"land": start + Vector2(dx, randf_range(2.0, 14.0)),
		"tex": tex,
		"age": 0.0,
	})


func spawn_tool_arc(wx: float, wz: float, kind: String = "chop") -> void:
	var wy: float = maxf(TerrainData.sample_height(wx, wz), sim.tide_height if sim != null else 0.0)
	var p_scr: Vector2 = TerrainData.world_to_25d(wx, wy + 0.85, wz)
	var flip: bool = (wx < sim.player_pos.x) if sim != null else false
	_tool_arcs.append({"pos": p_scr, "kind": kind, "flip": flip, "age": 0.0, "dur": 0.22})


func spawn_echo_wave(wx: float, wz: float, target_angle: float = 0.0, has_target: bool = false) -> void:
	var wy: float = maxf(TerrainData.sample_height(wx, wz), sim.tide_height if sim != null else 0.0)
	_echo_waves.append({
		"pos": TerrainData.world_to_25d(wx, wy + 0.3, wz),
		"angle": target_angle,
		"has_target": has_target,
		"age": 0.0,
		"dur": 3.2,
	})


func spawn_heart_bubble(wx: float, wz: float, txt: String) -> void:
	var wy: float = maxf(TerrainData.sample_height(wx, wz), sim.tide_height if sim != null else 0.0)
	var base: Vector2 = TerrainData.world_to_25d(wx, wy + 3.45, wz)
	_bubbles.append({"pos": base, "text": txt, "age": 0.0, "dur": 2.4})
	for i in range(6):
		_particles.append({
			"pos": base + Vector2(randf_range(-16.0, 16.0), randf_range(-6.0, 8.0)),
			"vel": Vector2(randf_range(-20.0, 20.0), randf_range(-58.0, -32.0)),
			"col": Color("#FF99AA") if (i % 2 == 0) else Color("#FFE394"),
			"size": randf_range(3.2, 5.2),
			"age": 0.0,
			"dur": randf_range(0.7, 1.15),
			"grav": -18.0,
		})


func spawn_loot_popup(wx: float, wz: float, item_id: String, amt: int, negative: bool = false) -> void:
	var wy: float = maxf(TerrainData.sample_height(wx, wz), sim.tide_height if sim != null else 0.0)
	var pos: Vector2 = TerrainData.world_to_25d(wx, wy + 1.5, wz)
	# Auto-stagger vertically so simultaneous loot popups never overlap!
	for existing in _popups:
		if pos.distance_to(existing["pos"]) < 52.0:
			pos.y -= 36.0
	var tex: Texture2D = SpriteLibrary.get_item_tex(item_id) if not item_id.is_empty() else null
	var txt: String = ("%d" % amt) if negative else ("+%d" % amt)
	var col: Color = Color("#ff7666") if negative else Color("#fff6cc")
	_popups.append({"pos": pos, "tex": tex, "text": txt, "col": col, "age": 0.0, "dur": 1.45})


func spawn_burst(kind: String, wx: float, wz: float) -> void:
	var wy: float = maxf(TerrainData.sample_height(wx, wz), sim.tide_height if sim != null else 0.0)
	var base: Vector2 = TerrainData.world_to_25d(wx, wy + 0.6, wz)
	var count: int = 12
	var cols: Array = [Color("#f7df94"), Color("#8de065")]
	var grav: float = 210.0
	match kind:
		"chop":
			cols = [Color("#8c5e34"), Color("#c9975b"), Color("#5ea840"), Color("#89cf55")]
			count = 14
		"clink":
			cols = [Color("#fff4b0"), Color("#ffbe4f"), Color("#a8b2bd")]
			count = 14
		"splash":
			cols = [Color("#9cf5ff"), Color("#ffffff"), Color("#4dd2e8")]
			count = 16
			_ripples.append({"pos": TerrainData.world_to_25d(wx, wy, wz), "col": Color(0.84, 0.98, 1.0, 0.78), "max_r": 46.0, "age": 0.0, "dur": 0.65})
		"crit":
			cols = [Color("#FFE675"), Color("#FFFFFF"), Color("#6FE8E2"), Color("#FFB84D")]
			count = 24
			grav = -30.0
			_ripples.append({"pos": TerrainData.world_to_25d(wx, wy, wz), "col": Color(1.0, 0.88, 0.42, 0.88), "max_r": 74.0, "age": 0.0, "dur": 0.85})
		"roast":
			cols = [Color("#ff9d3b"), Color("#ffe066"), Color("#e8dfd2")]
			count = 14
			grav = -45.0
		"build":
			cols = [Color("#ffe885"), Color("#ffffff"), Color("#d6aa63")]
			count = 18
			grav = 90.0
		"hurt":
			cols = [Color("#ff4f4f"), Color("#ff9178")]
			count = 12
		"heal":
			cols = [Color("#6cf296"), Color("#d4ffe1")]
			count = 10
			grav = -55.0
		"discover":
			cols = [Color("#6FE8E2"), Color("#FFE596"), Color("#FAF6EC")]
			count = 18
			grav = -42.0
			_ripples.append({"pos": TerrainData.world_to_25d(wx, wy, wz), "col": Color(0.95, 0.89, 0.62, 0.78), "max_r": 96.0, "age": 0.0, "dur": 1.35})
		_:
			cols = [Color("#fff0a6"), Color("#9bf7ff")]
			count = 10
			grav = 110.0

	for i in range(count):
		var ang: float = randf_range(-PI * 0.92, -PI * 0.08)
		var spd: float = randf_range(55.0, 165.0)
		_particles.append({
			"pos": base + Vector2(randf_range(-8.0, 8.0), randf_range(-6.0, 6.0)),
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 35.0),
			"col": cols[i % cols.size()],
			"size": randf_range(3.0, 6.2),
			"age": 0.0,
			"dur": randf_range(0.45, 0.85),
			"grav": grav,
		})


func spawn_step_ripple(wx: float, wz: float, in_water: bool) -> void:
	var wy: float = maxf(TerrainData.sample_height(wx, wz), sim.tide_height if sim != null else 0.0)
	var base_p: Vector2 = TerrainData.world_to_25d(wx, wy, wz)
	if in_water:
		_ripples.append({"pos": base_p, "col": Color(0.85, 0.98, 1.0, 0.62), "max_r": 26.0, "age": 0.0, "dur": 0.58})
		for _i in range(4):
			var ang: float = randf_range(-PI * 0.88, -PI * 0.12)
			var spd: float = randf_range(32.0, 72.0)
			_particles.append({
				"pos": base_p + Vector2(randf_range(-6.0, 6.0), -2.0),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd),
				"col": Color(0.86, 0.98, 1.0, 0.85),
				"size": randf_range(2.2, 3.8),
				"age": 0.0,
				"dur": randf_range(0.28, 0.45),
				"grav": 180.0,
			})
	else:
		_ripples.append({"pos": base_p, "col": Color(0.72, 0.60, 0.38, 0.48), "max_r": 16.0, "age": 0.0, "dur": 0.62})
		for _i in range(4):
			_particles.append({
				"pos": base_p + Vector2(randf_range(-8.0, 8.0), randf_range(-2.0, 2.0)),
				"vel": Vector2(randf_range(-22.0, 22.0), randf_range(-34.0, -14.0)),
				"col": Color(0.92, 0.85, 0.68, 0.78),
				"size": randf_range(3.6, 5.6),
				"age": 0.0,
				"dur": randf_range(0.36, 0.56),
				"grav": -14.0,
			})


func spawn_wake_ripple(wx: float, wz: float) -> void:
	var wy: float = sim.tide_height if sim != null else 0.0
	_ripples.append({"pos": TerrainData.world_to_25d(wx, wy, wz), "col": Color(0.92, 0.99, 1.0, 0.72), "max_r": 54.0, "age": 0.0, "dur": 0.95})


func show_move_target(wx: float, wz: float) -> void:
	var wy: float = maxf(TerrainData.sample_height(wx, wz), sim.tide_height if sim != null else 0.0)
	_move_marker = {"pos": TerrainData.world_to_25d(wx, wy, wz), "age": 0.0}


func _process(delta: float) -> void:
	anim_time += delta
	for i in range(_popups.size() - 1, -1, -1):
		_popups[i]["age"] += delta
		if float(_popups[i]["age"]) >= float(_popups[i]["dur"]):
			_popups.remove_at(i)
	for i in range(_particles.size() - 1, -1, -1):
		var p: Dictionary = _particles[i]
		p["age"] += delta
		if float(p["age"]) >= float(p["dur"]):
			_particles.remove_at(i)
		else:
			p["vel"] += Vector2(0.0, float(p["grav"]) * delta)
			p["pos"] += p["vel"] * delta
	for i in range(_ripples.size() - 1, -1, -1):
		_ripples[i]["age"] += delta
		if float(_ripples[i]["age"]) >= float(_ripples[i]["dur"]):
			_ripples.remove_at(i)
	for i in range(_echo_waves.size() - 1, -1, -1):
		_echo_waves[i]["age"] += delta
		if float(_echo_waves[i]["age"]) >= float(_echo_waves[i]["dur"]):
			_echo_waves.remove_at(i)
	for i in range(_bubbles.size() - 1, -1, -1):
		_bubbles[i]["age"] += delta
		if float(_bubbles[i]["age"]) >= float(_bubbles[i]["dur"]):
			_bubbles.remove_at(i)
	for i in range(_loot_orbs.size() - 1, -1, -1):
		_loot_orbs[i]["age"] = float(_loot_orbs[i]["age"]) + delta
		if float(_loot_orbs[i]["age"]) >= 0.88:
			_loot_orbs.remove_at(i)
	for i in range(_tool_arcs.size() - 1, -1, -1):
		_tool_arcs[i]["age"] = float(_tool_arcs[i]["age"]) + delta
		if float(_tool_arcs[i]["age"]) >= float(_tool_arcs[i]["dur"]):
			_tool_arcs.remove_at(i)
	if not _move_marker.is_empty():
		_move_marker["age"] = float(_move_marker["age"]) + delta
		if float(_move_marker["age"]) > 0.65:
			_move_marker.clear()
	queue_redraw()


func _draw_rounded_pill(rect: Rect2, radius: float, fill: Color, border: Color, bw: float = 1.5) -> void:
	var r: float = maxf(0.0, minf(radius, minf(rect.size.x, rect.size.y) * 0.5 - 0.5))
	var pts: PackedVector2Array = PackedVector2Array()
	var corners: Array = [
		[Vector2(rect.position.x + r, rect.position.y + r), PI, PI * 1.5],
		[Vector2(rect.end.x - r, rect.position.y + r), PI * 1.5, TAU],
		[Vector2(rect.end.x - r, rect.end.y - r), 0.0, PI * 0.5],
		[Vector2(rect.position.x + r, rect.end.y - r), PI * 0.5, PI],
	]
	for cn in corners:
		var c: Vector2 = cn[0]
		var a0: float = float(cn[1])
		var a1: float = float(cn[2])
		for s in range(5):
			var a: float = lerpf(a0, a1, float(s) / 4.0)
			var pt: Vector2 = c + Vector2(cos(a) * r, sin(a) * r)
			if pts.is_empty() or pts[pts.size() - 1].distance_squared_to(pt) > 0.04:
				pts.append(pt)
	if pts.size() >= 3 and pts[pts.size() - 1].distance_squared_to(pts[0]) <= 0.04:
		pts.remove_at(pts.size() - 1)
	if pts.size() >= 3:
		draw_colored_polygon(pts, fill)
		if bw > 0.0 and border.a > 0.0:
			pts.append(pts[0])
			draw_polyline(pts, border, bw, true)


func _draw() -> void:
	if sim == null:
		return

	# 1. Ground ripples, click-to-move ring & Echo Conch harmonic waves!
	for r in _ripples:
		var t: float = clampf(float(r["age"]) / float(r["dur"]), 0.0, 1.0)
		var rad: float = lerpf(4.0, float(r["max_r"]), t)
		var col: Color = r["col"]
		col.a *= (1.0 - t)
		_draw_ellipse_ring(r["pos"], rad, rad * TerrainData.OBLIQUE_Y, col, 2.0)

	for ew in _echo_waves:
		var et: float = clampf(float(ew["age"]) / float(ew["dur"]), 0.0, 1.0)
		var epos: Vector2 = ew["pos"]
		for k in range(3):
			var kt: float = clampf((et - float(k) * 0.14) / 0.72, 0.0, 1.0)
			if kt <= 0.0:
				continue
			var er: float = lerpf(16.0, 290.0, pow(kt, 0.68))
			var ea: float = (1.0 - kt) * (0.86 - float(k) * 0.14)
			var ecol: Color = Color(0.50, 0.96, 0.95, ea) if (k % 2 == 0) else Color(1.0, 0.90, 0.54, ea)
			var cw: float = 3.8 - float(k) * 0.7
			_draw_ellipse_ring(epos, er, er * TerrainData.OBLIQUE_Y, Color(ecol.r, ecol.g, ecol.b, ea * 0.26), cw + 4.5)
			_draw_ellipse_ring(epos, er, er * TerrainData.OBLIQUE_Y, ecol, cw)
		if bool(ew.get("has_target", false)):
			var dir_a: float = float(ew["angle"])
			var arc_fade: float = sin(et * PI) * 0.95
			var guide_r: float = lerpf(72.0, 128.0, pow(et, 0.5))
			var pts_arc: PackedVector2Array = PackedVector2Array()
			for s in range(13):
				var sa: float = dir_a + lerpf(-0.42, 0.42, float(s) / 12.0)
				pts_arc.append(epos + Vector2(cos(sa) * guide_r, sin(sa) * guide_r * TerrainData.OBLIQUE_Y))
			draw_polyline(pts_arc, Color(1.0, 0.90, 0.46, arc_fade * 0.28), 9.0, true)
			draw_polyline(pts_arc, Color(1.0, 0.93, 0.58, arc_fade), 4.4, true)
			var tip_p: Vector2 = epos + Vector2(cos(dir_a) * (guide_r + 14.0), sin(dir_a) * (guide_r + 14.0) * TerrainData.OBLIQUE_Y)
			draw_circle(tip_p, 16.0, Color(1.0, 0.92, 0.56, arc_fade * 0.26))
			draw_circle(tip_p, 8.5, Color(0.65, 0.98, 0.95, arc_fade * 0.45))
			var spts: PackedVector2Array = PackedVector2Array()
			for si in range(8):
				var sr: float = 11.5 if (si % 2 == 0) else 4.2
				var sa2: float = -PI * 0.5 + float(si) * (TAU / 8.0)
				spts.append(tip_p + Vector2(cos(sa2) * sr, sin(sa2) * sr))
			draw_colored_polygon(spts, Color(1.0, 0.97, 0.78, arc_fade))

	if sim.end_state == "Playing" and not build_mode and not demolish_mode and hover_pos != Vector2.INF:
		var hp: float = 0.72 + 0.28 * sin(anim_time * 4.5)
		_draw_ellipse_ring(hover_pos, 32.0 + hp * 4.0, (32.0 + hp * 4.0) * TerrainData.OBLIQUE_Y, Color(1.0, 0.88, 0.44, 0.62 * hp), 2.4)

	if not _move_marker.is_empty():
		var mt: float = clampf(float(_move_marker["age"]) / 0.65, 0.0, 1.0)
		var mr: float = lerpf(16.0, 4.0, mt)
		_draw_ellipse_ring(_move_marker["pos"], mr, mr * TerrainData.OBLIQUE_Y, Color(1.0, 0.90, 0.48, (1.0 - mt) * 0.85), 2.4)

	# 1b. Tool slash / scoop / clink watercolor arcs
	for ta in _tool_arcs:
		var tt: float = clampf(float(ta["age"]) / float(ta["dur"]), 0.0, 1.0)
		var ta_a: float = (1.0 - tt) * 0.92
		var tpos: Vector2 = ta["pos"]
		var tkind: String = String(ta["kind"])
		var tflip: float = -1.0 if bool(ta["flip"]) else 1.0
		var arc_col: Color = Color(1.0, 0.96, 0.82, ta_a) if tkind == "chop" else (Color(1.0, 0.84, 0.42, ta_a) if tkind == "clink" else Color(0.56, 0.95, 0.96, ta_a))
		var a_start: float = lerpf(-1.6, -0.3, tt) if tkind != "dig" else lerpf(1.4, 2.3, tt)
		var a_span: float = 1.45 if tkind != "dig" else 1.25
		var rad_arc: float = 34.0 if tkind != "dig" else 28.0
		var pts_ta: PackedVector2Array = PackedVector2Array()
		for si in range(9):
			var sa: float = a_start + a_span * (float(si) / 8.0)
			pts_ta.append(tpos + Vector2(cos(sa) * rad_arc * tflip, sin(sa) * rad_arc * 0.78))
		draw_polyline(pts_ta, Color(arc_col.r, arc_col.g, arc_col.b, ta_a * 0.35), 11.0 * (1.0 - tt * 0.5), true)
		draw_polyline(pts_ta, arc_col, 4.5 * (1.0 - tt * 0.45), true)

	# 2. Ambient 4-wing butterflies + gentle drifting hibiscus petals (sunny daytime) or luminous fireflies (night)
	if sim.weather != "Typhoon":
		if sim.is_night() or sim.hour >= 17.2:
			for i in range(18):
				var fx: float = sin(anim_time * 0.35 + float(i) * 1.9) * 26.0 + cos(float(i) * 2.7) * 12.0
				var fz: float = cos(anim_time * 0.42 + float(i) * 1.4) * 20.0 + sin(float(i) * 3.1) * 8.0
				var fy: float = maxf(0.8, TerrainData.sample_height(fx, fz)) + 1.4 + sin(anim_time * 2.6 + float(i)) * 0.6
				var fp: Vector2 = TerrainData.world_to_25d(fx, fy, fz)
				var glow: float = 0.45 + 0.55 * sin(anim_time * 3.8 + float(i) * 2.1)
				draw_circle(fp, 7.0, Color(0.86, 1.0, 0.42, glow * 0.18))
				draw_circle(fp, 2.4, Color(0.96, 1.0, 0.72, glow * 0.94))
		else:
			for i in range(5):
				var bx: float = sin(anim_time * 0.45 + float(i) * 2.1) * 16.0 + 6.0
				var bz: float = cos(anim_time * 0.40 + float(i) * 1.7) * 14.0 - 5.0
				var by: float = maxf(0.6, TerrainData.sample_height(bx, bz)) + 1.7 + sin(anim_time * 5.0 + float(i)) * 0.32
				var bp: Vector2 = TerrainData.world_to_25d(bx, by, bz)
				var wing_x: float = 4.0 + absf(sin(anim_time * 13.0 + float(i) * 1.5)) * 4.5
				var wcol: Color = Color("#ffca3a") if (i % 2 == 0) else Color("#ff8a5b")
				var lwing: PackedVector2Array = PackedVector2Array([
					bp, bp + Vector2(-wing_x, -5.0), bp + Vector2(-wing_x * 0.85, 2.0), bp + Vector2(-2.0, 3.5)
				])
				var rwing: PackedVector2Array = PackedVector2Array([
					bp, bp + Vector2(wing_x, -5.0), bp + Vector2(wing_x * 0.85, 2.0), bp + Vector2(2.0, 3.5)
				])
				draw_colored_polygon(lwing, wcol)
				draw_colored_polygon(rwing, wcol)
				draw_line(bp + Vector2(0, -3.5), bp + Vector2(0, 4.0), Color("#2b1c12"), 1.6, true)
			# Soft drifting pink hibiscus petals on breezy island days
			for pt in range(9):
				var px_w: float = fmod(float(pt) * 9.3 + anim_time * 0.85, 48.0) - 24.0 + sim.player_pos.x
				var pz_w: float = fmod(float(pt) * 6.7 - anim_time * 0.42 + 40.0, 34.0) - 17.0 + sim.player_pos.y
				var py_w: float = maxf(0.5, TerrainData.sample_height(px_w, pz_w)) + 1.6 + sin(anim_time * 1.8 + float(pt)) * 0.55
				var pp_s: Vector2 = TerrainData.world_to_25d(px_w, py_w, pz_w)
				var p_ang: float = anim_time * 1.6 + float(pt) * 0.9
				var pd: Vector2 = Vector2(cos(p_ang) * 4.2, sin(p_ang) * 2.2)
				draw_line(pp_s - pd, pp_s + pd, Color(1.0, 0.72, 0.76, 0.68), 3.0, true)

	# 3. Particles
	for p in _particles:
		var t: float = clampf(float(p["age"]) / float(p["dur"]), 0.0, 1.0)
		var col: Color = p["col"]
		col.a *= (1.0 - t)
		draw_circle(p["pos"], float(p["size"]) * (1.0 - t * 0.45), col)

	# 3a. Bouncing physical -> magnetic-to-player loot orbs!
	var p_orb_y: float = sim.tide_height if sim.in_raft else maxf(TerrainData.sample_height(sim.player_pos.x, sim.player_pos.y), sim.tide_height - 0.45)
	var p_orb_dst: Vector2 = TerrainData.world_to_25d(sim.player_pos.x, p_orb_y + 1.25, sim.player_pos.y)
	for orb in _loot_orbs:
		var oage: float = float(orb["age"])
		var opos: Vector2
		var osc: float = 1.0
		var oa: float = 1.0
		if oage < 0.42:
			var pt_o: float = oage / 0.42
			opos = (orb["start"] as Vector2).lerp(orb["land"], pt_o)
			opos.y -= sin(pt_o * PI) * 48.0
		elif oage < 0.50:
			opos = orb["land"]
		else:
			var mt_o: float = clampf((oage - 0.50) / 0.38, 0.0, 1.0)
			var ease_m: float = mt_o * mt_o
			opos = (orb["land"] as Vector2).lerp(p_orb_dst, ease_m)
			osc = lerpf(1.0, 0.45, ease_m)
			oa = 1.0 - ease_m * 0.45
		var osz: float = 24.0 * osc
		draw_circle(opos, osz * 0.62, Color(1.0, 0.94, 0.68, 0.32 * oa))
		draw_texture_rect(orb["tex"], Rect2(opos - Vector2(osz * 0.5, osz * 0.5), Vector2(osz, osz)), false, Color(1.0, 1.0, 1.0, oa))

	# 3b. Cozy Frosted-Ivory Speech / Heart Bubbles (shift upward when close to [E] prompt)
	var pr_scr: Vector2 = Vector2.INF
	if not current_prompt.is_empty() and current_prompt.has("wx"):
		pr_scr = TerrainData.world_to_25d(float(current_prompt["wx"]), float(current_prompt.get("wy", 1.2)), float(current_prompt["wz"]))
	for bub in _bubbles:
		var bt: float = clampf(float(bub["age"]) / float(bub["dur"]), 0.0, 1.0)
		var ba: float = 1.0 if bt < 0.68 else clampf((1.0 - bt) / 0.32, 0.0, 1.0)
		var bp2: Vector2 = bub["pos"] + Vector2(0.0, -pow(bt, 0.6) * 34.0)
		if pr_scr != Vector2.INF and absf(bp2.x - pr_scr.x) < 56.0 and absf(bp2.y - (pr_scr.y - 32.0)) < 48.0:
			bp2.y -= 24.0
		var btxt: String = bub["text"]
		var bw: float = (font.get_string_size(btxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x if font != null else 72.0) + 24.0
		var brect: Rect2 = Rect2(bp2 - Vector2(bw * 0.5, 15.0), Vector2(bw, 30.0))
		_draw_rounded_pill(Rect2(brect.position + Vector2(0, 3), brect.size), 15.0, Color(0.12, 0.10, 0.07, 0.16 * ba), Color(0, 0, 0, 0), 0.0)
		_draw_rounded_pill(brect, 15.0, Color(0.980, 0.960, 0.920, 0.95 * ba), Color(0.83, 0.77, 0.67, 0.85 * ba), 1.1)
		if font != null:
			draw_string(font, Vector2(brect.position.x + 12.0, bp2.y + 5.0), btxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.18, 0.15, 0.12, ba))

	# 4. Minimalist Ivory Loot Popups
	for pop in _popups:
		var t: float = clampf(float(pop["age"]) / float(pop["dur"]), 0.0, 1.0)
		var ease_y: float = pow(t, 0.52) * 56.0
		var alpha: float = 1.0 if t < 0.65 else clampf((1.0 - t) / 0.35, 0.0, 1.0)
		var base_p: Vector2 = pop["pos"] + Vector2(0.0, -ease_y)
		var is_neg: bool = String(pop["text"]).begins_with("-")

		var pill_w: float = 68.0 if pop["tex"] != null else 46.0
		var pill_r: Rect2 = Rect2(base_p - Vector2(pill_w * 0.5, 15.0), Vector2(pill_w, 30.0))
		_draw_rounded_pill(Rect2(pill_r.position + Vector2(0, 2.5), pill_r.size), 15.0, Color(0.12, 0.10, 0.07, 0.16 * alpha), Color(0, 0, 0, 0), 0.0)
		var p_fill: Color = Color(0.99, 0.91, 0.89, 0.95 * alpha) if is_neg else Color(0.980, 0.960, 0.920, 0.95 * alpha)
		var p_rim: Color = Color(0.82, 0.57, 0.52, 0.85 * alpha) if is_neg else Color(0.83, 0.77, 0.67, 0.85 * alpha)
		_draw_rounded_pill(pill_r, 15.0, p_fill, p_rim, 1.1)

		var text_x: float = base_p.x - 10.0
		if pop["tex"] != null:
			draw_texture_rect(pop["tex"], Rect2(pill_r.position + Vector2(7.0, 4.0), Vector2(22.0, 22.0)), false, Color(1, 1, 1, alpha))
			text_x = pill_r.position.x + 33.0
		var f_n: Font = num_font if num_font != null else font
		if f_n != null:
			var col: Color = Color(0.66, 0.24, 0.18, alpha) if is_neg else Color(0.18, 0.15, 0.12, alpha)
			draw_string(f_n, Vector2(text_x, base_p.y + 4.5), pop["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, col)

	# 4b. Pulsing coral-red target ring when hovering a building in demolish mode
	if sim.end_state == "Playing" and demolish_mode and demolish_target_pos != Vector2.INF:
		var dp: float = 0.5 + 0.5 * sin(anim_time * 7.5)
		var drx: float = 52.0 + dp * 6.0
		_draw_ellipse_ring(demolish_target_pos, drx + 4.0, (drx + 4.0) * TerrainData.OBLIQUE_Y, Color(0.95, 0.34, 0.28, 0.28 + dp * 0.22), 7.0)
		_draw_ellipse_ring(demolish_target_pos, drx, drx * TerrainData.OBLIQUE_Y, Color(0.98, 0.38, 0.30, 0.88), 2.8)

	# 5. Diegetic World-Space Frosted-Ivory Capsule + Coastal-Teal Circular [E] Keycap
	if sim.end_state == "Playing" and not build_mode and not demolish_mode and not current_prompt.is_empty() and current_prompt.has("wx"):
		var wx: float = float(current_prompt["wx"])
		var wz: float = float(current_prompt["wz"])
		var wy: float = float(current_prompt.get("wy", 1.2))
		var bob: float = sin(anim_time * 4.0) * 2.8
		var p2: Vector2 = TerrainData.world_to_25d(wx, wy, wz) + Vector2(0.0, -18.0 + bob)
		var short_txt: String = current_prompt.get("short", "")
		if short_txt.is_empty():
			return

		var txt_w: float = font.get_string_size(short_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x if font != null else 48.0
		var badge_w: float = 34.0 + txt_w + 14.0
		var badge_h: float = 30.0
		var xf_e: Transform2D = get_global_transform_with_canvas()
		var vp_e: Vector2 = get_viewport_rect().size
		var sx_e: float = maxf(0.01, xf_e.x.length())
		var sy_e: float = maxf(0.01, xf_e.y.length())
		var scr_e: Vector2 = xf_e * p2
		var cx_e: float = clampf(scr_e.x, 16.0 + badge_w * 0.5 * sx_e, vp_e.x - 16.0 - badge_w * 0.5 * sx_e)
		var cy_e: float = clampf(scr_e.y, 16.0 + badge_h * sy_e, vp_e.y - 94.0)
		p2 += Vector2((cx_e - scr_e.x) / sx_e, (cy_e - scr_e.y) / sy_e)
		var br: Rect2 = Rect2(p2 - Vector2(badge_w * 0.5, badge_h), Vector2(badge_w, badge_h))

		_draw_rounded_pill(Rect2(br.position + Vector2(0, 3.0), br.size), 15.0, Color(0.12, 0.10, 0.07, 0.22), Color(0, 0, 0, 0), 0.0)
		_draw_rounded_pill(br, 15.0, Color(0.980, 0.960, 0.920, 0.95), Color("#CBBBA0"), 1.2)

		draw_colored_polygon(PackedVector2Array([
			Vector2(p2.x - 5.0, p2.y - 0.5), Vector2(p2.x + 5.0, p2.y - 0.5), Vector2(p2.x, p2.y + 5.5)
		]), Color("#CBBBA0"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(p2.x - 3.8, p2.y - 1.5), Vector2(p2.x + 3.8, p2.y - 1.5), Vector2(p2.x, p2.y + 4.0)
		]), Color(0.980, 0.960, 0.920, 0.98))

		var ec: Vector2 = br.position + Vector2(15.5, 15.0)
		draw_circle(ec, 10.0, Color("#3E8285"))
		var f_key: Font = num_font if num_font != null else font
		if f_key != null:
			draw_string(f_key, ec + Vector2(-3.8, 4.2), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#FAF6EC"))
		if font != null:
			draw_string(font, br.position + Vector2(31.0, 20.0), short_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#2D261F"))

	# 6. Subtle World-Space Objective Compass Pointer orbiting the player's feet
	if sim.end_state == "Playing" and timing_state.is_empty() and not build_mode and not demolish_mode and not objective_target.is_empty():
		var tpos: Vector2 = objective_target.get("pos", Vector2.INF)
		if tpos != Vector2.INF and sim.player_pos.distance_to(tpos) > 8.5:
			var py_now: float = sim.tide_height if sim.in_raft else maxf(TerrainData.sample_height(sim.player_pos.x, sim.player_pos.y), sim.tide_height - 0.45)
			var ty_now: float = maxf(TerrainData.sample_height(tpos.x, tpos.y), sim.tide_height)
			var p_scr: Vector2 = TerrainData.world_to_25d(sim.player_pos.x, py_now, sim.player_pos.y)
			var t_scr: Vector2 = TerrainData.world_to_25d(tpos.x, ty_now, tpos.y)
			var dv: Vector2 = t_scr - p_scr
			if dv.length() > 16.0:
				var dn: Vector2 = dv.normalized()
				var perp: Vector2 = Vector2(-dn.y, dn.x)
				var urg: bool = bool(objective_target.get("urgent", false))
				var pulse_c: float = 0.65 + 0.35 * sin(anim_time * (5.2 if urg else 2.8))
				var orbit_r: float = (84.0 if sim.in_raft else 64.0) + (sin(anim_time * 5.2) * 5.0 if urg else 0.0)
				var tip: Vector2 = p_scr + dn * (orbit_r + 14.0)
				var base_l: Vector2 = p_scr + dn * orbit_r + perp * 7.5
				var base_r: Vector2 = p_scr + dn * orbit_r - perp * 7.5
				var pcol: Color = Color(0.24, 0.78, 0.62, 0.88 * pulse_c) if urg else Color(0.96, 0.82, 0.38, 0.78 * pulse_c)
				draw_colored_polygon(PackedVector2Array([tip, base_l, base_r]), pcol)
				draw_polyline(PackedVector2Array([tip, base_l, base_r, tip]), Color(0.22, 0.16, 0.10, 0.45 * pulse_c), 1.4, true)

	# 7. Diegetic Rhythm Timing Catch Bar above the player
	if sim.end_state == "Playing" and not timing_state.is_empty():
		var py_t: float = sim.tide_height if sim.in_raft else maxf(TerrainData.sample_height(sim.player_pos.x, sim.player_pos.y), sim.tide_height - 0.45)
		var bar_c: Vector2 = TerrainData.world_to_25d(sim.player_pos.x, py_t, sim.player_pos.y) + Vector2(0.0, -118.0)
		var bar_w: float = 164.0
		var bar_h: float = 24.0
		var bar_r: Rect2 = Rect2(bar_c - Vector2(bar_w * 0.5, bar_h * 0.5), Vector2(bar_w, bar_h))
		_draw_rounded_pill(Rect2(bar_r.position + Vector2(0, 3.0), bar_r.size), 12.0, Color(0.12, 0.10, 0.07, 0.24), Color(0, 0, 0, 0), 0.0)
		_draw_rounded_pill(bar_r, 12.0, Color(0.985, 0.968, 0.930, 0.96), Color("#CBBBA0"), 1.5)
		var track_x: float = bar_r.position.x + 12.0
		var track_w: float = bar_w - 24.0
		var track_y: float = bar_c.y - 5.0
		var track_h: float = 10.0
		_draw_rounded_pill(Rect2(track_x, track_y, track_w, track_h), 5.0, Color(0.84, 0.79, 0.69, 0.92), Color(0, 0, 0, 0), 0.0)
		# Coastal-teal Good zone [0.315..0.685]
		draw_rect(Rect2(track_x + track_w * 0.315, track_y, track_w * 0.37, track_h), Color("#4FA3A0"))
		# Golden Perfect sweet spot [0.425..0.575]
		draw_rect(Rect2(track_x + track_w * 0.425, track_y - 1.0, track_w * 0.15, track_h + 2.0), Color("#F2BD49"))
		# Sweeping pearl cursor
		var pos_u: float = clampf(float(timing_state.get("pos", 0.5)), 0.0, 1.0)
		var cur_x: float = track_x + track_w * pos_u
		draw_circle(Vector2(cur_x, bar_c.y), 10.5, Color(1.0, 0.92, 0.55, 0.36))
		draw_circle(Vector2(cur_x, bar_c.y), 7.2, Color("#FFFBF0"))
		draw_arc(Vector2(cur_x, bar_c.y), 7.2, 0.0, TAU, 16, Color("#2D261F"), 2.0, true)
		var cap: String = "精准撒网！按 [E] / 点击" if String(timing_state.get("kind", "")) == "fishing_spot" else "精准一铲！按 [E] / 点击"
		if font != null:
			var cw: float = font.get_string_size(cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			var cap_r: Rect2 = Rect2(bar_c + Vector2(-cw * 0.5 - 10.0, -34.0), Vector2(cw + 20.0, 20.0))
			_draw_rounded_pill(cap_r, 10.0, Color(0.985, 0.968, 0.930, 0.94), Color("#D4C5AA"), 1.0)
			draw_string(font, Vector2(cap_r.position.x + 10.0, cap_r.position.y + 14.0), cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#2D261F"))
		if sim.forage_streak >= 1 and font != null:
			var st_txt: String = "连击 ×%d" % sim.forage_streak
			var sw: float = font.get_string_size(st_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			var sr: Rect2 = Rect2(bar_c + Vector2(bar_w * 0.5 + 8.0, -10.0), Vector2(sw + 14.0, 20.0))
			_draw_rounded_pill(sr, 10.0, Color("#F9E7B6"), Color("#D6994B"), 1.1)
			draw_string(font, Vector2(sr.position.x + 7.0, sr.position.y + 14.0), st_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#7A5314"))


func _draw_ellipse_ring(center: Vector2, rx: float, ry: float, col: Color, width: float) -> void:
	var segs: int = 24
	var pts: PackedVector2Array = PackedVector2Array()
	pts.resize(segs + 1)
	for i in range(segs + 1):
		var a: float = (float(i) / float(segs)) * TAU
		pts[i] = center + Vector2(cos(a) * rx, sin(a) * ry)
	draw_polyline(pts, col, width, true)
