class_name WorldPropNode
extends Node2D

const S: float = TerrainData.PPU

var category: String = "" # node | drift | building | player | shipwreck | seagull | decor | crab | fish | lighthouse | totem | event
var data: Dictionary = {}
var sim: IslandSimulation
var is_ghost: bool = false
var ghost_color: Color = Color(0.23, 0.95, 0.45, 0.68)
var anim_time: float = 0.0
var hit_shake: float = 0.0
var lunge_t: float = 0.0
var lunge_dir: Vector2 = Vector2.ZERO
var _smooth_move: float = 0.0
var _last_facing_left: bool = false
var _turn_t: float = 0.0
var _action_pose: String = ""
var _action_t: float = 0.0
var _action_flip: bool = false
var cam: Camera2D = null
var _last_env_key: int = -1
var _ever_drawn: bool = false
var _skip_count: int = 0


func trigger_shake(amount: float = 0.28) -> void:
	hit_shake = maxf(hit_shake, amount)


func trigger_lunge(dir: Vector2) -> void:
	lunge_t = 0.22
	lunge_dir = dir.normalized() if dir.length() > 0.01 else Vector2(1.0, 0.0)


func trigger_action(pose: String, dir: Vector2) -> void:
	_action_pose = pose
	_action_t = 0.26
	_action_flip = (dir.x < -1.0) if absf(dir.x) > 1.0 else (sim.facing_left if sim != null else false)


func _process(delta: float) -> void:
	anim_time += delta
	if hit_shake > 0.0:
		hit_shake = maxf(0.0, hit_shake - delta * 1.4)
	if lunge_t > 0.0:
		lunge_t = maxf(0.0, lunge_t - delta)
	if _action_t > 0.0:
		_action_t = maxf(0.0, _action_t - delta)
	if _turn_t > 0.0:
		_turn_t = maxf(0.0, _turn_t - delta)
	if category == "player" and sim != null:
		var target_m: float = 1.0 if sim.is_moving else 0.0
		_smooth_move = lerpf(_smooth_move, target_m, clampf(delta * 14.0, 0.0, 1.0))
		if sim.facing_left != _last_facing_left:
			_last_facing_left = sim.facing_left
			_turn_t = 0.09
	if not visible:
		_skip_count += 1
		return
	if cam != null:
		var vp_sz: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(1440.0, 900.0)
		var z_x: float = maxf(0.25, cam.zoom.x)
		var z_y: float = maxf(0.25, cam.zoom.y)
		var hx: float = vp_sz.x * 0.5 / z_x + 380.0
		var hy: float = vp_sz.y * 0.5 / z_y + 380.0
		if absf(position.x - cam.position.x) > hx or absf(position.y - cam.position.y) > hy:
			_skip_count += 1
			return
	var is_static: bool = (category == "decor" and String(data.get("kind", "")) in ["shells", "basalt"]) or (category == "node" and String(data.get("kind", "")) in ["FlintBoulder", "TideClamRock", "ShipwreckCrate"])
	if is_static and hit_shake <= 0.001:
		var env_state: int = 1 if (sim != null and sim.weather == "Typhoon") else (2 if (sim != null and sim.is_night()) else 0)
		var env_key: int = env_state * 100 + int(data.get("ch", 1))
		if _ever_drawn and env_key == _last_env_key:
			_skip_count += 1
			return
		_last_env_key = env_key
	_ever_drawn = true
	queue_redraw()


func _draw_soft_shadow(rx: float, rz: float, offset: Vector2 = Vector2.ZERO, strength: float = 0.26) -> void:
	if is_ghost:
		return
	var stex: Texture2D = SpriteLibrary.get_soft_shadow_tex()
	if stex == null:
		return
	var off: Vector2 = offset + Vector2(rx * S * 0.16, rz * S * 0.10)
	var w: float = rx * S * 2.35
	var h: float = rz * S * TerrainData.OBLIQUE_Y * 2.35
	draw_texture_rect(stex, Rect2(off - Vector2(w * 0.5, h * 0.5), Vector2(w, h)), false, Color(1.0, 1.0, 1.0, clampf(strength * 1.45, 0.0, 0.95)))


func _draw_ring(rad: float, col: Color, width: float = 2.4) -> void:
	var segs: int = 32
	var pts: PackedVector2Array = PackedVector2Array()
	pts.resize(segs + 1)
	for i in range(segs + 1):
		var a: float = (float(i) / float(segs)) * TAU
		pts[i] = Vector2(cos(a) * rad * S, sin(a) * rad * S * TerrainData.OBLIQUE_Y)
	draw_polyline(pts, col, width, true)


func _draw_radial_glow(center: Vector2, max_r: float, col: Color, steps: int = 16) -> void:
	var gtex: Texture2D = SpriteLibrary.get_radial_glow_tex()
	if gtex == null:
		return
	var alpha: float = clampf(col.a * float(steps) * 0.52, 0.0, 0.85)
	draw_texture_rect(gtex, Rect2(center - Vector2(max_r, max_r), Vector2(max_r * 2.0, max_r * 2.0)), false, Color(col.r, col.g, col.b, alpha))


func _draw_sprite(tex_name: String, world_height: float, anchor_y: float = 0.90, offset: Vector2 = Vector2.ZERO, flip_x: bool = false, rot: float = 0.0, tint: Color = Color.WHITE, scale_xy: Vector2 = Vector2.ONE) -> void:
	var tex: Texture2D = SpriteLibrary.get_tex(tex_name)
	if tex == null:
		return
	var sz: Vector2 = tex.get_size()
	if sz.y <= 0.0:
		return
	var draw_h: float = world_height * S
	var draw_w: float = draw_h * (sz.x / sz.y)
	var final_tint: Color = tint
	if is_ghost:
		final_tint = Color(ghost_color.r, ghost_color.g, ghost_color.b, 0.72)
	elif sim != null and sim.weather == "Typhoon":
		final_tint = tint * Color(0.84, 0.89, 0.95, 1.0)
	elif sim != null and sim.is_night():
		final_tint = tint * Color(0.76, 0.82, 0.96, 1.0)

	var shake_off: Vector2 = Vector2(sin(anim_time * 62.0) * hit_shake * 14.0, 0.0) if hit_shake > 0.001 else Vector2.ZERO
	var shake_rot: float = sin(anim_time * 54.0) * hit_shake * 0.22 if hit_shake > 0.001 else 0.0
	if hit_shake > 0.10 and not is_ghost:
		final_tint = final_tint.lerp(Color(1.25, 1.22, 1.12, 1.0), 0.35)

	draw_set_transform(offset + shake_off, rot + shake_rot, Vector2((-1.0 if flip_x else 1.0) * scale_xy.x, scale_xy.y))
	var rect: Rect2 = Rect2(Vector2(-draw_w * 0.5, -draw_h * anchor_y), Vector2(draw_w, draw_h))
	draw_texture_rect(tex, rect, false, final_tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw() -> void:
	if sim == null:
		return
	match category:
		"node":
			_draw_resource_node()
		"drift":
			_draw_drift()
		"building":
			_draw_building()
		"player":
			_draw_player()
		"shipwreck":
			_draw_shipwreck()
		"seagull":
			_draw_seagull()
		"decor":
			_draw_decor()
		"crab":
			_draw_crab()
		"fish":
			_draw_fish()
		"lighthouse":
			_draw_lighthouse()
		"totem":
			_draw_totem()
		"event":
			_draw_event()
		"cat":
			_draw_cat()
		"echo":
			_draw_echo()
		"forage":
			_draw_forage()
		"fishing_spot":
			_draw_fishing_spot()
		"merchant":
			_draw_merchant()
		"crew_npc":
			_draw_crew_npc()
		"outpost":
			_draw_outpost()
		"patrol_boat":
			_draw_patrol_boat()
		"sand_spout":
			_draw_sand_spout()
		"buried_treasure":
			_draw_buried_treasure()
		"villager":
			_draw_villager()
		"hot_spring":
			_draw_hot_spring()
		"village_board":
			_draw_village_board()
		"tidal_pit":
			_draw_tidal_pit()
		"harbor_shrine":
			_draw_harbor_shrine()
		"deep_vortex":
			_draw_deep_vortex()


func _draw_resource_node() -> void:
	var kind: String = data.get("kind", "")
	var nid: int = int(data.get("id", 0))
	var ch: int = int(data.get("ch", 1))
	var max_ch: int = maxi(1, int(data.get("max_ch", 3)))
	var flip: bool = (nid % 2 == 1)
	var wind: float = sim.wind_strength
	var sway: float = sin(anim_time * (1.8 + wind * 3.8) + float(nid) * 0.85) * (0.025 + wind * 0.095)

	if ch <= 0:
		var rmax: float = maxf(1.0, float(data.get("regrow_max_h", 1.0)))
		var rcur: float = maxf(0.0, float(data.get("regrow_h", 0.0)))
		var prog: float = clampf(1.0 - rcur / rmax, 0.0, 1.0)
		var sprout_tint: Color = Color(0.92, 1.06, 0.88, 0.96)
		match kind:
			"PalmTree":
				if prog < 0.45:
					_draw_soft_shadow(0.95, 0.52, Vector2.ZERO, 0.24)
					_draw_sprite("palm_stump", 1.55, 0.86, Vector2.ZERO, flip)
				else:
					_draw_soft_shadow(1.10, 0.58, Vector2(0.18 * S, 0.04 * S), 0.22)
					_draw_sprite("palm_tree", 2.8, 0.93, Vector2.ZERO, flip, sway * 1.15, sprout_tint)
			"BambooCluster":
				if prog < 0.40:
					_draw_soft_shadow(0.85, 0.45, Vector2.ZERO, 0.20)
					draw_line(Vector2(-10, 0), Vector2(-12, -16), Color("#7D9458"), 5.5, true)
					draw_line(Vector2(0, 2), Vector2(2, -19), Color("#6B8449"), 6.0, true)
					draw_line(Vector2(11, 0), Vector2(13, -13), Color("#869E60"), 5.0, true)
				else:
					_draw_soft_shadow(0.88, 0.48, Vector2.ZERO, 0.20)
					_draw_sprite("bamboo_cluster", 2.0, 0.93, Vector2.ZERO, flip, sway * 1.1, sprout_tint)
			"BerryBush":
				_draw_soft_shadow(0.92, 0.52, Vector2.ZERO, 0.20)
				_draw_sprite("berry_bush", 2.15 * 0.72, 0.88, Vector2.ZERO, flip, sway * 0.2, Color(0.76, 0.80, 0.72, 0.78))
			"HerbTuft":
				_draw_soft_shadow(0.58, 0.34, Vector2.ZERO, 0.16)
				_draw_sprite("herb_tuft", 1.55 * 0.72, 0.88, Vector2.ZERO, flip, sway * 0.35, Color(0.76, 0.80, 0.72, 0.78))
			"FlintBoulder":
				_draw_soft_shadow(0.90, 0.50, Vector2.ZERO, 0.22)
				_draw_sprite("flint_boulder", 2.05 * 0.66, 0.86, Vector2.ZERO, flip, 0.0, Color(0.78, 0.78, 0.76, 0.82))
			"TideClamRock":
				_draw_soft_shadow(0.88, 0.48, Vector2.ZERO, 0.18)
				_draw_sprite("tide_clam_rock", 1.60 * 0.66, 0.82, Vector2.ZERO, flip, 0.0, Color(0.78, 0.78, 0.76, 0.82))
			"ShipwreckCrate":
				_draw_soft_shadow(1.0, 0.54, Vector2.ZERO, 0.20)
				_draw_sprite("shipwreck_crate", 2.25 * 0.65, 0.88, Vector2.ZERO, flip, 0.0, Color(0.72, 0.68, 0.64, 0.72))
		return

	var ch_ratio: float = float(ch) / float(max_ch)
	var sc_mult: float = lerpf(0.88, 1.0, ch_ratio)
	match kind:
		"PalmTree":
			_draw_soft_shadow(1.85 * sc_mult, 1.0 * sc_mult, Vector2(0.45 * S, 0.05 * S), 0.28)
			_draw_sprite("palm_tree", 6.1 * sc_mult, 0.93, Vector2.ZERO, flip, sway)
		"BambooCluster":
			_draw_soft_shadow(1.25 * sc_mult, 0.65 * sc_mult, Vector2.ZERO, 0.24)
			_draw_sprite("bamboo_cluster", 4.4 * sc_mult, 0.93, Vector2.ZERO, flip, sway * 0.9)
		"BerryBush":
			_draw_soft_shadow(1.20 * sc_mult, 0.68 * sc_mult, Vector2.ZERO, 0.26)
			_draw_sprite("berry_bush", 2.15 * sc_mult, 0.88, Vector2.ZERO, flip, sway * 0.25)
		"HerbTuft":
			_draw_soft_shadow(0.75 * sc_mult, 0.42 * sc_mult, Vector2.ZERO, 0.20)
			_draw_sprite("herb_tuft", 1.55 * sc_mult, 0.88, Vector2.ZERO, flip, sway * 0.45)
		"FlintBoulder":
			_draw_soft_shadow(1.30 * sc_mult, 0.72 * sc_mult, Vector2.ZERO, 0.30)
			_draw_sprite("flint_boulder", 2.05 * sc_mult, 0.86, Vector2.ZERO, flip)
		"TideClamRock":
			_draw_soft_shadow(1.25 * sc_mult, 0.68 * sc_mult, Vector2.ZERO, 0.22)
			_draw_sprite("tide_clam_rock", 1.60 * sc_mult, 0.82, Vector2.ZERO, flip)
		"ShipwreckCrate":
			_draw_soft_shadow(1.45 * sc_mult, 0.80 * sc_mult, Vector2.ZERO, 0.30)
			_draw_sprite("shipwreck_crate", 2.25 * sc_mult, 0.88, Vector2.ZERO, flip)

	# Show subtle ivory/teal remaining-charge pips on partially harvested nodes
	if ch < max_ch and max_ch <= 5:
		var spacing: float = 9.0
		var x0: float = -float(max_ch - 1) * spacing * 0.5
		for i in range(max_ch):
			var pc: Vector2 = Vector2(x0 + float(i) * spacing, 9.0)
			draw_circle(pc, 3.6, Color(0.18, 0.14, 0.10, 0.45))
			draw_circle(pc, 2.5, Color("#6FE8E2") if i < ch else Color(0.92, 0.88, 0.80, 0.30))


func _draw_drift() -> void:
	var kind: String = data.get("kind", "")
	var seed_val: float = float(data.get("seed", 0.0))
	var pulse: float = 0.78 + sin(anim_time * 3.8 + seed_val) * 0.14
	_draw_ring(pulse, Color(0.55, 0.96, 1.0, 0.55), 2.2)
	_draw_soft_shadow(0.62, 0.36, Vector2.ZERO, 0.22)

	var rock: float = sin(anim_time * 2.2 + seed_val) * 0.08
	match kind:
		"PlasticBottle":
			_draw_sprite("drift_bottle", 1.25, 0.78, Vector2.ZERO, false, rock)
		"Driftwood":
			_draw_sprite("drift_wood", 1.55, 0.78, Vector2.ZERO, false, rock * 0.5)
		"VineBundle":
			_draw_sprite("drift_vine", 1.35, 0.78, Vector2.ZERO, false, rock * 0.4)
		_:
			_draw_sprite("drift_scrap", 1.45, 0.82, Vector2.ZERO, false, rock * 0.3)


func _draw_crab() -> void:
	var seed_v: float = float(data.get("seed", 0.0))
	var wdist: float = float(data.get("walk_dist", 0.0))
	var is_g: bool = bool(data.get("golden", false))
	var fleeing: bool = bool(data.get("fleeing", false))
	var frame_k: String = "crab_walk_%d" % (int(floor(wdist * 3.8)) % 2)
	if SpriteLibrary.get_tex(frame_k) == null:
		frame_k = "beach_crab"
	var scuttle: float = sin(anim_time * (20.0 if fleeing else 11.0) + seed_v) * (0.12 if fleeing else 0.06)
	var flip: bool = cos(float(data.get("dir", 0.0))) < 0.0
	if is_g:
		var gp: float = 0.65 + 0.35 * sin(anim_time * 5.2 + seed_v)
		_draw_ring(0.88 + gp * 0.14, Color(1.0, 0.85, 0.25, 0.72 * gp), 2.2)
		_draw_radial_glow(Vector2(0.0, -0.3 * S), 1.45 * S, Color(1.0, 0.88, 0.32, 0.08 * gp), 10)
	_draw_soft_shadow(0.56, 0.32, Vector2.ZERO, 0.22)
	var tint_c: Color = Color(1.24, 1.06, 0.56, 1.0) if is_g else Color.WHITE
	_draw_sprite(frame_k, 1.18, 0.82, Vector2(0.0, -absf(scuttle) * 14.0), flip, scuttle, tint_c)
	if fleeing:
		var ex_y: float = -34.0 - absf(sin(anim_time * 12.0)) * 5.0
		draw_circle(Vector2(0.0, ex_y), 7.5, Color(0.96, 0.94, 0.88, 0.92))
		draw_rect(Rect2(Vector2(-1.4, ex_y - 4.8), Vector2(2.8, 5.8)), Color("#D94A38"), true)
		draw_circle(Vector2(0.0, ex_y + 3.2), 1.6, Color("#D94A38"))


func _draw_fish() -> void:
	var fx: float = float(data.get("x", 0.0))
	var fz: float = float(data.get("z", 0.0))
	if TerrainData.sample_height(fx, fz) > sim.tide_height - 0.14:
		return
	var ang: float = float(data.get("ang", 0.0))
	var ripple_p: float = fmod(anim_time * 0.85 + ang, 1.0)
	_draw_ring(0.55 + ripple_p * 1.05, Color(0.84, 0.99, 1.0, (1.0 - ripple_p) * 0.42), 1.6)
	var ftex: Texture2D = SpriteLibrary.get_tex("item_raw_fish")
	for i in range(3):
		var a: float = anim_time * 1.45 + float(i) * (TAU / 3.0) + ang
		var off: Vector2 = Vector2(cos(a) * 18.0, sin(a) * 10.5)
		var swim_ang: float = atan2(cos(a) * 10.5, -sin(a) * 18.0)
		if ftex != null:
			draw_set_transform(off, swim_ang + PI, Vector2(1.0, 1.0))
			draw_texture_rect(ftex, Rect2(Vector2(-12, -8), Vector2(24, 16)), false, Color(0.08, 0.34, 0.44, 0.56))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_shipwreck() -> void:
	_draw_soft_shadow(5.0, 2.35, Vector2(0.3 * S, 0.15 * S), 0.34)
	_draw_sprite("shipwreck_hull", 8.6, 0.86, Vector2.ZERO, false)
	# Subtle golden pulsing hatch glimmer when unsearched cabin rooms remain
	if sim.has_unsearched_cabin():
		var gp: float = 0.55 + 0.45 * sin(anim_time * 3.4)
		_draw_radial_glow(Vector2(-0.6 * S, -1.6 * S), 1.55 * S, Color(1.0, 0.86, 0.38, 0.065 * gp), 10)


func _draw_lighthouse() -> void:
	_draw_soft_shadow(2.9, 1.5, Vector2(0.35 * S, 0.1 * S), 0.34)
	if sim.lighthouse_repaired:
		var beam_ang: float = anim_time * 1.1
		var dir: Vector2 = Vector2(cos(beam_ang), sin(beam_ang) * 0.45)
		var perp: Vector2 = Vector2(-dir.y, dir.x).normalized()
		var lantern: Vector2 = Vector2(0.0, -5.85 * S)
		var beam_len: float = 13.5 * S
		var b_pts: PackedVector2Array = PackedVector2Array([
			lantern + perp * 10.0,
			lantern + dir * beam_len + perp * 88.0,
			lantern + dir * beam_len - perp * 88.0,
			lantern - perp * 10.0,
		])
		var b_cols: PackedColorArray = PackedColorArray([
			Color(1.0, 0.90, 0.48, 0.65),
			Color(1.0, 0.86, 0.42, 0.0),
			Color(1.0, 0.86, 0.42, 0.0),
			Color(1.0, 0.90, 0.48, 0.65),
		])
		draw_polygon(b_pts, b_cols)
		_draw_radial_glow(lantern, 3.6 * S, Color(1.0, 0.86, 0.42, 0.08), 14)
	_draw_sprite("lighthouse_tower", 7.4, 0.91, Vector2.ZERO, false)


func _draw_totem() -> void:
	_draw_soft_shadow(1.5, 0.8, Vector2.ZERO, 0.28)
	if not sim.totem_activated:
		var gp: float = 0.72 + 0.28 * sin(anim_time * 2.8)
		_draw_radial_glow(Vector2(0.0, -1.5 * S), 2.8 * S, Color(0.28, 0.95, 0.88, 0.075 * gp), 14)
		_draw_ring(1.6 + sin(anim_time * 2.5) * 0.16, Color(0.38, 0.98, 0.90, 0.42 * gp), 2.0)
	_draw_sprite("coral_totem", 3.25, 0.88, Vector2.ZERO, false)


func _draw_event() -> void:
	if sim.active_event.is_empty():
		return
	var kind: String = sim.active_event.get("kind", "lifeboat")
	var spr: String = sim.active_event.get("sprite", "lifeboat_event")
	var pulse: float = 1.4 + sin(anim_time * 3.8) * 0.22
	_draw_ring(pulse, Color(1.0, 0.86, 0.40, 0.72), 2.6)
	_draw_ring(pulse * 1.38, Color(0.42, 0.96, 1.0, 0.36), 1.8)
	var bob: float = sin(anim_time * 2.4) * 5.0
	if kind == "dolphin_pod":
		var ftex: Texture2D = SpriteLibrary.get_tex("item_raw_fish")
		for i in range(4):
			var a: float = anim_time * 2.1 + float(i) * (TAU / 4.0)
			var off: Vector2 = Vector2(cos(a) * 28.0, sin(a) * 16.0 - absf(sin(anim_time * 4.0 + float(i))) * 14.0)
			if ftex != null:
				draw_set_transform(off, a + PI * 0.5, Vector2(1.0, 1.0))
				draw_texture_rect(ftex, Rect2(Vector2(-18, -12), Vector2(36, 24)), false, Color(0.75, 0.90, 1.0, 0.92))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		_draw_soft_shadow(1.8, 1.0, Vector2.ZERO, 0.24)
		var h: float = 3.6 if kind == "raider_skiff" else (3.15 if kind == "sunken_bell" else (3.2 if kind == "lifeboat" else (2.4 if kind == "supply_buoy" else 1.55)))
		if kind == "raider_skiff":
			_draw_ring(2.2 + sin(anim_time * 3.8) * 0.16, Color(0.92, 0.36, 0.28, 0.65), 2.4)
		elif kind == "sunken_bell":
			_draw_radial_glow(Vector2(0.0, -1.2 * S), 3.4 * S, Color(1.0, 0.88, 0.42, 0.08), 12)
		_draw_sprite(spr, h, 0.82, Vector2(0.0, bob), false, sin(anim_time * 1.9) * 0.05)


func _draw_patrol_boat() -> void:
	var bob: float = sin(anim_time * 2.4) * 4.5
	var tilt: float = sin(anim_time * 1.7) * 0.035
	var flip: bool = bool(data.get("flip", false))
	var rp: float = fmod(anim_time * 0.85, 1.0)
	_draw_ring(1.8 + rp * 1.6, Color(0.84, 0.98, 1.0, (1.0 - rp) * 0.46), 2.0)
	_draw_soft_shadow(2.4, 1.25, Vector2(0.1 * S, 0.15 * S), 0.25)
	_draw_sprite("patrol_sloop", 4.55, 0.82, Vector2(0.0, bob), flip, tilt)


func _draw_cat() -> void:
	var st: String = String(sim.cat_state.get("state", "sleep" if bool(sim.cat_state.get("napping", false)) else "sit"))
	var moving: bool = bool(sim.cat_state.get("is_moving", false))
	var f_left: bool = bool(sim.cat_state.get("facing_left", cos(float(sim.cat_state.get("dir", 0.0))) < 0.0))
	var wdist: float = float(sim.cat_state.get("walk_dist", 0.0))
	if st == "sleep":
		_draw_soft_shadow(0.86, 0.44, Vector2.ZERO, 0.24)
		var br_s: float = sin(anim_time * 2.2) * 0.025
		_draw_sprite("cat_sleep", 1.18, 0.88, Vector2.ZERO, f_left, 0.0, Color.WHITE, Vector2(1.0 + br_s * 0.5, 1.0 - br_s * 0.5))
		var zp: float = fmod(anim_time * 0.65, 1.0)
		draw_circle(Vector2(10.0 + zp * 10.0, -28.0 - zp * 16.0), 2.5, Color(1.0, 0.96, 0.84, (1.0 - zp) * 0.72))
		draw_circle(Vector2(16.0 + zp * 12.0, -36.0 - zp * 20.0), 1.8, Color(1.0, 0.96, 0.84, (1.0 - zp) * 0.55))
	elif moving:
		var cw_idx: int = int(floor(wdist * (2.9 if st == "trot" else 2.2))) % 4
		var cw_key: String = "cat_walk_%d" % cw_idx
		if SpriteLibrary.get_tex(cw_key) == null:
			cw_key = "island_cat"
		var bob_w: float = absf(sin(wdist * PI * (1.45 if st == "trot" else 1.1))) * (3.2 if st == "trot" else 2.0)
		var tilt_w: float = sin(wdist * PI * 1.1) * 0.032
		_draw_soft_shadow(0.82, 0.42, Vector2.ZERO, 0.24)
		# cat_walk_0..3 face RIGHT natively -> flip_x = f_left
		_draw_sprite(cw_key, 1.48, 0.92, Vector2(0.0, -bob_w), f_left, tilt_w)
	else:
		var breathe: float = sin(anim_time * 2.6) * 0.022
		_draw_soft_shadow(0.76, 0.42, Vector2.ZERO, 0.25)
		# island_cat faces LEFT natively -> flip_x = not f_left
		_draw_sprite("island_cat", 1.78, 0.90, Vector2.ZERO, not f_left, 0.0, Color.WHITE, Vector2(1.0 - breathe * 0.5, 1.0 + breathe))
		if st == "point_treasure":
			var ex_c: float = -54.0 - absf(sin(anim_time * 8.0)) * 5.0
			draw_circle(Vector2(0.0, ex_c), 8.5, Color(1.0, 0.96, 0.84, 0.95))
			draw_rect(Rect2(Vector2(-1.6, ex_c - 5.2), Vector2(3.2, 6.4)), Color("#D89A24"), true)
			draw_circle(Vector2(0.0, ex_c + 3.6), 1.8, Color("#D89A24"))


func _draw_echo() -> void:
	var found: bool = bool(data.get("found", false))
	if found:
		var fp: float = 0.45 + 0.25 * sin(anim_time * 1.8)
		_draw_ring(0.85, Color(0.55, 0.95, 0.92, 0.16 * fp), 1.4)
		return
	var gp: float = 0.65 + 0.35 * sin(anim_time * 3.0 + float(data.get("x", 0.0)))
	_draw_ring(1.25 + sin(anim_time * 2.4) * 0.25, Color(0.52, 0.96, 0.94, 0.58 * gp), 2.2)
	_draw_ring(1.85 + sin(anim_time * 2.0 + 1.0) * 0.28, Color(1.0, 0.90, 0.56, 0.35 * gp), 1.6)
	_draw_radial_glow(Vector2(0.0, -1.2 * S), 2.2 * S, Color(0.55, 0.96, 0.98, 0.068 * gp), 12)
	var bob_e: float = sin(anim_time * 2.6 + float(data.get("z", 0.0))) * 7.0
	_draw_sprite("item_echo_conch", 1.35, 0.55, Vector2(0.0, -1.3 * S + bob_e), false, sin(anim_time * 1.8) * 0.12, Color(1.08, 1.06, 1.02, 0.95))


func _draw_forage() -> void:
	if sim == null:
		return
	var min_e: float = float(data.get("min_tide_expose", 0.25))
	if sim.tide_height > min_e:
		return
	if bool(data.get("looted", false)):
		# Dug-out wet sand hollow waiting for next high tide wash
		var sc_pts: PackedVector2Array = PackedVector2Array()
		for i in range(18):
			var a: float = (float(i) / 18.0) * TAU
			sc_pts.append(Vector2(cos(a) * 26.0, sin(a) * 14.0))
		draw_colored_polygon(sc_pts, Color(0.58, 0.48, 0.34, 0.42))
		var rim_pts: PackedVector2Array = PackedVector2Array()
		for i in range(19):
			var a2: float = (float(i) / 18.0) * TAU
			rim_pts.append(Vector2(cos(a2) * 27.5, sin(a2) * 15.0))
		draw_polyline(rim_pts, Color(0.86, 0.77, 0.58, 0.45), 2.2, true)
		var in_pts: PackedVector2Array = PackedVector2Array()
		for i in range(14):
			var a3: float = (float(i) / 14.0) * TAU
			in_pts.append(Vector2(cos(a3) * 14.0, sin(a3) * 7.5 + 1.5))
		draw_colored_polygon(in_pts, Color(0.32, 0.38, 0.40, 0.28))
		return
	var kind: String = String(data.get("kind", "beach_pool"))
	var seed_v: float = float(data.get("seed", 0.0))
	var pulse: float = 0.65 + 0.35 * sin(anim_time * 3.4 + seed_v)
	var is_rare: bool = (kind == "deep_bar" or kind == "coral_pool")
	var ring_col: Color = Color(1.0, 0.86, 0.36, 0.68 * pulse) if is_rare else Color(0.54, 0.96, 0.96, 0.56 * pulse)
	_draw_ring(1.18 + sin(anim_time * 2.4 + seed_v) * 0.14, ring_col, 2.2)
	_draw_sprite("forage_pool", 1.72, 0.64, Vector2.ZERO, int(data.get("id", 0)) % 2 == 1)
	for i in range(3):
		var bp: float = fmod(anim_time * 0.9 + seed_v + float(i) * 0.33, 1.0)
		var bx: float = sin(anim_time * 2.2 + float(i) * 2.1) * 14.0 + (float(i) - 1.0) * 10.0
		var by: float = -6.0 - bp * 18.0
		draw_circle(Vector2(bx, by), 2.0 + (1.0 - bp) * 2.2, Color(0.92, 0.99, 1.0, (1.0 - bp) * 0.72))


func _draw_fishing_spot() -> void:
	if not bool(data.get("alive", true)):
		return
	var tier: int = int(data.get("tier", 1))
	var seed_v: float = float(data.get("seed", 0.0))
	var ring_c: Color = Color(1.0, 0.85, 0.38, 0.64) if tier >= 3 else (Color(0.45, 0.96, 0.88, 0.60) if tier == 2 else Color(0.82, 0.98, 1.0, 0.52))
	for k in range(2):
		var rp: float = fmod(anim_time * 0.72 + seed_v * 0.4 + float(k) * 0.5, 1.0)
		var cc: Color = ring_c
		cc.a *= (1.0 - rp)
		_draw_ring(0.85 + rp * (1.85 + float(tier) * 0.25), cc, 2.2 if tier >= 3 else 1.8)
	var ftex: Texture2D = SpriteLibrary.get_tex("item_golden_tuna" if tier >= 3 else "item_raw_fish")
	var cnt: int = 3 + mini(2, tier)
	for i in range(cnt):
		var a: float = anim_time * (1.5 + float(tier) * 0.15) + float(i) * (TAU / float(cnt)) + seed_v
		var off: Vector2 = Vector2(cos(a) * (24.0 + float(tier) * 4.0), sin(a) * 13.0)
		var leap: float = maxf(0.0, sin(anim_time * 2.8 + float(i) * 1.9 + seed_v))
		var jump_y: float = -leap * leap * (14.0 if tier >= 3 else 8.0)
		if ftex != null:
			draw_set_transform(off + Vector2(0.0, jump_y), atan2(cos(a) * 13.0, -sin(a) * 26.0) + PI, Vector2.ONE)
			draw_texture_rect(ftex, Rect2(Vector2(-14, -10), Vector2(28, 20)), false, Color(0.95, 0.98, 1.0, 0.82) if leap > 0.4 else Color(0.16, 0.56, 0.68, 0.58))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_merchant() -> void:
	var bob: float = sin(anim_time * 1.9) * 5.0
	var tilt: float = sin(anim_time * 1.4) * 0.032
	_draw_ring(3.2 + sin(anim_time * 2.0) * 0.20, Color(1.0, 0.86, 0.44, 0.48), 2.4)
	_draw_soft_shadow(3.6, 1.85, Vector2(0.2 * S, 0.25 * S), 0.28)
	_draw_radial_glow(Vector2(-1.6 * S, -1.9 * S + bob), 2.6 * S, Color(1.0, 0.80, 0.34, 0.075), 12)
	_draw_sprite("merchant_ship", 6.2, 0.82, Vector2(0.0, bob), false, tilt)


func _draw_crew_npc() -> void:
	var sp: String = String(data.get("sprite", "crew_fisher"))
	var seed_v: float = float(data.get("seed", 0.0))
	var bob: float = absf(sin(anim_time * 3.4 + seed_v)) * 3.0
	var flip: bool = bool(data.get("flip", false))
	if data.has("x") and data.has("z"):
		var np: Vector2 = Vector2(float(data["x"]), float(data["z"]))
		if sim.player_pos.distance_to(np) < 8.0:
			flip = sim.player_pos.x < np.x
	_draw_soft_shadow(0.75, 0.42, Vector2.ZERO, 0.26)
	_draw_ring(0.95, Color(0.32, 0.72, 0.74, 0.34), 1.6)
	_draw_sprite(sp, 2.85, 0.94, Vector2(0.0, -bob), flip, sin(anim_time * 2.1 + seed_v) * 0.025)


func _draw_sand_spout() -> void:
	var seed_v: float = float(data.get("seed", 0.0))
	var pulse: float = fmod(anim_time * 1.15 + seed_v, 1.0)
	var hole_pts: PackedVector2Array = PackedVector2Array()
	for i in range(16):
		var a: float = (float(i) / 16.0) * TAU
		hole_pts.append(Vector2(cos(a) * 14.0, sin(a) * 7.8))
	draw_colored_polygon(hole_pts, Color(0.38, 0.30, 0.20, 0.56))
	_draw_ring(0.65 + pulse * 0.78, Color(0.76, 0.98, 1.0, (1.0 - pulse) * 0.78), 2.2)
	var jet_h: float = 18.0 + absf(sin(anim_time * 4.2 + seed_v)) * 22.0
	for k in range(5):
		var kp: float = fmod(anim_time * 1.85 + seed_v + float(k) * 0.20, 1.0)
		var kx: float = sin(anim_time * 3.0 + float(k) * 2.1) * (2.0 + kp * 10.0)
		var ky: float = -kp * jet_h
		draw_circle(Vector2(kx, ky), 2.4 + (1.0 - kp) * 2.6, Color(0.90, 0.99, 1.0, (1.0 - kp) * 0.88))


func _draw_buried_treasure() -> void:
	var gp: float = 0.60 + 0.40 * sin(anim_time * 4.2)
	_draw_ring(1.05 + sin(anim_time * 3.0) * 0.14, Color(1.0, 0.86, 0.34, 0.76 * gp), 2.4)
	_draw_radial_glow(Vector2(0.0, -4.0), 1.9 * S, Color(1.0, 0.88, 0.38, 0.085 * gp), 12)
	# Warm sandy mound
	var mpts: PackedVector2Array = PackedVector2Array()
	for i in range(18):
		var a: float = (float(i) / 18.0) * TAU
		mpts.append(Vector2(cos(a) * 24.0, sin(a) * 11.5))
	draw_colored_polygon(mpts, Color(0.86, 0.73, 0.46, 0.72))
	# Crisp golden X mark
	draw_line(Vector2(-12.0, -6.5), Vector2(12.0, 6.5), Color("#8B5A12"), 5.6, true)
	draw_line(Vector2(12.0, -6.5), Vector2(-12.0, 6.5), Color("#8B5A12"), 5.6, true)
	draw_line(Vector2(-12.0, -6.5), Vector2(12.0, 6.5), Color("#FFE168"), 3.2, true)
	draw_line(Vector2(12.0, -6.5), Vector2(-12.0, 6.5), Color("#FFE168"), 3.2, true)
	for s_i in range(4):
		var sp: float = fmod(anim_time * 0.85 + float(s_i) * 0.25, 1.0)
		var sx: float = cos(float(s_i) * 1.57 + anim_time * 1.2) * 18.0
		var sy: float = -6.0 - sp * 34.0
		draw_circle(Vector2(sx, sy), 2.2 + (1.0 - sp) * 2.0, Color(1.0, 0.94, 0.62, (1.0 - sp) * 0.92))


func _draw_outpost() -> void:
	var oid: String = String(data.get("id", ""))
	var conquered: bool = bool(sim.outposts.get(oid, false))
	var sway: float = sin(anim_time * 2.4 + float(data.get("x", 0.0))) * 0.03
	_draw_soft_shadow(1.6, 0.90, Vector2.ZERO, 0.28)
	if conquered:
		_draw_ring(2.15 + sin(anim_time * 2.2) * 0.14, Color(1.0, 0.88, 0.46, 0.52), 2.2)
		_draw_radial_glow(Vector2(-0.5 * S, -2.5 * S), 3.6 * S, Color(1.0, 0.84, 0.38, 0.065), 14)
		_draw_sprite("outpost_flag_ally", 4.15, 0.90, Vector2.ZERO, false, sway)
	else:
		_draw_ring(2.05 + sin(anim_time * 2.8) * 0.14, Color(0.92, 0.40, 0.32, 0.48), 2.0)
		_draw_sprite("outpost_flag_wild", 3.95, 0.90, Vector2.ZERO, false, sway)


func _draw_villager() -> void:
	var vid: String = String(data.get("id", ""))
	var vdef: Dictionary = VillagerDatabase.get_villager(vid)
	if vdef.is_empty():
		return
	var vs: Dictionary = sim.villagers.get(vid, {})
	if vs.is_empty():
		return
	var vp: Vector2 = Vector2(float(vs["x"]), float(vs["z"]))
	var dp: float = sim.player_pos.distance_to(vp)
	var sp: String = String(vdef.get("sprite", "npc_mu"))
	var flip: bool = bool(vs.get("facing_left", false))
	if dp < 6.0 and not sim.in_raft:
		flip = sim.player_pos.x < vp.x
	var moving: bool = bool(vs.get("is_moving", false))
	var bob: float = absf(sin(anim_time * (7.2 if moving else 2.6) + float(vid.hash() % 11))) * (4.0 if moving else 1.6)
	var accent: Color = vdef.get("accent", Color(0.32, 0.72, 0.74))
	_draw_soft_shadow(0.76, 0.42, Vector2.ZERO, 0.26)
	_draw_ring(0.95 + sin(anim_time * 2.2) * 0.06, Color(accent.r, accent.g, accent.b, 0.42), 1.8)
	_draw_sprite(sp, 3.0, 0.94, Vector2(0.0, -bob), flip, sin(anim_time * 3.0) * (0.035 if moving else 0.012))

	var q_ready: bool = sim.can_deliver_villager_quest(vid)
	var unread_chat: bool = int(vs.get("last_talk_day", 0)) < sim.day
	if q_ready:
		var ey: float = -3.35 * S - absf(sin(anim_time * 6.5)) * 5.0
		draw_circle(Vector2(0.0, ey), 10.5, Color("#FFF7DC"))
		draw_arc(Vector2(0.0, ey), 10.5, 0.0, TAU, 24, Color("#D89A24"), 2.0, true)
		var fb: Font = UITheme.get_serif_bold()
		draw_string(fb, Vector2(-4.0, ey + 6.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#C06818"))
	elif unread_chat and dp < 12.0:
		var ey2: float = -3.28 * S - absf(sin(anim_time * 3.2)) * 3.0
		draw_circle(Vector2(0.0, ey2), 8.5, Color(0.98, 0.96, 0.90, 0.92))
		draw_arc(Vector2(0.0, ey2), 8.5, 0.0, TAU, 20, Color(accent.r, accent.g, accent.b, 0.72), 1.6, true)
		var fr: Font = UITheme.get_serif_bold()
		draw_string(fr, Vector2(-6.5, ey2 + 4.0), "···", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, accent.darkened(0.2))

	var btimer: float = float(vs.get("bubble_timer", 0.0))
	var btext: String = String(vs.get("bubble_text", ""))
	if btimer > 0.0 and not btext.is_empty() and dp < 20.0:
		var ba: float = clampf(minf(btimer, 1.0) * 1.15, 0.0, 0.96)
		var fb_b: Font = UITheme.get_serif_reg()
		var tw: float = fb_b.get_string_size(btext, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		var bw: float = maxf(88.0, tw + 22.0)
		var bh: float = 28.0
		var by: float = -4.25 * S
		var rect_b: Rect2 = Rect2(Vector2(-bw * 0.5, by - bh), Vector2(bw, bh))
		draw_rect(rect_b, Color(0.98, 0.96, 0.90, ba * 0.96), true)
		draw_rect(rect_b, Color(0.55, 0.45, 0.34, ba * 0.65), false, 1.5)
		draw_string(fb_b, Vector2(-tw * 0.5, by - 9.0), btext, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.18, 0.15, 0.12, ba))
	elif dp < 6.5 and not sim.in_raft:
		var hearts: int = sim.get_villager_heart_count(vid)
		var htxt: String = "%s %d♥" % [String(vdef["name"]), hearts]
		var fn: Font = UITheme.get_serif_bold()
		var nw: float = fn.get_string_size(htxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		var rect_n: Rect2 = Rect2(Vector2(-(nw + 14.0) * 0.5, -3.72 * S), Vector2(nw + 14.0, 22.0))
		draw_rect(rect_n, Color(0.16, 0.14, 0.12, 0.72), true)
		draw_string(fn, Vector2(-nw * 0.5, -3.72 * S + 15.5), htxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#FAF6EC"))


func _draw_hot_spring() -> void:
	var gp: float = 0.68 + 0.32 * sin(anim_time * 2.2)
	_draw_soft_shadow(2.9, 1.65, Vector2.ZERO, 0.24)
	_draw_ring(2.75 + sin(anim_time * 1.8) * 0.12, Color(0.45, 0.94, 0.90, 0.48 * gp), 2.2)
	_draw_radial_glow(Vector2(0.0, -0.5 * S), 4.2 * S, Color(0.42, 0.96, 0.92, 0.065 * gp), 14)
	_draw_sprite("hot_spring_pool", 4.1, 0.76, Vector2.ZERO, false, 0.0)
	for si in range(8):
		var sp: float = fmod(anim_time * 0.34 + float(si) * 0.125, 1.0)
		var sx: float = sin(anim_time * 1.5 + float(si) * 1.9) * (16.0 + sp * 20.0) + (float(si % 3) - 1.0) * 20.0
		var sy: float = -18.0 - sp * 68.0
		draw_circle(Vector2(sx, sy), 6.0 + sp * 11.0, Color(0.95, 0.99, 1.0, (1.0 - sp) * 0.26))


func _draw_village_board() -> void:
	_draw_soft_shadow(1.15, 0.60, Vector2.ZERO, 0.26)
	if sim.has_any_villager_quest_ready():
		_draw_ring(1.35 + sin(anim_time * 3.4) * 0.12, Color(1.0, 0.86, 0.36, 0.68), 2.2)
	_draw_sprite("village_board", 2.95, 0.90, Vector2.ZERO, false, 0.0)


func _draw_building() -> void:
	var btype: String = data.get("type", "")
	var bid: int = int(data.get("id", 0))
	var def: Dictionary = ItemDatabase.get_building(btype)
	var rad: float = float(def.get("rad", 1.5))
	var rattle: float = sin(anim_time * 18.0 + float(bid)) * 0.025 if (not is_ghost and sim.weather == "Typhoon") else 0.0

	if btype == "Raft" and not is_ghost and sim.in_raft and bid == sim.raft_id:
		return

	if is_ghost:
		_draw_ring(rad * 1.0, ghost_color, 3.0)
	else:
		_draw_soft_shadow(rad * 1.15, rad * 0.66, Vector2.ZERO, 0.30)

	match btype:
		"FloatingDeck":
			var bob_fd: float = sin(anim_time * 1.9 + float(bid)) * 2.2
			if not is_ghost:
				_draw_ring(2.65 + sin(anim_time * 1.7 + float(bid)) * 0.10, Color(0.84, 0.98, 1.0, 0.36), 1.8)
			_draw_sprite("floating_deck", 4.35, 0.62, Vector2(0.0, bob_fd), false, 0.0)
		"DriftNetWall":
			var bob_dn: float = sin(anim_time * 2.1 + float(bid)) * 2.6
			if not is_ghost and int(data.get("net_stock", 0)) > 0:
				_draw_ring(2.45 + sin(anim_time * 3.2) * 0.14, Color(1.0, 0.88, 0.42, 0.68), 2.2)
			_draw_sprite("drift_net_wall", 4.35, 0.72, Vector2(0.0, bob_dn), false, sin(anim_time * 1.6 + float(bid)) * 0.02)
		"AquacultureCage":
			var bob_aq: float = sin(anim_time * 2.0 + float(bid)) * 2.4
			var ready_aq: bool = float(data.get("cage_prog", 0.0)) >= 1.0
			if not is_ghost:
				_draw_ring(2.55 + sin(anim_time * 2.6) * 0.12, Color(1.0, 0.88, 0.38, 0.75) if ready_aq else Color(0.42, 0.96, 0.92, 0.45), 2.2)
			_draw_sprite("aquaculture_cage", 4.45, 0.68, Vector2(0.0, bob_aq), false, 0.0)
		"SeafoodFactory":
			var bob_sf: float = sin(anim_time * 1.6 + float(bid)) * 2.0
			if not is_ghost:
				_draw_radial_glow(Vector2(0.0, -1.6 * S), 4.6 * S, Color(1.0, 0.78, 0.34, 0.065), 14)
				if int(data.get("proc_ready", 0)) > 0:
					_draw_ring(2.75 + sin(anim_time * 3.0) * 0.14, Color(1.0, 0.86, 0.38, 0.66), 2.2)
			_draw_sprite("seafood_factory", 5.25, 0.82, Vector2(0.0, bob_sf), false, rattle * 0.4)
		"DesalinationTower":
			var bob_dt: float = sin(anim_time * 1.7 + float(bid)) * 2.0
			if not is_ghost:
				_draw_ring(2.35 + sin(anim_time * 2.2) * 0.10, Color(0.45, 0.92, 1.0, 0.46), 1.9)
				if float(data.get("water", 0.0)) >= 1.0:
					_draw_radial_glow(Vector2(0.0, -3.2 * S), 3.6 * S, Color(0.36, 0.92, 1.0, 0.075), 12)
			_draw_sprite("desalination_tower", 5.15, 0.84, Vector2(0.0, bob_dt), false, rattle * 0.3)
		"LivestreamBooth":
			var bob_lb: float = sin(anim_time * 1.9 + float(bid)) * 2.2
			if not is_ghost:
				var gp_lb: float = 0.72 + 0.28 * sin(anim_time * 3.4 + float(bid))
				_draw_radial_glow(Vector2(0.0, -1.8 * S), 4.8 * S, Color(1.0, 0.90, 0.56, 0.08 * gp_lb), 14)
				if sim.total_hours >= float(data.get("cd_until", 0.0)):
					_draw_ring(2.55 + gp_lb * 0.16, Color(1.0, 0.72, 0.44, 0.65), 2.2)
			_draw_sprite("livestream_booth", 4.65, 0.82, Vector2(0.0, bob_lb), false, rattle * 0.4)
		"Raft":
			var bob_r: float = sin(anim_time * 2.2 + float(bid)) * 3.5
			var bt_m: int = 1 if is_ghost else clampi(sim.boat_tier, 1, 6)
			var is_sloop: bool = bt_m >= 2
			if not is_ghost:
				var pulse_r: float = 0.55 + 0.45 * sin(anim_time * 2.8)
				_draw_ring((2.55 if is_sloop else 2.20) + sin(anim_time * 2.2) * 0.16, Color(1.0, 0.90, 0.52, 0.52 + 0.25 * pulse_r) if bt_m >= 3 else Color(0.55, 0.97, 0.94, 0.46 + 0.30 * pulse_r), 2.6)
				_draw_radial_glow(Vector2(0.0, -1.6 * S), 3.8 * S, Color(1.0, 0.86, 0.42, 0.068 * pulse_r), 12)
			if is_sloop:
				var mspr: String = FloatingBaseSystem.get_boat_sprite(bt_m)
				var mh: float = 4.6 if bt_m <= 3 else (5.1 if bt_m == 4 else 5.5)
				_draw_sprite(mspr, mh, 0.82, Vector2.ZERO + Vector2(0.0, bob_r), false, sin(anim_time * 1.5) * 0.025)
			else:
				_draw_sprite("raft_docked", 3.1, 0.80, Vector2.ZERO + Vector2(0.0, bob_r), false, sin(anim_time * 1.6) * 0.03)
			if not is_ghost and not sim.in_raft and sim.player_pos.distance_to(Vector2(float(data.get("x", 0.0)), float(data.get("z", 0.0)))) < 24.0:
				var lbl_r: String = "◆ %s [V]" % String(FloatingBaseSystem.get_boat_info(bt_m).get("short", "小渔舟"))
				_draw_clamped_badge(-3.45 * S + bob_r + 11.0, lbl_r, Color(0.11, 0.34, 0.38, 0.88), Color(0.62, 0.94, 0.88, 0.82), Color("#FAF6EC"), 1.3)
		"SeafoodKitchen":
			if not is_ghost:
				_draw_radial_glow(Vector2(0.0, -1.2 * S), 4.6 * S, Color(1.0, 0.72, 0.30, 0.065), 16)
			_draw_sprite("seafood_kitchen", 4.35, 0.88, Vector2.ZERO, false, rattle)
			if not is_ghost:
				for st_k in range(5):
					var sp_k: float = fmod(anim_time * 0.48 + float(st_k) * 0.20 + float(bid), 1.0)
					var sx_k: float = -0.35 * S + sin(anim_time * 2.3 + float(st_k) * 1.5) * (6.0 + sp_k * 8.0)
					var sy_k: float = (-2.65 - sp_k * 1.65) * S
					draw_circle(Vector2(sx_k, sy_k), 3.8 + sp_k * 5.8, Color(1.0, 0.97, 0.90, (1.0 - sp_k) * 0.28))
		"WoodenPier":
			if not is_ghost:
				_draw_ring(2.35 + sin(anim_time * 1.8 + float(bid)) * 0.08, Color(0.84, 0.97, 1.0, 0.32), 1.8)
			_draw_sprite("wooden_pier", 4.4, 0.68, Vector2.ZERO, false, 0.0)
		"FishMarketStall":
			if not is_ghost and (sim.harbor_tribute_gold > 0 or not sim.harbor_tribute_items.is_empty() or sim.is_expedition_ready()):
				_draw_ring(2.3 + sin(anim_time * 3.0) * 0.14, Color(1.0, 0.86, 0.38, 0.56), 2.2)
			_draw_sprite("fish_market_stall", 4.6, 0.86, Vector2.ZERO, false, rattle)
		"CrewBarracks":
			if not is_ghost:
				_draw_radial_glow(Vector2(0.4 * S, -1.3 * S), 4.8 * S, Color(1.0, 0.76, 0.30, 0.06), 16)
			_draw_sprite("crew_barracks", 5.35, 0.88, Vector2.ZERO, false, rattle)
		"WatchTower":
			if not is_ghost:
				var gp_t: float = 0.72 + 0.28 * sin(anim_time * 2.4 + float(bid))
				_draw_radial_glow(Vector2(0.0, -4.6 * S), 6.2 * S, Color(1.0, 0.86, 0.42, 0.075 * gp_t), 16)
			_draw_sprite("watch_tower", 6.2, 0.92, Vector2.ZERO, false, rattle * 0.5)
		"HarborLantern":
			if not is_ghost:
				var gp_l: float = 0.78 + 0.22 * sin(anim_time * 3.4 + float(bid))
				_draw_radial_glow(Vector2(0.42 * S, -2.05 * S), 4.4 * S, Color(1.0, 0.84, 0.36, 0.08 * gp_l), 14)
			_draw_sprite("harbor_lantern_post", 3.65, 0.92, Vector2.ZERO, false, rattle * 0.4)
		"FlowerArch":
			_draw_sprite("flower_arch", 4.55, 0.90, Vector2.ZERO, false, sin(anim_time * 1.8 + float(bid)) * 0.015 + rattle * 0.5)
		"ShellFountain":
			if not is_ghost:
				_draw_ring(1.85 + sin(anim_time * 2.2 + float(bid)) * 0.08, Color(0.56, 0.96, 0.98, 0.42), 1.8)
			_draw_sprite("shell_fountain", 3.55, 0.86, Vector2.ZERO, false, 0.0)
			if not is_ghost:
				for sp_i in range(4):
					var dp: float = fmod(anim_time * 1.1 + float(sp_i) * 0.25 + float(bid), 1.0)
					var dx: float = (float(sp_i) - 1.5) * 8.0
					var dy: float = -1.9 * S + dp * 1.1 * S
					draw_circle(Vector2(dx, dy), 2.0 + (1.0 - dp) * 1.4, Color(0.84, 0.98, 1.0, (1.0 - dp) * 0.75))
		"CargoWarehouse":
			if not is_ghost:
				_draw_radial_glow(Vector2(0.0, -1.2 * S), 4.2 * S, Color(1.0, 0.78, 0.32, 0.052), 14)
				if sim.harbor_tribute_gold > 0 or sim.is_expedition_ready():
					_draw_ring(2.5 + sin(anim_time * 3.0) * 0.14, Color(1.0, 0.86, 0.38, 0.54), 2.2)
			_draw_sprite("cargo_warehouse", 5.15, 0.88, Vector2.ZERO, false, rattle * 0.4)
		"ArchipelagoMonument":
			if not is_ghost:
				var gp_m: float = 0.75 + 0.25 * sin(anim_time * 2.6 + float(bid))
				_draw_ring(2.4 + sin(anim_time * 2.2) * 0.15, Color(1.0, 0.88, 0.44, 0.62), 2.4)
				_draw_radial_glow(Vector2(0.0, -4.9 * S), 7.2 * S, Color(1.0, 0.88, 0.44, 0.095 * gp_m), 18)
			_draw_sprite("archipelago_monument", 6.45, 0.92, Vector2.ZERO, false, 0.0)
		"Hammock":
			var h_sway: float = sin(anim_time * 1.5 + float(bid)) * 0.025
			_draw_sprite("cozy_hammock", 3.2, 0.86, Vector2.ZERO, false, h_sway + rattle)
		"WindChime":
			var wc_sway: float = sin(anim_time * 2.3 + float(bid)) * 0.035
			if not is_ghost:
				var gp_w: float = 0.5 + 0.5 * sin(anim_time * 2.2 + float(bid))
				_draw_ring(2.6 + gp_w * 0.55, Color(0.65, 0.96, 0.94, 0.22 * (1.0 - gp_w * 0.4)), 1.6)
				_draw_radial_glow(Vector2(0.0, -1.9 * S), 2.4 * S, Color(1.0, 0.92, 0.66, 0.045 * gp_w), 10)
			_draw_sprite("cozy_wind_chime", 3.45, 0.90, Vector2.ZERO, false, wc_sway + rattle)
		"TeaStove":
			if not is_ghost:
				_draw_radial_glow(Vector2(0.0, -0.8 * S), 3.6 * S, Color(1.0, 0.72, 0.28, 0.055), 14)
			_draw_sprite("cozy_tea_stove", 2.95, 0.88, Vector2.ZERO, false, rattle)
			if not is_ghost:
				for st in range(4):
					var sp: float = fmod(anim_time * 0.45 + float(st) * 0.25 + float(bid), 1.0)
					var sx: float = -4.0 + sin(anim_time * 2.1 + float(st) * 1.7) * (5.0 + sp * 7.0)
					var sy: float = (-2.3 - sp * 1.35) * S
					draw_circle(Vector2(sx, sy), 3.5 + sp * 5.0, Color(1.0, 0.97, 0.90, (1.0 - sp) * 0.26))
		"Campfire":
			var lit: bool = bool(data.get("is_lit", false)) or is_ghost
			if lit and not is_ghost:
				var pulse_r: float = (5.0 + sin(anim_time * 6.5 + float(bid)) * 0.35) * S
				_draw_radial_glow(Vector2(0.0, -0.55 * S), pulse_r, Color(1.0, 0.64, 0.18, 0.062), 18)
			_draw_sprite("campfire", 2.05, 0.78, Vector2.ZERO, false, rattle)
			if lit and not is_ghost:
				var flk: float = 0.94 + sin(anim_time * 11.0 + float(bid)) * 0.10
				_draw_sprite("flame_burst", 2.15 * flk, 0.88, Vector2(0.0, -0.30 * S), false, sin(anim_time * 7.0 + float(bid)) * 0.06, Color(1.05, 1.0, 0.95, 0.96))
				for e in range(6):
					var ep: float = fmod(anim_time * 0.72 + float(e) * 0.166 + float(bid), 1.0)
					var ex: float = sin(anim_time * 4.2 + float(e) * 2.1) * (0.35 + ep * 0.45) * S
					var ey: float = (-1.15 - ep * 2.1) * S
					draw_circle(Vector2(ex, ey), maxf(1.8, (1.0 - ep * 0.55) * 0.09 * S), Color(1.0, 0.88, 0.42, (1.0 - ep) * 0.95))

		"LeanToShelter":
			_draw_sprite("lean_to_shelter", 3.65, 0.86, Vector2.ZERO, false, rattle)

		"TimberHut":
			if not is_ghost:
				_draw_radial_glow(Vector2(0.65 * S, -1.0 * S), 4.0 * S, Color(1.0, 0.74, 0.28, 0.055), 14)
			_draw_sprite("timber_hut", 5.15, 0.88, Vector2.ZERO, false, rattle)
			if not is_ghost:
				for sm in range(4):
					var sp: float = fmod(anim_time * 0.34 + float(sm) * 0.25 + float(bid), 1.0)
					var smx: float = 0.85 * S + sp * 18.0 + sin(anim_time * 1.4 + float(sm) * 1.9) * (4.0 + sp * 8.0)
					var smy: float = (-4.05 - sp * 1.85) * S
					draw_circle(Vector2(smx, smy), 4.0 + sp * 7.5, Color(0.98, 0.96, 0.91, (1.0 - sp) * 0.22))

		"WaterStill":
			_draw_sprite("water_still", 2.95, 0.86, Vector2.ZERO, false, rattle)
			if not is_ghost and float(data.get("water", 0.0)) >= 1.0:
				var bob_y: float = sin(anim_time * 4.2) * 4.0
				_draw_radial_glow(Vector2(0.0, -1.2 * S), 1.5 * S, Color(0.28, 0.86, 1.0, 0.065), 10)
				_draw_sprite("item_water_bottle", 1.15, 0.5, Vector2(0.0, -2.95 * S + bob_y))

		"TideFishTrap":
			if not is_ghost:
				_draw_ring(1.25 + sin(anim_time * 2.4) * 0.1, Color(0.88, 0.97, 1.0, 0.35), 2.0)
			_draw_sprite("tide_fish_trap", 2.45, 0.82, Vector2.ZERO, false, rattle)
			if not is_ghost and int(data.get("fish", 0)) > 0:
				var bob_f: float = sin(anim_time * 4.5) * 4.0
				_draw_sprite("item_raw_fish", 1.10, 0.5, Vector2(0.0, -2.2 * S + bob_f))

		"DryingRack":
			_draw_sprite("drying_rack", 3.05, 0.88, Vector2.ZERO, false, rattle)

		"SignalBeacon":
			var lit_b: bool = bool(data.get("is_lit", false))
			if lit_b and not is_ghost:
				_draw_radial_glow(Vector2(0.0, -3.2 * S), 8.2 * S, Color(1.0, 0.54, 0.12, 0.055), 20)
			_draw_sprite("signal_beacon", 4.65, 0.90, Vector2.ZERO, false, rattle)
			if lit_b and not is_ghost:
				var beam_outer: PackedVector2Array = PackedVector2Array([
					Vector2(-1.45 * S, -3.1 * S), Vector2(1.45 * S, -3.1 * S),
					Vector2(0.45 * S, -17.0 * S), Vector2(-0.45 * S, -17.0 * S),
				])
				var cols_outer: PackedColorArray = PackedColorArray([
					Color(1.0, 0.72, 0.22, 0.62), Color(1.0, 0.72, 0.22, 0.62),
					Color(1.0, 0.45, 0.12, 0.0), Color(1.0, 0.45, 0.12, 0.0),
				])
				draw_polygon(beam_outer, cols_outer)
				var beam_core: PackedVector2Array = PackedVector2Array([
					Vector2(-0.72 * S, -3.1 * S), Vector2(0.72 * S, -3.1 * S),
					Vector2(0.20 * S, -14.5 * S), Vector2(-0.20 * S, -14.5 * S),
				])
				var cols_core: PackedColorArray = PackedColorArray([
					Color(1.0, 0.94, 0.62, 0.90), Color(1.0, 0.94, 0.62, 0.90),
					Color(1.0, 0.72, 0.28, 0.0), Color(1.0, 0.72, 0.28, 0.0),
				])
				draw_polygon(beam_core, cols_core)

				var flk: float = 0.95 + sin(anim_time * 9.5) * 0.09
				_draw_sprite("flame_burst", 4.15 * flk, 0.90, Vector2(0.0, -2.85 * S), false, sin(anim_time * 6.0) * 0.05, Color(1.08, 1.0, 0.95, 1.0))
				for e in range(10):
					var ep: float = fmod(anim_time * 0.52 + float(e) * 0.10, 1.0)
					var ex: float = sin(anim_time * 3.2 + float(e) * 1.9) * (0.55 + ep * 1.15) * S
					var ey: float = (-3.4 - ep * 10.5) * S
					draw_circle(Vector2(ex, ey), maxf(2.0, (1.0 - ep * 0.55) * 0.13 * S), Color(1.0, 0.90, 0.48, (1.0 - ep) * 0.95))

	if not is_ghost:
		var dur: float = float(data.get("dur", 100.0))
		var max_d: float = maxf(1.0, float(data.get("max_dur", 100.0)))
		var pct: float = clampf(dur / max_d, 0.0, 1.0)
		if pct < 0.94:
			var bw: float = 44.0
			var by: float = 12.0
			draw_rect(Rect2(Vector2(-bw * 0.5 - 1.0, by - 1.0), Vector2(bw + 2.0, 7.0)), Color(0.08, 0.06, 0.04, 0.82), true)
			var bar_col: Color = Color("#72e86b") if pct > 0.55 else (Color("#f5b836") if pct > 0.25 else Color("#ef4747"))
			draw_rect(Rect2(Vector2(-bw * 0.5, by), Vector2(bw * pct, 5.0)), bar_col, true)


func _draw_player() -> void:
	var equipped: bool = sim.has_equip("PalmHat") or sim.spear_tier() > 0

	if sim.in_raft:
		var rock_y: float = sin(anim_time * 2.8) * 4.0
		var tilt: float = sin(anim_time * 2.2) * 0.04 + (0.06 if (sim.is_moving and not sim.facing_left) else (-0.06 if sim.is_moving else 0.0))
		var rp: float = fmod(anim_time * 1.1, 1.0)
		var bt: int = clampi(sim.boat_tier, 1, 6)
		var is_big: bool = bt >= 2
		var ring_col: Color = Color(1.0, 0.88, 0.48, (1.0 - rp) * 0.62) if bt >= 3 else Color(0.86, 0.99, 1.0, (1.0 - rp) * 0.48)
		_draw_ring((2.75 if bt >= 4 else (2.55 if is_big else 2.05)) + rp * 1.35, ring_col, 2.6 if bt >= 3 else 2.2)
		_draw_soft_shadow(3.0 if bt >= 4 else (2.75 if is_big else 2.4), 1.45 if is_big else 1.25, Vector2(0.0, 0.35 * S), 0.24)
		if bt >= 3:
			_draw_radial_glow(Vector2(0.0, -2.0 * S + rock_y), (4.8 + float(bt - 3) * 1.1) * S, Color(1.0, 0.84, 0.38, 0.072), 14)
		if bt >= 6:
			var beam_dir: Vector2 = Vector2(-1.0 if sim.facing_left else 1.0, 0.15).normalized()
			var perp_b: Vector2 = Vector2(-beam_dir.y, beam_dir.x)
			var l_org: Vector2 = Vector2((-0.7 if sim.facing_left else 0.7) * S, -3.5 * S + rock_y)
			var b_end: Vector2 = l_org + beam_dir * 9.5 * S
			draw_polygon(PackedVector2Array([l_org + perp_b * 8.0, b_end + perp_b * 58.0, b_end - perp_b * 58.0, l_org - perp_b * 8.0]), PackedColorArray([Color(1.0, 0.92, 0.54, 0.42), Color(1.0, 0.86, 0.40, 0.0), Color(1.0, 0.86, 0.40, 0.0), Color(1.0, 0.92, 0.54, 0.42)]))
		var boat_spr: String = FloatingBaseSystem.get_boat_sprite(bt)
		var boat_h: float = 4.5 if bt == 1 else (5.65 if bt <= 3 else (6.15 if bt == 4 else (6.55 if bt == 5 else 6.85)))
		_draw_sprite(boat_spr, boat_h, 0.72, Vector2(0.0, rock_y + 0.50 * S), sim.facing_left, tilt * 0.75)
		var tex_name_r: String = "player_equipped" if equipped else "player_base"
		var py_off: float = (-0.42 if is_big else -0.1) * S
		_draw_sprite(tex_name_r, 2.75, 0.92, Vector2((-0.25 if sim.facing_left else 0.25) * S, rock_y + py_off), sim.facing_left, tilt * 0.5)
		if sim.has_equip("WilsonBall"):
			_draw_sprite("wilson", 0.95, 0.88, Vector2((0.85 if sim.facing_left else -0.85) * S, rock_y + py_off - 0.05 * S), sim.facing_left)
		return

	var base_key: String = "player_equipped" if equipped else "player_base"
	var draw_h: float = 3.25 if equipped else 3.05
	var lunge_phase: float = sin((lunge_t / 0.22) * PI) if lunge_t > 0.0 else 0.0
	var lunge_off: Vector2 = lunge_dir * lunge_phase * 16.0
	var tex_name: String = base_key
	var draw_flip: bool = sim.facing_left
	var bob: float = 0.0
	var walk_tilt: float = 0.0
	var scale_xy: Vector2 = Vector2.ONE
	var shadow_s: float = 1.0

	if _action_t > 0.0 and not _action_pose.is_empty():
		var act_key: String = "player_action_%s" % _action_pose
		if SpriteLibrary.get_tex(act_key) != null:
			tex_name = act_key
		draw_flip = _action_flip
		var a_ph: float = sin((_action_t / 0.26) * PI)
		walk_tilt = (-0.10 if _action_flip else 0.10) * a_ph
		scale_xy = Vector2(1.0 + a_ph * 0.09, 1.0 - a_ph * 0.07)
	elif sim.is_moving:
		var stride_phase: float = sim.walk_dist * 1.55
		var step_sin: float = absf(sin(stride_phase * PI * 0.5))
		if sim.facing_dir == "up":
			var up_idx: int = int(floor(stride_phase)) % 2
			var up_key: String = "%s_up_%d" % [base_key, up_idx]
			tex_name = up_key if SpriteLibrary.get_tex(up_key) != null else base_key
			draw_flip = false
			walk_tilt = sin(stride_phase * PI) * 0.035
		elif sim.is_sprinting:
			var run_step: int = int(floor(stride_phase * 1.25)) % 4
			var run_key: String = ("%s_run_0" % base_key) if (run_step % 2 == 0) else ("%s_walk_%d" % [base_key, run_step])
			tex_name = run_key if SpriteLibrary.get_tex(run_key) != null else base_key
			walk_tilt = (-0.085 if sim.facing_left else 0.085) + sin(stride_phase * PI) * 0.04
		else:
			var frame_idx: int = int(floor(stride_phase)) % 4
			var walk_key: String = "%s_walk_%d" % [base_key, frame_idx]
			tex_name = walk_key if SpriteLibrary.get_tex(walk_key) != null else base_key
			walk_tilt = (-0.06 if sim.facing_left else 0.06) + sin(stride_phase * PI) * 0.03
		bob = step_sin * (0.24 if sim.is_sprinting else 0.14) * S * _smooth_move
		var sq: float = 1.0 + (step_sin - 0.5) * (0.085 if sim.is_sprinting else 0.048) * _smooth_move
		scale_xy = Vector2(2.0 - sq, sq)
		shadow_s = 1.0 - step_sin * 0.16 * _smooth_move
	else:
		var br: float = sin(anim_time * 2.4) * 0.018
		bob = 0.0
		scale_xy = Vector2(1.0 - br * 0.5, 1.0 + br)

	if _turn_t > 0.0:
		var ts: float = sin((_turn_t / 0.09) * PI)
		scale_xy.x *= (1.0 - ts * 0.24)
		scale_xy.y *= (1.0 + ts * 0.05)
	if lunge_phase > 0.0 and _action_t <= 0.0:
		scale_xy *= Vector2(1.0 + lunge_phase * 0.08, 1.0 - lunge_phase * 0.08)
		walk_tilt += (-0.12 if lunge_dir.x < 0.0 else 0.12) * lunge_phase

	_draw_soft_shadow(0.82 * shadow_s, 0.46 * shadow_s, Vector2.ZERO, 0.30)

	if bool(sim.vitals.get("in_water", false)):
		var rp2: float = fmod(anim_time * 1.4, 1.0)
		_draw_ring(0.55 + rp2 * 0.65, Color(0.82, 0.98, 1.0, (1.0 - rp2) * 0.55), 2.0)

	if sim.has_equip("WilsonBall"):
		var w_side: float = (1.28 if sim.facing_left else -1.28) * S
		var w_hop: float = absf(sin(anim_time * 3.1)) * 0.16 * S
		var w_base: Vector2 = Vector2(w_side, 0.14 * S)
		_draw_soft_shadow(0.42, 0.25, w_base, 0.26)
		_draw_sprite("wilson", 1.15, 0.88, w_base + Vector2(0.0, -w_hop), sim.facing_left)

	_draw_sprite(tex_name, draw_h, 0.94, Vector2(0.0, -bob) + lunge_off, draw_flip, walk_tilt, Color.WHITE, scale_xy)


func _draw_seagull() -> void:
	var alt: float = 115.0 + sin(anim_time * 3.1) * 12.0
	var bank: float = sin(anim_time * 4.5) * 0.08
	var flip: bool = bool(data.get("flip", false))
	var wing_key: String = "seagull" if (sin(anim_time * 5.2) >= 0.0) else "seagull_wings_down"
	if SpriteLibrary.get_tex(wing_key) == null:
		wing_key = "seagull"
	_draw_soft_shadow(0.70, 0.35, Vector2.ZERO, 0.16)
	_draw_sprite(wing_key, 1.85, 0.50, Vector2.ZERO + Vector2(0.0, -alt), flip, bank)


func _draw_decor() -> void:
	var kind: String = data.get("kind", "fern")
	var flip: bool = bool(data.get("flip", false))
	var sc: float = float(data.get("scale", 1.0))
	var sway: float = sin(anim_time * (1.8 + sim.wind_strength * 3.5) + float(data.get("seed", 0))) * (0.02 + sim.wind_strength * 0.05)

	match kind:
		"fern":
			_draw_soft_shadow(0.85 * sc, 0.48 * sc, Vector2.ZERO, 0.18)
			_draw_sprite("decor_fern", 1.45 * sc, 0.85, Vector2.ZERO, flip, sway)
		"shells":
			_draw_sprite("decor_shells", 0.92 * sc, 0.75, Vector2.ZERO, flip)
		"hibiscus":
			_draw_soft_shadow(0.75 * sc, 0.42 * sc, Vector2.ZERO, 0.22)
			_draw_sprite("decor_hibiscus", 1.25 * sc, 0.86, Vector2.ZERO, flip, sway * 0.2)
		"basalt":
			_draw_soft_shadow(1.35 * sc, 0.72 * sc, Vector2.ZERO, 0.28)
			_draw_sprite("decor_basalt", 2.30 * sc, 0.88, Vector2.ZERO, flip)


func _draw_tidal_pit() -> void:
	var looted: bool = bool(data.get("looted", false))
	var water_pct: float = float(data.get("water_pct", 1.0))
	var st_done: int = int(data.get("stage_done", 0))
	var st_tot: int = maxi(1, int(data.get("stages", 2)))
	var tier_id: String = String(data.get("tier", "mud_pit"))
	var seed_v: float = float(data.get("id", 1)) * 1.37
	var exposed: bool = PitForageSystem.is_pit_exposed(data, sim)

	if looted:
		_draw_sprite("tidal_pit_drained", 2.9, 0.72, Vector2.ZERO, false, 0.0, Color(0.84, 0.84, 0.82, 0.56))
		return

	var pit_spr: String = "tidal_pit_full" if water_pct > 0.45 else "tidal_pit_drained"
	var draw_h: float = 3.2 if tier_id == "mud_pit" else (3.5 if tier_id == "reef_pit" else 3.85)
	_draw_soft_shadow(1.85, 1.0, Vector2(0.0, 0.1 * S), 0.22)
	_draw_sprite(pit_spr, draw_h, 0.72, Vector2.ZERO, false)

	if exposed:
		var pulse: float = 0.5 + 0.5 * sin(anim_time * 3.4 + seed_v)
		var ring_col: Color = Color(1.0, 0.84, 0.32, 0.72 * (0.65 + 0.35 * pulse)) if tier_id == "wreck_pit" else (Color(0.36, 0.94, 0.90, 0.76 * (0.65 + 0.35 * pulse)) if tier_id == "reef_pit" else Color(1.0, 0.88, 0.44, 0.68 * (0.65 + 0.35 * pulse)))
		_draw_ring(1.95 + pulse * 0.25, ring_col, 2.5)
		_draw_radial_glow(Vector2(0.0, -0.35 * S), 2.3 * S, Color(ring_col.r, ring_col.g, ring_col.b, 0.075 * pulse), 10)
		# Bubbling fish/crab activity inside the pit!
		for b_i in range(4):
			var bp: float = fmod(anim_time * 1.35 + seed_v + float(b_i) * 0.25, 1.0)
			var bx: float = cos(float(b_i) * 1.7 + anim_time * 1.4) * 20.0
			var by: float = -6.0 - bp * 20.0
			draw_circle(Vector2(bx, by), 2.4 + (1.0 - bp) * 2.2, Color(0.92, 0.99, 1.0, (1.0 - bp) * 0.82))

		# Show pump working next to the pit if player started draining or owns a pump
		var pump_lv: int = PitForageSystem.get_player_pump_tier(sim)
		if st_done > 0 and pump_lv > 0:
			var p_spr: String = "water_pump_lv2" if pump_lv >= 2 else "water_pump_lv1"
			var vib: float = sin(anim_time * 28.0) * 1.8
			_draw_sprite(p_spr, 1.45, 0.88, Vector2(1.55 * S, -0.15 * S + vib), false)

		# Subtle distant callout badge when approaching (hidden < 5.0m so it never overlaps the floating [E] prompt!)
		var pp: Vector2 = Vector2(float(data.get("x", 0.0)), float(data.get("z", 0.0)))
		var dp: float = sim.player_pos.distance_to(pp)
		if dp >= 5.0 and dp < 20.0:
			var tinfo_l: Dictionary = PitForageSystem.PIT_TIERS.get(String(data.get("tier", "mud_pit")), PitForageSystem.PIT_TIERS["mud_pit"])
			var req_l: int = int(tinfo_l.get("req_pump", 0))
			var req_txt: String = "徒手可盘" if req_l == 0 else ("需抽水泵" if req_l == 1 else "需柴油抽水机")
			if req_l > 0 and pump_lv >= req_l:
				req_txt = "可抽水"
			var label_txt: String = ("◆ 抽水 %d/%d" % [st_done, st_tot]) if st_done > 0 else "◆ %s · %s" % [String(data.get("label", "潮汐大坑")), req_txt]
			var by: float = -2.35 * S - sin(anim_time * 3.0 + seed_v) * 3.0
			_draw_clamped_badge(by, label_txt, Color(0.99, 0.96, 0.88, 0.92), Color("#C48A30"), Color("#4A2E14"), 1.6)


func _draw_clamped_badge(local_cy: float, lbl: String, bg: Color, rim: Color, ink: Color, rim_w: float = 1.5) -> void:
	var fb: Font = UITheme.get_serif_bold()
	var tw: float = fb.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	var bw: float = tw + 18.0
	var bh: float = 22.0
	var xform: Transform2D = get_global_transform_with_canvas()
	var vp: Vector2 = get_viewport_rect().size
	var sc_x: float = maxf(0.01, xform.x.length())
	var sc_y: float = maxf(0.01, xform.y.length())
	var scr: Vector2 = xform * Vector2(0.0, local_cy)
	if scr.x < -30.0 or scr.x > vp.x + 30.0 or scr.y < -20.0 or scr.y > vp.y + 20.0:
		return
	var half_w_s: float = bw * 0.5 * sc_x
	var half_h_s: float = bh * 0.5 * sc_y
	var cx_s: float = clampf(scr.x, 16.0 + half_w_s, vp.x - 16.0 - half_w_s)
	var cy_s: float = clampf(scr.y, 16.0 + half_h_s, vp.y - 96.0 - half_h_s)
	if cx_s - half_w_s < 350.0 and cy_s - half_h_s < 142.0:
		cy_s = 148.0 + half_h_s
	if cx_s + half_w_s > vp.x - 344.0 and cy_s - half_h_s < 194.0:
		cy_s = 200.0 + half_h_s
	var ox: float = (cx_s - scr.x) / sc_x
	var oy: float = local_cy + (cy_s - scr.y) / sc_y
	var rect_b: Rect2 = Rect2(Vector2(ox - bw * 0.5, oy - bh * 0.5), Vector2(bw, bh))
	draw_rect(rect_b, bg, true)
	draw_rect(rect_b, rim, false, rim_w)
	draw_string(fb, Vector2(ox - tw * 0.5, oy + 4.5), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)


func _draw_harbor_shrine() -> void:
	var done_cnt: int = HarborRestorationSystem.get_completed_count(sim)
	var pulse: float = 0.65 + 0.35 * sin(anim_time * 2.6)
	_draw_soft_shadow(2.75, 1.45, Vector2(0.15 * S, 0.12 * S), 0.32)
	var ring_col: Color = Color(1.0, 0.86, 0.40, 0.68 * pulse) if done_cnt >= 6 else Color(0.32, 0.88, 0.80, 0.52 * pulse)
	_draw_ring(2.55 + sin(anim_time * 2.0) * 0.14, ring_col, 2.2)
	if done_cnt >= 1:
		_draw_radial_glow(Vector2(0.0, -2.5 * S), (3.4 + float(done_cnt) * 0.45) * S, Color(1.0, 0.84, 0.42, 0.068 * pulse), 14)
	_draw_sprite("harbor_shrine", 5.65, 0.90, Vector2.ZERO, false, 0.0)
	var dp: float = sim.player_pos.distance_to(HarborRestorationSystem.HARBOR_SHRINE_POS)
	if dp >= 5.0 and dp < 24.0:
		var lbl: String = "◆ 老港复兴殿堂 %d/6 [K]" % done_cnt
		var by: float = -5.6 * S - sin(anim_time * 2.5) * 3.0
		_draw_clamped_badge(by, lbl, Color(0.99, 0.96, 0.89, 0.92), Color("#2D7E76"), Color("#1D5652"), 1.5)


func _draw_deep_vortex() -> void:
	var rdy: bool = bool(data.get("ready", true))
	var req_b: int = int(data.get("req_boat", 3))
	var seed_v: float = float(data.get("x", 0.0)) * 0.13
	var rot_v: float = anim_time * (0.95 if rdy else 0.35)
	var pulse: float = 0.65 + 0.35 * sin(anim_time * 3.6 + seed_v)
	var rp: float = fmod(anim_time * 0.65 + seed_v, 1.0)
	_draw_ring(2.4 + rp * 2.1, Color(0.32, 0.92, 0.98, (1.0 - rp) * (0.65 if rdy else 0.28)), 2.5)
	if rdy:
		_draw_radial_glow(Vector2.ZERO, 4.2 * S, Color(0.28, 0.90, 0.96, 0.08 * pulse), 14)
	_draw_sprite("deep_vortex", 5.2, 0.52, Vector2.ZERO, false, sin(rot_v) * 0.10, Color.WHITE if rdy else Color(0.75, 0.82, 0.88, 0.62))
	if rdy:
		for k in range(4):
			var ka: float = anim_time * 1.9 + float(k) * (TAU / 4.0)
			var kr: float = 1.65 * S
			draw_circle(Vector2(cos(ka) * kr, sin(ka) * kr * TerrainData.OBLIQUE_Y - 6.0), 3.0, Color(1.0, 0.92, 0.52, 0.85 * pulse))
	var vp: Vector2 = Vector2(float(data.get("x", 0.0)), float(data.get("z", 0.0)))
	var dp: float = sim.player_pos.distance_to(vp)
	if dp >= 6.8 and dp < 34.0:
		var lbl_v: String = "◆ %s (Lv.%d+)" % [String(data.get("name", "深海涡流")), req_b]
		_draw_clamped_badge(-2.8 * S, lbl_v, Color(0.08, 0.24, 0.34, 0.88), Color("#4CE4F2"), Color("#EBFBFD"), 1.4)


