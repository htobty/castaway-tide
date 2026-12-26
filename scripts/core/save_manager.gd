class_name SaveManager
extends RefCounted

const DEFAULT_DIR: String = "user://saves"


static func _ensure_dir(base_dir: String) -> void:
	if not DirAccess.dir_exists_absolute(base_dir):
		DirAccess.make_dir_recursive_absolute(base_dir)


static func _slot_path(slot_id: int, base_dir: String) -> String:
	return base_dir.path_join("slot_%d.json" % slot_id)


static func _meta_path(base_dir: String) -> String:
	return base_dir.path_join("meta.json")


static func serialize_sim(sim: IslandSimulation) -> Dictionary:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var saved_at: String = "%02d-%02d %02d:%02d" % [int(dt.get("month", 1)), int(dt.get("day", 1)), int(dt.get("hour", 0)), int(dt.get("minute", 0))]
	return {
		"version": 18,
		"saved_at": saved_at,
		"day": sim.day,
		"hour": sim.hour,
		"total_hours": sim.total_hours,
		"time_scale": sim.time_scale,
		"end_state": sim.end_state,
		"typhoon_survived": sim.typhoon_survived,
		"death_reason": sim.death_reason,
		"cozy_mode": sim.cozy_mode,
		"story_chapter": sim.story_chapter,
		"unlocked_chapters": sim.unlocked_chapters.duplicate(true),
		"story_log": sim.story_log.duplicate(true),
		"tide_echoes": sim.tide_echoes.duplicate(true),
		"cat_state": sim.cat_state.duplicate(true),
		"star_tide_unlocked": sim.star_tide_unlocked,
		"visited_biomes": sim.visited_biomes.duplicate(true),
		"gold": sim.gold,
		"boat_tier": sim.boat_tier,
		"unlocked_sectors": sim.unlocked_sectors.duplicate(true),
		"seafood_caught": sim.seafood_caught.duplicate(true),
		"seafood_records": sim.seafood_records.duplicate(true),
		"buried_treasure": sim.buried_treasure.duplicate(true),
		"market_hot_items": sim.market_hot_items.duplicate(true),
		"active_buffs": sim.active_buffs.duplicate(true),
		"merchant_last_day": sim.merchant_last_day,
		"forage_streak": sim.forage_streak,
		"daily_orders": sim.daily_orders.duplicate(true),
		"orders_completed": sim.orders_completed,
		"daily_orders_bonus_claimed": sim.daily_orders_bonus_claimed,
		"forage_spots": sim.forage_spots.duplicate(true),
		"fishing_spots": sim.fishing_spots.duplicate(true),
		"crew_members": sim.crew_members.duplicate(true),
		"outposts": sim.outposts.duplicate(true),
		"harbor_tribute_gold": sim.harbor_tribute_gold,
		"harbor_tribute_items": sim.harbor_tribute_items.duplicate(true),
		"last_tribute_day": sim.last_tribute_day,
		"active_expedition": sim.active_expedition.duplicate(true),
		"completed_expeditions": sim.completed_expeditions,
		"villagers": sim.villagers.duplicate(true),
		"hot_spring_cd_until": sim.hot_spring_cd_until,
		"barton_blessing": sim.barton_blessing,
		"tidal_pits": sim.tidal_pits.duplicate(true),
		"auctions_won": sim.auctions_won,
		"last_auction_day": sim.last_auction_day,
		"daily_merchant_sold": sim.daily_merchant_sold,
		"daily_merchant_day": sim.daily_merchant_day,
		"auction_sold_counts": sim.auction_sold_counts.duplicate(),
		"shrine_low_tide_day": sim.shrine_low_tide_day,
		"next_drama_day": sim.next_drama_day,
		"pending_payouts": sim.pending_payouts.duplicate(true),
		"day_snapshot": sim.day_snapshot.duplicate(true),
		"pits_cleared": sim.pits_cleared,
		"reputation": sim.reputation,
		"life_values": sim.life_values.duplicate(true),
		"last_festival_day": sim.last_festival_day,
		"vortex_spots": sim.vortex_spots.duplicate(true),
		"romance_state": sim.romance_state.duplicate(true),
		"restoration_state": sim.restoration_state.duplicate(true),
		"shrine_prayer": sim.shrine_prayer,
		"drama_seen": sim.drama_seen.duplicate(true),
		"album_entries": sim.album_entries.duplicate(true),
		"life_ending_id": sim.life_ending_id,
		"player_pos": [sim.player_pos.x, sim.player_pos.y],
		"facing_left": sim.facing_left,
		"facing_dir": sim.facing_dir,
		"in_raft": sim.in_raft,
		"raft_id": sim.raft_id,
		"lighthouse_repaired": sim.lighthouse_repaired,
		"totem_activated": sim.totem_activated,
		"event_cooldown_h": sim.event_cooldown_h,
		"events_completed": sim.events_completed,
		"last_autosave_day": sim.last_autosave_day,
		"next_id": sim._next_id,
		"drift_timer": sim._drift_timer,
		"last_tide_was_high": sim._last_tide_was_high,
		"stats": sim.stats.duplicate(true),
		"vitals": sim.vitals.duplicate(true),
		"inventory": sim.inventory.duplicate(true),
		"handbook": sim.handbook.duplicate(true),
		"nodes": sim.nodes.duplicate(true),
		"drift_items": sim.drift_items.duplicate(true),
		"buildings": sim.buildings.duplicate(true),
		"crabs": sim.crabs.duplicate(true),
		"fish_schools": sim.fish_schools.duplicate(true),
		"cabin_rooms": sim.cabin_rooms.duplicate(true),
		"active_event": sim.active_event.duplicate(true),
	}


static func deserialize_sim(sim: IslandSimulation, data: Dictionary) -> bool:
	if data.is_empty() or not data.has("day") or not data.has("inventory"):
		return false
	sim.day = int(data.get("day", 1))
	sim.hour = float(data.get("hour", 7.5))
	sim.total_hours = float(data.get("total_hours", 7.5))
	sim.time_scale = float(data.get("time_scale", 1.0))
	sim.end_state = String(data.get("end_state", "Playing"))
	sim.typhoon_survived = bool(data.get("typhoon_survived", false))
	sim.death_reason = String(data.get("death_reason", ""))
	sim.cozy_mode = bool(data.get("cozy_mode", false))
	sim.story_chapter = int(data.get("story_chapter", 0))
	sim.unlocked_chapters = []
	if data.has("unlocked_chapters") and typeof(data["unlocked_chapters"]) == TYPE_ARRAY:
		for cv in data["unlocked_chapters"]:
			var ci: int = int(cv)
			if not (ci in sim.unlocked_chapters):
				sim.unlocked_chapters.append(ci)
	else:
		for ci in range(1, sim.story_chapter + 1):
			sim.unlocked_chapters.append(ci)
	sim.story_log = data.get("story_log", []).duplicate(true)
	if data.has("tide_echoes") and data["tide_echoes"].size() > 0:
		sim.tide_echoes = data["tide_echoes"].duplicate(true)
	else:
		sim.tide_echoes = StoryManager.build_initial_echoes()
	if data.has("cat_state") and typeof(data["cat_state"]) == TYPE_DICTIONARY:
		sim.cat_state = data["cat_state"].duplicate(true)
		if not sim.cat_state.has("state"):
			sim.cat_state["state"] = "sleep" if bool(sim.cat_state.get("napping", false)) else "sit"
		if not sim.cat_state.has("is_moving"):
			sim.cat_state["is_moving"] = false
		if not sim.cat_state.has("walk_dist"):
			sim.cat_state["walk_dist"] = 0.0
		if not sim.cat_state.has("facing_left"):
			sim.cat_state["facing_left"] = cos(float(sim.cat_state.get("dir", 0.0))) < 0.0
		if not sim.cat_state.has("sniff_cd"):
			sim.cat_state["sniff_cd"] = 28.0
	sim.star_tide_unlocked = bool(data.get("star_tide_unlocked", false))
	if data.has("visited_biomes") and typeof(data["visited_biomes"]) == TYPE_DICTIONARY:
		sim.visited_biomes = data["visited_biomes"].duplicate(true)
	else:
		sim.visited_biomes = {"Beach": true}
	sim.biome_banner_text = ""
	sim.biome_banner_sub = ""
	sim.biome_banner_timer = 0.0
	sim.memory_whisper_title = ""
	sim.memory_whisper_body = ""
	sim.memory_whisper_timer = 0.0
	sim.gold = int(data.get("gold", 30))
	sim.boat_tier = clampi(int(data.get("boat_tier", 1)), 1, 6)
	if data.has("unlocked_sectors") and typeof(data["unlocked_sectors"]) == TYPE_DICTIONARY:
		sim.unlocked_sectors = data["unlocked_sectors"].duplicate(true)
	else:
		sim.unlocked_sectors = {"home_bay": true}
	if data.has("seafood_caught") and typeof(data["seafood_caught"]) == TYPE_DICTIONARY:
		sim.seafood_caught = {}
		for sk in data["seafood_caught"].keys():
			sim.seafood_caught[String(sk)] = int(data["seafood_caught"][sk])
	else:
		sim.seafood_caught = {}
	if data.has("seafood_records") and typeof(data["seafood_records"]) == TYPE_DICTIONARY:
		sim.seafood_records = {}
		for rk in data["seafood_records"].keys():
			sim.seafood_records[String(rk)] = float(data["seafood_records"][rk])
	else:
		sim.seafood_records = {}
	if data.has("buried_treasure") and typeof(data["buried_treasure"]) == TYPE_DICTIONARY:
		sim.buried_treasure = data["buried_treasure"].duplicate(true)
	else:
		sim.buried_treasure = {}
	if data.has("market_hot_items") and typeof(data["market_hot_items"]) == TYPE_ARRAY:
		sim.market_hot_items = data["market_hot_items"].duplicate(true)
	else:
		sim.market_hot_items = []
	if data.has("active_buffs") and typeof(data["active_buffs"]) == TYPE_DICTIONARY:
		sim.active_buffs = {}
		for bk in data["active_buffs"].keys():
			sim.active_buffs[String(bk)] = float(data["active_buffs"][bk])
	else:
		sim.active_buffs = {}
	sim.merchant_last_day = int(data.get("merchant_last_day", sim.day))
	sim.forage_streak = int(data.get("forage_streak", 0))
	sim.orders_completed = int(data.get("orders_completed", 0))
	sim.daily_orders_bonus_claimed = bool(data.get("daily_orders_bonus_claimed", false))
	if data.has("daily_orders") and typeof(data["daily_orders"]) == TYPE_ARRAY and data["daily_orders"].size() > 0:
		sim.daily_orders = data["daily_orders"].duplicate(true)
	else:
		sim.refresh_daily_orders()
	if data.has("forage_spots") and typeof(data["forage_spots"]) == TYPE_ARRAY and data["forage_spots"].size() > 0:
		sim.forage_spots = []
		for fs in data["forage_spots"]:
			sim.forage_spots.append({
				"id": int(fs["id"]), "x": float(fs["x"]), "z": float(fs["z"]),
				"kind": String(fs["kind"]), "min_tide_expose": float(fs["min_tide_expose"]),
				"sector": String(fs.get("sector", "home_bay")),
				"looted": bool(fs.get("looted", false)),
				"refill_after_h": float(fs.get("refill_after_h", 0.0)),
				"seed": float(fs.get("seed", 0.0)),
				"y": float(fs.get("y", TerrainData.sample_height(float(fs["x"]), float(fs["z"])))),
			})
	if data.has("fishing_spots") and typeof(data["fishing_spots"]) == TYPE_ARRAY and data["fishing_spots"].size() > 0:
		sim.fishing_spots = []
		for fg in data["fishing_spots"]:
			sim.fishing_spots.append({
				"id": int(fg["id"]), "x": float(fg["x"]), "z": float(fg["z"]),
				"tier": int(fg["tier"]), "name": String(fg["name"]),
				"sector": String(fg.get("sector", "home_bay")),
				"alive": bool(fg.get("alive", true)), "respawn_h": float(fg.get("respawn_h", 0.0)),
				"seed": float(fg.get("seed", 0.0)),
			})
	if data.has("crew_members") and typeof(data["crew_members"]) == TYPE_DICTIONARY:
		sim.crew_members = data["crew_members"].duplicate(true)
	else:
		sim.crew_members = {}
	if data.has("outposts") and typeof(data["outposts"]) == TYPE_DICTIONARY:
		sim.outposts = data["outposts"].duplicate(true)
	else:
		sim.outposts = {}
	sim.harbor_tribute_gold = int(data.get("harbor_tribute_gold", 0))
	if data.has("harbor_tribute_items") and typeof(data["harbor_tribute_items"]) == TYPE_DICTIONARY:
		sim.harbor_tribute_items = {}
		for tk in data["harbor_tribute_items"].keys():
			sim.harbor_tribute_items[String(tk)] = int(data["harbor_tribute_items"][tk])
	else:
		sim.harbor_tribute_items = {}
	sim.last_tribute_day = int(data.get("last_tribute_day", sim.day))
	if data.has("active_expedition") and typeof(data["active_expedition"]) == TYPE_DICTIONARY:
		sim.active_expedition = data["active_expedition"].duplicate(true)
	else:
		sim.active_expedition = {}
	sim.completed_expeditions = int(data.get("completed_expeditions", 0))
	sim.active_villager_id = ""
	sim.hot_spring_cd_until = float(data.get("hot_spring_cd_until", 0.0))
	sim.barton_blessing = bool(data.get("barton_blessing", false))
	sim.active_auction = {}
	sim.auctions_won = int(data.get("auctions_won", 0))
	sim.last_auction_day = int(data.get("last_auction_day", -1))
	sim.daily_merchant_sold = int(data.get("daily_merchant_sold", 0))
	sim.daily_merchant_day = int(data.get("daily_merchant_day", sim.day))
	sim.auction_sold_counts = data.get("auction_sold_counts", {}).duplicate() if data.get("auction_sold_counts", {}) is Dictionary else {}
	sim.shrine_low_tide_day = int(data.get("shrine_low_tide_day", -99))
	sim.next_drama_day = int(data.get("next_drama_day", sim.day + 3))
	sim.pending_payouts = data.get("pending_payouts", []).duplicate(true) if data.get("pending_payouts", []) is Array else []
	sim.day_snapshot = data.get("day_snapshot", {}).duplicate(true) if data.get("day_snapshot", {}) is Dictionary else {}
	sim.pending_daily_summary = {}
	sim.pits_cleared = int(data.get("pits_cleared", 0))
	sim.reputation = int(data.get("reputation", 0))
	sim.last_festival_day = int(data.get("last_festival_day", 0))
	if data.has("life_values") and typeof(data["life_values"]) == TYPE_DICTIONARY:
		sim.life_values = {
			"righteous": int(data["life_values"].get("righteous", 0)),
			"tycoon": int(data["life_values"].get("tycoon", 0)),
			"warmth": int(data["life_values"].get("warmth", 0)),
		}
	else:
		sim.life_values = {"righteous": 0, "tycoon": 0, "warmth": 0}
	if data.has("tidal_pits") and typeof(data["tidal_pits"]) == TYPE_ARRAY and data["tidal_pits"].size() > 0:
		sim.tidal_pits = []
		for tp in data["tidal_pits"]:
			sim.tidal_pits.append({
				"id": int(tp["id"]), "x": float(tp["x"]), "z": float(tp["z"]),
				"y": float(tp.get("y", TerrainData.sample_height(float(tp["x"]), float(tp["z"])))),
				"tier": String(tp.get("tier", "mud_pit")),
				"sector": String(tp.get("sector", "home_bay")),
				"label": String(tp.get("label", "潮汐大坑")),
				"stages": int(tp.get("stages", 2)),
				"stage_done": int(tp.get("stage_done", 0)),
				"water_pct": float(tp.get("water_pct", 1.0)),
				"looted": bool(tp.get("looted", false)),
				"refill_after_h": float(tp.get("refill_after_h", 0.0)),
			})
	else:
		sim.tidal_pits = PitForageSystem.build_initial_pits()
	sim._init_villagers()
	if data.has("villagers") and typeof(data["villagers"]) == TYPE_DICTIONARY:
		for vid in data["villagers"].keys():
			if sim.villagers.has(vid) and typeof(data["villagers"][vid]) == TYPE_DICTIONARY:
				var src_v: Dictionary = data["villagers"][vid]
				var dst_v: Dictionary = sim.villagers[vid]
				dst_v["pts"] = int(src_v.get("pts", dst_v["pts"]))
				dst_v["last_talk_day"] = int(src_v.get("last_talk_day", 0))
				dst_v["last_gift_day"] = int(src_v.get("last_gift_day", 0))
				dst_v["gift_week"] = int(src_v.get("gift_week", -1))
				dst_v["gift_week_count"] = int(src_v.get("gift_week_count", 0))
				dst_v["quest_done"] = bool(src_v.get("quest_done", false))
				dst_v["event2_done"] = bool(src_v.get("event2_done", false))
				dst_v["event4_done"] = bool(src_v.get("event4_done", false))
				dst_v["discovered_loved"] = src_v.get("discovered_loved", []).duplicate(true)
	sim.active_story = {}
	sim.active_drama = {}
	sim.shrine_prayer = String(data.get("shrine_prayer", "none"))
	sim.life_ending_id = String(data.get("life_ending_id", ""))
	if data.has("vortex_spots") and typeof(data["vortex_spots"]) == TYPE_ARRAY and data["vortex_spots"].size() > 0:
		sim.vortex_spots = []
		for vx in data["vortex_spots"]:
			sim.vortex_spots.append({
				"id": String(vx["id"]),
				"name": String(vx.get("name", "深海涡流")),
				"x": float(vx["x"]),
				"z": float(vx["z"]),
				"req_boat": int(vx.get("req_boat", 3)),
				"ready": bool(vx.get("ready", true)),
				"respawn_h": float(vx.get("respawn_h", 0.0)),
			})
	else:
		sim.vortex_spots = FloatingBaseSystem.build_initial_vortexes()
	sim.romance_state = RomanceFamilySystem.build_initial_state()
	if data.has("romance_state") and typeof(data["romance_state"]) == TYPE_DICTIONARY:
		var src_rs: Dictionary = data["romance_state"]
		sim.romance_state["dating_ids"] = src_rs.get("dating_ids", []).duplicate(true)
		sim.romance_state["engaged_id"] = String(src_rs.get("engaged_id", ""))
		sim.romance_state["spouse_id"] = String(src_rs.get("spouse_id", ""))
		sim.romance_state["wedding_day"] = int(src_rs.get("wedding_day", 0))
		sim.romance_state["last_spouse_day"] = int(src_rs.get("last_spouse_day", 0))
		sim.romance_state["dating_since"] = int(src_rs.get("dating_since", 0))
	sim.restoration_state = HarborRestorationSystem.build_initial_state()
	if data.has("restoration_state") and typeof(data["restoration_state"]) == TYPE_DICTIONARY:
		for hk in sim.restoration_state.keys():
			if data["restoration_state"].has(hk) and typeof(data["restoration_state"][hk]) == TYPE_ARRAY:
				var src_arr: Array = data["restoration_state"][hk]
				var dst_arr: Array = [false, false, false]
				for si in range(mini(3, src_arr.size())):
					dst_arr[si] = bool(src_arr[si])
				sim.restoration_state[hk] = dst_arr
	sim.drama_seen = []
	if data.has("drama_seen") and typeof(data["drama_seen"]) == TYPE_ARRAY:
		for ds in data["drama_seen"]:
			sim.drama_seen.append(String(ds))
	sim.album_entries = []
	if data.has("album_entries") and typeof(data["album_entries"]) == TYPE_ARRAY:
		for ae in data["album_entries"]:
			sim.album_entries.append(String(ae))

	var pp: Array = data.get("player_pos", [TerrainData.PLAYER_SPAWN.x, TerrainData.PLAYER_SPAWN.y])
	if pp.size() >= 2:
		sim.player_pos = Vector2(float(pp[0]), float(pp[1]))
	sim.facing_left = bool(data.get("facing_left", false))
	sim.facing_dir = String(data.get("facing_dir", "side"))
	sim.is_moving = false
	sim.is_sprinting = false
	sim.in_raft = bool(data.get("in_raft", false))
	sim.raft_id = int(data.get("raft_id", -1))
	sim.lighthouse_repaired = bool(data.get("lighthouse_repaired", false))
	sim.totem_activated = bool(data.get("totem_activated", false))
	sim.event_cooldown_h = float(data.get("event_cooldown_h", 10.0))
	sim.events_completed = int(data.get("events_completed", 0))
	sim.last_autosave_day = int(data.get("last_autosave_day", sim.day))
	sim._next_id = int(data.get("next_id", 200))
	sim._drift_timer = float(data.get("drift_timer", 0.0))
	sim._last_tide_was_high = bool(data.get("last_tide_was_high", false))

	sim.stats = {}
	for k in data.get("stats", {}).keys():
		sim.stats[k] = int(data["stats"][k])

	sim.vitals = {}
	for k in data.get("vitals", {}).keys():
		var val = data["vitals"][k]
		if k in ["sheltered", "warmed", "in_water"]:
			sim.vitals[k] = bool(val)
		else:
			sim.vitals[k] = float(val)

	sim.inventory = {}
	for k in data.get("inventory", {}).keys():
		var cnt: int = int(data["inventory"][k])
		if cnt > 0:
			sim.inventory[k] = cnt

	if data.has("handbook"):
		sim.handbook = data["handbook"].duplicate(true)

	sim.nodes.clear()
	for n in data.get("nodes", []):
		var rg_val: float = float(n.get("regrow_h", 0.0))
		var rg_max: float = float(n.get("regrow_max_h", rg_val if rg_val > 0.0 else 0.0))
		sim.nodes.append({
			"id": int(n["id"]), "kind": String(n["kind"]),
			"x": float(n["x"]), "z": float(n["z"]), "y": float(n["y"]),
			"ch": int(n["ch"]), "max_ch": int(n["max_ch"]),
			"regrow_h": rg_val,
			"regrow_max_h": rg_max,
		})

	sim.drift_items.clear()
	for d in data.get("drift_items", []):
		sim.drift_items.append({
			"id": int(d["id"]), "kind": String(d["kind"]),
			"item": String(d["item"]), "amt": int(d["amt"]),
			"x": float(d["x"]), "z": float(d["z"]),
			"landed": bool(d["landed"]), "seed": float(d.get("seed", 0.0)),
		})

	sim.buildings.clear()
	for b in data.get("buildings", []):
		sim.buildings.append({
			"id": int(b["id"]), "type": String(b["type"]),
			"x": float(b["x"]), "z": float(b["z"]), "y": float(b["y"]),
			"dur": float(b.get("dur", 100.0)), "max_dur": float(b.get("max_dur", float(b.get("dur", 150.0)))),
			"is_lit": bool(b.get("is_lit", false)),
			"fuel": float(b.get("fuel", 0.0)),
			"water": float(b.get("water", 0.0)),
			"fish": int(b.get("fish", 0)),
			"cd_until": float(b.get("cd_until", 0.0)),
			"net_stock": int(b.get("net_stock", 0)),
			"net_prog": float(b.get("net_prog", 0.0)),
			"cage_item": String(b.get("cage_item", "")),
			"cage_prog": float(b.get("cage_prog", 0.0)),
			"proc_ready": int(b.get("proc_ready", 0)),
			"proc_prog": float(b.get("proc_prog", 0.0)),
		})

	sim.crabs.clear()
	for c in data.get("crabs", []):
		sim.crabs.append({
			"id": int(c["id"]),
			"x": float(c["x"]), "z": float(c["z"]),
			"home_x": float(c["home_x"]), "home_z": float(c["home_z"]),
			"dir": float(c["dir"]), "move_t": float(c["move_t"]),
			"alive": bool(c["alive"]), "respawn_h": float(c.get("respawn_h", 0.0)),
			"seed": float(c.get("seed", 0.0)),
			"golden": bool(c.get("golden", false)),
			"fleeing": bool(c.get("fleeing", false)),
			"walk_dist": float(c.get("walk_dist", 0.0)),
		})

	sim.fish_schools.clear()
	for f in data.get("fish_schools", []):
		sim.fish_schools.append({
			"id": int(f["id"]),
			"cx": float(f["cx"]), "cz": float(f["cz"]),
			"x": float(f["x"]), "z": float(f["z"]),
			"ang": float(f["ang"]), "rad": float(f["rad"]),
			"alive": bool(f["alive"]), "respawn_h": float(f.get("respawn_h", 0.0)),
		})

	if data.has("cabin_rooms"):
		sim.cabin_rooms = data["cabin_rooms"].duplicate(true)
	sim.active_event = data.get("active_event", {}).duplicate(true)
	sim.fx_events.clear()
	sim.pending_ui_action = ""
	sim.recalc_env()
	return true


static func save_slot(sim: IslandSimulation, slot_id: int, base_dir: String = DEFAULT_DIR) -> Dictionary:
	_ensure_dir(base_dir)
	var payload: Dictionary = serialize_sim(sim)
	var path: String = _slot_path(slot_id, base_dir)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "msg": "无法写入存档"}
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	return {"ok": true, "slot": slot_id, "saved_at": payload["saved_at"]}


static func load_slot(sim: IslandSimulation, slot_id: int, base_dir: String = DEFAULT_DIR) -> Dictionary:
	var path: String = _slot_path(slot_id, base_dir)
	if not FileAccess.file_exists(path):
		return {"ok": false, "msg": "存档不存在"}
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"ok": false, "msg": "无法读取存档"}
	var txt: String = f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "msg": "存档格式损坏"}
	if not deserialize_sim(sim, parsed):
		return {"ok": false, "msg": "存档数据不完整"}
	return {"ok": true, "slot": slot_id, "day": sim.day}


static func get_slot_summary(slot_id: int, base_dir: String = DEFAULT_DIR) -> Dictionary:
	var path: String = _slot_path(slot_id, base_dir)
	if not FileAccess.file_exists(path):
		return {"exists": false, "slot": slot_id}
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"exists": false, "slot": slot_id}
	var txt: String = f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"exists": false, "slot": slot_id}
	var pp: Array = parsed.get("player_pos", [18.0, -18.0])
	var biome: String = TerrainData.sample_biome(float(pp[0]), float(pp[1])) if pp.size() >= 2 else "Beach"
	var hh: int = int(floor(float(parsed.get("hour", 7.5)))) % 24
	var mm: int = int(floor(fmod(float(parsed.get("hour", 7.5)), 1.0) * 60.0))
	return {
		"exists": true,
		"slot": slot_id,
		"day": int(parsed.get("day", 1)),
		"clock": "%02d:%02d" % [hh, mm],
		"biome": biome,
		"built": parsed.get("buildings", []).size(),
		"saved_at": String(parsed.get("saved_at", "")),
		"end_state": String(parsed.get("end_state", "Playing")),
		"cozy_mode": bool(parsed.get("cozy_mode", false)),
		"story_chapter": int(parsed.get("story_chapter", 0)),
	}


static func delete_slot(slot_id: int, base_dir: String = DEFAULT_DIR) -> bool:
	var path: String = _slot_path(slot_id, base_dir)
	if FileAccess.file_exists(path):
		return DirAccess.remove_absolute(path) == OK
	return false


static func load_meta(base_dir: String = DEFAULT_DIR) -> Dictionary:
	var path: String = _meta_path(base_dir)
	var default_audio: Dictionary = {"bgm": 0.72, "ambient": 0.65, "sfx": 0.80, "muted": false}
	if not FileAccess.file_exists(path):
		return {"unlocked_endings": [], "best_days": 0, "total_victories": 0, "audio": default_audio}
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"unlocked_endings": [], "best_days": 0, "total_victories": 0, "audio": default_audio}
	var txt: String = f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"unlocked_endings": [], "best_days": 0, "total_victories": 0, "audio": default_audio}
	var audio_v = parsed.get("audio", default_audio)
	return {
		"unlocked_endings": parsed.get("unlocked_endings", []),
		"best_days": int(parsed.get("best_days", 0)),
		"total_victories": int(parsed.get("total_victories", 0)),
		"audio": audio_v.duplicate(true) if typeof(audio_v) == TYPE_DICTIONARY else default_audio,
	}


static func record_ending(ending_id: String, day_count: int, base_dir: String = DEFAULT_DIR) -> Dictionary:
	_ensure_dir(base_dir)
	var meta: Dictionary = load_meta(base_dir)
	var unlocked: Array = meta.get("unlocked_endings", [])
	if not (ending_id in unlocked):
		unlocked.append(ending_id)
	meta["unlocked_endings"] = unlocked
	meta["best_days"] = maxi(int(meta.get("best_days", 0)), day_count)
	meta["total_victories"] = int(meta.get("total_victories", 0)) + 1
	var f: FileAccess = FileAccess.open(_meta_path(base_dir), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(meta, "\t"))
		f.close()
	return meta


static func load_audio_prefs(base_dir: String = DEFAULT_DIR) -> Dictionary:
	var meta: Dictionary = load_meta(base_dir)
	var a: Dictionary = meta.get("audio", {})
	return {
		"bgm": clampf(float(a.get("bgm", 0.72)), 0.0, 1.0),
		"ambient": clampf(float(a.get("ambient", 0.65)), 0.0, 1.0),
		"sfx": clampf(float(a.get("sfx", 0.80)), 0.0, 1.0),
		"muted": bool(a.get("muted", false)),
	}


static func save_audio_prefs(prefs: Dictionary, base_dir: String = DEFAULT_DIR) -> Dictionary:
	_ensure_dir(base_dir)
	var meta: Dictionary = load_meta(base_dir)
	meta["audio"] = {
		"bgm": clampf(float(prefs.get("bgm", 0.72)), 0.0, 1.0),
		"ambient": clampf(float(prefs.get("ambient", 0.65)), 0.0, 1.0),
		"sfx": clampf(float(prefs.get("sfx", 0.80)), 0.0, 1.0),
		"muted": bool(prefs.get("muted", false)),
	}
	var f: FileAccess = FileAccess.open(_meta_path(base_dir), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(meta, "\t"))
		f.close()
	return meta["audio"]
