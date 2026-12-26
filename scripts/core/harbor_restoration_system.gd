class_name HarborRestorationSystem
extends RefCounted

# ==============================================================================
# 《强哥的一生》老渔港六大复兴殿堂（星露谷式社区收集包 + 海神祈潮 + 十年终章解锁）
# ==============================================================================

# Verified dry central-east Home Bay terrace (h=1.62m, >=12.1m clear of all villagers, >=3.5m clear of nodes)
const HARBOR_SHRINE_POS: Vector2 = Vector2(14.5, -2.5)

const HALLS: Array = [
	{
		"id": "old_pier_monument",
		"name": "老码头石碑",
		"subtitle": "重修百年泊舟基石",
		"perk": "六岛一键瞬航永久免费",
		"reward_gold": 120,
		"slots": [
			{"item": "Plank", "qty": 4},
			{"item": "Rope", "qty": 3},
			{"item": "CatEyeSnail", "qty": 1},
		],
	},
	{
		"id": "seafood_market_hall",
		"name": "海风海鲜集市",
		"subtitle": "兴旺群岛鲜货商道",
		"perk": "全海产出售价格永久 +25%",
		"reward_gold": 160,
		"slots": [
			{"item": "BlueCrab", "qty": 2},
			{"item": "KingCrab", "qty": 1},
			{"item": "SeafoodGiftBox", "qty": 1},
		],
	},
	{
		"id": "keel_shipyard",
		"name": "龙骨大船坞",
		"subtitle": "复兴远洋造船工艺",
		"perk": "解锁 Lv.5 深海母船与 Lv.6 灯塔旗舰",
		"reward_gold": 200,
		"slots": [
			{"item": "ScrapMetal", "qty": 3},
			{"item": "Tarp", "qty": 2},
			{"item": "RedGrouper", "qty": 1},
		],
	},
	{
		"id": "tide_sea_shrine",
		"name": "潮汐海神祠",
		"subtitle": "虔敬风浪祈愿丰年",
		"perk": "开启海神祈潮（明日大退潮 / 荧光星潮夜）",
		"reward_gold": 180,
		"slots": [
			{"item": "PearlOyster", "qty": 1},
			{"item": "GiantAbalone", "qty": 1},
			{"item": "LuminousSquid", "qty": 1},
		],
	},
	{
		"id": "village_teahouse",
		"name": "乡亲议事茶楼",
		"subtitle": "渔村烟火共叙冷暖",
		"perk": "全岛民好感提升 +30% · 港口分红翻倍",
		"reward_gold": 180,
		"slots": [
			{"item": "BerryTea", "qty": 2},
			{"item": "CoconutSoup", "qty": 2},
			{"item": "GrilledCrab", "qty": 1},
		],
	},
	{
		"id": "decade_lighthouse",
		"name": "十年渔港主灯塔",
		"subtitle": "千帆归港的传世坐标",
		"perk": "开启《十年灯火大典》与五大人生终章",
		"reward_gold": 300,
		"slots": [
			{"item": "GoldenDragonLobster", "qty": 1},
			{"item": "BluefinTuna", "qty": 1},
			{"item": "SunkenPorcelain", "qty": 1},
		],
	},
]


# v5.1 十年节奏：殿堂按年份/季节逐座开放（第1年 1–2 座 → 第4年 6 座）
const HALL_OPEN_DAY: Dictionary = {
	"old_pier_monument": 1,
	"seafood_market_hall": 15,
	"keel_shipyard": 57,
	"tide_sea_shrine": 85,
	"village_teahouse": 113,
	"decade_lighthouse": 169,
}


static func get_hall_open_day(hall_id: String) -> int:
	return int(HALL_OPEN_DAY.get(hall_id, 1))


static func is_hall_open(sim: IslandSimulation, hall_id: String) -> bool:
	return sim.day >= get_hall_open_day(hall_id)


static func get_hall_open_text(hall_id: String) -> String:
	return "%s 开放" % CalendarFestivalSystem.format_date_compact(get_hall_open_day(hall_id))


static func build_initial_state() -> Dictionary:
	var st: Dictionary = {}
	for h in HALLS:
		st[String(h["id"])] = [false, false, false]
	return st


static func get_hall_def(hall_id: String) -> Dictionary:
	for h in HALLS:
		if String(h["id"]) == hall_id:
			return h
	return {}


static func is_hall_complete(sim: IslandSimulation, hall_id: String) -> bool:
	var arr: Array = sim.restoration_state.get(hall_id, [])
	if arr.size() < 3:
		return false
	for v in arr:
		if not bool(v):
			return false
	return true


static func get_completed_count(sim: IslandSimulation) -> int:
	var cnt: int = 0
	for h in HALLS:
		if is_hall_complete(sim, String(h["id"])):
			cnt += 1
	return cnt


static func get_total_slots_filled(sim: IslandSimulation) -> int:
	var cnt: int = 0
	for h in HALLS:
		var arr: Array = sim.restoration_state.get(String(h["id"]), [])
		for v in arr:
			if bool(v):
				cnt += 1
	return cnt


static func contribute_slot(sim: IslandSimulation, hall_id: String, slot_idx: int) -> Dictionary:
	var hdef: Dictionary = get_hall_def(hall_id)
	if hdef.is_empty():
		return {"ok": false, "msg": "未找到对应复兴殿堂"}
	var slots: Array = hdef.get("slots", [])
	if slot_idx < 0 or slot_idx >= slots.size():
		return {"ok": false, "msg": "无效供奉栏位"}
	if not sim.restoration_state.has(hall_id):
		sim.restoration_state[hall_id] = [false, false, false]
	var arr: Array = sim.restoration_state[hall_id]
	if bool(arr[slot_idx]):
		return {"ok": false, "msg": "该收集项已完成供奉！"}

	if not is_hall_open(sim, hall_id):
		var msg_o: String = "「%s」还在荒废中，乡亲们说要等到%s才凑得齐人手" % [String(hdef["name"]), CalendarFestivalSystem.format_date_compact(get_hall_open_day(hall_id))]
		sim.set_toast(msg_o, true)
		return {"ok": false, "msg": msg_o}
	var req: Dictionary = slots[slot_idx]
	var iid: String = String(req["item"])
	var qty: int = int(req["qty"])
	var iname: String = String(ItemDatabase.get_item(iid).get("name", iid))
	if sim.count_item(iid) < qty:
		var msg_l: String = "材料不足：需 %s ×%d（当前 %d）" % [iname, qty, sim.count_item(iid)]
		sim.set_toast(msg_l, true)
		return {"ok": false, "msg": msg_l}

	sim.remove_item(iid, qty)
	arr[slot_idx] = true
	sim.restoration_state[hall_id] = arr
	sim.reputation += 10
	sim.life_values["righteous"] = int(sim.life_values.get("righteous", 0)) + 6
	sim.vitals["san"] = clampf(float(sim.vitals["san"]) + 8.0, 0.0, 100.0)

	var hall_now_done: bool = is_hall_complete(sim, hall_id)
	if hall_now_done:
		var rg: int = int(hdef.get("reward_gold", 150))
		sim.gold += rg
		sim.reputation += 25
		sim.life_values["righteous"] = int(sim.life_values.get("righteous", 0)) + 15
		var done_cnt: int = get_completed_count(sim)
		if done_cnt >= 1:
			sim.unlock_album_entry("first_hall_restored")
		if done_cnt >= HALLS.size():
			sim.unlock_album_entry("harbor_fully_restored")
		sim.emit_fx("discover", HARBOR_SHRINE_POS.x, HARBOR_SHRINE_POS.y, iid, qty, "victory")
		sim.biome_banner_text = "殿堂复兴 · %s（%d/6）！" % [String(hdef["name"]), done_cnt]
		sim.biome_banner_sub = "解锁特权：%s · 奖励 +%d 金" % [String(hdef["perk"]), rg]
		sim.biome_banner_timer = 5.0
		var msg_done: String = "恭喜！「%s」全面复兴！特权【%s】已永久生效，奖励 +%d 金！" % [String(hdef["name"]), String(hdef["perk"]), rg]
		sim.log_event(msg_done, false, true)
		return {"ok": true, "hall_completed": true, "completed_count": done_cnt, "msg": msg_done}

	sim.emit_fx("pickup", HARBOR_SHRINE_POS.x, HARBOR_SHRINE_POS.y, iid, qty, "chime")
	var msg_ok: String = "已向「%s」献上 %s×%d（声望 +10）！" % [String(hdef["name"]), iname, qty]
	sim.set_toast(msg_ok, false)
	return {"ok": true, "hall_completed": false, "completed_count": get_completed_count(sim), "msg": msg_ok}


static func set_shrine_prayer(sim: IslandSimulation, mode: String) -> Dictionary:
	if not is_hall_complete(sim, "tide_sea_shrine"):
		var msg_lk: String = "需先复兴「潮汐海神祠」才能祈愿控潮！"
		sim.set_toast(msg_lk, true)
		return {"ok": false, "msg": msg_lk}
	if not (mode in ["low_tide", "star_tide", "none"]):
		return {"ok": false, "msg": "未知祈潮模式"}
	if mode == "low_tide" and sim.day - sim.shrine_low_tide_day < 7:
		var msg_cd: String = "海神刚显过灵，七日内不可再祈大退潮（还需 %d 天）" % (7 - (sim.day - sim.shrine_low_tide_day))
		sim.set_toast(msg_cd, true)
		return {"ok": false, "msg": msg_cd}
	sim.shrine_prayer = mode
	if mode == "low_tide":
		sim.shrine_low_tide_day = sim.day
		sim.tide_height = -0.35
		for p in sim.tidal_pits:
			p["looted"] = false
			p["stage_done"] = 0
			p["water_pct"] = 1.0
		sim.emit_fx("discover", HARBOR_SHRINE_POS.x, HARBOR_SHRINE_POS.y, "", 0, "echo")
		var msg_lt: String = "海神祈潮生效！海水瞬间退至大低潮，全岛潮汐大坑重新注满盲盒！"
		sim.log_event(msg_lt, false, true)
		return {"ok": true, "mode": mode, "msg": msg_lt}
	elif mode == "star_tide":
		sim.star_tide_unlocked = true
		sim.emit_fx("discover", HARBOR_SHRINE_POS.x, HARBOR_SHRINE_POS.y, "", 0, "chime")
		var msg_st: String = "海神星潮祈愿生效！荧光星潮永久点亮，今夜海湾流光溢彩！"
		sim.log_event(msg_st, false, true)
		return {"ok": true, "mode": mode, "msg": msg_st}
	return {"ok": true, "mode": "none", "msg": "已恢复自然潮汐节奏"}
