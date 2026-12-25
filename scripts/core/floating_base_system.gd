class_name FloatingBaseSystem
extends RefCounted

# ==============================================================================
# 《强哥的一生》疯狂水世界「水上浮城」建造 + Lv.1~Lv.6 渔船进化 + 深海涡流引擎
# ==============================================================================

const FLOATING_BUILDING_TYPES: Array = [
	"FloatingDeck",
	"DriftNetWall",
	"AquacultureCage",
	"SeafoodFactory",
	"DesalinationTower",
	"LivestreamBooth",
]

const BOAT_TIERS: Dictionary = {
	1: {
		"tier": 1,
		"name": "远航木筏 (Lv.1)",
		"short": "木筏 Lv.1",
		"speed": 10.2,
		"power": 0,
		"sprite": "raft_sailing",
		"desc": "浅海与近岸赶海起步之舟",
	},
	2: {
		"tier": 2,
		"name": "双帆渔船 (Lv.2)",
		"short": "双帆船 Lv.2",
		"speed": 13.0,
		"power": 12,
		"sprite": "fishing_sloop",
		"desc": "航速 13.0m/s · 闯外海深水渔场",
	},
	3: {
		"tier": 3,
		"name": "柴油渔船 (Lv.3)",
		"short": "柴油船 Lv.3",
		"speed": 15.5,
		"power": 24,
		"sprite": "boat_lv3_diesel",
		"desc": "航速 15.5m/s · 解锁东海深渊涡流 · 黄金船灯",
	},
	4: {
		"tier": 4,
		"name": "远洋拖网船 (Lv.4)",
		"short": "拖网船 Lv.4",
		"speed": 17.5,
		"power": 42,
		"sprite": "boat_lv4_trawler",
		"desc": "航速 17.5m/s · 解锁西渊暗流 · 远洋捕捞丰收",
	},
	5: {
		"tier": 5,
		"name": "深海母船 (Lv.5)",
		"short": "深海母船 Lv.5",
		"speed": 19.5,
		"power": 62,
		"sprite": "boat_lv5_mothership",
		"desc": "航速 19.5m/s · 闯北渊龙涡 · 全海王爆率大涨",
	},
	6: {
		"tier": 6,
		"name": "十年灯塔旗舰 (Lv.6)",
		"short": "灯塔旗舰 Lv.6",
		"speed": 21.5,
		"power": 90,
		"sprite": "boat_lv6_flagship",
		"desc": "极速 21.5m/s · 移动海上灯塔光柱 · 群岛传世旗舰",
	},
}

const VORTEX_DEFS: Array = [
	{
		"id": "vortex_east",
		"name": "东海深渊涡流",
		"x": 45.0,
		"z": -24.0,
		"req_boat": 3,
		"sector": "home_bay",
		"drops": ["BluefinTuna", "GiantAbalone", "MantisShrimp", "SunkenPorcelain"],
	},
	{
		"id": "vortex_west",
		"name": "西渊翡翠暗流",
		"x": -42.0,
		"z": -26.0,
		"req_boat": 4,
		"sector": "home_bay",
		"drops": ["SnowCrab", "SeaCucumber", "SilverPomfret", "AncientCoinBox"],
	},
	{
		"id": "vortex_north",
		"name": "北极深海龙涡",
		"x": -6.0,
		"z": 44.0,
		"req_boat": 5,
		"sector": "home_bay",
		"drops": ["CoralTrout", "GiantGeoduck", "BluefinTuna", "GoldenDragonLobster"],
	},
]

const DRIFT_NET_POOL: Array = [
	["Plank", 2],
	["ScrapMetal", 1],
	["Rope", 2],
	["PlasticBottle", 2],
	["BlueCrab", 2],
	["SunkenPorcelain", 1],
]


static func is_floating_building(btype: String) -> bool:
	return btype in FLOATING_BUILDING_TYPES


static func get_boat_info(tier: int) -> Dictionary:
	var t: int = clampi(tier, 1, 6)
	return BOAT_TIERS.get(t, BOAT_TIERS[1])


static func get_boat_speed(tier: int) -> float:
	return float(get_boat_info(tier).get("speed", 10.2))


static func get_boat_power(tier: int) -> int:
	return int(get_boat_info(tier).get("power", 0))


static func get_boat_sprite(tier: int) -> String:
	return String(get_boat_info(tier).get("sprite", "raft_sailing"))


static func is_valid_shallow_sea(wx: float, wz: float) -> bool:
	var h: float = TerrainData.sample_height(wx, wz)
	return h >= -2.15 and h <= -0.04


static func is_on_floating_deck(sim: IslandSimulation, wx: float, wz: float) -> bool:
	var p: Vector2 = Vector2(wx, wz)
	for b in sim.buildings:
		var bt: String = String(b.get("type", ""))
		if bt in FLOATING_BUILDING_TYPES:
			var rad: float = 2.85 if bt == "FloatingDeck" else 2.35
			if Vector2(float(b["x"]), float(b["z"])).distance_to(p) <= rad:
				return true
	return false


static func has_livestream_booth(sim: IslandSimulation) -> bool:
	for b in sim.buildings:
		if String(b.get("type", "")) == "LivestreamBooth" and float(b.get("dur", 0.0)) > 0.0:
			return true
	return false


static func get_floating_sell_bonus(sim: IslandSimulation) -> float:
	return 0.20 if has_livestream_booth(sim) else 0.0


static func count_floating_buildings(sim: IslandSimulation) -> int:
	var cnt: int = 0
	for b in sim.buildings:
		if is_floating_building(String(b.get("type", ""))):
			cnt += 1
	return cnt


static func build_initial_vortexes() -> Array:
	var out: Array = []
	for vd in VORTEX_DEFS:
		out.append({
			"id": String(vd["id"]),
			"name": String(vd["name"]),
			"x": float(vd["x"]),
			"z": float(vd["z"]),
			"req_boat": int(vd["req_boat"]),
			"ready": true,
			"respawn_h": 0.0,
		})
	return out


static func refresh_vortexes(sim: IslandSimulation) -> void:
	for vx in sim.vortex_spots:
		if not bool(vx.get("ready", true)) and sim.total_hours >= float(vx.get("respawn_h", 0.0)):
			vx["ready"] = true


static func _has_nearby_desalination(sim: IslandSimulation, bx: float, bz: float) -> bool:
	var pos: Vector2 = Vector2(bx, bz)
	for b in sim.buildings:
		if String(b.get("type", "")) == "DesalinationTower" and float(b.get("dur", 0.0)) > 0.0:
			if Vector2(float(b["x"]), float(b["z"])).distance_to(pos) <= 14.0:
				return true
	return false


static func tick_floating_buildings(sim: IslandSimulation, game_hours: float) -> void:
	if game_hours <= 0.0:
		return
	for b in sim.buildings:
		var bt: String = String(b.get("type", ""))
		if not is_floating_building(bt):
			continue
		match bt:
			"DriftNetWall":
				var stock: int = int(b.get("net_stock", 0))
				if stock < 3:
					var prog: float = float(b.get("net_prog", 0.0)) + game_hours / 8.0
					while prog >= 1.0 and stock < 3:
						prog -= 1.0
						stock += 1
					b["net_prog"] = prog
					b["net_stock"] = stock
			"AquacultureCage":
				var cage_item: String = String(b.get("cage_item", ""))
				var speed_mult: float = 1.25 if _has_nearby_desalination(sim, float(b["x"]), float(b["z"])) else 1.0
				var denom: float = 36.0 if not cage_item.is_empty() else 48.0
				var cprog: float = float(b.get("cage_prog", 0.0)) + (game_hours * speed_mult) / denom
				b["cage_prog"] = minf(1.0, cprog)
			"DesalinationTower":
				var w: float = float(b.get("water", 0.0))
				if w < 3.0:
					b["water"] = minf(3.0, w + game_hours / 8.0)
			"SeafoodFactory":
				var ready: int = int(b.get("proc_ready", 0))
				if ready < 3:
					var pprog: float = float(b.get("proc_prog", 0.0)) + game_hours / 16.0
					while pprog >= 1.0 and ready < 3:
						pprog -= 1.0
						ready += 1
					b["proc_prog"] = pprog
					b["proc_ready"] = ready


static func interact_floating_building(sim: IslandSimulation, b: Dictionary) -> Dictionary:
	var bt: String = String(b.get("type", ""))
	var bx: float = float(b["x"])
	var bz: float = float(b["z"])
	match bt:
		"FloatingDeck":
			var msg_d: String = "水上浮台宽阔稳固！可在周边浅海继续加建网墙、深海网箱与直播亭。"
			sim.set_toast(msg_d, false)
			return {"ok": true, "msg": msg_d}
		"DriftNetWall":
			var stock: int = int(b.get("net_stock", 0))
			if stock <= 0:
				var pct: int = int(round(float(b.get("net_prog", 0.0)) * 100.0))
				var msg_w: String = "漂流网墙拦货中（%d%%），满格后可一键收获漂流木板与珍稀盲盒！" % pct
				sim.set_toast(msg_w, false)
				return {"ok": false, "msg": msg_w}
			var got_names: Array = []
			for _i in range(stock):
				var pick: Array = DRIFT_NET_POOL[sim._rng.randi() % DRIFT_NET_POOL.size()]
				var iid: String = String(pick[0])
				var qty: int = int(pick[1])
				sim.add_item(iid, qty)
				if iid in ItemDatabase.SEAFOOD_CODEX_IDS:
					sim._record_seafood_catch(iid, qty, 1)
				got_names.append("%s×%d" % [String(ItemDatabase.get_item(iid).get("name", iid)), qty])
			b["net_stock"] = 0
			sim.stats["harvested"] = int(sim.stats.get("harvested", 0)) + stock
			sim.emit_fx("pickup", bx, bz, "Plank", stock, "pickup")
			var msg_n: String = "漂流网墙自动拦网大丰收：%s！" % "、".join(got_names)
			sim.set_toast(msg_n, false)
			return {"ok": true, "msg": msg_n, "count": stock}
		"AquacultureCage":
			var citem: String = String(b.get("cage_item", ""))
			var cprog: float = float(b.get("cage_prog", 0.0))
			if cprog >= 1.0:
				var out_item: String = citem if not citem.is_empty() else "BlueCrab"
				var out_qty: int = 3 if not citem.is_empty() else 1
				sim.add_item(out_item, out_qty)
				if out_item in ItemDatabase.SEAFOOD_CODEX_IDS:
					sim._record_seafood_catch(out_item, out_qty, 2)
				b["cage_prog"] = 0.0
				b["cage_item"] = ""
				sim.reputation += 4
				sim.emit_fx("discover", bx, bz, out_item, out_qty, "victory")
				var oname: String = String(ItemDatabase.get_item(out_item).get("name", out_item))
				var msg_h: String = "深海网箱满笼起网！收获养殖 %s×%d！" % [oname, out_qty]
				sim.set_toast(msg_h, false)
				return {"ok": true, "msg": msg_h, "item": out_item, "qty": out_qty}
			if citem.is_empty():
				# Auto-stock the highest value raw seafood in inventory
				var best_id: String = ""
				var best_p: int = -1
				for sid in ItemDatabase.SEAFOOD_CODEX_IDS:
					if sim.count_item(String(sid)) > 0:
						var p: int = int(ItemDatabase.get_item(String(sid)).get("price", 0))
						if p > best_p:
							best_p = p
							best_id = String(sid)
				if best_id.is_empty():
					var pct_idle: int = int(round(cprog * 100.0))
					var msg_no: String = "网箱空置中（自然聚鱼 %d%%）——带 1 只海鲜来按 [E] 即可放苗，36h 翻倍产 3 只！" % pct_idle
					sim.set_toast(msg_no, false)
					return {"ok": false, "msg": msg_no}
				sim.remove_item(best_id, 1)
				b["cage_item"] = best_id
				b["cage_prog"] = 0.0
				var bname: String = String(ItemDatabase.get_item(best_id).get("name", best_id))
				sim.emit_fx("splash", bx, bz, best_id, 1, "splash")
				var msg_st: String = "已投放「%s」苗种入网箱！36小时后可丰收 ×3（旁建淡化塔提速25%%）！" % bname
				sim.set_toast(msg_st, false)
				return {"ok": true, "msg": msg_st, "stocked": best_id}
			var pct_c: int = int(round(cprog * 100.0))
			var cname: String = String(ItemDatabase.get_item(citem).get("name", citem))
			var msg_p: String = "深海网箱正在培育「%s」（%d%%），成熟后将产出 ×3！" % [cname, pct_c]
			sim.set_toast(msg_p, false)
			return {"ok": false, "msg": msg_p}
		"SeafoodFactory":
			var ready: int = int(b.get("proc_ready", 0))
			if ready > 0:
				sim.add_item("SeafoodGiftBox", ready)
				b["proc_ready"] = 0
				sim.emit_fx("pickup", bx, bz, "SeafoodGiftBox", ready, "coin")
				var msg_pr: String = "海产加工坊出货！领取「豪华海味礼盒」×%d（单价125金）！" % ready
				sim.set_toast(msg_pr, false)
				return {"ok": true, "msg": msg_pr, "qty": ready}
			# Otherwise pack 2 raw seafood from inventory immediately into 1 SeafoodGiftBox!
			var raw_list: Array = []
			for sid in ItemDatabase.SEAFOOD_CODEX_IDS:
				var q: int = sim.count_item(String(sid))
				for _k in range(mini(q, 2 - raw_list.size())):
					raw_list.append(String(sid))
				if raw_list.size() >= 2:
					break
			if raw_list.size() >= 2:
				for r_id in raw_list:
					sim.remove_item(r_id, 1)
				sim.add_item("SeafoodGiftBox", 1)
				sim.reputation += 3
				sim.emit_fx("discover", bx, bz, "SeafoodGiftBox", 1, "coin")
				var msg_pk: String = "海产加工坊流水线运转！2份鲜货精装为「豪华海味礼盒×1」（售125金）！"
				sim.set_toast(msg_pk, false)
				return {"ok": true, "msg": msg_pk, "qty": 1}
			var pct_f: int = int(round(float(b.get("proc_prog", 0.0)) * 100.0))
			var msg_fn: String = "加工坊自动产箱中（%d%%）——带 2 份生海产来可当场封装「海味礼盒」！" % pct_f
			sim.set_toast(msg_fn, false)
			return {"ok": false, "msg": msg_fn}
		"DesalinationTower":
			var w: int = int(floor(float(b.get("water", 0.0))))
			if w <= 0:
				var pct_w: int = int(round(float(b.get("water", 0.0)) * 100.0))
				var msg_dw: String = "光伏淡化塔制水中（%d%%），同时为周围 14m 网箱提速 +25%%！" % pct_w
				sim.set_toast(msg_dw, false)
				return {"ok": false, "msg": msg_dw}
			b["water"] = maxf(0.0, float(b.get("water", 0.0)) - float(w))
			sim.add_item("FreshWaterBottle", w)
			sim.emit_fx("pickup", bx, bz, "FreshWaterBottle", w, "splash")
			var msg_dg: String = "光伏淡化塔接满清甜淡水瓶 ×%d！" % w
			sim.set_toast(msg_dg, false)
			return {"ok": true, "msg": msg_dg, "qty": w}
		"LivestreamBooth":
			var cd: float = float(b.get("cd_until", 0.0))
			if sim.total_hours < cd:
				var rem: int = maxi(1, int(ceil(cd - sim.total_hours)))
				var msg_lc: String = "海景直播间刚播完爆款带货（全海产售价永久+20%%），%d 小时后可再开播！" % rem
				sim.set_toast(msg_lc, false)
				return {"ok": false, "msg": msg_lc}
			b["cd_until"] = sim.total_hours + 18.0
			var tip_gold: int = 60 + mini(80, int(sim.reputation / 4))
			sim.gold += tip_gold
			sim.reputation += 8
			sim.life_values["tycoon"] = int(sim.life_values.get("tycoon", 0)) + 5
			sim.vitals["san"] = clampf(float(sim.vitals["san"]) + 10.0, 0.0, 100.0)
			sim.emit_fx("coin", bx, bz, "", 0, "coin")
			var msg_lv: String = "海景直播开播爆火！收获打赏 +%d 金、声望 +8（全海产售价+20%%生效中）！" % tip_gold
			sim.log_event(msg_lv, false, true)
			return {"ok": true, "msg": msg_lv, "gold": tip_gold}
	return {"ok": false, "msg": "未知浮城设施"}


static func dive_vortex(sim: IslandSimulation, vortex_id: String) -> Dictionary:
	var vx: Dictionary = {}
	for v in sim.vortex_spots:
		if String(v["id"]) == vortex_id:
			vx = v
			break
	if vx.is_empty():
		return {"ok": false, "msg": "未找到深海涡流"}
	if not sim.in_raft:
		var msg_b: String = "需先登船航行至涡流海域才能深潜打捞！"
		sim.set_toast(msg_b, true)
		return {"ok": false, "msg": msg_b}
	var req_b: int = int(vx.get("req_boat", 3))
	if sim.boat_tier < req_b:
		var bname: String = String(get_boat_info(req_b).get("name", "高级渔船"))
		var msg_r: String = "涡流暗涌汹涌！需先升级至「%s」才可安全下网打捞！" % bname
		sim.set_toast(msg_r, true)
		return {"ok": false, "msg": msg_r}
	if not bool(vx.get("ready", true)):
		var msg_cd: String = "这处深海涡流刚捞空，18 小时后随深海寒流再度涌现！"
		sim.set_toast(msg_cd, false)
		return {"ok": false, "msg": msg_cd}

	var def_drops: Array = ["BluefinTuna", "GiantAbalone"]
	for vd in VORTEX_DEFS:
		if String(vd["id"]) == vortex_id:
			def_drops = vd["drops"]
			break

	vx["ready"] = false
	vx["respawn_h"] = sim.total_hours + 18.0
	var primary: String = String(def_drops[sim._rng.randi() % def_drops.size()])
	var secondary: String = String(def_drops[(sim._rng.randi() + 1) % def_drops.size()])
	var bonus_qty: int = 2 if sim.boat_tier >= 5 else 1
	sim.add_item(primary, bonus_qty)
	sim.add_item(secondary, 1)
	if primary in ItemDatabase.SEAFOOD_CODEX_IDS:
		sim._record_seafood_catch(primary, bonus_qty, 3)
	if secondary in ItemDatabase.SEAFOOD_CODEX_IDS:
		sim._record_seafood_catch(secondary, 1, 2)
	sim.reputation += 15
	sim.vitals["san"] = clampf(float(sim.vitals["san"]) + 12.0, 0.0, 100.0)
	sim.emit_fx("discover", float(vx["x"]), float(vx["z"]), primary, bonus_qty, "victory")
	var p_name: String = String(ItemDatabase.get_item(primary).get("name", primary))
	var s_name: String = String(ItemDatabase.get_item(secondary).get("name", secondary))
	var msg: String = "深海涡流满载而归！捞获传说级「%s×%d」与「%s×1」（声望+15）！" % [p_name, bonus_qty, s_name]
	sim.log_event(msg, false, true)
	sim.biome_banner_text = "深海涡流爆获 · %s！" % p_name
	sim.biome_banner_sub = "%s×%d · %s×1" % [p_name, bonus_qty, s_name]
	sim.biome_banner_timer = 4.2
	return {"ok": true, "primary": primary, "secondary": secondary, "qty": bonus_qty, "msg": msg}
