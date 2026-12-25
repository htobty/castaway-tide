class_name TerrainData
extends RefCounted

const WORLD_MIN_X: float = -132.0
const WORLD_MAX_X: float = 136.0
const WORLD_MIN_Z: float = -124.0
const WORLD_MAX_Z: float = 128.0

const HIGHLAND_PEAK: Vector2 = Vector2(-14.0, 14.0)
const REEF_CENTER: Vector2 = Vector2(72.0, 0.0)
const PLAYER_SPAWN: Vector2 = Vector2(18.0, -18.0)

# Archipelago Expansion Landmarks (Multi-Island World — 6 Islands)
const NORTH_ISLAND: Vector2 = Vector2(-22.0, 74.0)
const LIGHTHOUSE_POS: Vector2 = Vector2(-22.0, 76.0)
const SOUTH_ISLAND: Vector2 = Vector2(24.0, -72.0)
const TOTEM_POS: Vector2 = Vector2(24.0, -72.0)
const WEST_ISLAND: Vector2 = Vector2(-68.0, -28.0)
const WEST_SHRINE_POS: Vector2 = Vector2(-68.0, -29.0)
const SPRING_ISLAND: Vector2 = Vector2(68.0, 66.0)
const HOT_SPRING_POS: Vector2 = Vector2(68.0, 67.5)
const MERCHANT_POS: Vector2 = Vector2(33.2, -22.4)
const SHIPWRECK_HATCH_POS: Vector2 = Vector2(73.5, -2.5)
const STARTER_PIER_POS: Vector2 = Vector2(27.5, -27.5)
const STARTER_RAFT_POS: Vector2 = Vector2(29.5, -29.5)

const SEA_SECTOR_ORDER: Array = ["home_bay", "east_reef", "spring_isle", "south_coral", "west_mist", "north_lighthouse"]
const SEA_SECTORS: Dictionary = {
	"home_bay": {
		"name": "主岛近海湾",
		"cost": 0,
		"center": Vector2(0.0, 0.0),
		"radius": 47.0,
		"sail_pos": Vector2(29.5, -29.5),
		"npc_id": "villager_mu",
		"species": ["Clam", "RazorClam", "BlueCrab", "SeaBream"],
		"desc": "风平浪静的起始海域，渔村码头停靠着你的小渔舟，退潮即可赶海与出海。",
	},
	"east_reef": {
		"name": "东侧沉船沙洲",
		"cost": 120,
		"center": Vector2(72.0, 0.0),
		"radius": 34.0,
		"sail_pos": Vector2(59.0, 5.5),
		"npc_id": "villager_xiyue",
		"species": ["RazorClam", "BlueCrab", "SeaUrchin"],
		"desc": "白鸥号搁浅的东侧礁岛，航海绘师「汐月」常在此写生收集旧邮船的故事。",
	},
	"spring_isle": {
		"name": "东北苍青温泉岛",
		"cost": 180,
		"center": Vector2(68.0, 66.0),
		"radius": 34.0,
		"sail_pos": Vector2(53.5, 53.5),
		"npc_id": "villager_linglan",
		"species": ["RazorClam", "SeaUrchin", "PearlOyster", "LuminousSquid"],
		"desc": "蒸汽袅袅的天然海景温泉竹岛，泡温泉回满状态并享 8h 元气加成，隐居着铃兰婆婆。",
	},
	"south_coral": {
		"name": "南侧珊瑚渔湾",
		"cost": 240,
		"center": Vector2(24.0, -72.0),
		"radius": 34.0,
		"sail_pos": Vector2(19.5, -57.5),
		"npc_id": "",
		"species": ["SeaUrchin", "LuminousSquid", "PearlOyster"],
		"desc": "温暖清澈的南珊瑚环礁，夜幕下盛产夜光鱿与珍珠生蚝。",
	},
	"west_mist": {
		"name": "西侧迷雾渔礁",
		"cost": 420,
		"center": Vector2(-68.0, -28.0),
		"radius": 34.0,
		"sail_pos": Vector2(-53.0, -17.0),
		"npc_id": "villager_barton",
		"species": ["PearlOyster", "LuminousSquid", "GoldenTuna"],
		"desc": "神秘翡翠礁岛！退休船长「巴顿」守望于此，外海涌流汇聚深海金枪鱼群。",
	},
	"north_lighthouse": {
		"name": "北侧灯塔深海",
		"cost": 680,
		"center": Vector2(-22.0, 74.0),
		"radius": 34.0,
		"sail_pos": Vector2(-16.0, 58.5),
		"npc_id": "",
		"species": ["SeaBream", "PearlOyster", "GoldenTuna"],
		"desc": "守塔人海伯长守的北岛深水渔场，盛产高价金枪鱼与珍珠。",
	},
}

# 2.5D Oblique Projection Constants (shared by Terrain, Entities, Camera, and Mouse Picking)
const PPU: float = 28.0
const OBLIQUE_Y: float = 0.72
const ELEV_Y: float = 0.16


static func world_to_25d(wx: float, wy: float, wz: float) -> Vector2:
	var elev_px: float = maxf(0.0, wy) * PPU * ELEV_Y
	return Vector2(wx * PPU, -wz * PPU * OBLIQUE_Y - elev_px)


static func screen_world_to_xz(pos_25d: Vector2) -> Vector2:
	return Vector2(
		clampf(pos_25d.x / PPU, WORLD_MIN_X + 4.0, WORLD_MAX_X - 4.0),
		clampf(-pos_25d.y / (PPU * OBLIQUE_Y), WORLD_MIN_Z + 4.0, WORLD_MAX_Z - 4.0)
	)


static func screen_world_to_xz_elevated(pos_25d: Vector2) -> Vector2:
	var wx: float = clampf(pos_25d.x / PPU, WORLD_MIN_X + 4.0, WORLD_MAX_X - 4.0)
	var wz: float = clampf(-pos_25d.y / (PPU * OBLIQUE_Y), WORLD_MIN_Z + 4.0, WORLD_MAX_Z - 4.0)
	for _i in range(4):
		var h: float = maxf(0.0, sample_height(wx, wz))
		var elev_px: float = h * PPU * ELEV_Y
		wz = clampf(-(pos_25d.y + elev_px) / (PPU * OBLIQUE_Y), WORLD_MIN_Z + 4.0, WORLD_MAX_Z - 4.0)
	return Vector2(wx, wz)


static func sample_height_grad(x: float, z: float) -> Vector2:
	const EPS: float = 0.45
	return Vector2(
		sample_height(x + EPS, z) - sample_height(x - EPS, z),
		sample_height(x, z + EPS) - sample_height(x, z - EPS)
	)


static func pseudo_noise(x: float, z: float) -> float:
	var n: float = sin(x * 0.17 + 1.1) * cos(z * 0.15 - 0.6)
	n += 0.5 * sin(x * 0.37 - z * 0.29 + 2.3)
	n += 0.25 * cos(x * 0.71 + z * 0.63)
	return n / 1.75


static func sample_height(x: float, z: float) -> float:
	var noise: float = pseudo_noise(x, z)
	var r: float = sqrt(x * x + z * z)
	var effective_radius: float = 38.5 + noise * 3.8
	var main_h: float = -2.6

	if r < effective_radius + 9.0:
		var t: float = clampf(1.0 - r / effective_radius, 0.0, 1.0)
		main_h = pow(t, 0.72) * 2.55 - 0.18
		if r >= effective_radius:
			var s: float = clampf((r - effective_radius) / 9.0, 0.0, 1.0)
			main_h = lerpf(-0.18, -2.6, s)
		else:
			main_h += noise * 0.22 * clampf(t * 2.0, 0.0, 1.0)

	var px_h: float = x - HIGHLAND_PEAK.x
	var pz_h: float = z - HIGHLAND_PEAK.y
	var pd_sq: float = px_h * px_h + pz_h * pz_h
	if pd_sq < 324.0:
		var pd: float = sqrt(pd_sq)
		var pt: float = clampf(1.0 - pd / 18.0, 0.0, 1.0)
		var ridge: float = smoothstep(0.0, 1.0, pt) * 4.2
		if pd < 4.5:
			ridge = minf(ridge, 3.85)
		main_h = maxf(main_h, ridge + 1.0 + noise * 0.15)
		if pd < 11.0 and main_h < 3.6:
			main_h += pt * 1.1

	var bar_h: float = -2.6
	if x > 28.0 and x < 68.0:
		var u: float = clampf((x - 32.0) / 30.0, 0.0, 1.0)
		var curve_z: float = sin(u * PI) * 3.2
		var dz: float = absf(z - curve_z)
		var half_w: float = 4.6 + sin(u * PI * 2.0) * 0.5
		if dz < half_w + 4.0:
			var cross: float = clampf(1.0 - dz / (half_w + 4.0), 0.0, 1.0)
			bar_h = lerpf(-2.4, -0.42 + noise * 0.06, smoothstep(0.0, 1.0, cross))

	var rx_d: float = x - REEF_CENTER.x
	var rz_d: float = z - REEF_CENTER.y
	var rd_sq: float = rx_d * rx_d + rz_d * rz_d
	var reef_h: float = -2.6
	if rd_sq < 441.0:
		var rd: float = sqrt(rd_sq)
		var reef_r: float = 13.0 + noise * 1.4
		if rd < reef_r + 6.0:
			if rd < reef_r:
				var rt: float = clampf(1.0 - rd / reef_r, 0.0, 1.0)
				reef_h = pow(rt, 0.65) * 2.15 - 0.12 + noise * 0.12
			else:
				var s2: float = clampf((rd - reef_r) / 6.0, 0.0, 1.0)
				reef_h = lerpf(-0.12, -2.6, s2)

	# North Lighthouse Atoll (organic craggy island with sandy landing cove on south rim)
	var nx_d: float = x - NORTH_ISLAND.x
	var nz_d: float = z - NORTH_ISLAND.y
	var nd_sq: float = nx_d * nx_d + nz_d * nz_d
	var north_h: float = -2.6
	if nd_sq < 729.0:
		var nd: float = sqrt(nd_sq)
		var n_ang: float = atan2(nz_d, nx_d)
		var north_r: float = 14.5 + noise * 1.5 + sin(n_ang * 3.0 + 0.6) * 1.9 + cos(n_ang * 2.0 - 0.5) * 1.3
		if nd < north_r + 6.5:
			if nd < north_r:
				var nt: float = clampf(1.0 - nd / north_r, 0.0, 1.0)
				north_h = pow(nt, 0.68) * 3.15 - 0.10 + noise * 0.14
				if z < 64.5:
					var cove_blend: float = clampf((64.5 - z) / 6.0, 0.0, 1.0)
					north_h = lerpf(north_h, minf(north_h, 0.72), cove_blend * 0.65)
			else:
				var sn: float = clampf((nd - north_r) / 6.5, 0.0, 1.0)
				north_h = lerpf(-0.10, -2.6, sn)

	# South Coral Atoll (organic ivory-sand palm reef island with crescent coves)
	var sx_d: float = x - SOUTH_ISLAND.x
	var sz_d: float = z - SOUTH_ISLAND.y
	var sd_sq: float = sx_d * sx_d + sz_d * sz_d
	var south_h: float = -2.6
	if sd_sq < 729.0:
		var sd: float = sqrt(sd_sq)
		var s_ang: float = atan2(sz_d, sx_d)
		var south_r: float = 14.2 + noise * 1.4 + sin(s_ang * 3.0 - 0.8) * 1.8 + cos(s_ang * 2.0 + 0.9) * 1.2
		if sd < south_r + 6.5:
			if sd < south_r:
				var st: float = clampf(1.0 - sd / south_r, 0.0, 1.0)
				south_h = pow(st, 0.62) * 1.95 - 0.10 + noise * 0.10
			else:
				var ss: float = clampf((sd - south_r) / 6.5, 0.0, 1.0)
				south_h = lerpf(-0.10, -2.6, ss)

	# West Mist Atoll (5th island — emerald-sand offshore fishing sanctuary)
	var wx_d: float = x - WEST_ISLAND.x
	var wz_d: float = z - WEST_ISLAND.y
	var wd_sq: float = wx_d * wx_d + wz_d * wz_d
	var west_h: float = -2.6
	if wd_sq < 729.0:
		var wd: float = sqrt(wd_sq)
		var w_ang: float = atan2(wz_d, wx_d)
		var west_r: float = 14.6 + noise * 1.5 + sin(w_ang * 3.0 + 1.1) * 1.9 + cos(w_ang * 2.0 - 0.8) * 1.4
		if wd < west_r + 6.5:
			if wd < west_r:
				var wt: float = clampf(1.0 - wd / west_r, 0.0, 1.0)
				west_h = pow(wt, 0.65) * 2.35 - 0.10 + noise * 0.12
			else:
				var sw: float = clampf((wd - west_r) / 6.5, 0.0, 1.0)
				west_h = lerpf(-0.10, -2.6, sw)

	# Azure Spring Isle (6th island — bamboo hot spring sanctuary with gentle SW landing cove)
	var spx_d: float = x - SPRING_ISLAND.x
	var spz_d: float = z - SPRING_ISLAND.y
	var spd_sq: float = spx_d * spx_d + spz_d * spz_d
	var spring_h: float = -2.6
	if spd_sq < 841.0:
		var spd: float = sqrt(spd_sq)
		var sp_ang: float = atan2(spz_d, spx_d)
		var spring_r: float = 15.8 + noise * 1.4 + sin(sp_ang * 3.0 + 0.5) * 1.6 + cos(sp_ang * 2.0 - 0.7) * 1.1
		if spd < spring_r + 6.8:
			if spd < spring_r:
				var spt: float = clampf(1.0 - spd / spring_r, 0.0, 1.0)
				spring_h = pow(spt, 0.64) * 2.65 - 0.10 + noise * 0.10
				if x < 63.0 and z < 61.0:
					var sc_blend: float = clampf(((63.0 - x) + (61.0 - z)) / 10.0, 0.0, 1.0)
					spring_h = lerpf(spring_h, minf(spring_h, 0.68), sc_blend * 0.65)
			else:
				var sp_s: float = clampf((spd - spring_r) / 6.8, 0.0, 1.0)
				spring_h = lerpf(-0.10, -2.6, sp_s)

	return maxf(maxf(maxf(maxf(main_h, bar_h), reef_h), maxf(north_h, south_h)), maxf(west_h, spring_h))


static func sample_biome(x: float, z: float) -> String:
	var h: float = sample_height(x, z)
	var rd: float = Vector2(x, z).distance_to(REEF_CENTER)
	if rd < 13.5 and h >= -0.05:
		return "OuterReef"
	var nd: float = Vector2(x, z).distance_to(NORTH_ISLAND)
	if nd < 15.0 and h >= -0.05:
		return "NorthLighthouse"
	var sd: float = Vector2(x, z).distance_to(SOUTH_ISLAND)
	if sd < 14.5 and h >= -0.05:
		return "SouthCoralAtoll"
	var wd: float = Vector2(x, z).distance_to(WEST_ISLAND)
	if wd < 15.5 and h >= -0.05:
		return "WestMistReef"
	var pd: float = Vector2(x, z).distance_to(SPRING_ISLAND)
	if pd < 16.5 and h >= -0.05:
		return "AzureSpringIsle"
	var u: float = clampf((x - 32.0) / 30.0, 0.0, 1.0)
	if x > 33.0 and x < 63.0 and absf(z - sin(u * PI) * 3.2) < 6.0 and h > -0.75 and h < 0.35:
		return "Sandbar"
	if h < -0.55:
		return "DeepWater"
	if h < 0.45:
		return "Intertidal"
	if h < 1.05:
		return "Beach"
	if h < 2.00:
		return "PalmGrove"
	if h < 3.05:
		return "Jungle"
	return "VolcanicHighland"


static func smooth_biome_color(x: float, z: float, h: float) -> Color:
	var g: float = pseudo_noise(x * 1.9, z * 1.9) * 0.030 + pseudo_noise(x * 5.2 + 11.0, z * 5.2 - 7.0) * 0.016
	var sand_wet: Color = Color(0.76, 0.67, 0.46)
	var beach: Color = Color(0.95, 0.87, 0.63)
	var grass: Color = Color(0.49, 0.72, 0.32)
	var jungle: Color = Color(0.24, 0.50, 0.24)
	var highland: Color = Color(0.46, 0.41, 0.36)
	var summit: Color = Color(0.33, 0.29, 0.27)

	var c: Color
	if h < 0.25:
		c = sand_wet
	elif h < 0.74:
		c = sand_wet.lerp(beach, smoothstep(0.10, 0.62, h))
	elif h < 1.18:
		c = beach.lerp(grass, smoothstep(0.74, 1.18, h))
	elif h < 2.28:
		c = grass.lerp(jungle, smoothstep(1.48, 2.28, h))
	elif h < 3.30:
		c = jungle.lerp(highland, smoothstep(2.38, 3.26, h))
	else:
		c = highland.lerp(summit, smoothstep(3.55, 4.80, h))

	var rd: float = Vector2(x, z).distance_to(REEF_CENTER)
	if rd < 14.5 and h >= -0.25:
		var rm: float = clampf(1.0 - (rd - 7.5) / 7.0, 0.0, 1.0) * 0.72
		var reef_col: Color = Color(0.62, 0.56, 0.45).lerp(Color(0.40, 0.43, 0.38), clampf((h - 0.15) / 1.1, 0.0, 1.0))
		c = c.lerp(reef_col, rm)

	# North Lighthouse coastal slate-stone cliff tint
	var nd: float = Vector2(x, z).distance_to(NORTH_ISLAND)
	if nd < 16.0 and h >= 0.45:
		var nm: float = clampf(1.0 - (nd - 4.0) / 12.0, 0.0, 1.0) * 0.78
		var slate_col: Color = Color(0.56, 0.58, 0.60).lerp(Color(0.36, 0.41, 0.46), clampf((h - 0.6) / 2.2, 0.0, 1.0))
		c = c.lerp(slate_col, nm * smoothstep(0.55, 1.35, h))

	# South Coral Atoll warm ivory-coral sand tint
	var sd: float = Vector2(x, z).distance_to(SOUTH_ISLAND)
	if sd < 15.5 and h >= -0.15 and h < 1.18:
		var sm: float = clampf(1.0 - (sd - 5.0) / 10.5, 0.0, 1.0) * 0.75
		c = c.lerp(Color(0.98, 0.91, 0.72), sm)

	# West Mist Atoll misty emerald-sand & sea-teal basalt tint
	var wd: float = Vector2(x, z).distance_to(WEST_ISLAND)
	if wd < 16.0 and h >= -0.15:
		var wm: float = clampf(1.0 - (wd - 5.0) / 11.0, 0.0, 1.0) * 0.68
		var mist_col: Color = Color(0.84, 0.90, 0.78).lerp(Color(0.24, 0.48, 0.42), clampf((h - 0.35) / 1.8, 0.0, 1.0))
		c = c.lerp(mist_col, wm)

	# Azure Spring Isle serene jade-bamboo & mist-stone tint
	var pd: float = Vector2(x, z).distance_to(SPRING_ISLAND)
	if pd < 17.5 and h >= -0.15:
		var pm: float = clampf(1.0 - (pd - 5.5) / 12.0, 0.0, 1.0) * 0.68
		var spring_col: Color = Color(0.86, 0.92, 0.80).lerp(Color(0.32, 0.62, 0.50), clampf((h - 0.30) / 1.9, 0.0, 1.0))
		c = c.lerp(spring_col, pm)

	return Color(
		clampf(c.r + g, 0.0, 1.0),
		clampf(c.g + g, 0.0, 1.0),
		clampf(c.b + g * 0.85, 0.0, 1.0),
		1.0
	)


static func get_sector_for_pos(x: float, z: float) -> String:
	var p: Vector2 = Vector2(x, z)
	if x >= 44.0 and absf(z) <= 18.0:
		return "east_reef"
	if p.length() <= 47.0:
		return "home_bay"
	for sid in ["east_reef", "spring_isle", "south_coral", "west_mist", "north_lighthouse"]:
		var sec: Dictionary = SEA_SECTORS[sid]
		if p.distance_to(sec["center"]) <= float(sec["radius"]):
			return sid
	var best_id: String = "east_reef"
	var best_d: float = 99999.0
	for sid in ["east_reef", "spring_isle", "south_coral", "west_mist", "north_lighthouse"]:
		var d: float = p.distance_to(SEA_SECTORS[sid]["center"])
		if d < best_d:
			best_d = d
			best_id = sid
	return best_id


static func is_walkable(x: float, z: float, tide_height: float) -> bool:
	if x < WORLD_MIN_X + 4.0 or x > WORLD_MAX_X - 4.0 or z < WORLD_MIN_Z + 4.0 or z > WORLD_MAX_Z - 4.0:
		return false
	return sample_height(x, z) >= tide_height - 0.44


static func is_sailable(x: float, z: float, tide_height: float) -> bool:
	if x < WORLD_MIN_X + 3.0 or x > WORLD_MAX_X - 3.0 or z < WORLD_MIN_Z + 3.0 or z > WORLD_MAX_Z - 3.0:
		return false
	return sample_height(x, z) <= tide_height + 0.35


static func is_open_sea_horizon(x: float, z: float) -> bool:
	return x <= -114.0 or x >= 100.5 or z <= -106.0 or z >= 110.0


static func find_nearby_shore(pos: Vector2, tide_height: float, max_dist: float = 5.8) -> Vector2:
	var dists: Array = [1.8, 2.8, 3.8, 4.8, max_dist]
	for d in dists:
		for i in range(16):
			var ang: float = (float(i) / 16.0) * TAU
			var cand: Vector2 = pos + Vector2(cos(ang), sin(ang)) * float(d)
			if cand.x < WORLD_MIN_X + 4.0 or cand.x > WORLD_MAX_X - 4.0 or cand.y < WORLD_MIN_Z + 4.0 or cand.y > WORLD_MAX_Z - 4.0:
				continue
			if sample_height(cand.x, cand.y) >= tide_height + 0.12:
				return cand
	return Vector2.INF
