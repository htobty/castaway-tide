class_name PitForageSystem
extends RefCounted

# ==============================================================================
# 《强哥的一生》赶海短剧核心引擎：
# 1. 三阶潮汐大坑（人工盘坑：抽水排干 -> 翻石清淤 -> 盲盒爆窝）
# 2. 东南码头估价师 & 三轮竞价打脸（势利鱼贩大金链 vs 豪爽拍卖商海味姐）
# ==============================================================================

const PIT_TIERS: Dictionary = {
	"mud_pit": {
		"name": "泥滩潮汐大坑",
		"req_pump": 0,
		"stages": 2,
		"tool_hint": "徒手水瓢即可盘干",
		"min_tide": 0.38,
		"loot_count": 3,
		"refill_h": 36.0,
		"jackpot_chance": 0.35,
		"bonus_chance": 0.10,
	},
	"reef_pit": {
		"name": "礁石深水盲盒坑",
		"req_pump": 1,
		"stages": 3,
		"tool_hint": "需「便携电动抽水泵」(商船75金)",
		"min_tide": 0.26,
		"loot_count": 4,
		"refill_h": 60.0,
		"jackpot_chance": 0.50,
		"bonus_chance": 0.25,
	},
	"wreck_pit": {
		"name": "沉船暗涌海王坑",
		"req_pump": 2,
		"stages": 3,
		"tool_hint": "需「柴油大功率抽水机」(商船260金)",
		"min_tide": 0.30,
		"loot_count": 5,
		"refill_h": 72.0,
		"jackpot_chance": 0.70,
		"bonus_chance": 0.45,
	},
}

# 5 处精确核验过的海岸潮汐大坑坐标（全部通过低潮可通行 + 避开所有节点/据点/潮池校验）
const PIT_DEFS: Array = [
	{"id": 1, "x": 15.5, "z": -30.0, "tier": "mud_pit", "sector": "home_bay", "label": "南滩泥洼大坑"},
	{"id": 2, "x": 33.8, "z": -2.5, "tier": "reef_pit", "sector": "home_bay", "label": "东湾礁石深坑"},
	{"id": 3, "x": 63.5, "z": -8.5, "tier": "reef_pit", "sector": "east_reef", "label": "沉船礁盘盲盒坑"},
	{"id": 4, "x": 52.5, "z": 65.0, "tier": "reef_pit", "sector": "spring_isle", "label": "温泉竹湾热流坑"},
	{"id": 5, "x": -52.5, "z": -23.5, "tier": "wreck_pit", "sector": "west_mist", "label": "西迷雾海王巨坑"},
]

const AUCTION_ELIGIBLE_ITEMS: Array = [
	"GoldenDragonLobster", "WildYellowCroaker", "KingCrab", "GiantOyster",
	"RedGrouper", "SunkenPorcelain", "AncientCoinBox", "GoldenTuna", "PearlOyster",
	"BluefinTuna", "GiantAbalone", "SnowCrab", "CoralTrout", "GiantGeoduck", "SeaCucumber",
]


static func build_initial_pits() -> Array:
	var out: Array = []
	for pd in PIT_DEFS:
		var tinfo: Dictionary = PIT_TIERS[String(pd["tier"])]
		var wx: float = float(pd["x"])
		var wz: float = float(pd["z"])
		out.append({
			"id": int(pd["id"]),
			"x": wx,
			"z": wz,
			"y": TerrainData.sample_height(wx, wz),
			"tier": String(pd["tier"]),
			"sector": String(pd["sector"]),
			"label": String(pd["label"]),
			"stages": int(tinfo["stages"]),
			"stage_done": 0,
			"water_pct": 1.0,
			"looted": false,
			"refill_after_h": 0.0,
		})
	return out


static func get_player_pump_tier(sim: IslandSimulation) -> int:
	if sim.has_equip("WaterPumpLv2"):
		return 2
	if sim.has_equip("WaterPumpLv1"):
		return 1
	return 0


static func is_pit_exposed(pit: Dictionary, sim: IslandSimulation) -> bool:
	if bool(pit.get("looted", false)):
		return false
	if not sim.is_sector_unlocked(String(pit.get("sector", "home_bay"))):
		return false
	var tinfo: Dictionary = PIT_TIERS.get(String(pit.get("tier", "mud_pit")), PIT_TIERS["mud_pit"])
	return sim.tide_height <= float(tinfo.get("min_tide", 0.25))


static func refresh_pits_on_high_tide(sim: IslandSimulation) -> void:
	if sim.tide_height < 0.22:
		return
	for pit in sim.tidal_pits:
		if bool(pit.get("looted", false)) and sim.total_hours >= float(pit.get("refill_after_h", 0.0)):
			pit["looted"] = false
			pit["stage_done"] = 0
			pit["water_pct"] = 1.0


static func pump_or_clear_pit(sim: IslandSimulation, pit_id: int) -> Dictionary:
	var pit: Dictionary = {}
	for p in sim.tidal_pits:
		if int(p["id"]) == pit_id:
			pit = p
			break
	if pit.is_empty():
		return {"ok": false, "msg": "未找到该潮汐大坑"}
	if not sim.is_sector_unlocked(String(pit["sector"])):
		return {"ok": false, "msg": "该海域尚未开拓"}
	if bool(pit["looted"]):
		var left_h: float = maxf(0.0, float(pit.get("refill_after_h", 0.0)) - sim.total_hours)
		var msg_e: String = "这个大坑刚盘空啦，海货要养一阵子（约 %d 小时后的涨潮再补满）" % int(ceil(left_h))
		sim.set_toast(msg_e, true)
		return {"ok": false, "msg": msg_e}
	var tier_id: String = String(pit["tier"])
	var tinfo: Dictionary = PIT_TIERS.get(tier_id, PIT_TIERS["mud_pit"])
	if sim.tide_height > float(tinfo["min_tide"]):
		var msg_t: String = "当前潮位太高，等退潮露出坑沿再来盘坑！"
		sim.set_toast(msg_t, true)
		return {"ok": false, "msg": msg_t}

	var req_p: int = int(tinfo["req_pump"])
	var have_p: int = get_player_pump_tier(sim)
	if have_p < req_p:
		var msg_p: String = "水坑太深！%s 才能抽干" % String(tinfo["tool_hint"])
		sim.set_toast(msg_p, true)
		return {"ok": false, "msg": msg_p}

	var total_stages: int = int(pit.get("stages", tinfo["stages"]))
	var done: int = int(pit.get("stage_done", 0)) + 1
	# Higher-tier pump drains faster on lower-tier pits!
	if have_p > req_p and done < total_stages:
		done = mini(total_stages, done + 1)
	pit["stage_done"] = done
	pit["water_pct"] = clampf(1.0 - float(done) / float(total_stages), 0.0, 1.0)
	sim.vitals["hyd"] = clampf(float(sim.vitals["hyd"]) - 2.0, 0.0, 100.0)
	sim.vitals["hun"] = clampf(float(sim.vitals["hun"]) - 2.0, 0.0, 100.0)

	if done < total_stages:
		var pct_rem: int = int(round(float(pit["water_pct"]) * 100.0))
		sim.emit_fx("splash", float(pit["x"]), float(pit["z"]), "", 0, "oar")
		var msg_s: String = "抽水盘坑中（%d/%d）！水位降至 %d%%，隐约看到坑底有货在动！" % [done, total_stages, pct_rem]
		sim.set_toast(msg_s, false)
		return {"ok": true, "finished": false, "water_pct": float(pit["water_pct"]), "msg": msg_s}

	# Final stage: BURST THE BLIND-BOX NEST (爆窝！)
	pit["looted"] = true
	pit["water_pct"] = 0.0
	pit["refill_after_h"] = sim.total_hours + float(tinfo.get("refill_h", 36.0))
	var is_first_ever: bool = (sim.pits_cleared == 0)
	sim.pits_cleared += 1
	sim.stats["harvested"] = int(sim.stats.get("harvested", 0)) + 1

	var drops: Array = _roll_pit_drops(sim, tier_id, is_first_ever)
	var summary_parts: Array = []
	var top_item: String = ""
	var top_price: int = -1
	for d in drops:
		var iid: String = String(d["item"])
		var qty: int = int(d["qty"])
		sim.add_item(iid, qty)
		if iid in ItemDatabase.SEAFOOD_CODEX_IDS:
			sim._record_seafood_catch(iid, qty, 2 if int(ItemDatabase.get_item(iid).get("rarity", 1)) >= 3 else 1)
		var idef: Dictionary = ItemDatabase.get_item(iid)
		var p_val: int = int(idef.get("price", 0))
		if p_val > top_price:
			top_price = p_val
			top_item = iid
		summary_parts.append("%s×%d" % [String(idef.get("name", iid)), qty])

	sim.reputation += 6 if tier_id == "mud_pit" else (12 if tier_id == "reef_pit" else 20)
	sim.vitals["san"] = clampf(float(sim.vitals["san"]) + 14.0, 0.0, 100.0)
	sim.emit_fx("discover", float(pit["x"]), float(pit["z"]), top_item, 1, "victory")
	var banner_msg: String = "大坑爆窝啦！捞出：%s！快拿去码头找大金链/海味姐竞价！" % "、".join(summary_parts)
	sim.log_event(banner_msg, false, true)
	sim.biome_banner_text = "盘坑爆窝 · %s！" % String(ItemDatabase.get_item(top_item).get("name", top_item))
	sim.biome_banner_sub = "、".join(summary_parts)
	sim.biome_banner_timer = 4.5
	return {
		"ok": true,
		"finished": true,
		"drops": drops,
		"top_item": top_item,
		"first_pit": is_first_ever,
		"msg": banner_msg,
	}


static func _roll_pit_drops(sim: IslandSimulation, tier_id: String, is_first_ever: bool) -> Array:
	# Unforgettable Day-1 short-drama hook: Qiang's very first pit ALWAYS bursts a Golden Dragon Lobster!
	if is_first_ever:
		return [
			{"item": "GoldenDragonLobster", "qty": 1},
			{"item": "BlueCrab", "qty": 2},
			{"item": "CatEyeSnail", "qty": 2},
		]
	var season: String = CalendarFestivalSystem.get_season_id(sim.day)
	var luck: float = (0.18 if sim.has_buff("forage_luck") else 0.0) + (0.15 if sim.has_buff("hot_spring") else 0.0) + (0.10 if sim.has_equip("TideRake") else 0.0)
	var out: Array = []

	var king_pool: Array = []
	match tier_id:
		"mud_pit":
			king_pool = ["GoldenDragonLobster", "KingCrab", "ReefOctopus", "CatEyeSnail"]
		"reef_pit":
			king_pool = ["GoldenDragonLobster", "WildYellowCroaker", "KingCrab", "RedGrouper", "SunkenPorcelain"]
		_:
			king_pool = ["GoldenDragonLobster", "WildYellowCroaker", "GiantOyster", "SunkenPorcelain", "AncientCoinBox"]
	if season == "Summer":
		king_pool.append("GoldenDragonLobster")
	elif season == "Autumn":
		king_pool.append("KingCrab")
		king_pool.append("WildYellowCroaker")
	elif season == "Winter":
		king_pool.append("GiantOyster")
		king_pool.append("RedGrouper")
	elif season == "Spring":
		king_pool.append("CatEyeSnail")

	var tinfo: Dictionary = PIT_TIERS.get(tier_id, PIT_TIERS["mud_pit"])
	var common_pool: Array = ["RazorClam", "BlueCrab", "CatEyeSnail", "ReefOctopus", "SeaUrchin"]
	var common_qty: int = 2 if tier_id == "mud_pit" else 3
	# Primary jackpot catch — NOT guaranteed any more (盲盒有空窝，才有惊喜)
	if sim._rng.randf() < float(tinfo.get("jackpot_chance", 0.4)) + luck * 0.5:
		var jackpot: String = String(king_pool[sim._rng.randi() % king_pool.size()])
		out.append({"item": jackpot, "qty": 1})
	else:
		common_qty += 1
		out.append({"item": "RazorClam", "qty": 2})

	# Secondary seasonal shellfish & crab bundle
	var second: String = String(common_pool[sim._rng.randi() % common_pool.size()])
	out.append({"item": second, "qty": common_qty})

	# Bonus blind-box antique or pearl on lucky/high-tier pits
	var bonus_chance: float = float(tinfo.get("bonus_chance", 0.1)) + luck
	if sim._rng.randf() < bonus_chance:
		var antique_pool: Array = ["PearlOyster", "SunkenPorcelain", "AncientCoinBox"]
		var bonus_item: String = String(antique_pool[sim._rng.randi() % antique_pool.size()])
		out.append({"item": bonus_item, "qty": 1})
	return out


# ==============================================================================
# 码头估价师 & 三轮竞价打脸短剧系统（大金链压价 vs 海味姐抬价）
# ==============================================================================

static func get_auctionable_items(sim: IslandSimulation) -> Array:
	var out: Array = []
	for iid in AUCTION_ELIGIBLE_ITEMS:
		var q: int = sim.count_item(String(iid))
		if q > 0:
			out.append(String(iid))
	return out


static func start_auction(sim: IslandSimulation, item_id: String = "") -> Dictionary:
	var chosen: String = item_id
	if chosen.is_empty():
		var avail: Array = get_auctionable_items(sim)
		if avail.is_empty():
			var msg_n: String = "行囊里暂无稀世海王或古董盲盒！先去退潮「盘大坑」捞一窝大货吧！"
			sim.set_toast(msg_n, true)
			return {"ok": false, "msg": msg_n}
		# Pick highest-value eligible treasure automatically
		var best_p: int = -1
		for aid in avail:
			var pv: int = int(ItemDatabase.get_item(String(aid)).get("price", 0))
			if pv > best_p:
				best_p = pv
				chosen = String(aid)
	if sim.count_item(chosen) <= 0:
		return {"ok": false, "msg": "背包中没有该珍品"}
	if sim.last_auction_day >= 0 and sim.day - sim.last_auction_day < 2:
		var wait_d: int = 2 - (sim.day - sim.last_auction_day)
		var msg_d: String = "码头海鲜拍卖隔日开市，请等 %d 天后再带海王来叫价吧！" % wait_d
		sim.set_toast(msg_d, true)
		return {"ok": false, "msg": msg_d}

	var idef: Dictionary = ItemDatabase.get_item(chosen)
	var iname: String = String(idef.get("name", chosen))
	var sat: float = get_auction_saturation(sim, chosen)
	var base_p: int = maxi(30, int(round(float(idef.get("price", 60)) * CalendarFestivalSystem.get_season_price_mult(chosen, sim.day) * sat)))
	var lowball: int = maxi(20, int(round(float(base_p) * 0.65)))
	sim.active_auction = {
		"item_id": chosen,
		"item_name": iname,
		"base_price": base_p,
		"round": 1,
		"max_rounds": 3,
		"current_bid": lowball,
		"used_moves": [],
		"jin_line": "嗤！强子，就这只「%s」也敢拿来码头献丑？表哥念亲戚情分，%d 金收了，爱卖不卖！" % [iname, lowball],
		"haiwei_line": "慢着！大金链别坑自家人！强哥，把货摆亮堂点，让大伙瞧瞧真成色！",
		"barrage": ["围观渔民：大金链又开始黑心压价了！", "阿浪：强哥别急，亮绝活打他脸！"] if sat >= 0.99 else ["围观渔民：这季已经第 %d 回见这货了，不稀罕咯……" % get_auction_repeat_count(sim, chosen), "海味姐：货是好货，就是最近太多了。"],
		"finished": false,
	}
	sim.pending_ui_action = "open_auction"
	return {"ok": true, "auction": sim.active_auction}


static func auction_tactic(sim: IslandSimulation, move_id: String) -> Dictionary:
	if sim.active_auction.is_empty() or bool(sim.active_auction.get("finished", false)):
		return {"ok": false, "msg": "当前没有进行中的码头竞价"}
	var auc: Dictionary = sim.active_auction
	var used: Array = auc.get("used_moves", [])
	if move_id in used:
		return {"ok": false, "msg": "这一招已经用过啦，换一招反击或落锤成交！"}
	var rnd: int = int(auc.get("round", 1))
	var max_r: int = int(auc.get("max_rounds", 3))
	if rnd > max_r:
		return {"ok": false, "msg": "三轮竞价已到顶峰，快点击成交落锤吧！"}

	var base_p: int = int(auc["base_price"])
	var cur_bid: int = int(auc["current_bid"])
	var iname: String = String(auc["item_name"])
	var mult_add: float = 0.42
	var rep_bonus: int = 3
	var jin_l: String = ""
	var hw_l: String = ""
	var brg: Array = auc.get("barrage", [])

	match move_id:
		"show_live":
			mult_add = 0.45
			cur_bid = maxi(cur_bid + int(round(base_p * mult_add)), int(round(base_p * 1.15)))
			jin_l = "哎哟喂！这「%s」活蹦乱跳分量这么沉？！……那、那我加到 %d 金总行了吧！" % [iname, cur_bid - 15]
			hw_l = "好成色！壳亮肉满，这种野生品相十天半月都难遇！我出 %d 金！" % cur_bid
			brg.append("码头游客：卧槽这品相绝了！活体金光闪闪！")
		"call_haiwei":
			mult_add = 0.52
			cur_bid = maxi(cur_bid + int(round(base_p * mult_add)), int(round(base_p * 1.30)))
			jin_l = "海味姐你存心跟我抢货是不是？！强子你别听她的，我再咬牙加点！"
			hw_l = "强哥讲究诚信、不掺假货！今天这只极品「%s」，海味楼直接叫价 %d 金！" % [iname, cur_bid]
			brg.append("阿木大叔：哈哈哈大金链脸都绿了！")
		"reveal_origin":
			mult_add = 0.38
			rep_bonus = 7
			cur_bid = maxi(cur_bid + int(round(base_p * mult_add)), int(round(base_p * 1.12)))
			jin_l = "啥？！大退潮深坑里亲手盘出来的野生货？！……好小子算你狠，这回表哥看走眼了！"
			hw_l = "纯野生盘坑头茬货！给强哥记一笔好口碑，我再抬一口到 %d 金！" % cur_bid
			brg.append("围观乡亲：强哥牛啊！盘大坑盘出黄金来！")
		_:
			return {"ok": false, "msg": "未知竞价策略"}

	# Cap around 1.8x base price (v5.1 rebalance — 打脸爽，但不再一夜暴富)
	cur_bid = mini(cur_bid, int(round(float(base_p) * 1.65)))
	used.append(move_id)
	auc["used_moves"] = used
	auc["current_bid"] = cur_bid
	auc["round"] = rnd + 1
	auc["jin_line"] = jin_l
	auc["haiwei_line"] = hw_l
	if brg.size() > 3:
		brg = brg.slice(brg.size() - 3)
	auc["barrage"] = brg
	sim.reputation += rep_bonus
	sim.emit_fx("coin", sim.player_pos.x, sim.player_pos.y, "", 0, "coin")
	return {"ok": true, "current_bid": cur_bid, "round": int(auc["round"]), "auction": auc}


static func accept_auction(sim: IslandSimulation) -> Dictionary:
	if sim.active_auction.is_empty():
		return {"ok": false, "msg": "当前无拍卖"}
	var auc: Dictionary = sim.active_auction
	var iid: String = String(auc["item_id"])
	var iname: String = String(auc["item_name"])
	var price: int = int(auc["current_bid"])
	var base_p: int = int(auc["base_price"])
	if sim.count_item(iid) <= 0:
		sim.active_auction = {}
		return {"ok": false, "msg": "背包中该物品已不存在"}

	sim.remove_item(iid, 1)
	sim.gold += price
	sim.auctions_won += 1
	sim.last_auction_day = sim.day
	var sk: String = _auction_season_key(sim, iid)
	sim.auction_sold_counts[sk] = int(sim.auction_sold_counts.get(sk, 0)) + 1
	var slapped_jin: bool = price >= int(round(float(base_p) * 1.35))
	var rep_gain: int = 12 if slapped_jin else 5
	sim.reputation += rep_gain
	# 人生价值只认"每季前三场"，避免刷拍卖把结局锁死成浮城大亨
	if _season_auction_total(sim) <= 3:
		sim.life_values["tycoon"] = int(sim.life_values.get("tycoon", 0)) + (4 if slapped_jin else 2)
	sim.vitals["san"] = clampf(float(sim.vitals["san"]) + (16.0 if slapped_jin else 8.0), 0.0, 100.0)
	if sim.villagers.has("villager_haiwei"):
		sim.villagers["villager_haiwei"]["pts"] = mini(200, int(sim.villagers["villager_haiwei"].get("pts", 0)) + 6)
	sim.active_auction = {}
	sim.emit_fx("discover", sim.player_pos.x, sim.player_pos.y, iid, 1, "victory")
	var msg: String = "成交落锤！「%s」高价拍出 +%d 金（声望 +%d）！大金链服气得直挠头！" % [iname, price, rep_gain] if slapped_jin else "成交落锤！「%s」售出 +%d 金（声望 +%d）！" % [iname, price, rep_gain]
	sim.log_event(msg, false, true)
	return {"ok": true, "earned": price, "slapped_jin": slapped_jin, "rep_gain": rep_gain, "msg": msg}


# ------------------------------------------------------------------------------
# v5.1 市场饱和：同一季节里反复拍卖同一种海王，乡亲们就不稀罕了（每次 -15%，最低 50%）
# ------------------------------------------------------------------------------
static func _auction_season_key(sim: IslandSimulation, item_id: String) -> String:
	var season_serial: int = int(floor(float(maxi(1, sim.day) - 1) / float(CalendarFestivalSystem.DAYS_PER_SEASON)))
	return "%d:%s" % [season_serial, item_id]


static func get_auction_repeat_count(sim: IslandSimulation, item_id: String) -> int:
	return int(sim.auction_sold_counts.get(_auction_season_key(sim, item_id), 0))


static func get_auction_saturation(sim: IslandSimulation, item_id: String) -> float:
	return maxf(0.35, 1.0 - 0.20 * float(get_auction_repeat_count(sim, item_id)))


static func is_auction_open_today(sim: IslandSimulation) -> bool:
	return sim.last_auction_day != sim.day


static func _season_auction_total(sim: IslandSimulation) -> int:
	var season_serial: int = int(floor(float(maxi(1, sim.day) - 1) / float(CalendarFestivalSystem.DAYS_PER_SEASON)))
	var prefix: String = "%d:" % season_serial
	var tot: int = 0
	for k in sim.auction_sold_counts.keys():
		if String(k).begins_with(prefix):
			tot += int(sim.auction_sold_counts[k])
	return tot
