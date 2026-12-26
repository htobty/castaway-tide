class_name RomanceFamilySystem
extends RefCounted

# ==============================================================================
# 《强哥的一生》10♥ 恋爱、定情、海岛求婚婚礼与伴侣日常引擎
# ==============================================================================

const ROMANCEABLE_IDS: Array = [
	"villager_lan",
	"villager_xiyue",
	"villager_xiaoyu",
]

const SPOUSE_MORNING_GIFTS: Dictionary = {
	"villager_lan": {
		"item": "SeafoodFeast",
		"qty": 1,
		"gold": 25,
		"line": "小岚早起炖好了一锅海鲜大餐塞进你包里：『强哥，出海归来记得趁热吃哦！』",
	},
	"villager_xiyue": {
		"item": "PearlOyster",
		"qty": 1,
		"gold": 35,
		"line": "汐月替你整理好海图，递来一颗晨潮珍珠生蚝：『今天风向极好，愿你一路满载！』",
	},
	"villager_xiaoyu": {
		"item": "UniBowl",
		"qty": 1,
		"gold": 45,
		"line": "小渔剪完昨晚的赶海爆款短视频，顺手递来海胆盖饭与分红：『强哥，粉丝都夸你帅！』",
	},
}


static func build_initial_state() -> Dictionary:
	return {
		"dating_ids": [],
		"engaged_id": "",
		"spouse_id": "",
		"wedding_day": 0,
		"last_spouse_day": 0,
	}


static func is_romanceable(vid: String) -> bool:
	return vid in ROMANCEABLE_IDS


static func is_dating(sim: IslandSimulation, vid: String) -> bool:
	var dating: Array = sim.romance_state.get("dating_ids", [])
	return vid in dating


static func get_relationship_label(sim: IslandSimulation, vid: String) -> String:
	var rs: Dictionary = sim.romance_state
	if String(rs.get("spouse_id", "")) == vid:
		return "海岛伴侣 ♥"
	if String(rs.get("engaged_id", "")) == vid:
		return "已定婚约 ♥"
	if vid in rs.get("dating_ids", []):
		return "热恋中 ♥"
	var pts: int = int(sim.villagers.get(vid, {}).get("pts", 0))
	var hearts: int = VillagerDatabase.get_hearts(pts)
	if hearts >= 6:
		return "至交好友"
	if hearts >= 3:
		return "熟络乡亲"
	return "初识岛民"


static func give_pearl_brooch(sim: IslandSimulation, vid: String) -> Dictionary:
	if not is_romanceable(vid):
		var msg_nr: String = "这位乡亲是你的挚友长辈，暂不可赠送定情珍珠贝哦。"
		sim.set_toast(msg_nr, true)
		return {"ok": false, "msg": msg_nr}
	if not sim.villagers.has(vid):
		return {"ok": false, "msg": "未找到该岛民"}
	var vdef: Dictionary = VillagerDatabase.get_villager(vid)
	var vname: String = String(vdef.get("name", vid))
	var rs: Dictionary = sim.romance_state
	if String(rs.get("spouse_id", "")) == vid or String(rs.get("engaged_id", "")) == vid or is_dating(sim, vid):
		var msg_dup: String = "你与 %s 早已心意相通啦！" % vname
		sim.set_toast(msg_dup, false)
		return {"ok": false, "msg": msg_dup}
	var hearts: int = VillagerDatabase.get_hearts(int(sim.villagers[vid].get("pts", 0)))
	if hearts < 6:
		var msg_h: String = "需先与 %s 达到 6♥（当前 %d♥）才可赠送「定情珍珠贝」表白！" % [vname, hearts]
		sim.set_toast(msg_h, true)
		return {"ok": false, "msg": msg_h}
	if sim.day < 22:
		var msg_t: String = "%s 还在悄悄观察你——日子还长，等夏天的海风再吹一阵吧（第1年夏季第8日后）" % vname
		sim.set_toast(msg_t, true)
		return {"ok": false, "msg": msg_t}
	if sim.count_item("PearlBrooch") <= 0:
		var msg_i: String = "背包中还没有「定情珍珠贝」——请先去海鸥商船购买（180金）！"
		sim.set_toast(msg_i, true)
		return {"ok": false, "msg": msg_i}

	sim.remove_item("PearlBrooch", 1)
	var dating: Array = rs.get("dating_ids", [])
	if not (vid in dating):
		dating.append(vid)
		rs["dating_since"] = sim.day
	rs["dating_ids"] = dating
	var max_pts: int = VillagerDatabase.MAX_HEARTS * VillagerDatabase.HEART_PTS_PER_HEART
	sim.villagers[vid]["pts"] = mini(max_pts, int(sim.villagers[vid].get("pts", 0)) + 15)
	sim.life_values["warmth"] = int(sim.life_values.get("warmth", 0)) + 15
	sim.vitals["san"] = clampf(float(sim.vitals["san"]) + 20.0, 0.0, 100.0)
	sim.unlock_album_entry("first_love")
	sim.emit_fx("discover", sim.player_pos.x, sim.player_pos.y, "PearlBrooch", 1, "chime")
	var msg: String = "表白成功！%s 害羞收下「定情珍珠贝」，两人正式确定恋人关系！（温情+15）" % vname
	sim.log_event(msg, false, true)
	return {"ok": true, "msg": msg}


static func propose_marriage(sim: IslandSimulation, vid: String) -> Dictionary:
	if not is_romanceable(vid):
		return {"ok": false, "msg": "无法向该角色求婚"}
	var rs: Dictionary = sim.romance_state
	if not String(rs.get("spouse_id", "")).is_empty():
		var msg_m: String = "强哥已经成家啦，好好珍惜身边的伴侣吧！"
		sim.set_toast(msg_m, true)
		return {"ok": false, "msg": msg_m}
	if not String(rs.get("engaged_id", "")).is_empty():
		var msg_e: String = "你已定下海岛婚约，正筹备盛大婚礼呢！"
		sim.set_toast(msg_e, false)
		return {"ok": false, "msg": msg_e}
	var vdef: Dictionary = VillagerDatabase.get_villager(vid)
	var vname: String = String(vdef.get("name", vid))
	if not is_dating(sim, vid):
		var msg_d: String = "请先在 6♥ 时赠送「定情珍珠贝」与 %s 确立恋爱关系！" % vname
		sim.set_toast(msg_d, true)
		return {"ok": false, "msg": msg_d}
	var hearts: int = VillagerDatabase.get_hearts(int(sim.villagers[vid].get("pts", 0)))
	if hearts < 10:
		var msg_h: String = "需先与 %s 达到满心 10♥（当前 %d♥）才可献上潮汐誓约戒求婚！" % [vname, hearts]
		sim.set_toast(msg_h, true)
		return {"ok": false, "msg": msg_h}
	if CalendarFestivalSystem.get_year(sim.day) < 2:
		var msg_y: String = "婚姻是一辈子的事。和 %s 再多相处些日子吧——第2年春天再谈婚论嫁" % vname
		sim.set_toast(msg_y, true)
		return {"ok": false, "msg": msg_y}
	if int(rs.get("dating_since", sim.day)) > sim.day - 21:
		var msg_ds: String = "你们才刚确定关系不久，再处一段时间（恋爱满 21 天）再求婚吧"
		sim.set_toast(msg_ds, true)
		return {"ok": false, "msg": msg_ds}
	if not sim.has_building("TimberHut"):
		var msg_hut: String = "先为未来的小家建一座遮风挡雨的「抗风木屋」再来求婚吧！"
		sim.set_toast(msg_hut, true)
		return {"ok": false, "msg": msg_hut}
	if sim.count_item("TideVowRing") <= 0:
		var msg_r: String = "需要「潮汐誓约戒」才能求婚——请先在海鸥商船定制（480金）！"
		sim.set_toast(msg_r, true)
		return {"ok": false, "msg": msg_r}

	sim.remove_item("TideVowRing", 1)
	rs["engaged_id"] = vid
	rs["wedding_day"] = sim.day + 3
	sim.add_item("WeddingCake", 1)
	sim.life_values["warmth"] = int(sim.life_values.get("warmth", 0)) + 20
	sim.vitals["san"] = 100.0
	sim.emit_fx("discover", sim.player_pos.x, sim.player_pos.y, "TideVowRing", 1, "victory")
	var msg: String = "求婚成功！%s 含泪点头答应——3 天后（或随时点『举办海岛婚礼』）全村共庆大喜！" % vname
	sim.log_event(msg, false, true)
	return {"ok": true, "wedding_day": int(rs["wedding_day"]), "msg": msg}


static func hold_wedding(sim: IslandSimulation, force_now: bool = false) -> Dictionary:
	var rs: Dictionary = sim.romance_state
	var eid: String = String(rs.get("engaged_id", ""))
	if eid.is_empty():
		return {"ok": false, "msg": "目前尚未订婚"}
	var wday: int = int(rs.get("wedding_day", sim.day))
	if not force_now and sim.day < wday:
		var msg_w: String = "海岛婚礼定于第 %d 天举行，也可在岛民页点击『立刻举办海岛婚礼』！" % wday
		sim.set_toast(msg_w, false)
		return {"ok": false, "msg": msg_w}

	var vdef: Dictionary = VillagerDatabase.get_villager(eid)
	var vname: String = String(vdef.get("name", eid))
	rs["spouse_id"] = eid
	rs["engaged_id"] = ""
	rs["wedding_day"] = sim.day
	rs["last_spouse_day"] = sim.day
	var max_pts: int = VillagerDatabase.MAX_HEARTS * VillagerDatabase.HEART_PTS_PER_HEART
	for vid in sim.villagers.keys():
		sim.villagers[vid]["pts"] = mini(max_pts, int(sim.villagers[vid].get("pts", 0)) + 15)
	sim.gold += 200
	sim.reputation += 30
	sim.life_values["warmth"] = int(sim.life_values.get("warmth", 0)) + 30
	sim.vitals["san"] = 100.0
	sim.vitals["hp"] = 100.0
	sim.unlock_album_entry("island_wedding")
	sim.emit_fx("discover", sim.player_pos.x, sim.player_pos.y, "WeddingCake", 1, "victory")
	sim.biome_banner_text = "海岛大喜 · 强哥 & %s 百年好合！" % vname
	sim.biome_banner_sub = "全村 10 位乡亲齐贺 · 好感 +15 · 贺礼 +200 金"
	sim.biome_banner_timer = 5.5
	var msg: String = "海风见证百年好合！强哥与 %s 在老渔港举办盛大婚礼，全村乡亲献上贺礼 +200 金！" % vname
	sim.log_event(msg, false, true)
	return {"ok": true, "spouse_id": eid, "msg": msg}


static func on_new_day_spouse_routine(sim: IslandSimulation) -> void:
	var rs: Dictionary = sim.romance_state
	var eid: String = String(rs.get("engaged_id", ""))
	if not eid.is_empty() and sim.day >= int(rs.get("wedding_day", 99999)):
		hold_wedding(sim, true)
		return
	var sid: String = String(rs.get("spouse_id", ""))
	if sid.is_empty():
		return
	if int(rs.get("last_spouse_day", 0)) >= sim.day:
		return
	rs["last_spouse_day"] = sim.day
	var gdef: Dictionary = SPOUSE_MORNING_GIFTS.get(sid, SPOUSE_MORNING_GIFTS["villager_lan"])
	var gitem: String = String(gdef.get("item", "BerryTea"))
	var gqty: int = int(gdef.get("qty", 1))
	var ggold: int = int(gdef.get("gold", 25))
	sim.add_item(gitem, gqty)
	sim.gold += ggold
	sim.vitals["san"] = clampf(float(sim.vitals["san"]) + 10.0, 0.0, 100.0)
	# Spouse lovingly helps harvest 1 ready DriftNetWall or AquacultureCage on the floating base!
	var helped: bool = false
	for b in sim.buildings:
		var bt: String = String(b.get("type", ""))
		if bt == "DriftNetWall" and int(b.get("net_stock", 0)) > 0:
			FloatingBaseSystem.interact_floating_building(sim, b)
			helped = true
			break
		if bt == "AquacultureCage" and float(b.get("cage_prog", 0.0)) >= 1.0:
			FloatingBaseSystem.interact_floating_building(sim, b)
			helped = true
			break
	var extra: String = "（还顺手帮你收了水上浮城的网笼！）" if helped else ""
	sim.log_event("%s (+%d金)%s" % [String(gdef.get("line", "")), ggold, extra], false, false)
