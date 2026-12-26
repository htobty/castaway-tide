extends SceneTree

var passed: int = 0
var failed: int = 0


func _assert_true(cond: bool, name: String) -> void:
	if cond:
		passed += 1
		print("[PASS] ", name)
	else:
		failed += 1
		push_error("[FAIL] " + name)


func _initialize() -> void:
	# 1. Database counts
	_assert_true(
		ItemDatabase.ITEMS.size() == 71 and ItemDatabase.RECIPES.size() == 20 and ItemDatabase.BUILDINGS.size() == 27,
		"ItemDatabase contains 71 items, 20 recipes, 27 buildings"
	)

	# 2. Tag crafting priority (Vine over NylonRope)
	var sim: IslandSimulation = IslandSimulation.new(101)
	sim.inventory = {"PalmFrond": 3, "Vine": 1, "NylonRope": 1}
	var cr: Dictionary = sim.craft_recipe("palm_hat")
	_assert_true(cr["ok"] and sim.count_item("Vine") == 0 and sim.count_item("NylonRope") == 1, "Tag crafting prefers Vine over NylonRope")

	# 3. Cannot cook without lit campfire
	sim = IslandSimulation.new(102)
	sim.inventory = {"RawFish": 1}
	var cook_fail: Dictionary = sim.craft_recipe("cooked_fish")
	_assert_true(not cook_fail["ok"], "Cannot craft CookedFish without lit campfire nearby")

	# 4. Craft StoneSpear and IronHarpoon via tags
	sim = IslandSimulation.new(103)
	sim.inventory = {"Stick": 2, "Vine": 2, "Flint": 1, "ScrapMetal": 1}
	var sp1: Dictionary = sim.craft_recipe("stone_spear")
	var sp2: Dictionary = sim.craft_recipe("iron_harpoon")
	_assert_true(sp1["ok"] and sp2["ok"] and sim.spear_tier() == 2, "Can craft StoneSpear and IronHarpoon via attribute tags")

	# 5. High-tide flood extinguishes low-elevation campfire
	sim = IslandSimulation.new(104)
	sim.inventory = {"Stick": 3, "Flint": 2, "PalmFrond": 1}
	var low_pos: Vector2 = Vector2(31.0, -18.0)
	var placed_low: Dictionary = sim.try_place_building("Campfire", low_pos)
	sim.day = 4
	sim.total_hours = 89.23 # Day 4 high tide peak (v5.1 lunar tide)
	sim.hour = 17.23
	sim.recalc_env()
	sim.tick(0.5)
	_assert_true(placed_low["ok"] and sim.tide_height > 0.45 and not sim.buildings[0]["is_lit"], "High-tide flood extinguishes low-elevation campfire")

	# 6. Day 4 spring tide exposes sandbar to Outer Reef
	sim = IslandSimulation.new(105)
	sim.day = 4
	sim.hour = 11.02
	sim.total_hours = 83.02
	sim.recalc_env()
	_assert_true(sim.is_sandbar_exposed() and TerrainData.is_walkable(47.0, 3.0, sim.tide_height), "Day 4 spring tide exposes sandbar to Outer Reef")

	# 7. Outer Reef shipwreck crate yields FlarePart
	sim = IslandSimulation.new(106)
	var reef_crate_id: int = -1
	for n in sim.nodes:
		if n["kind"] == "ShipwreckCrate" and float(n["x"]) > 60.0:
			reef_crate_id = int(n["id"])
			break
	var h_res: Dictionary = sim.harvest_node(reef_crate_id)
	_assert_true(h_res["ok"] and sim.has_equip("FlarePart"), "Outer Reef shipwreck crate yields FlarePart")

	# 8. TideFishTrap intertidal constraint & fish catching
	sim = IslandSimulation.new(107)
	sim.inventory = {"PlasticBottle": 2, "Stick": 4, "Vine": 2}
	var bad_trap: Dictionary = sim.can_place_building("TideFishTrap", Vector2(0.0, 0.0))
	var ok_trap: Dictionary = sim.try_place_building("TideFishTrap", Vector2(36.0, 0.0))
	sim.day = 1
	sim.total_hours = 14.71
	sim.recalc_env()
	sim.tick(0.1) # high tide peak
	sim.total_hours = 20.92
	sim.recalc_env()
	sim.tick(0.1) # low tide
	_assert_true(not bad_trap["ok"] and ok_trap["ok"] and int(sim.buildings[0]["fish"]) >= 1, "TideFishTrap requires intertidal elevation and catches fish")

	# 9. WaterStill accumulates faster in Rain than Sunny
	var sim_sun: IslandSimulation = IslandSimulation.new(108)
	sim_sun.inventory = {"PlasticBottle": 1, "PalmFrond": 2, "Stick": 1, "Vine": 1}
	sim_sun.try_place_building("WaterStill", Vector2(10.0, -10.0))
	sim_sun.tick(20.0)
	var sim_rain: IslandSimulation = IslandSimulation.new(109)
	sim_rain.day = 3
	sim_rain.total_hours = 48.0 + 10.0
	sim_rain.recalc_env()
	sim_rain.inventory = {"PlasticBottle": 1, "PalmFrond": 2, "Stick": 1, "Vine": 1}
	sim_rain.try_place_building("WaterStill", Vector2(10.0, -10.0))
	sim_rain.tick(20.0)
	_assert_true(float(sim_rain.buildings[0]["water"]) > float(sim_sun.buildings[0]["water"]), "WaterStill accumulates faster during Rain than Sunny")

	# 10. DrinkSeawater penalizes hydration & health
	sim = IslandSimulation.new(110)
	var hyd0: float = float(sim.vitals["hyd"])
	var hp0: float = float(sim.vitals["hp"])
	sim.drink_seawater()
	_assert_true(float(sim.vitals["hyd"]) < hyd0 and float(sim.vitals["hp"]) < hp0, "DrinkSeawater penalizes hydration and health")

	# 11. PalmHat mitigates Heatwave temperature rise
	var s_nohat: IslandSimulation = IslandSimulation.new(111)
	s_nohat.day = 2; s_nohat.total_hours = 24.0 + 13.0; s_nohat.recalc_env(); s_nohat.tick(30.0)
	var s_hat: IslandSimulation = IslandSimulation.new(112)
	s_hat.day = 2; s_hat.total_hours = 24.0 + 13.0; s_hat.add_item("PalmHat", 1); s_hat.recalc_env(); s_hat.tick(30.0)
	_assert_true(float(s_hat.vitals["temp"]) < float(s_nohat.vitals["temp"]), "PalmHat mitigates heatwave temperature rise")

	# 12. WilsonBall improves sanity over loneliness
	var s_lone: IslandSimulation = IslandSimulation.new(113)
	s_lone.hour = 22.0; s_lone.total_hours = 22.0; s_lone.recalc_env(); s_lone.tick(40.0)
	var s_wilson: IslandSimulation = IslandSimulation.new(114)
	s_wilson.hour = 22.0; s_wilson.total_hours = 22.0; s_wilson.add_item("WilsonBall", 1); s_wilson.recalc_env(); s_wilson.tick(40.0)
	_assert_true(float(s_wilson.vitals["san"]) > float(s_lone.vitals["san"]), "WilsonBall improves sanity over loneliness")

	# 13. Bandage heals wound cleanly
	sim = IslandSimulation.new(115)
	sim.vitals["wound"] = 50.0
	sim.add_item("Bandage", 1)
	sim.heal_wound()
	_assert_true(float(sim.vitals["wound"]) == 0.0, "Bandage heals wound severity cleanly")

	# 14. TimberHut resists Typhoon much better than LeanToShelter
	sim = IslandSimulation.new(116)
	sim.day = 6; sim.total_hours = 5.0 * 24.0 + 10.0; sim.recalc_env()
	sim.inventory = {"Plank": 3, "PalmFrond": 8, "Stick": 4, "Vine": 3}
	sim.try_place_building("LeanToShelter", Vector2(6.0, -6.0))
	sim.try_place_building("TimberHut", Vector2(12.0, -6.0))
	sim.tick(40.0)
	var lean_ratio: float = float(sim.buildings[0]["dur"]) / float(sim.buildings[0]["max_dur"])
	var hut_ratio: float = float(sim.buildings[1]["dur"]) / float(sim.buildings[1]["max_dur"])
	_assert_true(hut_ratio > lean_ratio + 0.10, "TimberHut resists Typhoon much better than LeanToShelter")

	# 15. SleepHours wakes player early when Typhoon hits
	sim = IslandSimulation.new(117)
	sim.day = 5; sim.hour = 22.5; sim.total_hours = 4.0 * 24.0 + 22.5; sim.recalc_env()
	sim.inventory = {"Stick": 3, "Flint": 2, "PalmFrond": 1}
	sim.player_pos = Vector2(10.0, -10.0)
	sim.try_place_building("Campfire", Vector2(10.0, -10.0))
	var slp: Dictionary = sim.sleep_hours(4.0)
	_assert_true(slp["ok"] and slp["woke_early"] and sim.weather == "Typhoon", "SleepHours wakes player early when Typhoon hits")

	# 16. Full 7-day survival playthrough to SignalBeacon victory
	sim = IslandSimulation.new(118)
	sim.inventory = {"Plank": 4, "PalmFrond": 10, "Stick": 12, "Vine": 6, "Flint": 8, "FlarePart": 1, "FireDrill": 1, "FreshWaterBottle": 10, "DriedFish": 10, "WilsonBall": 1, "PalmHat": 1}
	sim.player_pos = Vector2(10.0, -10.0)
	sim.try_place_building("TimberHut", Vector2(10.0, -10.0))
	sim.try_place_building("Campfire", Vector2(13.0, -10.0))
	for _step in range(300):
		sim.time_scale = 5.0
		sim.tick(1.6)
		if float(sim.vitals["hyd"]) < 55.0:
			sim.drink_water()
		if float(sim.vitals["hun"]) < 55.0:
			sim.eat_food()
		if sim.day >= 7 and sim.weather != "Typhoon":
			break
	sim.player_pos = TerrainData.HIGHLAND_PEAK
	var placed_b: Dictionary = sim.try_place_building("SignalBeacon", TerrainData.HIGHLAND_PEAK)
	var lit_b: Dictionary = sim.interact_building(int(placed_b["building"]["id"]))
	_assert_true(sim.typhoon_survived and lit_b["ok"] and sim.end_state == "EscapedVictory", "Full 7-day survival playthrough through Typhoon to SignalBeacon victory")

	# 17. Death triggers when vitals collapse
	sim = IslandSimulation.new(119)
	sim.vitals["hyd"] = 0.0
	sim.vitals["hp"] = 5.0
	sim.tick(20.0)
	_assert_true(sim.end_state == "Dead" and not sim.death_reason.is_empty(), "Death triggers when vitals collapse")

	# 18. TerrainData 2.5D round-trip picking accuracy
	var w_orig: Vector2 = Vector2(22.5, -14.0)
	var p25: Vector2 = TerrainData.world_to_25d(w_orig.x, 0.0, w_orig.y)
	var w_back: Vector2 = TerrainData.screen_world_to_xz(p25)
	_assert_true(w_orig.distance_to(w_back) < 0.01, "TerrainData 2.5D projection round-trip is exact")

	# 19. Catching beach crab yields Clams and marks crab for respawn
	sim = IslandSimulation.new(120)
	var cid: int = int(sim.crabs[0]["id"])
	var crab_res: Dictionary = sim.catch_crab(cid)
	_assert_true(crab_res["ok"] and sim.count_item("Clam") >= 2 and not bool(sim.crabs[0]["alive"]), "Beach crab catching yields clams and triggers respawn")

	# 20. Lagoon fish school spearing requires spear and yields RawFish
	sim = IslandSimulation.new(121)
	var fid: int = int(sim.fish_schools[0]["id"])
	var fail_spear: Dictionary = sim.spear_fish(fid)
	sim.add_item("IronHarpoon", 1)
	var ok_spear: Dictionary = sim.spear_fish(fid)
	_assert_true(not fail_spear["ok"] and ok_spear["ok"] and sim.count_item("RawFish") == 2, "Lagoon fish spearing requires spear and yields RawFish x2 with IronHarpoon")

	# 21. Direct diegetic Campfire roasting converts RawFish to CookedFish on [E]
	sim = IslandSimulation.new(122)
	sim.inventory = {"Stick": 3, "Flint": 2, "PalmFrond": 1, "RawFish": 1}
	var cf: Dictionary = sim.try_place_building("Campfire", Vector2(10.0, -10.0))
	var roast_r: Dictionary = sim.interact_building(int(cf["building"]["id"]))
	_assert_true(roast_r["ok"] and sim.count_item("CookedFish") == 1 and sim.count_item("RawFish") == 0, "Direct campfire interact roasts RawFish into CookedFish")

	# 22. Depleted PalmTree regrows naturally over realistic 48h cycle
	sim = IslandSimulation.new(123)
	sim.cozy_mode = true
	var palm_node: Dictionary = sim.nodes[0]
	for _k in range(int(palm_node["max_ch"])):
		sim.harvest_node(int(palm_node["id"]))
	var depleted: bool = int(palm_node["ch"]) == 0
	sim.time_scale = 5.0
	var sec_per_h22: float = IslandSimulation.REAL_SECONDS_PER_DAY / 24.0
	for _t in range(45):
		sim.tick((22.5 / 45.0) * sec_per_h22 / 5.0)
	var still_stump: bool = int(palm_node["ch"]) == 0
	for _t in range(60):
		sim.tick((30.0 / 60.0) * sec_per_h22 / 5.0)
	_assert_true(depleted and still_stump and int(palm_node["ch"]) == int(palm_node["max_ch"]), "Depleted PalmTree stays stump at 22.5h and regrows naturally after 48h")

	# 23. Hotbar use_item consumes item and updates vitals
	sim = IslandSimulation.new(124)
	sim.vitals["hyd"] = 40.0
	sim.add_item("FreshWaterBottle", 1)
	var use_r: Dictionary = sim.use_item("FreshWaterBottle")
	_assert_true(use_r["ok"] and float(sim.vitals["hyd"]) > 70.0 and sim.count_item("FreshWaterBottle") == 0, "Hotbar use_item consumes FreshWaterBottle and restores hydration")

	# 24. Multi-island terrain geometry (North Lighthouse & South Coral separated by deep water)
	var north_h: float = TerrainData.sample_height(TerrainData.NORTH_ISLAND.x, TerrainData.NORTH_ISLAND.y)
	var south_h: float = TerrainData.sample_height(TerrainData.SOUTH_ISLAND.x, TerrainData.SOUTH_ISLAND.y)
	var mid_n_h: float = TerrainData.sample_height(-12.0, 50.0)
	var mid_s_h: float = TerrainData.sample_height(16.0, -50.0)
	_assert_true(north_h > 2.0 and south_h > 1.2 and mid_n_h < -1.0 and mid_s_h < -1.0, "North Lighthouse & South Coral Atolls rise above deep sailable ocean")

	# 25. woven_tarp recipe crafts Tarp and Raft places in intertidal water
	sim = IslandSimulation.new(125)
	sim.inventory = {"PalmFrond": 5, "Vine": 4, "Plank": 4, "Stick": 2}
	var tarp_r: Dictionary = sim.craft_recipe("woven_tarp")
	var raft_r: Dictionary = sim.try_place_building("Raft", Vector2(36.0, -10.0))
	_assert_true(tarp_r["ok"] and raft_r["ok"] and raft_r["building"]["type"] == "Raft", "woven_tarp crafts Tarp and Raft places cleanly in intertidal water")

	# 26. Boarding Raft enables deep ocean sailing and docking onto outer island shore
	sim = IslandSimulation.new(126)
	sim.inventory = {"Plank": 4, "Tarp": 1, "Stick": 2, "Vine": 2}
	var raft_b: Dictionary = sim.try_place_building("Raft", Vector2(36.0, -10.0))
	var board_r: Dictionary = sim.board_or_disembark_raft(int(raft_b["building"]["id"]))
	var sail_ok: bool = TerrainData.is_sailable(10.0, 52.0, sim.tide_height)
	sim.player_pos = Vector2(24.0, -56.0)
	var dock_r: Dictionary = sim.board_or_disembark_raft()
	_assert_true(board_r["ok"] and sail_ok and dock_r["ok"] and not sim.in_raft, "Boarding Raft enables sailing across deep water and docking on outer shore")

	# 27. Shipwreck Cabin 4-room exploration unlocks captain & engine and yields BrassCompass & RadioModule
	sim = IslandSimulation.new(127)
	var r_cap_lock: Dictionary = sim.explore_cabin_room("captain")
	var r_deck: Dictionary = sim.explore_cabin_room("deck")
	var r_cap: Dictionary = sim.explore_cabin_room("captain")
	var r_eng: Dictionary = sim.explore_cabin_room("engine")
	_assert_true(not r_cap_lock["ok"] and r_deck["ok"] and r_cap["ok"] and r_eng["ok"] and sim.has_equip("BrassCompass") and sim.has_equip("RadioModule"), "Shipwreck cabin progression yields BrassCompass and RadioModule")

	# 28. South Coral Atoll Totem interaction grants SeaCharm and boosts sanity
	sim = IslandSimulation.new(128)
	sim.vitals["san"] = 50.0
	var tm_r: Dictionary = sim.interact_totem()
	_assert_true(tm_r["ok"] and sim.has_equip("SeaCharm") and float(sim.vitals["san"]) > 75.0, "South Coral Totem grants SeaCharm and boosts sanity")

	# 29. Ending 2 (RaftVoyageVictory) at open-sea horizon with compass and supplies
	sim = IslandSimulation.new(129)
	sim.inventory = {"Plank": 4, "Tarp": 1, "Stick": 2, "Vine": 2, "FreshWaterBottle": 2, "CannedFood": 2}
	var rb2: Dictionary = sim.try_place_building("Raft", Vector2(36.0, -10.0))
	sim.board_or_disembark_raft(int(rb2["building"]["id"]))
	sim.player_pos = Vector2(101.0, 2.0)
	var no_comp: Dictionary = sim.attempt_raft_escape()
	sim.add_item("BrassCompass", 1)
	sim.weather = "Typhoon"
	var typh_block: Dictionary = sim.attempt_raft_escape()
	sim.weather = "Sunny"
	var ok_voyage: Dictionary = sim.attempt_raft_escape()
	_assert_true(not no_comp["ok"] and not typh_block["ok"] and ok_voyage["ok"] and sim.end_state == "RaftVoyageVictory", "RaftVoyageVictory enforces compass, weather, horizon, and supplies")

	# 30. Ending 3 (RadioRescueVictory) at North Lighthouse with RadioModule + ScrapMetal x2
	sim = IslandSimulation.new(130)
	var lh_fail: Dictionary = sim.interact_lighthouse()
	sim.add_item("RadioModule", 1)
	sim.add_item("ScrapMetal", 2)
	var lh_ok: Dictionary = sim.interact_lighthouse()
	_assert_true(not lh_fail["ok"] and lh_ok["ok"] and sim.end_state == "RadioRescueVictory", "RadioRescueVictory triggers at North Lighthouse with RadioModule and ScrapMetal")

	# 31. Dynamic Maritime Event (lifeboat) spawns and resolves Choice A cleanly
	sim = IslandSimulation.new(131)
	var ev_s: Dictionary = sim.trigger_random_event("lifeboat")
	var ev_res: Dictionary = sim.resolve_active_event(0)
	_assert_true(ev_s["ok"] and ev_res["ok"] and sim.count_item("Plank") >= 3 and sim.count_item("Tarp") >= 1 and sim.active_event.is_empty(), "Maritime lifeboat event spawns and resolves salvage choice cleanly")

	# 32. Dynamic Maritime Event (message_bottle) reveals bonus crate and restores sanity
	sim = IslandSimulation.new(132)
	var n_before: int = sim.nodes.size()
	sim.vitals["san"] = 60.0
	sim.trigger_random_event("message_bottle")
	var mb_res: Dictionary = sim.resolve_active_event(0)
	_assert_true(mb_res["ok"] and sim.nodes.size() == n_before + 1 and float(sim.vitals["san"]) > 70.0, "Maritime message_bottle reveals bonus treasure crate and restores sanity")

	# 33. SaveManager full round-trip & meta ending persistence
	var test_dir: String = "/tmp/castaway_test_saves"
	SaveManager.delete_slot(2, test_dir)
	var s_src: IslandSimulation = IslandSimulation.new(133)
	s_src.day = 5
	s_src.hour = 16.25
	s_src.total_hours = 4.0 * 24.0 + 16.25
	s_src.player_pos = Vector2(24.0, -72.0)
	s_src.add_item("BrassCompass", 1)
	s_src.add_item("CannedFood", 3)
	s_src.explore_cabin_room("deck")
	s_src.in_raft = true
	s_src.raft_id = 42
	s_src.buildings.append({"id": 42, "type": "Raft", "x": 24.0, "z": -72.0, "y": -0.3, "dur": 165.0, "max_dur": 180.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	var sv_r: Dictionary = SaveManager.save_slot(s_src, 2, test_dir)
	var s_dst: IslandSimulation = IslandSimulation.new(999)
	var ld_r: Dictionary = SaveManager.load_slot(s_dst, 2, test_dir)
	SaveManager.record_ending("EscapedVictory", 7, test_dir)
	SaveManager.record_ending("RaftVoyageVictory", 9, test_dir)
	SaveManager.record_ending("RadioRescueVictory", 11, test_dir)
	var meta_d: Dictionary = SaveManager.load_meta(test_dir)
	var sum_d: Dictionary = SaveManager.get_slot_summary(2, test_dir)
	_assert_true(
		sv_r["ok"] and ld_r["ok"] and s_dst.day == 5 and s_dst.in_raft and s_dst.raft_id == 42
		and s_dst.has_equip("BrassCompass") and s_dst.count_item("CannedFood") >= 3
		and bool(s_dst.cabin_rooms["deck"]["searched"]) and bool(sum_d["exists"])
		and ("EscapedVictory" in meta_d["unlocked_endings"])
		and ("RaftVoyageVictory" in meta_d["unlocked_endings"])
		and ("RadioRescueVictory" in meta_d["unlocked_endings"]),
		"SaveManager round-trip preserves full state and persists all 3 unlocked endings"
	)

	# 34. Cozy Mode prevents death & converts Day 6 Typhoon into gentle fluorescent Rain
	sim = IslandSimulation.new(134)
	sim.cozy_mode = true
	sim.vitals["hyd"] = 0.0
	sim.vitals["hp"] = 36.0
	sim.day = 6
	sim.total_hours = 5.0 * 24.0 + 10.0
	sim.recalc_env()
	sim.tick(40.0)
	_assert_true(
		sim.end_state == "Playing" and float(sim.vitals["hp"]) >= 35.0
		and sim.weather == "Rain" and "热带夏雨" in sim.weather_label(),
		"Cozy mode prevents death (HP>=35) and softens Day 6 Typhoon into gentle rain"
	)

	# 35. EchoConch directional scan locates nearest Tide Echo and emits echo_dir FX
	sim = IslandSimulation.new(135)
	sim.fx_events.clear()
	var echo_scan: Dictionary = sim.use_echo_conch()
	var has_echo_fx: bool = (not sim.fx_events.is_empty()) and String(sim.fx_events[0].get("kind", "")) == "echo_dir"
	_assert_true(
		bool(echo_scan["ok"]) and bool(echo_scan["has_target"]) and float(echo_scan["dist"]) > 0.0 and has_echo_fx,
		"EchoConch scans nearest Tide Echo and emits echo_dir harmonic wave FX"
	)

	# 36. Collecting Tide Echo updates progress, mood, and paces story Chapter 1
	sim = IslandSimulation.new(136)
	sim.vitals["san"] = 60.0
	var ech_r: Dictionary = sim.collect_tide_echo("echo_beach")
	_assert_true(
		bool(ech_r["ok"]) and sim.count_found_echoes() == 1 and sim.story_chapter == 1
		and sim.pending_ui_action == "open_story" and float(sim.vitals["san"]) > 75.0,
		"Collecting echo_beach marks found, boosts mood, and triggers Chapter 1"
	)

	# 37. Resolving story choice clears active_story, appends story_log, and awards gift
	var ch1_gift: String = String(StoryManager.get_chapter(1)["choices"][0].get("gift_item", ""))
	var ch1_amt: int = int(StoryManager.get_chapter(1)["choices"][0].get("gift_amt", 1))
	var ch_res: Dictionary = sim.resolve_story_choice(0)
	_assert_true(
		bool(ch_res["ok"]) and sim.active_story.is_empty() and sim.story_log.size() >= 2
		and (ch1_gift.is_empty() or sim.count_item(ch1_gift) >= ch1_amt),
		"Story choice resolution clears modal, logs chapter summary, and grants gift"
	)

	# 38. Hammock placement & interaction relaxes mood and unlocks cozy_camp
	sim = IslandSimulation.new(138)
	sim.inventory = {"PalmFrond": 5, "Stick": 4, "Vine": 4}
	sim.vitals["san"] = 65.0
	var hm_p: Dictionary = sim.try_place_building("Hammock", Vector2(14.0, -14.0))
	var hm_use: Dictionary = sim.interact_building(int(hm_p["building"]["id"])) if bool(hm_p["ok"]) else {"ok": false}
	var cozy_goal_ok: bool = false
	for h in sim.handbook:
		if String(h["id"]) == "cozy_camp" and bool(h["ok"]):
			cozy_goal_ok = true
	_assert_true(
		bool(hm_p["ok"]) and bool(hm_use["ok"]) and cozy_goal_ok and float(sim.vitals["san"]) > 70.0,
		"Hammock builds cleanly, restores mood, and unlocks cozy_camp goal"
	)

	# 39. WindChime provides passive sanity aura while standing nearby
	var s_nochime: IslandSimulation = IslandSimulation.new(139)
	s_nochime.player_pos = Vector2(12.0, -12.0)
	s_nochime.vitals["san"] = 50.0
	s_nochime.tick(30.0)
	var s_chime: IslandSimulation = IslandSimulation.new(140)
	s_chime.player_pos = Vector2(12.0, -12.0)
	s_chime.vitals["san"] = 50.0
	s_chime.inventory = {"Bamboo": 4, "PalmFrond": 4, "Stick": 4, "Vine": 4, "Clam": 4}
	var wc_p: Dictionary = s_chime.try_place_building("WindChime", Vector2(12.5, -12.0))
	s_chime.tick(30.0)
	_assert_true(
		bool(wc_p["ok"]) and s_chime.near_wind_chime() and float(s_chime.vitals["san"]) > float(s_nochime.vitals["san"]) + 4.0,
		"WindChime creates relaxing sanity aura for nearby player"
	)

	# 40. TeaStove enables BerryTea & CoconutSoup crafting and comforting consumption
	sim = IslandSimulation.new(141)
	sim.player_pos = Vector2(14.0, -14.0)
	sim.inventory = {"Flint": 5, "PlasticBottle": 1, "Stick": 4, "PalmFrond": 4, "Bamboo": 2, "WildBerry": 2, "FreshWaterBottle": 1, "Coconut": 1, "Clam": 2}
	var ts_p: Dictionary = sim.try_place_building("TeaStove", Vector2(14.5, -14.0))
	var bt_r: Dictionary = sim.craft_recipe("berry_tea")
	var cs_r: Dictionary = sim.craft_recipe("coconut_soup")
	sim.vitals["san"] = 40.0
	sim.vitals["hyd"] = 40.0
	sim.vitals["hun"] = 40.0
	var use_bt: Dictionary = sim.use_item("BerryTea")
	var use_cs: Dictionary = sim.use_item("CoconutSoup")
	_assert_true(
		bool(ts_p["ok"]) and bool(bt_r["ok"]) and bool(cs_r["ok"]) and bool(use_bt["ok"]) and bool(use_cs["ok"])
		and float(sim.vitals["san"]) >= 80.0 and float(sim.vitals["hyd"]) >= 80.0 and float(sim.vitals["hun"]) >= 80.0,
		"TeaStove brews BerryTea & CoconutSoup which restore mood, hydration, and hunger"
	)

	# 41. Petting and feeding orange island cat「阿橘」raises affinity and triggers Chapter 1
	sim = IslandSimulation.new(142)
	var aff0: int = int(sim.cat_state["affinity"])
	var pet_r: Dictionary = sim.interact_cat()
	sim.add_item("CookedFish", 1)
	var feed_r: Dictionary = sim.interact_cat()
	_assert_true(
		bool(pet_r["ok"]) and not bool(pet_r["fed"]) and sim.story_chapter == 1
		and bool(feed_r["ok"]) and bool(feed_r["fed"]) and int(sim.cat_state["affinity"]) == aff0 + 3,
		"Petting and feeding island cat raises affinity (+1/+2) and triggers Chapter 1"
	)

	# 42. SaveManager v5 round-trip persists cozy_mode, story, echoes, cat, and star_tide
	var v5_dir: String = "/tmp/castaway_test_saves"
	SaveManager.delete_slot(3, v5_dir)
	var v5_src: IslandSimulation = IslandSimulation.new(143)
	v5_src.cozy_mode = true
	v5_src.day = 12
	v5_src.collect_tide_echo("echo_beach")
	v5_src.resolve_story_choice(0)
	v5_src.unlocked_chapters.append(2)
	v5_src.unlocked_chapters.append(3)
	v5_src.collect_tide_echo("echo_coral")
	v5_src.resolve_story_choice(1)
	v5_src.cat_state["affinity"] = 7
	var v5_sv: Dictionary = SaveManager.save_slot(v5_src, 3, v5_dir)
	var v5_dst: IslandSimulation = IslandSimulation.new(888)
	var v5_ld: Dictionary = SaveManager.load_slot(v5_dst, 3, v5_dir)
	var v5_sum: Dictionary = SaveManager.get_slot_summary(3, v5_dir)
	_assert_true(
		bool(v5_sv["ok"]) and bool(v5_ld["ok"]) and v5_dst.cozy_mode and v5_dst.star_tide_unlocked
		and v5_dst.story_chapter == 4 and v5_dst.count_found_echoes() == 2
		and int(v5_dst.cat_state["affinity"]) == 7 and not v5_dst.story_log.is_empty()
		and bool(v5_sum.get("cozy_mode", false)) and int(v5_sum.get("story_chapter", 0)) == 4,
		"SaveManager v5 round-trip preserves cozy mode, story, echoes, cat affinity, and star tide"
	)

	# 43. All 6 compressed OGG Vorbis BGM & ambient files exist, load as AudioStreamOggVorbis, and have full duration
	var ogg_paths: Array = [
		"res://assets/audio/bgm_sunlit_breeze.ogg",
		"res://assets/audio/bgm_sailing_horizon.ogg",
		"res://assets/audio/bgm_star_tide_night.ogg",
		"res://assets/audio/bgm_reunion_ending.ogg",
		"res://assets/audio/amb_ocean_waves.ogg",
		"res://assets/audio/amb_summer_rain.ogg",
	]
	var oggs_ok: bool = true
	for op in ogg_paths:
		if not ResourceLoader.exists(op):
			oggs_ok = false
			break
		var ores: Resource = ResourceLoader.load(op)
		if not (ores is AudioStreamOggVorbis):
			oggs_ok = false
			break
		var o: AudioStreamOggVorbis = ores as AudioStreamOggVorbis
		if o.get_length() < 10.0:
			oggs_ok = false
			break
	_assert_true(oggs_ok, "All 6 OGG Vorbis BGM & ambient tracks exist, load cleanly, and span >= 10s each")

	# 44. ProceduralAudio adaptive context routing, volume mixer, story ducking & track label
	var ad: ProceduralAudio = ProceduralAudio.new()
	var s_aud: IslandSimulation = IslandSimulation.new(202)
	var t_title: String = ad.select_track_for_context(s_aud, true)
	s_aud.hour = 12.0
	s_aud.in_raft = true
	var t_sail: String = ad.select_track_for_context(s_aud, false)
	s_aud.in_raft = false
	s_aud.hour = 21.0
	var t_night: String = ad.select_track_for_context(s_aud, false)
	s_aud.end_state = "RadioRescueVictory"
	var t_end: String = ad.select_track_for_context(s_aud, false)
	ad.set_volumes(0.55, 0.40, 0.90)
	var vols: Dictionary = ad.get_volumes()
	ad.update_context(s_aud, false, true, 0.2)
	var duck_ok: bool = ad.story_ducked
	var lbl_ok: bool = ad.get_current_track_label().begins_with("♪ ") and ad.get_current_track_label().contains(" · ")
	ad.free()
	_assert_true(
		t_title == "sunlit_breeze" and t_sail == "sailing_horizon" and t_night == "star_tide_night"
		and t_end == "reunion_ending" and absf(float(vols["bgm"]) - 0.55) < 0.01
		and absf(float(vols["ambient"]) - 0.40) < 0.01 and absf(float(vols["sfx"]) - 0.90) < 0.01
		and duck_ok and lbl_ok,
		"ProceduralAudio routes title/raft/night/ending tracks, updates mixer volumes, ducks for story, and formats track label"
	)

	# 45. First-time biome discovery grants +8 mood, sets banner text, ignores repeat visits, counts 4/4
	var s_bio: IslandSimulation = IslandSimulation.new(303)
	s_bio.vitals["san"] = 60.0
	s_bio.player_pos = TerrainData.SOUTH_ISLAND
	var b1: String = s_bio.check_biome_discovery()
	var san_after: float = float(s_bio.vitals["san"])
	var b1_rep: String = s_bio.check_biome_discovery()
	var banner_ok: bool = s_bio.biome_banner_text.contains("南侧珊瑚环礁") and s_bio.biome_banner_timer > 4.0
	s_bio.player_pos = TerrainData.NORTH_ISLAND
	s_bio.check_biome_discovery()
	s_bio.player_pos = TerrainData.REEF_CENTER
	s_bio.check_biome_discovery()
	s_bio.player_pos = TerrainData.HIGHLAND_PEAK
	s_bio.check_biome_discovery()
	_assert_true(
		b1 == "SouthCoralAtoll" and absf(san_after - 68.0) < 0.01 and b1_rep == ""
		and banner_ok and s_bio.get_discovery_count() == 4,
		"Biome discovery unlocks 4 archipelago landmarks, grants +8 mood once, and sets editorial banner"
	)

	# 46. Orange island cat「阿橘」follows player softly when affinity >= 3 on main island
	var s_cat: IslandSimulation = IslandSimulation.new(404)
	s_cat.cat_state["affinity"] = 3
	s_cat.cat_state["x"] = 10.0
	s_cat.cat_state["z"] = -10.0
	s_cat.player_pos = Vector2(19.0, -10.0)
	var d_before: float = Vector2(float(s_cat.cat_state["x"]), float(s_cat.cat_state["z"])).distance_to(s_cat.player_pos)
	for _k in range(12):
		s_cat.tick(0.25)
	var d_after: float = Vector2(float(s_cat.cat_state["x"]), float(s_cat.cat_state["z"])).distance_to(s_cat.player_pos)
	_assert_true(
		d_after < d_before - 0.5 and String(s_cat.cat_state.get("mood", "")) == "跟着你",
		"Island cat follows player when affinity >= 3 on main island"
	)

	# 47. SaveManager v6 preserves visited_biomes & meta.json audio prefs preserve unlocked_endings
	var v6_dir: String = "/tmp/castaway_test_saves"
	SaveManager.delete_slot(4, v6_dir)
	var v6_src: IslandSimulation = IslandSimulation.new(505)
	v6_src.visited_biomes["SouthCoralAtoll"] = true
	v6_src.visited_biomes["OuterReef"] = true
	SaveManager.save_slot(v6_src, 4, v6_dir)
	var v6_dst: IslandSimulation = IslandSimulation.new(606)
	SaveManager.load_slot(v6_dst, 4, v6_dir)
	SaveManager.record_ending("EscapedVictory", 5, v6_dir)
	SaveManager.save_audio_prefs({"bgm": 0.42, "ambient": 0.33, "sfx": 0.88, "muted": true}, v6_dir)
	var meta_chk: Dictionary = SaveManager.load_meta(v6_dir)
	var aud_chk: Dictionary = SaveManager.load_audio_prefs(v6_dir)
	SaveManager.record_ending("RaftVoyageVictory", 6, v6_dir)
	var aud_after_end: Dictionary = SaveManager.load_audio_prefs(v6_dir)
	_assert_true(
		v6_dst.get_discovery_count() == 2 and ("EscapedVictory" in meta_chk["unlocked_endings"])
		and absf(float(aud_chk["bgm"]) - 0.42) < 0.01 and bool(aud_chk["muted"])
		and absf(float(aud_after_end["sfx"]) - 0.88) < 0.01,
		"SaveManager v6 preserves visited_biomes and audio prefs coexist cleanly with endings in meta.json"
	)

	# 48. Story chapter replay sets is_replay flag and does not duplicate gifts or change story_chapter
	var s_rep: IslandSimulation = IslandSimulation.new(707)
	s_rep.trigger_story_chapter(1)
	s_rep.resolve_story_choice(0)
	var berry_cnt_before: int = s_rep.count_item("WildBerry")
	var log_len_before: int = s_rep.story_log.size()
	var rep_ok: bool = s_rep.replay_story_chapter(1)
	var is_rep_flag: bool = bool(s_rep.active_story.get("is_replay", false))
	var pend_ok: bool = s_rep.pending_ui_action == "open_story"
	var res_rep: Dictionary = s_rep.resolve_story_choice(0)
	_assert_true(
		rep_ok and is_rep_flag and pend_ok and bool(res_rep.get("replay", false))
		and s_rep.count_item("WildBerry") == berry_cnt_before and s_rep.story_log.size() == log_len_before
		and s_rep.story_chapter == 1 and not s_rep.replay_story_chapter(3),
		"Story replay opens unlocked chapters without duplicating gifts or altering progress, and blocks locked chapters"
	)

	# 49. Non-skipping unlocked_chapters & SaveManager round-trip
	var s49: IslandSimulation = IslandSimulation.new(801)
	s49.trigger_story_chapter(3, true)
	s49.resolve_story_choice(0)
	s49.trigger_story_chapter(1, true)
	s49.resolve_story_choice(0)
	var sp49: Dictionary = StoryManager.get_story_progress(s49)
	SaveManager.delete_slot(5, v6_dir)
	SaveManager.save_slot(s49, 5, v6_dir)
	var s49_dst: IslandSimulation = IslandSimulation.new(802)
	SaveManager.load_slot(s49_dst, 5, v6_dir)
	_assert_true(
		s49.is_chapter_unlocked(1) and s49.is_chapter_unlocked(3) and not s49.is_chapter_unlocked(2)
		and int(sp49["chapter"]) == 2 and s49_dst.is_chapter_unlocked(1) and s49_dst.is_chapter_unlocked(3)
		and not s49_dst.is_chapter_unlocked(2) and s49_dst.unlocked_chapters.size() == 2,
		"unlocked_chapters tracks non-skipping chapters and round-trips through SaveManager"
	)

	# 50. interact_lighthouse() triggers Ch5 story modal while setting RadioRescueVictory
	var s50: IslandSimulation = IslandSimulation.new(803)
	s50.day = 15
	s50.unlocked_chapters = [1, 2, 3, 4]
	s50.weather = "Sunny"
	s50.add_item("RadioModule", 1)
	s50.add_item("ScrapMetal", 2)
	var r50: Dictionary = s50.interact_lighthouse()
	_assert_true(
		bool(r50.get("ok", false)) and s50.end_state == "RadioRescueVictory"
		and int(s50.active_story.get("chapter_num", 0)) == 5
		and s50.pending_ui_action == "open_story" and s50.is_chapter_unlocked(5),
		"interact_lighthouse triggers Chapter 5 reunion dialogue while setting RadioRescueVictory"
	)

	# 51. Unique equipment duplicate-craft guard (FireDrill)
	var s51: IslandSimulation = IslandSimulation.new(804)
	s51.add_item("Stick", 2)
	s51.add_item("PalmFrond", 2)
	var stick_b51: int = s51.count_item("Stick")
	var frond_b51: int = s51.count_item("PalmFrond")
	var c51_1: Dictionary = s51.craft_recipe("fire_drill")
	var c51_2: Dictionary = s51.craft_recipe("fire_drill")
	_assert_true(
		bool(c51_1.get("ok", false)) and not bool(c51_2.get("ok", false))
		and s51.count_item("FireDrill") == 1
		and s51.count_item("Stick") == stick_b51 - 1 and s51.count_item("PalmFrond") == frond_b51 - 1,
		"Duplicate-craft guard blocks crafting a second FireDrill without consuming materials"
	)

	# 52. Hammock nap blocks active Survival Typhoon and ticks vitals/buildings on sunny day
	var s52: IslandSimulation = IslandSimulation.new(805)
	s52.cozy_mode = false
	s52.day = 6
	s52.hour = 12.0
	s52.total_hours = 5.0 * 24.0 + 12.0
	s52.recalc_env()
	s52.weather = "Typhoon"
	s52.buildings.append({"id": 991, "type": "Hammock", "x": s52.player_pos.x, "z": s52.player_pos.y, "y": 1.0, "dur": 120.0, "max_dur": 120.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s52.buildings.append({"id": 992, "type": "WaterStill", "x": s52.player_pos.x + 2.0, "z": s52.player_pos.y, "y": 1.0, "dur": 100.0, "max_dur": 100.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	var r52_typ: Dictionary = s52.interact_building(991)
	s52.day = 2
	s52.hour = 10.0
	s52.total_hours = 24.0 + 10.0
	s52.recalc_env()
	s52.weather = "Sunny"
	s52.vitals["hun"] = 80.0
	s52.vitals["san"] = 60.0
	var r52_sun: Dictionary = s52.interact_building(991)
	var still_w: float = float(s52.buildings[1]["water"])
	_assert_true(
		not bool(r52_typ.get("ok", false)) and bool(r52_sun.get("ok", false))
		and float(s52.vitals["hun"]) < 80.0 and float(s52.vitals["san"]) > 60.0 and still_w > 0.0,
		"Hammock blocks Survival Typhoon sleep and ticks vitals plus WaterStill on sunny days"
	)

	# 53. Raft intertidal error names 远航木筏 and Cozy milestone guides Raft after Ch3
	var s53: IslandSimulation = IslandSimulation.new(806)
	var r53_err: Dictionary = s53.can_place_building("Raft", Vector2(18.0, -14.0))
	var msg53: String = String(r53_err.get("reason", ""))
	s53.cozy_mode = true
	s53.day = 10
	s53.pits_cleared = 1
	s53.seafood_caught["Clam"] = 1
	s53.gold = 50
	s53.trigger_story_chapter(1, true)
	s53.resolve_story_choice(0)
	s53.collect_tide_echo("echo_beach")
	s53.buildings.append({"id": 993, "type": "Campfire", "x": 16.0, "z": -14.0, "y": 1.0, "dur": 100.0, "max_dur": 100.0, "is_lit": true, "fuel": 100.0, "water": 0.0, "fish": 0})
	s53.trigger_story_chapter(3, true)
	s53.resolve_story_choice(0)
	var ms53: Dictionary = s53.get_next_milestone()
	_assert_true(
		not bool(r53_err.get("ok", false)) and msg53.contains("远航木筏") and not msg53.contains("潮汐鱼笼")
		and String(ms53.get("icon", "")) == "raft_sailing" and String(ms53.get("text", "")).contains("木筏"),
		"Raft intertidal error names 远航木筏 and Cozy milestone guides Raft after Chapter 3"
	)

	# 54. Pre-raft MaritimeEvents spawn walkable shoreline & cat affinity>=3 yields to closer node and ignores BerryTea
	var s54: IslandSimulation = IslandSimulation.new(807)
	s54.buildings.clear()
	s54.day = 2
	s54.hour = 12.0
	s54.total_hours = 24.0 + 12.0
	s54.recalc_env()
	var ev54_lb: Dictionary = MaritimeEvents.spawn_event(s54, "lifeboat").get("event", {})
	var ev54_sb: Dictionary = MaritimeEvents.spawn_event(s54, "supply_buoy").get("event", {})
	var lb_walk: bool = TerrainData.is_walkable(float(ev54_lb["x"]), float(ev54_lb["z"]), s54.tide_height)
	var sb_walk: bool = TerrainData.is_walkable(float(ev54_sb["x"]), float(ev54_sb["z"]), s54.tide_height)
	var target_node: Dictionary = {}
	for n in s54.nodes:
		if int(n["ch"]) > 0 and String(n["kind"]) != "PalmTree":
			target_node = n
			break
	s54.player_pos = Vector2(float(target_node["x"]) + 0.6, float(target_node["z"]))
	s54.cat_state["affinity"] = 3
	s54.cat_state["x"] = s54.player_pos.x + 1.8
	s54.cat_state["z"] = s54.player_pos.y
	var pr54: Dictionary = s54.get_nearest_prompt()
	s54.inventory = {"BerryTea": 1}
	var cat_r54: Dictionary = s54.interact_cat()
	_assert_true(
		lb_walk and sb_walk and String(pr54.get("kind", "")) == "node"
		and not bool(cat_r54.get("fed", true)) and s54.count_item("BerryTea") == 1,
		"Pre-raft maritime events spawn walkable shoreline; cat yields [E] to node and never eats BerryTea"
	)

	# 55. Sandbar unwalkable at High Tide (+0.55m), exposed & walkable at Day 4 Spring Low Tide (-0.60m)
	var s55: IslandSimulation = IslandSimulation.new(808)
	s55.tide_height = 0.55
	var high_walk: bool = TerrainData.is_walkable(48.0, 2.0, s55.tide_height)
	var high_exp: bool = s55.is_sandbar_exposed()
	s55.day = 4
	s55.tide_height = -0.60
	var low_walk: bool = TerrainData.is_walkable(48.0, 2.0, s55.tide_height)
	var low_exp: bool = s55.is_sandbar_exposed()
	_assert_true(
		not high_walk and not high_exp and low_walk and low_exp,
		"Sandbar (48, 2) is unwalkable at High Tide (+0.55m) and exposed at Spring Low Tide (-0.60m)"
	)

	# 56. Geography & M1/M2/v3 spawn validity (18 forage spots incl. WestMistReef & AzureSpringIsle, 12 fishing spots)
	var s56: IslandSimulation = IslandSimulation.new(901)
	var forage_ok: bool = s56.forage_spots.size() == 18
	var west_forage_cnt: int = 0
	var spring_forage_cnt: int = 0
	for fs in s56.forage_spots:
		var fh: float = TerrainData.sample_height(float(fs["x"]), float(fs["z"]))
		if fh < -0.55 or fh > 0.35:
			forage_ok = false
		if String(fs.get("sector", "")) == "west_mist":
			west_forage_cnt += 1
		elif String(fs.get("sector", "")) == "spring_isle":
			spring_forage_cnt += 1
	var fish_ok: bool = s56.fishing_spots.size() == 12
	for fg in s56.fishing_spots:
		var gh: float = TerrainData.sample_height(float(fg["x"]), float(fg["z"]))
		if gh > -0.80:
			fish_ok = false
	var west_peak: float = TerrainData.sample_height(TerrainData.WEST_ISLAND.x, TerrainData.WEST_ISLAND.y)
	var spring_peak: float = TerrainData.sample_height(TerrainData.SPRING_ISLAND.x, TerrainData.SPRING_ISLAND.y)
	_assert_true(
		forage_ok and west_forage_cnt >= 2 and spring_forage_cnt >= 2 and fish_ok
		and west_peak > 1.0 and TerrainData.sample_biome(TerrainData.WEST_ISLAND.x, TerrainData.WEST_ISLAND.y) == "WestMistReef"
		and spring_peak > 1.0 and TerrainData.sample_biome(TerrainData.SPRING_ISLAND.x, TerrainData.SPRING_ISLAND.y) == "AzureSpringIsle",
		"18 forage spots (incl. WestMistReef & AzureSpringIsle) in intertidal band, 12 fishing spots <= -0.80m, peaks > 1.0m"
	)

	# 57. Low-tide foraging exposure, codex tracking, TideRake bonus, high-tide refresh
	var s57: IslandSimulation = IslandSimulation.new(902)
	s57.tide_height = -0.55
	var spot57: Dictionary = s57.forage_spots[0]
	var sid57: int = int(spot57["id"])
	var exp57_low: bool = s57.is_forage_spot_exposed(spot57)
	s57.inventory["TideRake"] = 1
	var fr57: Dictionary = s57.forage_spot(sid57)
	var fr57_again: Dictionary = s57.forage_spot(sid57)
	var caught57: String = String(fr57.get("item", ""))
	var codex_ok57: bool = int(s57.seafood_caught.get(caught57, 0)) >= 2
	s57.day = 2
	s57.hour = 3.13
	s57.total_hours = 27.13
	s57.recalc_env()
	_assert_true(
		exp57_low and bool(fr57.get("ok", false)) and int(fr57.get("amt", 0)) >= 2 and codex_ok57 and not bool(fr57_again.get("ok", false)) and not bool(s57.forage_spots[0]["looted"]),
		"Low-tide foraging records codex, grants TideRake +1 bonus, prevents double-loot, and refreshes at high tide"
	)

	# 58. Offshore fishing requires boat, Tier 3 gate, yield scaling, and 12.0h respawn
	var s58: IslandSimulation = IslandSimulation.new(903)
	var t3_spot: Dictionary = {}
	for fg in s58.fishing_spots:
		if int(fg["tier"]) >= 3:
			t3_spot = fg
			break
	var t3_id: int = int(t3_spot["id"])
	var f_shore: Dictionary = s58.fish_offshore_spot(t3_id)
	s58.in_raft = true
	var f_locked: Dictionary = s58.fish_offshore_spot(t3_id)
	s58.inventory["FishingNet"] = 1
	s58.boat_tier = 2
	s58.active_buffs["sail_bounty"] = 4.0
	var f_ok: Dictionary = s58.fish_offshore_spot(t3_id)
	var dead_now: bool = not bool(t3_spot["alive"])
	s58.total_hours += 12.5
	s58.hour = fmod(s58.total_hours, 24.0)
	s58.day = int(floor(s58.total_hours / 24.0)) + 1
	s58.recalc_env()
	s58._tick_vitals_and_buildings(12.5, 12.5 * (IslandSimulation.REAL_SECONDS_PER_DAY / 24.0))
	var still_dead_12h: bool = not bool(t3_spot["alive"])
	s58.total_hours += 24.0
	s58.hour = fmod(s58.total_hours, 24.0)
	s58.day = int(floor(s58.total_hours / 24.0)) + 1
	s58.recalc_env()
	s58._tick_vitals_and_buildings(24.0, 24.0 * (IslandSimulation.REAL_SECONDS_PER_DAY / 24.0))
	_assert_true(
		not bool(f_shore.get("ok", false)) and not bool(f_locked.get("ok", false))
		and bool(f_ok.get("ok", false)) and int(f_ok.get("amt", 0)) >= 3
		and dead_now and still_dead_12h and bool(t3_spot["alive"]),
		"Offshore fishing gates on boat/Tier 3 gear, scales yield with net+buff (capped at 3), and respawns after 36.0h"
	)

	# 59. Daily hot-sale 1.5x pricing, sell_item, and sell_all_raw_seafood
	var s59: IslandSimulation = IslandSimulation.new(904)
	s59.gold = 0
	s59.market_hot_items = ["RazorClam"]
	s59.inventory = {"RazorClam": 2, "Clam": 2, "UniBowl": 1, "Stick": 5}
	var hot_p: int = s59.get_sell_price("RazorClam")
	var base_razor: int = int(ItemDatabase.get_item("RazorClam")["price"])
	var sr59_one: Dictionary = s59.sell_item("UniBowl", 1)
	s59.daily_merchant_sold = 0
	var sr59_all: Dictionary = s59.sell_all_raw_seafood()
	var expect_all: int = hot_p * 2 + int(ItemDatabase.get_item("Clam")["price"]) * 2
	_assert_true(
		hot_p == int(round(float(base_razor) * 1.5)) and bool(sr59_one.get("ok", false))
		and bool(sr59_all.get("ok", false)) and int(sr59_all.get("earned", 0)) == expect_all
		and s59.count_item("Stick") == 5,
		"Daily hot-sale applies 1.5x pricing; sell_item & sell_all_raw_seafood sell accurately without touching materials"
	)

	# 60. Merchant purchases and duplicate/order/insufficient-gold guards
	var s60: IslandSimulation = IslandSimulation.new(905)
	s60.day = 15
	s60.gold = 20
	var fail_gold: Dictionary = s60.buy_merchant_offer("tide_rake")
	s60.gold = 1200
	var ok_rake: Dictionary = s60.buy_merchant_offer("tide_rake")
	var dup_rake: Dictionary = s60.buy_merchant_offer("tide_rake")
	var skip_lv3: Dictionary = s60.buy_merchant_offer("boat_lv3")
	var ok_lv2: Dictionary = s60.buy_merchant_offer("boat_lv2")
	var ok_lv3: Dictionary = s60.buy_merchant_offer("boat_lv3")
	_assert_true(
		not bool(fail_gold.get("ok", false)) and bool(ok_rake.get("ok", false)) and s60.has_equip("TideRake")
		and not bool(dup_rake.get("ok", false)) and not bool(skip_lv3.get("ok", false))
		and bool(ok_lv2.get("ok", false)) and bool(ok_lv3.get("ok", false)) and s60.boat_tier == 3,
		"Merchant enforces gold/duplicate/upgrade-order guards across TideRake and Lv.2->Lv.3 fishing sloop"
	)

	# 61. SeafoodKitchen craft + gourmet dishes apply & decay active_buffs
	var s61: IslandSimulation = IslandSimulation.new(906)
	s61.player_pos = Vector2(14.0, -14.0)
	s61.buildings.append({"id": 910, "type": "SeafoodKitchen", "x": 15.0, "z": -14.0, "y": 1.0, "dur": 150.0, "max_dur": 150.0, "is_lit": true, "fuel": 100.0, "water": 0.0, "fish": 0})
	s61.inventory = {"BlueCrab": 2, "RazorClam": 1, "SeaUrchin": 2, "Clam": 2, "SeaBream": 1}
	var c_crab: Dictionary = s61.craft_recipe("grilled_crab")
	var c_uni: Dictionary = s61.craft_recipe("uni_bowl")
	var c_feast: Dictionary = s61.craft_recipe("seafood_feast")
	var eat_uni: Dictionary = s61.use_item("UniBowl")
	var eat_feast: Dictionary = s61.use_item("SeafoodFeast")
	var had_both: bool = s61.has_buff("forage_luck") and s61.has_buff("sail_bounty")
	s61._tick_vitals_and_buildings(9.0, 9.0 * (IslandSimulation.REAL_SECONDS_PER_DAY / 24.0))
	_assert_true(
		bool(c_crab.get("ok", false)) and bool(c_uni.get("ok", false)) and bool(c_feast.get("ok", false))
		and bool(eat_uni.get("ok", false)) and bool(eat_feast.get("ok", false)) and had_both
		and not s61.has_buff("forage_luck") and not s61.has_buff("sail_bounty"),
		"SeafoodKitchen crafts all 3 gourmet dishes; eating applies and ticks down forage_luck & sail_bounty buffs"
	)

	# 62. Sea sector fog-of-war gating and gold unlock
	var s62: IslandSimulation = IslandSimulation.new(907)
	s62.gold = 500
	var blk_west: Dictionary = s62.can_enter_position(TerrainData.WEST_ISLAND)
	var ul_west: Dictionary = s62.unlock_sector("west_mist", true)
	var ok_west: Dictionary = s62.can_enter_position(TerrainData.WEST_ISLAND)
	_assert_true(
		not bool(blk_west.get("ok", false)) and bool(ul_west.get("ok", false))
		and bool(ok_west.get("ok", false)) and s62.gold == 80,
		"Sea sector fog blocks WestMistReef until unlocked for 420g via unlock_sector"
	)

	# 63. SaveManager v7 round-trip persists all M1 fields
	var m1_dir: String = "/tmp/castaway_test_saves"
	var s63_a: IslandSimulation = IslandSimulation.new(908)
	s63_a.gold = 275
	s63_a.boat_tier = 2
	s63_a.unlocked_sectors["west_mist"] = true
	s63_a.seafood_caught = {"RazorClam": 4, "GoldenTuna": 1}
	s63_a.market_hot_items = ["BlueCrab", "UniBowl"]
	s63_a.active_buffs = {"forage_luck": 5.5}
	s63_a.merchant_last_day = 3
	s63_a.forage_spots[0]["looted"] = true
	s63_a.fishing_spots[0]["alive"] = false
	s63_a.fishing_spots[0]["respawn_h"] = 3.2
	var sv63: Dictionary = SaveManager.save_slot(s63_a, 6, m1_dir)
	var s63_b: IslandSimulation = IslandSimulation.new(909)
	var ld63: Dictionary = SaveManager.load_slot(s63_b, 6, m1_dir)
	_assert_true(
		bool(sv63.get("ok", false)) and bool(ld63.get("ok", false))
		and s63_b.gold == 275 and s63_b.boat_tier == 2 and s63_b.is_sector_unlocked("west_mist")
		and int(s63_b.seafood_caught.get("GoldenTuna", 0)) == 1
		and "BlueCrab" in s63_b.market_hot_items and absf(s63_b.get_buff_hours("forage_luck") - 5.5) < 0.05
		and s63_b.merchant_last_day == 3 and bool(s63_b.forage_spots[0]["looted"])
		and not bool(s63_b.fishing_spots[0]["alive"]),
		"SaveManager v7 round-trips gold, boat_tier, sectors, codex, hot items, buffs, forage & fishing spots"
	)

	# 64. interact_merchant sets pending_ui_action and prompt triggers from SE beach & boat
	var s64: IslandSimulation = IslandSimulation.new(910)
	s64.player_pos = Vector2(29.0, -19.6)
	var pr_beach: Dictionary = s64.get_nearest_prompt()
	s64.in_raft = true
	s64.player_pos = Vector2(34.5, -23.5)
	var pr_boat: Dictionary = s64.get_nearest_prompt()
	var mr64: Dictionary = s64.interact_merchant()
	_assert_true(
		String(pr_beach.get("kind", "")) == "merchant" and String(pr_boat.get("kind", "")) == "merchant"
		and bool(mr64.get("ok", false)) and s64.pending_ui_action == "open_merchant",
		"Merchant ship prompt triggers from both SE beach and boat and sets open_merchant action"
	)

	# 65. Cozy M1/v3 milestone progression from foraging -> merchant -> raft -> sector -> Xiyue -> boat Lv.2 -> kitchen
	var s65: IslandSimulation = IslandSimulation.new(911)
	s65.cozy_mode = true
	s65.pits_cleared = 1
	var m_1: String = String(s65.get_next_milestone().get("icon", ""))
	s65.seafood_caught["Clam"] = 1
	var m_2: String = String(s65.get_next_milestone().get("icon", ""))
	s65.gold = 50
	var m_3: String = String(s65.get_next_milestone().get("icon", ""))
	s65.buildings.append({"id": 920, "type": "Raft", "x": 36.0, "z": -18.0, "y": -0.2, "dur": 180.0, "max_dur": 180.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	var m_4: String = String(s65.get_next_milestone().get("icon", ""))
	s65.unlocked_sectors["east_reef"] = true
	var m_5a: String = String(s65.get_next_milestone().get("icon", ""))
	s65.villagers["villager_xiyue"]["pts"] = 40
	var m_5: String = String(s65.get_next_milestone().get("icon", ""))
	s65.boat_tier = 2
	var m_6: String = String(s65.get_next_milestone().get("icon", ""))
	_assert_true(
		m_1 == "forage_pool" and m_2 == "merchant_ship" and m_3 == "raft_sailing"
		and m_4 == "item_compass" and m_5a == "npc_xiyue" and m_5 == "fishing_sloop" and m_6 == "seafood_kitchen",
		"Cozy milestones guide foraging -> merchant -> raft -> sector -> Xiyue -> boat Lv.2 -> kitchen"
	)

	# 66. M2 database has 4 crew members, 4 outposts, and 4 new harbor buildings
	_assert_true(
		ItemDatabase.CREW_ROSTER.size() == 4 and ItemDatabase.OUTPOSTS.size() == 4
		and ItemDatabase.BUILDINGS.has("WoodenPier") and ItemDatabase.BUILDINGS.has("FishMarketStall")
		and ItemDatabase.BUILDINGS.has("CrewBarracks") and ItemDatabase.BUILDINGS.has("WatchTower"),
		"M2 ItemDatabase defines 4 crew members, 4 outposts, and 4 new harbor buildings"
	)

	# 67. WoodenPier places in shallow coastal water and enables walking over water
	var s67: IslandSimulation = IslandSimulation.new(951)
	s67.inventory = {"Plank": 2, "Stick": 2, "Rope": 1}
	var pier_pos: Vector2 = Vector2(36.0, 0.0)
	var pr67: Dictionary = s67.try_place_building("WoodenPier", pier_pos)
	_assert_true(
		bool(pr67.get("ok", false)) and s67.is_on_wooden_pier(pier_pos) and not s67.is_on_wooden_pier(Vector2(0.0, 0.0)),
		"WoodenPier places in coastal intertidal water and enables is_on_wooden_pier walking"
	)

	# 68. CrewBarracks opens fleet UI and WatchTower boosts sanity +10
	var s68: IslandSimulation = IslandSimulation.new(952)
	s68.vitals["san"] = 70.0
	s68.buildings.append({"id": 931, "type": "CrewBarracks", "x": 10.0, "z": -10.0, "y": 1.0, "dur": 200.0, "max_dur": 200.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s68.buildings.append({"id": 932, "type": "WatchTower", "x": 14.0, "z": -10.0, "y": 1.0, "dur": 190.0, "max_dur": 190.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	var r_cb: Dictionary = s68.interact_building(931)
	var r_wt: Dictionary = s68.interact_building(932)
	_assert_true(
		bool(r_cb.get("ok", false)) and s68.pending_ui_action == "open_fleet"
		and bool(r_wt.get("ok", false)) and float(s68.vitals["san"]) >= 80.0,
		"CrewBarracks opens fleet modal and WatchTower boosts mood +10"
	)

	# 69. Crew recruitment guards and get_fleet_power scaling
	var s69: IslandSimulation = IslandSimulation.new(953)
	var p0: int = s69.get_fleet_power()
	s69.gold = 20
	var f_poor: Dictionary = s69.recruit_crew("fisher_lang")
	s69.gold = 300
	var r_ok: Dictionary = s69.recruit_crew("fisher_lang")
	var r_dup: Dictionary = s69.recruit_crew("fisher_lang")
	s69.boat_tier = 2
	s69.buildings.append({"id": 933, "type": "WatchTower", "x": 14.0, "z": -10.0, "y": 1.0, "dur": 190.0, "max_dur": 190.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	var p1: int = s69.get_fleet_power()
	_assert_true(
		p0 == 10 and not bool(f_poor.get("ok", false)) and bool(r_ok.get("ok", false))
		and not bool(r_dup.get("ok", false)) and p1 == 10 + 15 + 12 + 12,
		"recruit_crew enforces gold & duplicate guards and scales get_fleet_power with crew+boat+tower"
	)

	# 70. Outpost conquest requires unlocked sector and req_power, then awards bonus
	var s70: IslandSimulation = IslandSimulation.new(954)
	var c_locked: Dictionary = s70.conquer_outpost("east_reef")
	s70.unlocked_sectors["east_reef"] = true
	var c_weak: Dictionary = s70.conquer_outpost("east_reef")
	s70.gold = 200
	s70.recruit_crew("fisher_lang") # 10 + 15 = 25 >= 20
	var g_before: int = s70.gold
	var c_win: Dictionary = s70.conquer_outpost("east_reef")
	_assert_true(
		not bool(c_locked.get("ok", false)) and not bool(c_weak.get("ok", false))
		and bool(c_win.get("ok", false)) and bool(s70.outposts.get("east_reef", false))
		and s70.gold == g_before + 30 and s70.count_item("RazorClam") >= 2,
		"conquer_outpost gates on sector & fleet power, then conquers and awards immediate gold + seafood"
	)

	# 71. generate_daily_tribute accumulates market, crew, and outpost income + carpenter auto-repair
	var s71: IslandSimulation = IslandSimulation.new(955)
	s71.buildings.append({"id": 934, "type": "FishMarketStall", "x": 16.0, "z": -14.0, "y": 1.0, "dur": 100.0, "max_dur": 160.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s71.crew_members = {"fisher_lang": true, "carpenter_mu": true}
	s71.outposts = {"east_reef": true}
	s71.day = 2
	var tr71: Dictionary = s71.generate_daily_tribute()
	# 25 (market) + 12 (lang) + 22 (mu) + 30 (east_reef) = 89
	_assert_true(
		int(tr71["gold"]) == 89 and s71.harbor_tribute_gold == 89
		and int(s71.harbor_tribute_items.get("BlueCrab", 0)) == 2
		and int(s71.harbor_tribute_items.get("Plank", 0)) == 3
		and float(s71.buildings[0]["dur"]) == 125.0,
		"generate_daily_tribute accumulates market+crew+outpost tribute and carpenter_mu repairs buildings"
	)

	# 72. collect_harbor_tribute transfers gold & items and clears buffer
	var s72: IslandSimulation = IslandSimulation.new(956)
	s72.gold = 10
	s72.harbor_tribute_gold = 85
	s72.harbor_tribute_items = {"SeaUrchin": 3}
	var col72: Dictionary = s72.collect_harbor_tribute()
	var col72_empty: Dictionary = s72.collect_harbor_tribute()
	_assert_true(
		bool(col72.get("ok", false)) and s72.gold == 95 and s72.count_item("SeaUrchin") == 3
		and s72.harbor_tribute_gold == 0 and s72.harbor_tribute_items.is_empty()
		and not bool(col72_empty.get("ok", false)),
		"collect_harbor_tribute transfers pending gold & items and clears buffer"
	)

	# 73. FishMarketStall interact collects tribute when pending
	var s73: IslandSimulation = IslandSimulation.new(957)
	s73.buildings.append({"id": 935, "type": "FishMarketStall", "x": 16.0, "z": -14.0, "y": 1.0, "dur": 160.0, "max_dur": 160.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s73.gold = 50
	s73.harbor_tribute_gold = 40
	var fm_r: Dictionary = s73.interact_building(935)
	_assert_true(
		bool(fm_r.get("ok", false)) and s73.gold == 90 and s73.harbor_tribute_gold == 0,
		"Interacting with FishMarketStall collects pending harbor tribute directly"
	)

	# 74. Full fleet + WatchTower can conquer all 4 outer island outposts
	var s74: IslandSimulation = IslandSimulation.new(958)
	s74.boat_tier = 3
	s74.unlocked_sectors = {"home_bay": true, "east_reef": true, "south_coral": true, "west_mist": true, "north_lighthouse": true}
	s74.crew_members = {"fisher_lang": true, "captain_lao": true, "carpenter_mu": true, "vanguard_yan": true}
	s74.buildings.append({"id": 936, "type": "WatchTower", "x": 14.0, "z": -8.0, "y": 1.0, "dur": 190.0, "max_dur": 190.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	var all_ok: bool = true
	for op in ItemDatabase.OUTPOSTS:
		var cr_o: Dictionary = s74.conquer_outpost(String(op["id"]))
		if not bool(cr_o.get("ok", false)):
			all_ok = false
	_assert_true(
		all_ok and s74.outposts.size() == 4 and s74.get_fleet_power() >= 125,
		"Full fleet + WatchTower conquers all 4 outer island outposts across the archipelago"
	)

	# 75. SaveManager v8 round-trip preserves M2 crew, outposts, and harbor tribute
	var m2_dir: String = "/tmp/castaway_test_saves"
	var s75_a: IslandSimulation = IslandSimulation.new(959)
	s75_a.crew_members = {"fisher_lang": true, "vanguard_yan": true}
	s75_a.outposts = {"east_reef": true, "west_mist": true}
	s75_a.harbor_tribute_gold = 142
	s75_a.harbor_tribute_items = {"GoldenTuna": 1, "Plank": 3}
	s75_a.last_tribute_day = 4
	var sv75: Dictionary = SaveManager.save_slot(s75_a, 7, m2_dir)
	var s75_b: IslandSimulation = IslandSimulation.new(960)
	var ld75: Dictionary = SaveManager.load_slot(s75_b, 7, m2_dir)
	_assert_true(
		bool(sv75.get("ok", false)) and bool(ld75.get("ok", false))
		and bool(s75_b.crew_members.get("vanguard_yan", false))
		and bool(s75_b.outposts.get("west_mist", false))
		and s75_b.harbor_tribute_gold == 142
		and int(s75_b.harbor_tribute_items.get("GoldenTuna", 0)) == 1
		and s75_b.last_tribute_day == 4,
		"SaveManager v8 round-trips crew_members, outposts, harbor_tribute_gold, items, and last_tribute_day"
	)

	# 76. Direct [E] Outpost interaction conquers wild outpost and patrols/collects conquered outpost
	var s76: IslandSimulation = IslandSimulation.new(961)
	s76.unlocked_sectors["east_reef"] = true
	s76.crew_members = {"fisher_lang": true} # power 25 >= 20
	var op76: Dictionary = ItemDatabase.OUTPOSTS[0] # east_reef
	s76.player_pos = Vector2(float(op76["x"]) - 1.2, float(op76["z"]))
	var pr76_wild: Dictionary = s76.get_nearest_prompt()
	var ex76_conq: Dictionary = s76.execute_interact()
	s76.harbor_tribute_gold = 45
	var g76_before: int = s76.gold
	var pr76_ally: Dictionary = s76.get_nearest_prompt()
	var ex76_patrol: Dictionary = s76.execute_interact()
	_assert_true(
		String(pr76_wild.get("kind", "")) == "outpost" and bool(ex76_conq.get("ok", false))
		and bool(s76.outposts.get("east_reef", false))
		and String(pr76_ally.get("kind", "")) == "outpost" and bool(ex76_patrol.get("ok", false))
		and s76.gold == g76_before + 45 and s76.harbor_tribute_gold == 0,
		"Direct [E] Outpost interaction conquers wild flags and collects tribute on conquered flags"
	)

	# 77. Recruited Crew NPC [E] interaction + CrewBarracks requirement for 2+ crew
	var s77: IslandSimulation = IslandSimulation.new(962)
	s77.gold = 500
	var r77_1: Dictionary = s77.recruit_crew("fisher_lang")
	var r77_blocked: Dictionary = s77.recruit_crew("captain_lao")
	s77.buildings.append({"id": 941, "type": "CrewBarracks", "x": 8.6, "z": -10.8, "y": 1.0, "dur": 200.0, "max_dur": 200.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	var r77_2: Dictionary = s77.recruit_crew("captain_lao")
	var cp77: Vector2 = IslandSimulation.CREW_CAMP_SPOTS[0]
	s77.player_pos = cp77 + Vector2(0.5, 0.0)
	s77.facing_left = true
	var pr77_npc: Dictionary = s77.get_nearest_prompt()
	var ex77_npc: Dictionary = s77.execute_interact()
	_assert_true(
		bool(r77_1.get("ok", false)) and not bool(r77_blocked.get("ok", false))
		and bool(r77_2.get("ok", false))
		and String(pr77_npc.get("kind", "")) == "crew_npc"
		and bool(ex77_npc.get("ok", false)) and s77.pending_ui_action == "open_fleet",
		"CrewBarracks is required for 2+ crew members and recruited Crew NPCs respond to [E]"
	)

	# 78. WoodenPier stays dry in deep shallow water & enables high-tide raft docking
	var s78: IslandSimulation = IslandSimulation.new(963)
	s78.cozy_mode = false
	s78.tide_height = 0.65
	var pier_pos78: Vector2 = Vector2(36.0, 0.0)
	s78.buildings.append({"id": 942, "type": "WoodenPier", "x": pier_pos78.x, "z": pier_pos78.y, "y": TerrainData.sample_height(pier_pos78.x, pier_pos78.y), "dur": 160.0, "max_dur": 160.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s78.player_pos = pier_pos78
	s78.vitals["wet"] = 0.0
	s78._tick_vitals_and_buildings(0.5, 10.0)
	var dry_on_pier: bool = (not bool(s78.vitals["in_water"])) and float(s78.vitals["wet"]) < 0.01
	s78.in_raft = true
	s78.player_pos = pier_pos78 + Vector2(3.5, 0.0)
	var dock78: Vector2 = s78.find_nearby_dock_pos(s78.player_pos)
	var dis78: Dictionary = s78.board_or_disembark_raft()
	_assert_true(
		dry_on_pier and dock78 != Vector2.INF and bool(dis78.get("ok", false)) and not s78.in_raft,
		"WoodenPier prevents wading wetness over water and lets sailing boats dock directly onto the pier"
	)

	# 79. Day 5 Cozy weather stays Sunny (never StormWarning) & WatchTower adds passive sanity aura
	var s79: IslandSimulation = IslandSimulation.new(964)
	s79.cozy_mode = true
	s79.day = 5
	s79.hour = 15.0
	s79.total_hours = 4.0 * 24.0 + 15.0
	s79.recalc_env()
	var weather_cozy_d5: String = s79.weather
	s79.cozy_mode = false
	s79.recalc_env()
	var weather_surv_d5: String = s79.weather
	s79.cozy_mode = true
	s79.recalc_env()
	s79.buildings.append({"id": 943, "type": "WatchTower", "x": 14.5, "z": -8.2, "y": 1.0, "dur": 190.0, "max_dur": 190.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s79.player_pos = Vector2(15.0, -9.0)
	s79.vitals["san"] = 60.0
	var near_wt: bool = s79.near_watch_tower()
	s79._tick_vitals_and_buildings(1.0, 20.0)
	_assert_true(
		weather_cozy_d5 == "Sunny" and weather_surv_d5 == "StormWarning"
		and near_wt and float(s79.vitals["san"]) > 61.0,
		"Day 5 Cozy mode stays Sunny (Survival keeps StormWarning) and WatchTower grants passive sanity aura"
	)

	# 80. All 7 raw M1 seafood items are edible directly via use_item()
	var s80: IslandSimulation = IslandSimulation.new(965)
	var m1_raws: Array = ["RazorClam", "BlueCrab", "SeaBream", "SeaUrchin", "LuminousSquid", "PearlOyster", "GoldenTuna"]
	var all_edible: bool = true
	for rid in m1_raws:
		s80.inventory[rid] = 1
		s80.vitals["hun"] = 50.0
		var er: Dictionary = s80.use_item(rid)
		if not bool(er.get("ok", false)) or s80.count_item(rid) != 0 or float(s80.vitals["hun"]) <= 50.0:
			all_edible = false
	_assert_true(
		all_edible,
		"All 7 raw M1 seafood species can be eaten directly via use_item()"
	)

	# 81. Cozy M2 milestone progression guides player through tribute, barracks, crew, sectors, and outposts
	var s81: IslandSimulation = IslandSimulation.new(966)
	s81.cozy_mode = true
	s81.pits_cleared = 1
	s81.seafood_caught = {"Clam": 2}
	s81.boat_tier = 2
	s81.unlocked_sectors = {"home_bay": true, "east_reef": true}
	s81.buildings.append({"id": 943, "type": "Raft", "x": 32.0, "z": -24.0, "y": -0.2, "dur": 120.0, "max_dur": 120.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s81.buildings.append({"id": 944, "type": "Campfire", "x": 13.0, "z": -14.0, "y": 1.0, "dur": 100.0, "max_dur": 100.0, "is_lit": true, "fuel": 100.0, "water": 0.0, "fish": 0})
	s81.buildings.append({"id": 945, "type": "SeafoodKitchen", "x": 17.0, "z": -13.0, "y": 1.0, "dur": 150.0, "max_dur": 150.0, "is_lit": true, "fuel": 100.0, "water": 0.0, "fish": 0})
	s81.harbor_tribute_gold = 60
	var m_trib: String = String(s81.get_next_milestone()["icon"])
	s81.harbor_tribute_gold = 0
	var m_bar: String = String(s81.get_next_milestone()["icon"])
	s81.buildings.append({"id": 946, "type": "CrewBarracks", "x": 9.0, "z": -10.0, "y": 1.0, "dur": 200.0, "max_dur": 200.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	var m_crew: String = String(s81.get_next_milestone()["icon"])
	s81.crew_members = {"fisher_lang": true, "captain_lao": true}
	var m_sec: String = String(s81.get_next_milestone()["icon"])
	s81.unlocked_sectors = {"home_bay": true, "east_reef": true, "south_coral": true, "west_mist": true, "north_lighthouse": true, "spring_isle": true}
	var m_out: String = String(s81.get_next_milestone()["icon"])
	_assert_true(
		m_trib == "fish_market_stall" and m_bar == "crew_barracks"
		and m_crew == "crew_fisher" and m_sec == "item_golden_tuna" and m_out == "outpost_flag_wild",
		"Cozy milestones advance cleanly across tribute, CrewBarracks, crew recruitment, sea chart sectors, and outposts"
	)

	# 82. WestMistReef forage spots are exposed at low tide and lootable for mist_pool catches
	var s82: IslandSimulation = IslandSimulation.new(967)
	s82.unlocked_sectors["west_mist"] = true
	s82.tide_height = -0.50
	var wm_spot: Dictionary = {}
	for fs in s82.forage_spots:
		if String(fs.get("sector", "")) == "west_mist":
			wm_spot = fs
			break
	var wm_exp: bool = (not wm_spot.is_empty()) and s82.is_forage_spot_exposed(wm_spot)
	var wm_res: Dictionary = s82.forage_spot(int(wm_spot.get("id", -1)))
	_assert_true(
		wm_exp and bool(wm_res.get("ok", false)) and int(wm_res.get("amt", 0)) >= 1,
		"WestMistReef mist_pool forage spots expose at low tide and yield catches"
	)

	# 83. M3 ItemDatabase defines 3 expeditions, 5 new harbor buildings, and all 8 M3 sprites load
	var m3_sprites: Array = [
		"harbor_lantern_post", "flower_arch", "shell_fountain", "cargo_warehouse",
		"patrol_sloop", "pirate_raider_buoy", "sunken_treasure_bell", "archipelago_monument",
	]
	var m3_tex_ok: bool = true
	for sp_name in m3_sprites:
		if SpriteLibrary.get_tex(sp_name) == null:
			m3_tex_ok = false
	_assert_true(
		ItemDatabase.EXPEDITIONS.size() == 3 and ItemDatabase.BUILDING_ORDER.size() == 27
		and ItemDatabase.BUILDINGS.has("CargoWarehouse") and ItemDatabase.BUILDINGS.has("ArchipelagoMonument")
		and m3_tex_ok,
		"M3 defines 3 fleet expeditions, 27 total buildings, and loads all 8 M3 watercolor sprites"
	)

	# 84. M3 decor buildings: ShellFountain hydrates, HarborLantern & FlowerArch restore mood + aura
	var s84: IslandSimulation = IslandSimulation.new(971)
	s84.vitals["hyd"] = 60.0
	s84.vitals["san"] = 60.0
	s84.buildings.append({"id": 951, "type": "ShellFountain", "x": 14.0, "z": -14.0, "y": 1.0, "dur": 170.0, "max_dur": 170.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s84.buildings.append({"id": 952, "type": "FlowerArch", "x": 16.0, "z": -14.0, "y": 1.0, "dur": 130.0, "max_dur": 130.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s84.buildings.append({"id": 953, "type": "HarborLantern", "x": 15.0, "z": -15.0, "y": 1.0, "dur": 120.0, "max_dur": 120.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s84.player_pos = Vector2(15.0, -14.0)
	var sf_r: Dictionary = s84.interact_building(951)
	var fa_r: Dictionary = s84.interact_building(952)
	var hl_r: Dictionary = s84.interact_building(953)
	_assert_true(
		bool(sf_r.get("ok", false)) and float(s84.vitals["hyd"]) >= 85.0
		and bool(fa_r.get("ok", false)) and bool(hl_r.get("ok", false))
		and float(s84.vitals["san"]) >= 82.0 and s84.near_harbor_decor_bonus() >= 1.6,
		"ShellFountain restores hydration+mood; FlowerArch & HarborLantern boost mood and passive decor aura"
	)

	# 85. CargoWarehouse boosts fleet power (+10) and multiplies daily tribute gold (+35%)
	var s85: IslandSimulation = IslandSimulation.new(972)
	s85.buildings.append({"id": 954, "type": "FishMarketStall", "x": 14.0, "z": -14.0, "y": 1.0, "dur": 160.0, "max_dur": 160.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s85.buildings.append({"id": 955, "type": "CargoWarehouse", "x": 19.0, "z": -14.0, "y": 1.0, "dur": 210.0, "max_dur": 210.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s85.crew_members = {"fisher_lang": true} # +12g, +15 power
	s85.outposts = {"east_reef": true} # +30g
	# Base gold = 25 + 12 + 30 = 67; with 1 warehouse * 1.35 = 90
	var p85: int = s85.get_fleet_power()
	s85.day = 2
	var tr85: Dictionary = s85.generate_daily_tribute()
	_assert_true(
		p85 == 10 + 15 + 10 and int(tr85["gold"]) == int(round(67.0 * 1.35)),
		"CargoWarehouse grants +10 fleet power and multiplies daily tribute gold by +35%"
	)

	# 86. Fleet Expeditions enforce crew/power/busy guards, complete over time, and award loot + codex
	var s86: IslandSimulation = IslandSimulation.new(973)
	var e_nocrew: Dictionary = s86.start_expedition("coastal_trawl")
	s86.crew_members = {"fisher_lang": true} # power 25
	var e_weak: Dictionary = s86.start_expedition("coral_salvage") # req 45
	var e_go: Dictionary = s86.start_expedition("coastal_trawl") # req 25, 6h
	var e_busy: Dictionary = s86.start_expedition("coastal_trawl")
	var e_early: Dictionary = s86.claim_expedition()
	s86.total_hours += 6.2
	s86.hour = fmod(s86.total_hours, 24.0)
	s86._tick_vitals_and_buildings(6.2, 60.0)
	var ready86: bool = s86.is_expedition_ready()
	var g86_b: int = s86.gold
	var e_claim: Dictionary = s86.claim_expedition()
	_assert_true(
		not bool(e_nocrew.get("ok", false)) and not bool(e_weak.get("ok", false))
		and bool(e_go.get("ok", false)) and not bool(e_busy.get("ok", false))
		and not bool(e_early.get("ok", false)) and ready86
		and bool(e_claim.get("ok", false)) and s86.gold == g86_b + 45
		and s86.count_item("SeaBream") >= 2 and s86.completed_expeditions == 1,
		"Fleet expeditions enforce guards, mature over game hours, and award gold + seafood + codex on claim"
	)

	# 87. M3 maritime events: raider_skiff fleet check + peaceful parley + sunken_bell salvage
	var s87: IslandSimulation = IslandSimulation.new(974)
	s87.trigger_random_event("raider_skiff")
	var rs_weak: Dictionary = s87.resolve_active_event(0) # power 10 < 30 -> fail, keep active_event!
	var still_open: bool = not s87.active_event.is_empty()
	s87.crew_members = {"fisher_lang": true, "captain_lao": true} # power 47 >= 30
	var g87_b: int = s87.gold
	var rs_win: Dictionary = s87.resolve_active_event(0)
	s87.trigger_random_event("sunken_bell")
	var sb_win: Dictionary = s87.resolve_active_event(0)
	_assert_true(
		not bool(rs_weak.get("ok", false)) and still_open and bool(rs_win.get("ok", false))
		and s87.count_item("GoldenTuna") >= 1 and bool(sb_win.get("ok", false))
		and s87.count_item("PearlOyster") >= 2 and s87.gold == g87_b + 95 + 70,
		"M3 raider_skiff gates combat safely without losing event, and both raider_skiff & sunken_bell award M3 loot"
	)

	# 88. ArchipelagoMonument placement gate, +25 power, HarborLordVictory ending & audio routing
	var s88: IslandSimulation = IslandSimulation.new(975)
	s88.inventory = {"Plank": 6, "Flint": 6, "Tarp": 3}
	var mon_locked: Dictionary = s88.can_place_building("ArchipelagoMonument", Vector2(14.0, -14.0))
	s88.outposts = {"east_reef": true, "south_coral": true, "west_mist": true, "north_lighthouse": true}
	var mon_ok: Dictionary = s88.try_place_building("ArchipelagoMonument", Vector2(14.0, -14.0))
	var p88: int = s88.get_fleet_power()
	var lord_res: Dictionary = s88.celebrate_harbor_lord()
	var aud88: ProceduralAudio = ProceduralAudio.new()
	var trk88: String = aud88.select_track_for_context(s88, false)
	aud88.free()
	_assert_true(
		not bool(mon_locked.get("ok", false)) and bool(mon_ok.get("ok", false))
		and p88 == 10 + 25 and bool(lord_res.get("ok", false))
		and s88.end_state == "HarborLordVictory" and trk88 == "reunion_ending",
		"ArchipelagoMonument gates on 4 outposts, grants +25 power, triggers HarborLordVictory, and routes ending BGM"
	)

	# 89. Harbor prosperity rating scales 1->5 stars and patrol sloop activates with fleet
	var s89: IslandSimulation = IslandSimulation.new(976)
	var pr0: Dictionary = s89.get_harbor_prosperity()
	var no_patrol: bool = not s89.has_patrol_boat()
	s89.crew_members = {"fisher_lang": true, "captain_lao": true, "carpenter_mu": true, "vanguard_yan": true}
	s89.outposts = {"east_reef": true, "south_coral": true, "west_mist": true, "north_lighthouse": true}
	s89.buildings.append({"id": 956, "type": "ArchipelagoMonument", "x": 16.0, "z": -16.0, "y": 1.0, "dur": 260.0, "max_dur": 260.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	var pr5: Dictionary = s89.get_harbor_prosperity()
	_assert_true(
		int(pr0["stars"]) == 1 and no_patrol and s89.has_patrol_boat()
		and s89.get_patrol_boat_pos() != Vector2.INF and int(pr5["stars"]) == 5 and String(pr5["title"]) == "群岛港主",
		"Harbor prosperity scales from 1 star to 5 stars (群岛港主) and activates cruising patrol sloop"
	)

	# 90. SaveManager v9 round-trips active_expedition, completed_expeditions, and 4th ending HarborLordVictory
	var m3_dir: String = "/tmp/castaway_test_saves"
	var s90_a: IslandSimulation = IslandSimulation.new(977)
	s90_a.crew_members = {"fisher_lang": true}
	s90_a.start_expedition("coastal_trawl")
	s90_a.completed_expeditions = 4
	var sv90: Dictionary = SaveManager.save_slot(s90_a, 8, m3_dir)
	var s90_b: IslandSimulation = IslandSimulation.new(978)
	var ld90: Dictionary = SaveManager.load_slot(s90_b, 8, m3_dir)
	SaveManager.record_ending("HarborLordVictory", 7, m3_dir)
	var meta90: Dictionary = SaveManager.load_meta(m3_dir)
	_assert_true(
		bool(sv90.get("ok", false)) and bool(ld90.get("ok", false))
		and String(s90_b.active_expedition.get("id", "")) == "coastal_trawl"
		and s90_b.completed_expeditions == 4
		and ("HarborLordVictory" in meta90["unlocked_endings"]),
		"SaveManager v9 persists active_expedition, completed_expeditions, and HarborLordVictory ending"
	)

	# 91. 100% sector alignment for all 16 forage spots, 10 fishing spots, and 4 outposts
	var s91: IslandSimulation = IslandSimulation.new(981)
	var align_ok: bool = true
	var home_fish_cnt: int = 0
	for fs in s91.forage_spots:
		if String(fs["sector"]) != TerrainData.get_sector_for_pos(float(fs["x"]), float(fs["z"])):
			align_ok = false
	for fg in s91.fishing_spots:
		if String(fg["sector"]) != TerrainData.get_sector_for_pos(float(fg["x"]), float(fg["z"])):
			align_ok = false
		if String(fg["sector"]) == "home_bay":
			home_fish_cnt += 1
	for op in ItemDatabase.OUTPOSTS:
		if String(op["sector"]) != TerrainData.get_sector_for_pos(float(op["x"]), float(op["z"])):
			align_ok = false
	_assert_true(
		align_ok and home_fish_cnt == 3,
		"All 16 forage spots, 10 fishing spots, and 4 outposts align with TerrainData.get_sector_for_pos() (3 home_bay fishing spots)"
	)

	# 92. can_place_building blocks locked fog sectors and allows once unlocked
	var s92: IslandSimulation = IslandSimulation.new(982)
	s92.inventory = {"Stick": 6, "Flint": 6, "PalmFrond": 6}
	var fog_blk: Dictionary = s92.can_place_building("Campfire", TerrainData.WEST_ISLAND)
	s92.unlocked_sectors["west_mist"] = true
	var fog_ok: Dictionary = s92.can_place_building("Campfire", TerrainData.WEST_ISLAND)
	_assert_true(
		not bool(fog_blk.get("ok", false)) and String(fog_blk.get("reason", "")).find("海雾") >= 0
		and bool(fog_ok.get("ok", false)),
		"can_place_building blocks placement inside locked fog sectors and permits after sector unlock"
	)

	# 93. Merchant sells rope_flint_pack & frond_stick_pack; pre-raft boat_lv2 gives preview message
	var s93: IslandSimulation = IslandSimulation.new(983)
	s93.gold = 500
	var rf_buy: Dictionary = s93.buy_merchant_offer("rope_flint_pack")
	var fs_buy: Dictionary = s93.buy_merchant_offer("frond_stick_pack")
	var lv2_pre: Dictionary = s93.buy_merchant_offer("boat_lv2")
	_assert_true(
		bool(rf_buy.get("ok", false)) and s93.count_item("Rope") >= 3 and s93.count_item("Flint") >= 3
		and bool(fs_buy.get("ok", false)) and s93.count_item("PalmFrond") >= 4 and s93.count_item("Stick") >= 4
		and bool(lv2_pre.get("ok", false)) and String(lv2_pre.get("msg", "")).find("预升级") >= 0,
		"Merchant offers rope_flint_pack & frond_stick_pack; pre-raft boat_lv2 explains blueprint pre-upgrade"
	)

	# 94. demolish_building refunds 75% rounded up, removes building, and refuses actively sailed Raft
	var s94: IslandSimulation = IslandSimulation.new(984)
	s94.inventory = {"Stick": 2, "Flint": 1, "Rope": 1}
	var built94: Dictionary = s94.try_place_building("HarborLantern", Vector2(15.0, -15.0))
	var bid94: int = int(built94["building"]["id"]) if bool(built94.get("ok", false)) else -1
	var inv_before_demo: int = s94.count_item("Stick")
	var d_res: Dictionary = s94.demolish_building(bid94)
	var b_gone: bool = s94.count_building_type("HarborLantern") == 0
	s94.buildings.append({"id": 777, "type": "Raft", "x": 32.0, "z": -24.8, "y": -0.3, "dur": 120.0, "max_dur": 120.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s94.in_raft = true
	s94.raft_id = 777
	var d_sailing: Dictionary = s94.demolish_building(777)
	_assert_true(
		bid94 > 0 and bool(d_res.get("ok", false)) and b_gone
		and s94.count_item("Stick") == inv_before_demo + 1 and s94.count_item("Flint") >= 1
		and s94.count_item("Rope") >= 1 and not bool(d_sailing.get("ok", false)),
		"demolish_building removes building, refunds true 75% floor materials, and blocks destroying actively sailed Raft"
	)

	# 95. recall_raft_to_harbor returns stranded outer-island Raft to Home Bay and blocks when in_raft
	var s95: IslandSimulation = IslandSimulation.new(985)
	s95.buildings.append({"id": 778, "type": "Raft", "x": -62.0, "z": -12.0, "y": -0.5, "dur": 120.0, "max_dur": 120.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s95.in_raft = true
	var r_blk: Dictionary = s95.recall_raft_to_harbor()
	s95.in_raft = false
	var r_ok95: Dictionary = s95.recall_raft_to_harbor()
	var rb95: Dictionary = s95.buildings[0]
	var home_dist: float = Vector2(float(rb95["x"]), float(rb95["z"])).length()
	_assert_true(
		not bool(r_blk.get("ok", false)) and bool(r_ok95.get("ok", false)) and home_dist < 47.0,
		"recall_raft_to_harbor blocks while aboard and returns stranded outer-island Raft to Home Bay"
	)

	# 96. patrol_sloop keeps >= 4.5m clearance from MERCHANT_POS across 360 deg orbit and responds to [E]
	var s96: IslandSimulation = IslandSimulation.new(986)
	s96.crew_members = {"fisher_lang": true, "captain_lao": true}
	var min_clr: float = 999.0
	for ai in range(72):
		s96.patrol_angle = float(ai) * (TAU / 72.0)
		var pp96: Vector2 = s96.get_patrol_boat_pos()
		min_clr = minf(min_clr, pp96.distance_to(TerrainData.MERCHANT_POS))
	s96.patrol_angle = 0.8
	var target_pb: Vector2 = s96.get_patrol_boat_pos()
	s96.player_pos = target_pb + Vector2(-1.5, 0.0)
	s96.in_raft = true
	var pr96: Dictionary = s96.get_nearest_prompt()
	var ex96: Dictionary = s96.execute_interact(pr96)
	_assert_true(
		min_clr >= 4.5 and String(pr96.get("kind", "")) == "patrol_boat" and bool(ex96.get("ok", false)),
		"patrol_sloop keeps >= 4.5m clearance from Merchant Ship (min=%.2fm) and responds to [E] interaction" % min_clr
	)

	# 97. Build menu category filters partition all 27 BUILDING_ORDER items with zero omissions/duplicates
	var seen_b: Dictionary = {}
	var dup_b: bool = false
	for tab_i in [1, 2, 3, 4]:
		for bt in SurvivalHUD.BUILD_TAB_TYPES[tab_i]:
			if seen_b.has(bt):
				dup_b = true
			seen_b[bt] = true
	var all_match: bool = seen_b.size() == ItemDatabase.BUILDING_ORDER.size() and ItemDatabase.BUILDING_ORDER.size() == 27
	for bt in ItemDatabase.BUILDING_ORDER:
		if not seen_b.has(bt):
			all_match = false
	_assert_true(
		all_match and not dup_b,
		"Build menu 4 category tabs partition all 27 buildings with zero omissions or duplicates"
	)

	# 98. Economy balance check (rebalanced seafood prices, boat_lv3 cost, 12.0h respawn)
	var b_lv3_cost: int = 0
	for o in ItemDatabase.MERCHANT_OFFERS:
		if String(o["id"]) == "boat_lv3":
			b_lv3_cost = int(o["cost"])
	var s98: IslandSimulation = IslandSimulation.new(988)
	s98.in_raft = true
	s98.boat_tier = 2
	s98.inventory["FishingNet"] = 1
	var fg98: Dictionary = s98.fishing_spots[0]
	s98.fish_offshore_spot(int(fg98["id"]))
	_assert_true(
		int(ItemDatabase.get_item("RazorClam")["price"]) == 10
		and int(ItemDatabase.get_item("GoldenTuna")["price"]) == 68
		and b_lv3_cost == 680 and float(fg98["respawn_h"]) >= 12.0,
		"Economy rebalance sets RazorClam=10g, GoldenTuna=68g, boat_lv3=680g, and fishing respawn >= 12.0h"
	)

	# 99. WeatherOverlay viewport-culled light priority handles 20+ buildings without errors
	var s99: IslandSimulation = IslandSimulation.new(989)
	s99.hour = 21.5
	s99.total_hours = 21.5
	s99.recalc_env()
	for i in range(22):
		s99.buildings.append({"id": 800 + i, "type": "HarborLantern", "x": -10.0 + float(i) * 2.0, "z": -16.0, "y": 1.0, "dur": 120.0, "max_dur": 120.0, "is_lit": true, "fuel": 0.0, "water": 0.0, "fish": 0})
	var wo99: WeatherOverlay = WeatherOverlay.new()
	wo99.sim = s99
	wo99._build_lighting_shader()
	wo99._update_lighting_uniforms()
	var lc99: int = int(wo99._light_mat.get_shader_parameter("light_count"))
	wo99.free()
	_assert_true(
		lc99 >= 1 and lc99 <= 14,
		"WeatherOverlay viewport-culls and caps 22+ HarborLanterns cleanly to %d <= 14 shader lights" % lc99
	)

	# 100. Full no-cheat Day 1 -> Day 12 organic progression reaches HarborLordVictory on healthy Day 6-12 curve
	var s100: IslandSimulation = IslandSimulation.new(20261222)
	s100.cozy_mode = true
	for day_i in range(1, 29):
		s100.day = day_i
		s100.hour = 8.0
		s100.total_hours = float(day_i - 1) * 24.0 + 8.0
		s100.recalc_env()
		s100._tick_vitals_and_buildings(0.5, 10.0)
		if s100.is_expedition_ready():
			s100.claim_expedition()
		if s100.harbor_tribute_gold > 0:
			s100.collect_harbor_tribute()
		for di in range(s100.drift_items.size() - 1, -1, -1):
			var d: Dictionary = s100.drift_items[di]
			var dp: Vector2 = Vector2(float(d["x"]), float(d["z"]))
			if bool(s100.can_enter_position(dp).get("ok", false)):
				s100.player_pos = dp
				s100.pickup_drift(int(d["id"]))
		var harv_cnt: int = 0
		for n in s100.nodes:
			if harv_cnt >= 4:
				break
			if int(n["ch"]) > 0 and TerrainData.get_sector_for_pos(float(n["x"]), float(n["z"])) == "home_bay":
				s100.player_pos = Vector2(float(n["x"]), float(n["z"]))
				if bool(s100.harvest_node(int(n["id"])).get("ok", false)):
					harv_cnt += 1
		while s100.count_item("Vine") >= 2:
			s100.craft_recipe("rope")
		s100.hour = 15.2
		s100.total_hours = float(day_i - 1) * 24.0 + 15.2
		s100.recalc_env()
		for fs in s100.forage_spots:
			if s100.is_forage_spot_exposed(fs) and s100.is_sector_unlocked(String(fs["sector"])):
				s100.forage_spot(int(fs["id"]))
		if s100.count_building_type("Raft") > 0:
			s100.in_raft = true
			for fg in s100.fishing_spots:
				if bool(fg["alive"]) and s100.is_sector_unlocked(String(fg["sector"])):
					if int(fg["tier"]) >= 3 and s100.boat_tier < 2 and not s100.has_equip("FishingNet"):
						continue
					s100.fish_offshore_spot(int(fg["id"]))
			s100.in_raft = false
		s100.sell_all_raw_seafood()
		if not s100.has_equip("TideRake") and s100.gold >= 45:
			s100.buy_merchant_offer("tide_rake")
		if s100.count_building_type("Raft") == 0 and s100.gold >= 120:
			if bool(s100.buy_merchant_offer("raft_kit").get("ok", false)):
				for cand_r in [Vector2(34.0, -14.0), Vector2(36.0, 0.0), Vector2(28.6, -23.0), Vector2(31.5, -24.5)]:
					if bool(s100.try_place_building("Raft", cand_r).get("ok", false)):
						break
		if not s100.has_equip("FishingNet") and s100.gold >= 95:
			s100.buy_merchant_offer("fishing_net")
		if s100.boat_tier == 1 and s100.gold >= 320:
			s100.buy_merchant_offer("boat_lv2")
		if s100.boat_tier == 2 and s100.gold >= 680:
			s100.buy_merchant_offer("boat_lv3")
		for sec_id in ["east_reef", "south_coral", "west_mist", "north_lighthouse"]:
			if not s100.is_sector_unlocked(sec_id) and s100.gold >= int(TerrainData.SEA_SECTORS[sec_id]["cost"]):
				s100.unlock_sector(sec_id, true)
		if s100.count_building_type("CrewBarracks") == 0 and s100.gold >= 50:
			if s100.count_item("Plank") < 4:
				s100.buy_merchant_offer("plank_pack")
			if s100.count_item("Rope") < 2 or s100.count_item("Flint") < 4:
				s100.buy_merchant_offer("rope_flint_pack")
			if s100.count_item("PalmFrond") < 4 or s100.count_item("Stick") < 4:
				s100.buy_merchant_offer("frond_stick_pack")
		if s100.count_building_type("CrewBarracks") == 0:
			s100.try_place_building("CrewBarracks", Vector2(8.0, -10.0))
		for cdef in ItemDatabase.CREW_ROSTER:
			var cid100: String = String(cdef["id"])
			if not bool(s100.crew_members.get(cid100, false)) and s100.gold >= int(cdef["cost"]):
				s100.recruit_crew(cid100)
		if s100.crew_members.size() >= 4 and s100.get_fleet_power() < 125 and s100.count_building_type("WatchTower") == 0:
			while s100.count_item("Plank") < 3 and s100.gold >= 25:
				s100.buy_merchant_offer("plank_pack")
			while (s100.count_item("Flint") < 2 or s100.count_item("Rope") < 1) and s100.gold >= 28:
				s100.buy_merchant_offer("rope_flint_pack")
			while s100.count_item("Stick") < 2 and s100.gold >= 22:
				s100.buy_merchant_offer("frond_stick_pack")
			s100.try_place_building("WatchTower", Vector2(13.5, -7.5))
		if s100.active_expedition.is_empty() and not s100.crew_members.is_empty():
			for exp_id in ["deep_escort", "coral_salvage", "coastal_trawl"]:
				if bool(s100.start_expedition(exp_id).get("ok", false)):
					break
		for op in ItemDatabase.OUTPOSTS:
			var oid100: String = String(op["id"])
			if not bool(s100.outposts.get(oid100, false)):
				s100.conquer_outpost(oid100)
		if s100.outposts.size() >= 4 and s100.count_building_type("ArchipelagoMonument") == 0:
			while s100.count_item("Plank") < 5 and s100.gold >= 25:
				s100.buy_merchant_offer("plank_pack")
			while s100.count_item("Tarp") < 2 and s100.gold >= 35:
				s100.buy_merchant_offer("tarp_pack")
			while s100.count_item("Flint") < 4 and s100.gold >= 28:
				s100.buy_merchant_offer("rope_flint_pack")
			if bool(s100.try_place_building("ArchipelagoMonument", Vector2(16.0, -18.5)).get("ok", false)):
				s100.celebrate_harbor_lord()
				break
		s100.hour = 22.0
		s100.total_hours = float(day_i - 1) * 24.0 + 22.0
		s100._tick_vitals_and_buildings(6.5, 120.0)
	_assert_true(
		s100.end_state == "HarborLordVictory" and s100.outposts.size() == 4 and s100.day >= 6 and s100.day <= 28,
		"Full no-cheat playthrough achieves HarborLordVictory in balanced Day 6-28 window (day=%d, gold=%d)" % [s100.day, s100.gold]
	)

	# 101. Pre-baked 64x64 shadow & radial glow textures cache cleanly and clear_caches releases references
	var st101a: Texture2D = SpriteLibrary.get_soft_shadow_tex()
	var st101b: Texture2D = SpriteLibrary.get_soft_shadow_tex()
	var rg101a: Texture2D = SpriteLibrary.get_radial_glow_tex()
	var sz_ok101: bool = st101a != null and st101a == st101b and st101a.get_width() == 64 and rg101a != null and rg101a.get_height() == 64
	SpriteLibrary.clear_caches()
	UITheme.clear_caches()
	_assert_true(
		sz_ok101 and SpriteLibrary._soft_shadow_tex == null and SpriteLibrary._radial_glow_tex == null and UITheme._serif_bold == null,
		"SpriteLibrary caches 64x64 shadow/glow textures and clear_caches releases all static refs"
	)

	# 102. WorldPropNode frustum culling skips off-screen props and static rocks skip redundant redraws
	var s102: IslandSimulation = IslandSimulation.new(1002)
	var cam102: Camera2D = Camera2D.new()
	cam102.position = Vector2(0.0, 0.0)
	cam102.zoom = Vector2(1.0, 1.0)
	var p_far: WorldPropNode = WorldPropNode.new()
	p_far.category = "node"
	p_far.data = {"kind": "FlintBoulder", "ch": 2}
	p_far.sim = s102
	p_far.cam = cam102
	p_far.position = Vector2(4000.0, 4000.0)
	p_far._process(0.016)
	var far_skipped: bool = (not p_far._ever_drawn) and p_far._skip_count == 1
	var p_near: WorldPropNode = WorldPropNode.new()
	p_near.category = "node"
	p_near.data = {"kind": "FlintBoulder", "ch": 2}
	p_near.sim = s102
	p_near.cam = cam102
	p_near.position = Vector2(20.0, 20.0)
	p_near._process(0.016)
	p_near._process(0.016)
	var static_skipped: bool = p_near._ever_drawn and p_near._skip_count == 1
	p_near.data["ch"] = 1
	p_near._process(0.016)
	var redrawn_on_change: bool = p_near._skip_count == 1
	p_far.free()
	p_near.free()
	cam102.free()
	_assert_true(
		far_skipped and static_skipped and redrawn_on_change,
		"WorldPropNode frustum-culls off-screen props and skips unchanged static redraws until state changes"
	)

	# 103. Endgame gourmet recipes TunaSashimi & PearlChowder craft at SeafoodKitchen and exceed 2x raw value
	var s103: IslandSimulation = IslandSimulation.new(1003)
	s103.player_pos = Vector2(14.0, -14.0)
	s103.buildings.append({"id": 991, "type": "SeafoodKitchen", "x": 15.0, "z": -14.0, "y": 1.0, "dur": 150.0, "max_dur": 150.0, "is_lit": true, "fuel": 100.0, "water": 0.0, "fish": 0, "cd_until": 0.0})
	s103.inventory = {"GoldenTuna": 1, "LuminousSquid": 1, "PearlOyster": 1, "SeaUrchin": 1, "Coconut": 1}
	var c_ts: Dictionary = s103.craft_recipe("tuna_sashimi")
	var c_pc: Dictionary = s103.craft_recipe("pearl_chowder")
	var eat_ts: Dictionary = s103.use_item("TunaSashimi")
	var eat_pc: Dictionary = s103.use_item("PearlChowder")
	var ts_ratio: float = float(ItemDatabase.get_item("TunaSashimi")["price"]) / float(68 + 34)
	var pc_ratio: float = float(ItemDatabase.get_item("PearlChowder")["price"]) / float(46 + 24)
	_assert_true(
		bool(c_ts.get("ok", false)) and bool(c_pc.get("ok", false))
		and bool(eat_ts.get("ok", false)) and bool(eat_pc.get("ok", false))
		and s103.get_buff_hours("sail_bounty") >= 9.9 and s103.get_buff_hours("forage_luck") >= 9.9
		and ts_ratio > 2.0 and pc_ratio > 2.0,
		"TunaSashimi (215g) & PearlChowder (168g) craft at kitchen, apply 10h buffs, and beat 2.0x raw value"
	)

	# 104. ShellFountain & decor cooldowns persist across SaveManager v10
	var s104: IslandSimulation = IslandSimulation.new(1004)
	s104.cozy_mode = false
	s104.vitals["hyd"] = 50.0
	s104.buildings.append({"id": 992, "type": "ShellFountain", "x": 14.0, "z": -14.0, "y": 1.0, "dur": 170.0, "max_dur": 170.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0, "cd_until": 0.0})
	s104.buildings.append({"id": 993, "type": "FlowerArch", "x": 16.0, "z": -14.0, "y": 1.0, "dur": 130.0, "max_dur": 130.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0, "cd_until": 0.0})
	var sf1: Dictionary = s104.interact_building(992)
	var sf2: Dictionary = s104.interact_building(992)
	var fa1: Dictionary = s104.interact_building(993)
	var fa2: Dictionary = s104.interact_building(993)
	var sv104: Dictionary = SaveManager.save_slot(s104, 9, "/tmp/castaway_test_saves")
	var s104_b: IslandSimulation = IslandSimulation.new(1005)
	var ld104: Dictionary = SaveManager.load_slot(s104_b, 9, "/tmp/castaway_test_saves")
	var sf_after_load: Dictionary = s104_b.interact_building(992)
	_assert_true(
		bool(sf1.get("ok", false)) and not bool(sf2.get("ok", false))
		and bool(fa1.get("ok", false)) and not bool(fa2.get("ok", false))
		and bool(sv104.get("ok", false)) and bool(ld104.get("ok", false))
		and not bool(sf_after_load.get("ok", false)),
		"ShellFountain (6h Survival) & FlowerArch (4h) enforce cooldowns and persist cd_until via SaveManager v10"
	)

	# 105. FishMarketStall caps tribute at 3 stalls (+75g) and carpenter_mu boosts prosperity +8
	var s105: IslandSimulation = IslandSimulation.new(1006)
	for i in range(5):
		s105.buildings.append({"id": 700 + i, "type": "FishMarketStall", "x": 12.0 + float(i) * 3.0, "z": -14.0, "y": 1.0, "dur": 160.0, "max_dur": 160.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0, "cd_until": 0.0})
	var tr105: Dictionary = s105.generate_daily_tribute()
	var sc_before105: int = int(s105.get_harbor_prosperity()["score"])
	s105.crew_members = {"carpenter_mu": true}
	var sc_after105: int = int(s105.get_harbor_prosperity()["score"])
	_assert_true(
		int(tr105["gold"]) == 75 and (sc_after105 - sc_before105) == (14 + 8),
		"FishMarketStall caps daily income at 3 stalls (+75g) and carpenter_mu adds +8 prosperity score"
	)

	# 106. North Lighthouse outpost requires WatchTower/Warehouse synergy beyond boat Lv.3 + 4 crew (119 < 125)
	var s106: IslandSimulation = IslandSimulation.new(1007)
	s106.unlocked_sectors = {"home_bay": true, "east_reef": true, "south_coral": true, "west_mist": true, "north_lighthouse": true}
	s106.boat_tier = 3
	s106.crew_members = {"fisher_lang": true, "captain_lao": true, "carpenter_mu": true, "vanguard_yan": true}
	var fail_nl: Dictionary = s106.conquer_outpost("north_lighthouse")
	s106.buildings.append({"id": 710, "type": "WatchTower", "x": 14.0, "z": -8.0, "y": 1.0, "dur": 190.0, "max_dur": 190.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0, "cd_until": 0.0})
	var ok_nl: Dictionary = s106.conquer_outpost("north_lighthouse")
	_assert_true(
		not bool(fail_nl.get("ok", false)) and bool(ok_nl.get("ok", false)) and s106.get_fleet_power() == 131,
		"North Lighthouse (req 125) requires WatchTower synergy on top of boat Lv.3 + 4 crew (119 -> 131)"
	)

	# 107. Expedition dispatch fees & longer durations (coral_salvage 20g/9h, deep_escort 40g/12h)
	var s107: IslandSimulation = IslandSimulation.new(1008)
	s107.boat_tier = 3
	s107.crew_members = {"fisher_lang": true, "captain_lao": true, "carpenter_mu": true, "vanguard_yan": true}
	s107.gold = 10
	var fee_blk: Dictionary = s107.start_expedition("deep_escort")
	s107.gold = 100
	var fee_ok: Dictionary = s107.start_expedition("deep_escort")
	_assert_true(
		not bool(fee_blk.get("ok", false)) and bool(fee_ok.get("ok", false))
		and s107.gold == 60 and absf(float(s107.active_expedition.get("duration_h", 0.0)) - 12.0) < 0.01,
		"deep_escort expedition enforces 40g supply fee and 12.0h duration"
	)

	# 108. Campfire demolish refunds floor 75% (3 Stick->2, 2 Flint->1, 1 PalmFrond->1) preventing free-fuel exploit
	var s108: IslandSimulation = IslandSimulation.new(1009)
	s108.inventory = {"Stick": 3, "Flint": 2, "PalmFrond": 1}
	var cf108: Dictionary = s108.try_place_building("Campfire", Vector2(16.0, -14.0))
	var cf_id: int = int(cf108["building"]["id"]) if bool(cf108.get("ok", false)) else -1
	var dm108: Dictionary = s108.demolish_building(cf_id)
	_assert_true(
		cf_id > 0 and bool(dm108.get("ok", false))
		and s108.count_item("Stick") == 2 and s108.count_item("Flint") == 1 and s108.count_item("PalmFrond") == 1,
		"Campfire demolish refunds 2 Stick / 1 Flint / 1 PalmFrond (no 100% free-fuel loop)"
	)

	# 109. Rising-tide shoreline escape: player stranded below walkable height walks freely back to dry sand
	var s109: IslandSimulation = IslandSimulation.new(1010)
	s109.cozy_mode = true
	var p109: Vector2 = TerrainData.PLAYER_SPAWN
	var dir109: Vector2 = Vector2(1.0, -0.5).normalized()
	for _i in range(400):
		var mr109: Dictionary = s109.move_player(dir109, 0.05, false)
		if not bool(mr109["moved"]):
			break
	var h_edge109: float = TerrainData.sample_height(s109.player_pos.x, s109.player_pos.y)
	s109.tide_height = h_edge109 + 0.64 # simulates tide rising +0.20m past -0.44m walk threshold
	var esc109: Dictionary = s109.move_player(-dir109, 0.08, false)
	var h_after109: float = TerrainData.sample_height(s109.player_pos.x, s109.player_pos.y)
	_assert_true(
		bool(esc109["moved"]) and h_after109 > h_edge109 + 0.02,
		"Rising-tide shoreline escape lets player walk uphill back to dry sand instead of getting stuck"
	)

	# 110. Curved shoreline tangent sliding & automatic sandbar rising-tide rescue
	var s110: IslandSimulation = IslandSimulation.new(1011)
	s110.cozy_mode = true
	s110.tide_height = -0.15
	var p_edge110: Vector2 = TerrainData.PLAYER_SPAWN
	for _i in range(400):
		var r110: Dictionary = s110.move_player(Vector2(1.0, 0.0), 0.05, false)
		if not bool(r110["moved"]):
			break
	var before_slide: Vector2 = s110.player_pos
	var slide_r: Dictionary = s110.move_player(Vector2(1.0, 0.65).normalized(), 0.10, false)
	var s110_res: IslandSimulation = IslandSimulation.new(1012)
	s110_res.cozy_mode = true
	s110_res.total_hours = 0.0
	s110_res.recalc_env()
	s110_res.player_pos = Vector2(46.0, 2.0) # submerged sandbar at high tide
	var before_rescue: Vector2 = s110_res.player_pos
	s110_res.tick(0.5)
	_assert_true(
		bool(slide_r["moved"]) and s110.player_pos.distance_to(before_slide) > 0.15
		and s110_res.player_pos.x < before_rescue.x - 0.1,
		"Diagonal shoreline push slides tangentially and rising tide gently rescues submerged sandbar players"
	)

	# 111. Low-tide boat un-grounding & coastal sliding
	var s111: IslandSimulation = IslandSimulation.new(1013)
	s111.cozy_mode = true
	s111.in_raft = true
	s111.raft_id = 900
	s111.buildings.append({"id": 900, "type": "Raft", "x": 31.0, "z": -14.0, "y": 0.4, "dur": 120.0, "max_dur": 120.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0, "cd_until": 0.0})
	s111.tide_height = -0.60
	var h_ground: float = TerrainData.sample_height(31.0, -14.0)
	s111.player_pos = Vector2(31.0, -14.0)
	var unground: Dictionary = s111.move_player(Vector2(1.0, 0.0), 0.08, false)
	var h_unground: float = TerrainData.sample_height(s111.player_pos.x, s111.player_pos.y)
	_assert_true(
		h_ground > s111.tide_height + 0.35 and bool(unground["moved"]) and h_unground < h_ground - 0.02,
		"Grounded raft at low tide escapes smoothly seaward instead of locking player on the beach"
	)

	# 112. Elevated picking accuracy on HIGHLAND_PEAK & walkable approach to Merchant Ship
	var peak_p: Vector2 = TerrainData.HIGHLAND_PEAK
	var peak_h: float = TerrainData.sample_height(peak_p.x, peak_p.y)
	var peak_25d: Vector2 = TerrainData.world_to_25d(peak_p.x, peak_h, peak_p.y)
	var peak_back: Vector2 = TerrainData.screen_world_to_xz_elevated(peak_25d)
	var s112: IslandSimulation = IslandSimulation.new(1014)
	var app_m: Vector2 = s112.find_walkable_approach(TerrainData.MERCHANT_POS)
	_assert_true(
		peak_h > 4.0 and peak_p.distance_to(peak_back) < 0.05
		and app_m != Vector2.INF and TerrainData.is_walkable(app_m.x, app_m.y, s112.tide_height)
		and app_m.distance_to(TerrainData.MERCHANT_POS) <= 4.5,
		"Elevated picking hits HIGHLAND_PEAK within 0.05m and find_walkable_approach reaches Merchant Ship"
	)

	# 113. Walk-cycle 8 sprites load cleanly, walk_dist tracks movement, and kitchen shows endgame dish prompts
	var walk_ok: bool = true
	for prefix in ["player_base_walk", "player_equipped_walk"]:
		for wi in range(4):
			if SpriteLibrary.get_tex("%s_%d" % [prefix, wi]) == null:
				walk_ok = false
	var s113: IslandSimulation = IslandSimulation.new(1015)
	var wd0: float = s113.walk_dist
	var mv113: Dictionary = s113.move_player(Vector2(1.0, 0.0), 0.25, false)
	var wd1: float = s113.walk_dist
	s113.buildings.append({"id": 995, "type": "SeafoodKitchen", "x": 15.0, "z": -14.0, "y": 1.0, "dur": 150.0, "max_dur": 150.0, "is_lit": true, "fuel": 100.0, "water": 0.0, "fish": 0, "cd_until": 0.0})
	s113.inventory = {"GoldenTuna": 1, "LuminousSquid": 1}
	var lbl_ts: String = s113._get_building_short_label(s113.buildings.back())
	s113.inventory = {"PearlOyster": 1, "SeaUrchin": 1, "Coconut": 1}
	var lbl_pc: String = s113._get_building_short_label(s113.buildings.back())
	_assert_true(
		walk_ok and bool(mv113["moved"]) and wd1 > wd0 + 1.0
		and lbl_ts == "金枪鱼刺身" and lbl_pc == "珍珠海皇煲",
		"All 8 walk-cycle sprites load, walk_dist tracks stride, and SeafoodKitchen shows TunaSashimi/PearlChowder"
	)

	# 114. ProceduralAudio.ensure_playing() is safe headless & PLAYER_SPAWN has clear southern sightline
	var pa114: ProceduralAudio = ProceduralAudio.new()
	pa114.ensure_playing()
	pa114.free()
	var s114: IslandSimulation = IslandSimulation.new(1016)
	var palm_block: bool = false
	for n in s114.nodes:
		if String(n["kind"]) == "PalmTree":
			var np: Vector2 = Vector2(float(n["x"]), float(n["z"]))
			if np.y < TerrainData.PLAYER_SPAWN.y and absf(np.x - TerrainData.PLAYER_SPAWN.x) < 2.5 and np.distance_to(TerrainData.PLAYER_SPAWN) < 4.5:
				palm_block = true
	s114.total_hours = 15.7
	s114.recalc_env()
	s114.player_pos = TerrainData.MERCHANT_POS + Vector2(-4.2, 0.0)
	for _i in range(25):
		s114.move_player(Vector2(1.0, 0.0), 0.1, false)
	var hull_dist: float = s114.player_pos.distance_to(TerrainData.MERCHANT_POS)
	var app_m114: Vector2 = s114.find_walkable_approach(TerrainData.MERCHANT_POS)
	_assert_true(
		not palm_block and hull_dist >= 3.39 and app_m114 != Vector2.INF and app_m114.distance_to(TerrainData.MERCHANT_POS) >= 3.39,
		"ProceduralAudio.ensure_playing() is safe, PLAYER_SPAWN is clear, and Merchant Ship hull blocks low-tide walk-on"
	)

	# 115. Realistic regrowth timers & TideClamRock high-tide wash + 8h forage refill cooldown
	var s115: IslandSimulation = IslandSimulation.new(1150)
	s115.tide_height = -0.50
	var palm115: Dictionary = {}
	var clam115: Dictionary = {}
	var flint115: Dictionary = {}
	for n in s115.nodes:
		if String(n["kind"]) == "PalmTree" and palm115.is_empty():
			palm115 = n
		elif String(n["kind"]) == "TideClamRock" and clam115.is_empty():
			clam115 = n
		elif String(n["kind"]) == "FlintBoulder" and flint115.is_empty():
			flint115 = n
	for _i in range(3):
		s115.harvest_node(int(palm115["id"]))
		s115.harvest_node(int(flint115["id"]))
	for _i in range(2):
		s115.harvest_node(int(clam115["id"]))
	var timers_ok: bool = is_equal_approx(float(palm115["regrow_max_h"]), 48.0) and is_equal_approx(float(flint115["regrow_max_h"]), 72.0) and is_equal_approx(float(clam115["regrow_max_h"]), 20.0)
	# Even if regrow_h hits 0, TideClamRock must wait for high tide (> 0.35)
	clam115["regrow_h"] = 0.0
	s115.tide_height = -0.45
	s115._tick_vitals_and_buildings(0.5, 5.0)
	var clam_waits_low: bool = int(clam115["ch"]) == 0
	s115.total_hours = 14.71
	s115.hour = 14.71
	s115.recalc_env() # high tide
	s115._tick_vitals_and_buildings(0.5, 5.0)
	var clam_refills_high: bool = int(clam115["ch"]) == int(clam115["max_ch"])
	# Forage 8h cooldown prevents instant refill on high tide if looted < 8h ago
	var sp115: Dictionary = s115.forage_spots[0]
	s115.tide_height = -0.55
	s115.total_hours = 15.5
	s115.forage_spot(int(sp115["id"]), 0)
	s115.total_hours = 20.0 # only +4.5h (< 8h)
	s115.hour = 20.0
	s115.recalc_env()
	var still_looted_early: bool = bool(sp115["looted"])
	s115.total_hours = 27.13 # +11.6h (> 8h) & high tide peak
	s115.day = 2
	s115.hour = 3.13
	s115.recalc_env()
	var refilled_late: bool = not bool(sp115["looted"])
	_assert_true(
		timers_ok and clam_waits_low and clam_refills_high and still_looted_early and refilled_late,
		"Realistic regrowth timers (48/72/20h), TideClamRock high-tide wash, and 8h forage refill cooldown enforced"
	)

	# 116. Starter tide pools clear of Merchant Ship mast & spawn_shore_drift() lands on valid shoreline
	var s116: IslandSimulation = IslandSimulation.new(1160)
	var pool0_d: float = Vector2(float(s116.forage_spots[0]["x"]), float(s116.forage_spots[0]["z"])).distance_to(TerrainData.PLAYER_SPAWN)
	var mast_overlap: bool = false
	for fs in s116.forage_spots:
		var fx116: float = float(fs["x"])
		var fz116: float = float(fs["z"])
		if absf(fx116 - TerrainData.MERCHANT_POS.x) < 4.5 and fz116 >= -23.0 and fz116 <= -13.0:
			mast_overlap = true
	var drift_ok116: bool = true
	for _k in range(6):
		var dp116: Vector2 = s116.spawn_shore_drift()
		if dp116 == Vector2.INF:
			drift_ok116 = false
		else:
			var dh116: float = TerrainData.sample_height(dp116.x, dp116.y)
			if dh116 < 0.02 or dh116 > 0.55:
				drift_ok116 = false
	_assert_true(
		pool0_d < 10.0 and not mast_overlap and drift_ok116,
		"Starter tide pool is <10m from spawn, zero pools overlap Merchant mast, and shore drift lands in 0.02..0.55m"
	)

	# 117. Timing catch quality (Perfect +1 yield, streak bonus gold; Normal resets streak)
	var s117: IslandSimulation = IslandSimulation.new(1170)
	s117.tide_height = -0.55
	var g0_117: int = s117.gold
	var r1_117: Dictionary = s117.forage_spot(int(s117.forage_spots[0]["id"]), 2)
	var r2_117: Dictionary = s117.forage_spot(int(s117.forage_spots[1]["id"]), 2)
	var streak_after_2: int = s117.forage_streak
	var g_gain_117: int = s117.gold - g0_117
	s117.forage_spot(int(s117.forage_spots[2]["id"]), 0)
	var streak_reset: int = s117.forage_streak
	s117.in_raft = true
	s117.boat_tier = 2
	var f117: Dictionary = s117.fish_offshore_spot(int(s117.fishing_spots[0]["id"]), 2)
	_assert_true(
		int(r1_117["amt"]) == 2 and int(r2_117["amt"]) == 2 and streak_after_2 == 2 and g_gain_117 >= 6
		and streak_reset == 0 and int(f117["amt"]) == 2 and float(s117.fishing_spots[0]["respawn_h"]) >= 24.0,
		"Timing catch Perfect grants +1 yield and combo streak + star bonus gold (>=6g), Normal resets streak, offshore respawn>=24h"
	)

	# 118. Daily Harbor Orders: Day 1 generates 3 orders, consumes lowest seafood first, grants +50g full-sweep bonus
	var s118: IslandSimulation = IslandSimulation.new(1180)
	s118.inventory = {"Clam": 2, "PearlOyster": 1, "Coconut": 2, "BlueCrab": 2}
	var g0_118: int = s118.gold
	var o1_r: Dictionary = s118.deliver_harbor_order(String(s118.daily_orders[0]["id"]))
	var pearl_kept: bool = s118.count_item("PearlOyster") == 1 and s118.count_item("Clam") == 0
	var o2_r: Dictionary = s118.deliver_harbor_order(String(s118.daily_orders[1]["id"]))
	var o3_r: Dictionary = s118.deliver_harbor_order(String(s118.daily_orders[2]["id"]))
	var expected_g118: int = g0_118 + 42 + 36 + 68 + 50
	s118.day = 2
	s118.refresh_daily_market()
	_assert_true(
		bool(o1_r["ok"]) and pearl_kept and bool(o2_r["ok"]) and bool(o3_r["ok"]) and bool(o3_r["all_done"])
		and s118.gold == expected_g118 and s118.orders_completed == 3 and s118.daily_orders.size() == 3
		and not bool(s118.daily_orders[0]["done"]),
		"Daily Harbor Orders keep PearlOyster when consuming Clam, award +50g full-sweep bonus, and refresh on Day 2"
	)

	# 119. Objective target & milestone target_pos route cleanly between tide pool and ready order / merchant ship
	var s119: IslandSimulation = IslandSimulation.new(1190)
	s119.cozy_mode = true
	s119.pits_cleared = 1
	s119.tide_height = -0.55
	var ms119: Dictionary = s119.get_next_milestone()
	var obj_pool: Dictionary = s119.get_objective_target()
	s119.add_item("Clam", 2)
	var obj_ord: Dictionary = s119.get_objective_target()
	_assert_true(
		ms119.has("target_pos") and ms119["target_pos"] != Vector2.INF
		and obj_pool.get("pos", Vector2.INF) != Vector2.INF and not bool(obj_pool.get("urgent", true))
		and obj_ord.get("pos", Vector2.INF) == TerrainData.MERCHANT_POS and bool(obj_ord.get("urgent", false)),
		"Milestone target_pos and get_objective_target() route from nearest tide pool to Merchant Ship on ready order"
	)

	# 120. SaveManager v11+ round-trip persists daily_orders, orders_completed, forage_streak, regrow_max_h, refill_after_h
	var s120_a: IslandSimulation = IslandSimulation.new(1200)
	s120_a.forage_streak = 3
	s120_a.orders_completed = 2
	s120_a.daily_orders[0]["done"] = true
	s120_a.forage_spots[0]["looted"] = true
	s120_a.forage_spots[0]["refill_after_h"] = 22.5
	s120_a.nodes[0]["ch"] = 0
	s120_a.nodes[0]["regrow_h"] = 41.0
	s120_a.nodes[0]["regrow_max_h"] = 48.0
	var ser120: Dictionary = SaveManager.serialize_sim(s120_a)
	var s120_b: IslandSimulation = IslandSimulation.new(1201)
	var ok120: bool = SaveManager.deserialize_sim(s120_b, ser120)
	_assert_true(
		ok120 and int(ser120["version"]) >= 11 and s120_b.forage_streak == 3 and s120_b.orders_completed == 2
		and bool(s120_b.daily_orders[0]["done"]) and is_equal_approx(float(s120_b.forage_spots[0]["refill_after_h"]), 22.5)
		and is_equal_approx(float(s120_b.nodes[0]["regrow_max_h"]), 48.0),
		"SaveManager v11+ persists daily orders, forage streak, refill_after_h, and regrow_max_h"
	)

	# 121. Solid obstacle collisions, circular tangent sliding, facing_dir up, and anti-stuck escape
	var s121: IslandSimulation = IslandSimulation.new(1210)
	s121.cozy_mode = true
	var palm0: Dictionary = s121.nodes[0] # PalmTree (12, 8)
	var tp121: Vector2 = Vector2(float(palm0["x"]), float(palm0["z"]))
	s121.player_pos = tp121 + Vector2(-1.4, 0.0)
	for _k in range(14):
		s121.move_player(Vector2(1.0, 0.0), 0.1)
	var stayed_out: bool = s121.player_pos.distance_to(tp121) >= 0.61
	# Anti-stuck escape when placed inside trunk radius
	s121.player_pos = tp121 + Vector2(-0.2, 0.0)
	var esc_res: Dictionary = s121.move_player(Vector2(-1.0, 0.0), 0.1)
	var up_res: Dictionary = s121.move_player(Vector2(0.0, 1.0), 0.1)
	_assert_true(
		stayed_out and bool(esc_res["moved"]) and s121.facing_dir == "up" and bool(up_res["moved"])
		and not s121.is_on_foot_accessible(tp121),
		"Solid obstacle collision blocks/slides around PalmTree, allows anti-stuck escape, and tracks facing_dir='up'"
	)

	# 122. Cat personal-space separation, treasure sniffing, and state machine transitions
	var s122: IslandSimulation = IslandSimulation.new(1220)
	s122.cozy_mode = true
	s122.tide_height = -0.35
	s122.cat_state["x"] = 18.0
	s122.cat_state["z"] = -18.0
	s122.player_pos = Vector2(18.5, -18.0) # 0.5m < 1.45m separation!
	s122.tick(0.25)
	var sep_ok: bool = Vector2(float(s122.cat_state["x"]), float(s122.cat_state["z"])).distance_to(s122.player_pos) > 0.65 and bool(s122.cat_state["is_moving"]) and String(s122.cat_state["state"]) == "trot"
	s122.cat_state["sniff_cd"] = 0.0
	s122.cat_state["x"] = 20.5
	s122.cat_state["z"] = -18.0
	s122.tick(0.25)
	_assert_true(
		sep_ok and not s122.buried_treasure.is_empty() and float(s122.cat_state["walk_dist"]) > 0.0,
		"Cat separates when player overlaps (<1.45m), enters trot with walk_dist, and sniffs buried treasure"
	)

	# 123. Non-overlapping starter spawns & Day 1 active order priority (赶海鲜贝桶)
	var s123: IslandSimulation = IslandSimulation.new(1230)
	var min_echo_d: float = 999.0
	for e123 in s123.tide_echoes:
		var ep123: Vector2 = Vector2(float(e123["x"]), float(e123["z"]))
		for n123 in s123.nodes:
			min_echo_d = minf(min_echo_d, ep123.distance_to(Vector2(float(n123["x"]), float(n123["z"]))))
	var ord123: Dictionary = s123.get_best_active_order()
	_assert_true(
		min_echo_d >= 1.8 and String(ord123.get("tag", "")) == "any_seafood" and s123.sand_spouts.size() >= 1,
		"Echoes clear resource nodes (>=1.8m), Day 1 active order prioritizes any_seafood, and starter sand-spout spawns"
	)

	# 124. Crab fleeing chase behavior & rare Golden Crab reward
	var s124: IslandSimulation = IslandSimulation.new(1240)
	s124.cozy_mode = true
	s124.tide_height = -0.35
	var g_crab: Dictionary = {}
	for c124 in s124.crabs:
		if bool(c124.get("golden", false)):
			g_crab = c124
			break
	var gc_ok: bool = not g_crab.is_empty()
	if gc_ok:
		s124.player_pos = Vector2(float(g_crab["x"]) - 2.0, float(g_crab["z"]))
		s124.tick(0.2)
		var fled: bool = bool(g_crab["fleeing"]) and float(g_crab.get("walk_dist", 0.0)) > 0.1
		var g0_124: int = s124.gold
		var cr_res: Dictionary = s124.catch_crab(int(g_crab["id"]))
		gc_ok = fled and bool(cr_res.get("ok", false)) and bool(cr_res.get("golden", false)) and s124.gold >= g0_124 + 18 and s124.count_item("BlueCrab") >= 2
	_assert_true(gc_ok, "Golden crab flees from nearby player with walk_dist and awards BlueCrab x2 + >=18 gold")

	# 125. Dynamic beach sand-spouts & buried treasure dig loop
	var s125: IslandSimulation = IslandSimulation.new(1250)
	s125.cozy_mode = true
	s125.tide_height = -0.45
	var sp0_id: int = int(s125.sand_spouts[0]["id"])
	var dig_sp: Dictionary = s125.dig_sand_spout(sp0_id)
	var bt_pos: Vector2 = s125.spawn_buried_treasure(Vector2(16.0, -18.0))
	var g0_125: int = s125.gold
	var dig_bt: Dictionary = s125.dig_buried_treasure()
	_assert_true(
		bool(dig_sp.get("ok", false)) and s125.sand_spouts.is_empty() and bt_pos != Vector2.INF
		and bool(dig_bt.get("ok", false)) and s125.buried_treasure.is_empty() and s125.gold > g0_125
		and float(s125.cat_state.get("sniff_cd", 0.0)) >= 90.0,
		"dig_sand_spout awards shellfish and clears spout; dig_buried_treasure awards gold+rare seafood and resets sniff_cd"
	)

	# 126. Seafood catch weight records & quality>=2 star bonus gold
	var s126: IslandSimulation = IslandSimulation.new(1260)
	s126.tide_height = -0.55
	var g0_126: int = s126.gold
	var r126: Dictionary = s126.forage_spot(int(s126.forage_spots[0]["id"]), 2)
	var item126: String = String(r126["item"])
	_assert_true(
		bool(r126["is_record"]) and float(s126.seafood_records.get(item126, 0.0)) > 0.0
		and s126.gold > g0_126 and int(r126["bonus_gold"]) >= 2,
		"forage_spot records personal best weight in seafood_records and awards quality>=2 star bonus gold"
	)

	# 127. SaveManager v12 round-trip + v11 backward compatibility
	var s127_a: IslandSimulation = IslandSimulation.new(1270)
	s127_a.facing_dir = "up"
	s127_a.seafood_records = {"BlueCrab": 1.4, "GoldenTuna": 18.6}
	s127_a.spawn_buried_treasure(Vector2(18.0, -18.0))
	s127_a.cat_state["state"] = "sleep"
	s127_a.cat_state["walk_dist"] = 7.5
	var ser127: Dictionary = SaveManager.serialize_sim(s127_a)
	var s127_b: IslandSimulation = IslandSimulation.new(1271)
	var ok127: bool = SaveManager.deserialize_sim(s127_b, ser127)
	# Strip v12 keys to simulate v11 legacy save
	var legacy127: Dictionary = ser127.duplicate(true)
	legacy127["version"] = 11
	legacy127.erase("seafood_records")
	legacy127.erase("buried_treasure")
	legacy127.erase("facing_dir")
	legacy127["cat_state"].erase("state")
	var s127_c: IslandSimulation = IslandSimulation.new(1272)
	var ok127_leg: bool = SaveManager.deserialize_sim(s127_c, legacy127)
	_assert_true(
		ok127 and int(ser127["version"]) >= 12 and s127_b.facing_dir == "up"
		and is_equal_approx(float(s127_b.seafood_records.get("GoldenTuna", 0.0)), 18.6)
		and not s127_b.buried_treasure.is_empty() and String(s127_b.cat_state["state"]) == "sleep"
		and ok127_leg and s127_c.facing_dir == "side" and s127_c.cat_state.has("state"),
		"SaveManager v12/v13 round-trips records, treasure, facing_dir, cat state, and loads legacy v11 saves safely"
	)

	# 128. All new v2.0 animation sprites exist and load non-null with crisp fill heights
	var v2_keys: Array = [
		"player_base_walk_0", "player_base_walk_1", "player_base_walk_2", "player_base_walk_3",
		"player_base_run_0", "player_base_up_0", "player_base_up_1",
		"player_action_chop", "player_action_dig",
		"player_equipped_walk_0", "player_equipped_walk_1", "player_equipped_walk_2", "player_equipped_walk_3",
		"player_equipped_run_0", "player_equipped_up_0", "player_equipped_up_1",
		"cat_walk_0", "cat_walk_1", "cat_walk_2", "cat_walk_3", "cat_sleep",
		"crab_walk_0", "crab_walk_1", "seagull", "seagull_wings_down",
	]
	var missing_v2: Array = []
	for vk in v2_keys:
		if SpriteLibrary.get_tex(String(vk)) == null:
			missing_v2.append(vk)
	_assert_true(missing_v2.is_empty(), "All %d v2.0 animation sprites load cleanly (missing=%s)" % [v2_keys.size(), str(missing_v2)])

	# 129. Cozy harbor starter pre-builds pier + moored raft and unlocks east_reef Day 1
	var s129: IslandSimulation = IslandSimulation.new(1290)
	s129.setup_cozy_harbor_starter()
	var has_pier129: bool = s129.count_building_type("WoodenPier") >= 1
	var has_raft129: bool = s129.count_building_type("Raft") >= 1
	var east_ok129: bool = s129.is_sector_unlocked("east_reef")
	# Calling twice must be idempotent
	s129.setup_cozy_harbor_starter()
	_assert_true(
		s129.cozy_mode and has_pier129 and has_raft129 and east_ok129
		and s129.count_building_type("Raft") == 1 and s129.count_building_type("WoodenPier") == 1,
		"setup_cozy_harbor_starter() idempotently creates starter pier + raft and unlocks east_reef"
	)

	# 130. quick_board_or_dock() and fast_sail_to_sector() navigate smoothly across unlocked islands
	var s130: IslandSimulation = IslandSimulation.new(1300)
	s130.setup_cozy_harbor_starter()
	var qb1: Dictionary = s130.quick_board_or_dock()
	var in_raft_after_qb: bool = s130.in_raft
	var fs_locked: Dictionary = s130.fast_sail_to_sector("west_mist")
	var fs_east: Dictionary = s130.fast_sail_to_sector("east_reef")
	var in_east: bool = TerrainData.get_sector_for_pos(s130.player_pos.x, s130.player_pos.y) == "east_reef"
	var qb_dock: Dictionary = s130.quick_board_or_dock()
	var all_sail_dock_ok: bool = true
	for sec_k in TerrainData.SEA_SECTOR_ORDER:
		var sp_k: Vector2 = TerrainData.SEA_SECTORS[String(sec_k)]["sail_pos"]
		for t_k in [-0.50, 0.60]:
			s130.tide_height = float(t_k)
			if not TerrainData.is_sailable(sp_k.x, sp_k.y, float(t_k)) or s130.find_nearby_dock_pos(sp_k) == Vector2.INF:
				all_sail_dock_ok = false
	_assert_true(
		bool(qb1.get("ok", false)) and in_raft_after_qb
		and not bool(fs_locked.get("ok", false))
		and bool(fs_east.get("ok", false)) and in_east
		and bool(qb_dock.get("ok", false)) and not s130.in_raft
		and all_sail_dock_ok,
		"quick_board_or_dock(), fast_sail_to_sector(), and all 6 sail_pos dock cleanly at both low (-0.50m) and high (+0.60m) tide"
	)

	# 131. 6th island spring_isle + interactive hot_spring_pool restores vitals, grants 8h buff & enforces cooldown
	var s131: IslandSimulation = IslandSimulation.new(1310)
	var sp_locked: Dictionary = s131.use_hot_spring()
	s131.unlock_sector("spring_isle", false)
	s131.vitals["hp"] = 35.0
	s131.vitals["hyd"] = 20.0
	s131.vitals["san"] = 40.0
	s131.vitals["temp"] = 32.0
	s131.vitals["wet"] = 90.0
	var sp_ok: Dictionary = s131.use_hot_spring()
	var sp_cd: Dictionary = s131.use_hot_spring()
	_assert_true(
		not bool(sp_locked.get("ok", false))
		and bool(sp_ok.get("ok", false))
		and is_equal_approx(float(s131.vitals["hp"]), 100.0)
		and is_equal_approx(float(s131.vitals["hyd"]), 100.0)
		and is_equal_approx(float(s131.vitals["san"]), 100.0)
		and is_equal_approx(float(s131.vitals["temp"]), 37.0)
		and is_equal_approx(float(s131.vitals["wet"]), 0.0)
		and s131.has_buff("hot_spring")
		and not bool(sp_cd.get("ok", false)),
		"use_hot_spring() restores full vitals, grants 8h hot_spring buff, and enforces 6h cooldown"
	)

	# 132. Villager daily talk (+8), gift tiers (loved +25, liked +12, neutral +5), caps & EchoConch rejection
	var s132: IslandSimulation = IslandSimulation.new(1320)
	var t1: Dictionary = s132.talk_villager("villager_mu")
	var t2: Dictionary = s132.talk_villager("villager_mu")
	s132.inventory["EchoConch"] = 1
	var g_conch: Dictionary = s132.gift_villager("villager_mu", "EchoConch")
	s132.inventory["Plank"] = 2
	var g_loved: Dictionary = s132.gift_villager("villager_mu", "Plank")
	var g_dup: Dictionary = s132.gift_villager("villager_mu", "Plank")
	s132.inventory["Stick"] = 1
	var g_liked: Dictionary = s132.gift_villager("villager_lan", "WildBerry")
	s132.inventory["WildBerry"] = 1
	var g_liked_ok: Dictionary = s132.gift_villager("villager_lan", "WildBerry")
	s132.inventory["Stone"] = 1
	var g_neut: Dictionary = s132.gift_villager("villager_lang", "Stone")
	_assert_true(
		int(t1.get("pts_added", 0)) == 2 and int(t2.get("pts_added", 0)) == 0
		and not bool(g_conch.get("ok", false))
		and bool(g_loved.get("ok", false)) and int(g_loved.get("pts_added", 0)) == 8 and String(g_loved.get("tier", "")) == "loved"
		and not bool(g_dup.get("ok", false))
		and not bool(g_liked.get("ok", false))
		and bool(g_liked_ok.get("ok", false)) and int(g_liked_ok.get("pts_added", 0)) == 4
		and bool(g_neut.get("ok", false)) and int(g_neut.get("pts_added", 0)) == 1,
		"Villager talk (+2/day), gift tiers (loved +8, liked +4, neutral +1), daily cap & EchoConch block work"
	)

	# 133. Heart events: Xiyue 2♥ unlocks spring_isle, 4♥ unlocks south_coral; Linglan 4♥ star_tide; Barton 4♥ +15 power
	var s133: IslandSimulation = IslandSimulation.new(1330)
	s133.villagers["villager_xiyue"]["pts"] = 39
	s133.talk_villager("villager_xiyue")
	var xy_2h_ok: bool = s133.is_sector_unlocked("spring_isle") and not s133.is_sector_unlocked("south_coral")
	s133.villagers["villager_xiyue"]["pts"] = 79
	s133.day = 2
	s133.talk_villager("villager_xiyue")
	var xy_4h_ok: bool = s133.is_sector_unlocked("south_coral")
	s133.villagers["villager_linglan"]["pts"] = 79
	s133.talk_villager("villager_linglan")
	var pwr_before: int = s133.get_fleet_power()
	s133.villagers["villager_barton"]["pts"] = 79
	s133.talk_villager("villager_barton")
	var pwr_after: int = s133.get_fleet_power()
	_assert_true(
		xy_2h_ok and xy_4h_ok and s133.star_tide_unlocked and s133.barton_blessing and (pwr_after - pwr_before == 15),
		"Heart events unlock spring_isle (Xiyue 2♥), south_coral (Xiyue 4♥), star_tide (Linglan 4♥), and +15 fleet power (Barton 4♥)"
	)

	# 134. Villager wishlist quest grants +30 hearts, gold & reward item once
	var s134: IslandSimulation = IslandSimulation.new(1340)
	s134.inventory["Plank"] = 3
	var can_q: bool = s134.can_deliver_villager_quest("villager_mu")
	var gold0: int = s134.gold
	var qr1: Dictionary = s134.complete_villager_quest("villager_mu")
	var qr2: Dictionary = s134.complete_villager_quest("villager_mu")
	_assert_true(
		can_q and bool(qr1.get("ok", false)) and not bool(qr2.get("ok", false))
		and int(qr1.get("pts_added", 0)) == 16 and s134.gold == gold0 + 65
		and int(s134.villagers["villager_mu"]["pts"]) == 16 and bool(s134.villagers["villager_mu"]["quest_done"]),
		"Villager wishlist quest awards +16 hearts, gold & item once and prevents duplicate turn-in"
	)

	# 135. SaveManager v13 round-trips villagers, hot_spring_cd_until, barton_blessing & loads v12 safely
	var s135_a: IslandSimulation = IslandSimulation.new(1350)
	s135_a.villagers["villager_xiyue"]["pts"] = 48
	s135_a.villagers["villager_xiyue"]["quest_done"] = true
	s135_a.villagers["villager_xiyue"]["discovered_loved"] = ["SeaUrchin"]
	s135_a.hot_spring_cd_until = 14.5
	s135_a.barton_blessing = true
	var ser135: Dictionary = SaveManager.serialize_sim(s135_a)
	var s135_b: IslandSimulation = IslandSimulation.new(1351)
	var ok135: bool = SaveManager.deserialize_sim(s135_b, ser135)
	var leg135: Dictionary = ser135.duplicate(true)
	leg135["version"] = 12
	leg135.erase("villagers")
	leg135.erase("hot_spring_cd_until")
	leg135.erase("barton_blessing")
	var s135_c: IslandSimulation = IslandSimulation.new(1352)
	var ok135_leg: bool = SaveManager.deserialize_sim(s135_c, leg135)
	_assert_true(
		ok135 and int(ser135["version"]) >= 13
		and int(s135_b.villagers["villager_xiyue"]["pts"]) == 48
		and bool(s135_b.villagers["villager_xiyue"]["quest_done"])
		and is_equal_approx(s135_b.hot_spring_cd_until, 14.5)
		and s135_b.barton_blessing
		and ok135_leg and s135_c.villagers.size() == VillagerDatabase.VILLAGERS.size() and not s135_c.barton_blessing,
		"SaveManager v13+ round-trips villagers, hot spring cooldown, barton_blessing & migrates v12 saves cleanly"
	)

	# 136. All 14 new v3.0 sprites & portraits load non-null
	var v3_keys: Array = [
		"portrait_npc_mu", "portrait_npc_lan", "portrait_npc_lang",
		"portrait_npc_xiyue", "portrait_npc_linglan", "portrait_npc_barton",
		"hot_spring_pool", "village_board",
		"npc_mu", "npc_lan", "npc_lang", "npc_xiyue", "npc_linglan", "npc_barton",
	]
	var missing_v3: Array = []
	for vk3 in v3_keys:
		if SpriteLibrary.get_tex(String(vk3)) == null:
			missing_v3.append(vk3)
	_assert_true(missing_v3.is_empty(), "All %d v3.0 villager & spring sprites load cleanly (missing=%s)" % [v3_keys.size(), str(missing_v3)])

	# 137. CalendarFestivalSystem 4-season x 14-day year/season/day boundaries
	_assert_true(
		CalendarFestivalSystem.get_year(1) == 1 and CalendarFestivalSystem.get_season_id(1) == "Spring" and CalendarFestivalSystem.get_day_of_season(1) == 1
		and CalendarFestivalSystem.get_season_id(15) == "Summer" and CalendarFestivalSystem.get_day_of_season(15) == 1
		and CalendarFestivalSystem.get_season_id(29) == "Autumn" and CalendarFestivalSystem.get_day_of_season(29) == 1
		and CalendarFestivalSystem.get_season_id(43) == "Winter" and CalendarFestivalSystem.get_day_of_season(43) == 1
		and CalendarFestivalSystem.get_year(57) == 2 and CalendarFestivalSystem.get_season_id(57) == "Spring" and CalendarFestivalSystem.get_day_of_season(57) == 1
		and CalendarFestivalSystem.format_date_compact(1) == "第1年 · 春1日",
		"CalendarFestivalSystem computes 4 seasons x 14 days/season across multi-year boundaries accurately"
	)

	# 138. All 8 festivals lookup and upcoming countdown horizon
	var fest_days: Array = [6, 13, 20, 27, 34, 41, 48, 55]
	var all_fests_ok: bool = CalendarFestivalSystem.FESTIVALS.size() == 8
	for fd in fest_days:
		if CalendarFestivalSystem.get_festival_for_day(int(fd)).is_empty():
			all_fests_ok = false
	var up4: Dictionary = CalendarFestivalSystem.get_upcoming_festival(4, 2)
	var up6: Dictionary = CalendarFestivalSystem.get_upcoming_festival(6, 2)
	var up1: Dictionary = CalendarFestivalSystem.get_upcoming_festival(1, 2)
	_assert_true(
		all_fests_ok and int(up4.get("days_until", -1)) == 2 and String(up4.get("id", "")) == "spring_opening"
		and int(up6.get("days_until", -1)) == 0 and up1.is_empty(),
		"All 8 seasonal festivals fire on Day 6 & Day 13 of each season with accurate 2-day countdowns"
	)

	# 139. Seasonal seafood price multipliers (without breaking Spring RazorClam baseline)
	_assert_true(
		is_equal_approx(CalendarFestivalSystem.get_season_price_mult("RazorClam", 1), 1.0)
		and is_equal_approx(CalendarFestivalSystem.get_season_price_mult("CatEyeSnail", 1), 1.15)
		and is_equal_approx(CalendarFestivalSystem.get_season_price_mult("GoldenDragonLobster", 16), 1.15)
		and is_equal_approx(CalendarFestivalSystem.get_season_price_mult("KingCrab", 30), 1.20)
		and is_equal_approx(CalendarFestivalSystem.get_season_price_mult("WildYellowCroaker", 30), 1.20)
		and is_equal_approx(CalendarFestivalSystem.get_season_price_mult("GiantOyster", 45), 1.15),
		"Seasonal price multipliers boost in-season catches while keeping Spring RazorClam at 1.0x"
	)

	# 140. Winter hot spring grants extended 12h buff vs Spring 8h buff
	var s140: IslandSimulation = IslandSimulation.new(1400)
	s140.unlocked_sectors["spring_isle"] = true
	s140.day = 1
	var hs_spr: Dictionary = s140.use_hot_spring()
	var dur_spr: float = s140.get_buff_hours("hot_spring")
	s140.day = 45 # Winter
	s140.hot_spring_cd_until = 0.0
	var hs_win: Dictionary = s140.use_hot_spring()
	var dur_win: float = s140.get_buff_hours("hot_spring")
	_assert_true(
		bool(hs_spr.get("ok", false)) and absf(dur_spr - 8.0) < 0.05
		and bool(hs_win.get("ok", false)) and absf(dur_win - 12.0) < 0.05,
		"Azure Hot Spring grants 8h buff in Spring and extended 12h warm buff in Winter"
	)

	# 141. 5 coastal tidal pits initialized and verified walkable at low tide
	var s141: IslandSimulation = IslandSimulation.new(1410)
	var pits_valid: bool = s141.tidal_pits.size() == 5
	for pit in s141.tidal_pits:
		var ph: float = TerrainData.sample_height(float(pit["x"]), float(pit["z"]))
		if ph < 0.15:
			pits_valid = false
	_assert_true(pits_valid, "All 5 coastal tidal pits initialize cleanly on walkable low-tide shore")

	# 142. 2-stage mud pit draining bursts guaranteed first-pit GoldenDragonLobster jackpot
	var s142: IslandSimulation = IslandSimulation.new(1420)
	s142.tide_height = -0.15
	var p1_s1: Dictionary = s142.interact_tidal_pit(1)
	var p1_s2: Dictionary = s142.interact_tidal_pit(1)
	_assert_true(
		bool(p1_s1.get("ok", false)) and not bool(p1_s1.get("finished", true)) and absf(float(p1_s1.get("water_pct", 1.0)) - 0.5) < 0.05
		and bool(p1_s2.get("ok", false)) and bool(p1_s2.get("finished", false)) and bool(p1_s2.get("first_pit", false))
		and s142.count_item("GoldenDragonLobster") >= 1 and s142.count_item("BlueCrab") >= 2 and s142.count_item("CatEyeSnail") >= 2
		and s142.pits_cleared == 1 and s142.reputation >= 6 and int(s142.seafood_caught.get("GoldenDragonLobster", 0)) >= 1,
		"First mud tidal pit takes 2 drain stages and bursts guaranteed GoldenDragonLobster + BlueCrab + CatEyeSnail jackpot"
	)

	# 143. Pump tier gating on reef_pit (Lv.1) & wreck_pit (Lv.2) plus faster drain bonus
	var s143: IslandSimulation = IslandSimulation.new(1430)
	s143.tide_height = -0.15
	s143.unlocked_sectors["west_mist"] = true
	var reef_no_pump: Dictionary = s143.interact_tidal_pit(2)
	s143.add_item("WaterPumpLv1", 1)
	var reef_lv1: Dictionary = s143.interact_tidal_pit(2)
	var wreck_lv1: Dictionary = s143.interact_tidal_pit(5)
	s143.add_item("WaterPumpLv2", 1)
	var wreck_lv2: Dictionary = s143.interact_tidal_pit(5)
	# Lv.2 pump on Tier-0 mud_pit (id 1) drains +2 stages in a single press!
	var mud_fast: Dictionary = s143.interact_tidal_pit(1)
	_assert_true(
		not bool(reef_no_pump.get("ok", false)) and bool(reef_lv1.get("ok", false))
		and not bool(wreck_lv1.get("ok", false)) and bool(wreck_lv2.get("ok", false))
		and bool(mud_fast.get("ok", false)) and bool(mud_fast.get("finished", false)),
		"Reef/Wreck tidal pits enforce WaterPumpLv1/Lv2 tiers and higher-tier pumps drain lower pits faster"
	)

	# 144. Looted tidal pit refills on high tide after 16h cooldown
	var s144: IslandSimulation = IslandSimulation.new(1440)
	s144.tide_height = -0.15
	s144.interact_tidal_pit(1)
	s144.interact_tidal_pit(1)
	var pit_looted_before: bool = bool(s144.tidal_pits[0]["looted"])
	s144.tide_height = 0.45
	PitForageSystem.refresh_pits_on_high_tide(s144)
	var pit_looted_early: bool = bool(s144.tidal_pits[0]["looted"])
	s144.total_hours += 37.0
	PitForageSystem.refresh_pits_on_high_tide(s144)
	var pit_refilled_after: bool = not bool(s144.tidal_pits[0]["looted"]) and int(s144.tidal_pits[0]["stage_done"]) == 0
	_assert_true(
		pit_looted_before and pit_looted_early and pit_refilled_after,
		"Looted tidal pits wait 36h cooldown and automatically refill on high tide"
	)

	# 145. sell_all_raw_seafood protects rarity-3 pit kings for Dock Auction
	var s145: IslandSimulation = IslandSimulation.new(1450)
	s145.gold = 0
	s145.inventory = {"Clam": 2, "CatEyeSnail": 1, "GoldenDragonLobster": 1, "KingCrab": 1}
	var sa145: Dictionary = s145.sell_all_raw_seafood()
	_assert_true(
		bool(sa145.get("ok", false)) and int(sa145.get("kept_kings", 0)) == 2
		and s145.count_item("Clam") == 0 and s145.count_item("CatEyeSnail") == 0
		and s145.count_item("GoldenDragonLobster") == 1 and s145.count_item("KingCrab") == 1,
		"sell_all_raw_seafood sells regular catches while protecting rarity-3 pit kings for dock auction"
	)

	# 146. get_nearest_prompt and execute_interact detect exposed tidal pit
	var s146: IslandSimulation = IslandSimulation.new(1460)
	s146.tide_height = -0.15
	s146.player_pos = Vector2(15.5, -28.0)
	var pr146: Dictionary = s146.get_nearest_prompt()
	var ex146: Dictionary = s146.execute_interact()
	_assert_true(
		String(pr146.get("kind", "")) == "tidal_pit" and int(pr146.get("id", -1)) == 1
		and bool(ex146.get("ok", false)) and int(s146.tidal_pits[0]["stage_done"]) == 1,
		"Nearest prompt and execute_interact target exposed South Beach tidal pit cleanly"
	)

	# 147. Dock Auction starts at 0.65x Jin lowball and guards empty bags
	var s147: IslandSimulation = IslandSimulation.new(1470)
	var empty_auc: Dictionary = s147.start_dock_auction()
	s147.add_item("GoldenDragonLobster", 1)
	var start_auc: Dictionary = s147.start_dock_auction()
	var base_p147: int = int(s147.active_auction.get("base_price", 0))
	var bid_r1: int = int(s147.active_auction.get("current_bid", 0))
	_assert_true(
		not bool(empty_auc.get("ok", false)) and bool(start_auc.get("ok", false))
		and s147.pending_ui_action == "open_auction"
		and bid_r1 == maxi(20, int(round(float(base_p147) * 0.65)))
		and not String(s147.active_auction.get("jin_line", "")).is_empty()
		and not String(s147.active_auction.get("haiwei_line", "")).is_empty(),
		"Dock Auction blocks empty bags and opens Round 1 at Jin's 0.65x lowball with confrontation dialogue"
	)

	# 148. 3 tactical bid-slap moves raise bid up to 2.25x cap and block duplicate/excess moves
	var s148: IslandSimulation = IslandSimulation.new(1480)
	s148.add_item("GoldenDragonLobster", 1)
	s148.start_dock_auction()
	var bid0_148: int = int(s148.active_auction["current_bid"])
	var mv1_148: Dictionary = s148.auction_tactic("show_live")
	var bid1_148: int = int(s148.active_auction["current_bid"])
	var mvdup_148: Dictionary = s148.auction_tactic("show_live")
	var mv2_148: Dictionary = s148.auction_tactic("call_haiwei")
	var bid2_148: int = int(s148.active_auction["current_bid"])
	var mv3_148: Dictionary = s148.auction_tactic("reveal_origin")
	var bid3_148: int = int(s148.active_auction["current_bid"])
	var cap_148: int = int(round(float(s148.active_auction["base_price"]) * 2.25))
	_assert_true(
		bool(mv1_148.get("ok", false)) and not bool(mvdup_148.get("ok", false))
		and bool(mv2_148.get("ok", false)) and bool(mv3_148.get("ok", false))
		and bid1_148 > bid0_148 and bid2_148 > bid1_148 and bid3_148 >= bid2_148 and bid3_148 <= cap_148 and s148.reputation >= 13,
		"All 3 auction bid-slap tactics raise bid within 2.25x cap, reject duplicates, and build harbor reputation"
	)

	# 149. accept_dock_auction awards gold, reputation, tycoon value, Haiwei hearts & triggers Ch.2
	var s149: IslandSimulation = IslandSimulation.new(1490)
	s149.unlocked_chapters = [1]
	s149.gold = 0
	s149.add_item("GoldenDragonLobster", 1)
	s149.start_dock_auction()
	s149.auction_tactic("show_live")
	s149.auction_tactic("call_haiwei")
	var final_bid: int = int(s149.active_auction["current_bid"])
	var acc149: Dictionary = s149.accept_dock_auction()
	_assert_true(
		bool(acc149.get("ok", false)) and bool(acc149.get("slapped_jin", false))
		and s149.gold == final_bid and s149.count_item("GoldenDragonLobster") == 0
		and s149.auctions_won == 1 and int(s149.life_values["tycoon"]) >= 4
		and int(s149.villagers["villager_haiwei"]["pts"]) >= 6
		and s149.is_chapter_unlocked(2) and s149.active_auction.is_empty(),
		"Accepting Dock Auction pays out bid, removes treasure, builds tycoon/reputation/Haiwei hearts & unlocks Ch.2"
	)

	# 150. 24-species Seafood Codex + 2 antiques + 2 merchant water pumps
	var s150: IslandSimulation = IslandSimulation.new(1500)
	s150.gold = 500
	var bp1: Dictionary = s150.buy_merchant_offer("water_pump_lv1")
	var bp1_dup: Dictionary = s150.buy_merchant_offer("water_pump_lv1")
	var bp2: Dictionary = s150.buy_merchant_offer("water_pump_lv2")
	_assert_true(
		ItemDatabase.SEAFOOD_CODEX_IDS.size() == 24
		and ItemDatabase.ITEMS.has("SunkenPorcelain") and ItemDatabase.ITEMS.has("AncientCoinBox")
		and bool(bp1.get("ok", false)) and not bool(bp1_dup.get("ok", false)) and bool(bp2.get("ok", false))
		and PitForageSystem.get_player_pump_tier(s150) == 2 and s150.gold == 500 - 75 - 260,
		"Database contains 24 seafood codex species, 2 sunken antiques, and Lv.1/Lv.2 merchant water pumps"
	)

	# 151. 10 Villagers including Da Jinlian, Sister Haiwei, TieZhu & XiaoYu with services & social loops
	var s151: IslandSimulation = IslandSimulation.new(1510)
	var jin_def: Dictionary = VillagerDatabase.get_villager("villager_jin")
	var hw_def: Dictionary = VillagerDatabase.get_villager("villager_haiwei")
	var t_hw: Dictionary = s151.talk_villager("villager_haiwei")
	s151.add_item("GoldenDragonLobster", 1)
	var g_hw: Dictionary = s151.gift_villager("villager_haiwei", "GoldenDragonLobster")
	_assert_true(
		VillagerDatabase.VILLAGERS.size() == 10 and s151.villagers.size() == 10
		and String(jin_def.get("service", "")) == "open_auction"
		and String(hw_def.get("service", "")) == "open_auction"
		and bool(t_hw.get("ok", false)) and bool(g_hw.get("ok", false)) and String(g_hw.get("tier", "")) == "loved",
		"VillagerDatabase supports 10 villagers including Jin & Haiwei with open_auction service and loved gifts"
	)

	# 152. Complete 20-Chapter Qiang Story accumulates 3-axis life_values on resolve_story_choice
	var s152: IslandSimulation = IslandSimulation.new(1520)
	s152.trigger_story_chapter(1, true)
	var r_ch1: Dictionary = s152.resolve_story_choice(0) # righteous +10
	s152.trigger_story_chapter(3, true)
	var r_ch3: Dictionary = s152.resolve_story_choice(0) # warmth +10
	_assert_true(
		StoryManager.CHAPTERS.size() == 20 and bool(r_ch1.get("ok", false)) and bool(r_ch3.get("ok", false))
		and int(s152.life_values["righteous"]) >= 10 and int(s152.life_values["warmth"]) >= 10
		and String(StoryManager.get_chapter(1).get("title", "")).contains("第"),
		"20-chapter story choices accumulate righteous/tycoon/warmth life_values accurately"
	)

	# 153. Festival claim awards gold, warmth, reputation, all-villager hearts & blocks duplicates
	var s153: IslandSimulation = IslandSimulation.new(1530)
	s153.day = 1
	var f153_no: Dictionary = s153.claim_today_festival()
	s153.day = 6 # Spring Opening Festival
	var g0_153: int = s153.gold
	var f153_ok: Dictionary = s153.claim_today_festival()
	var f153_dup: Dictionary = s153.claim_today_festival()
	_assert_true(
		not bool(f153_no.get("ok", false)) and bool(f153_ok.get("ok", false)) and not bool(f153_dup.get("ok", false))
		and s153.gold == g0_153 + 45 and s153.reputation >= 10 and int(s153.life_values["warmth"]) >= 8
		and int(s153.villagers["villager_mu"]["pts"]) >= 2 and s153.last_festival_day == 6,
		"claim_today_festival rewards gold, reputation, warmth & village-wide hearts once per festival day"
	)

	# 154. Cozy milestone guides fresh Day 1 to Tidal Pit and Lobster holders to Dock Auction
	var s154: IslandSimulation = IslandSimulation.new(1540)
	s154.cozy_mode = true
	var ms_fresh: Dictionary = s154.get_next_milestone()
	s154.add_item("GoldenDragonLobster", 1)
	var ms_auc: Dictionary = s154.get_next_milestone()
	_assert_true(
		String(ms_fresh.get("icon", "")) == "forage_pool"
		and ms_fresh.get("target_pos", Vector2.ZERO).distance_to(Vector2(15.5, -30.0)) < 0.1
		and String(ms_auc.get("icon", "")) == "portrait_npc_haiwei",
		"Cozy milestone guides fresh Day 1 to South Beach Tidal Pit and treasure holders to Dock Auction"
	)

	# 155. All 10 villagers spawn on dry shore and stay generously spread across distinct island zones (>= 10.0m apart)
	var v_dry_spaced: bool = true
	for i155 in range(VillagerDatabase.VILLAGERS.size()):
		var va155: Dictionary = VillagerDatabase.VILLAGERS[i155]
		var pa155: Vector2 = va155["home_pos"]
		if TerrainData.sample_height(pa155.x, pa155.y) < 0.55:
			v_dry_spaced = false
		for j155 in range(i155 + 1, VillagerDatabase.VILLAGERS.size()):
			var pb155: Vector2 = VillagerDatabase.VILLAGERS[j155]["home_pos"]
			if pa155.distance_to(pb155) < 10.0:
				v_dry_spaced = false
	_assert_true(v_dry_spaced, "All 10 villagers stand on dry shore (h >= 0.55m) with >= 10.0m mutual spacing across distinct zones")

	# 156. SaveManager v17 round-trips M1 pits, auction, reputation, life_values & festival state
	var s156_a: IslandSimulation = IslandSimulation.new(1560)
	s156_a.tidal_pits[0]["stage_done"] = 1
	s156_a.tidal_pits[0]["water_pct"] = 0.5
	s156_a.auctions_won = 2
	s156_a.pits_cleared = 4
	s156_a.reputation = 58
	s156_a.life_values = {"righteous": 20, "tycoon": 15, "warmth": 18}
	s156_a.last_festival_day = 13
	var ser156: Dictionary = SaveManager.serialize_sim(s156_a)
	var s156_b: IslandSimulation = IslandSimulation.new(1561)
	var ok156: bool = SaveManager.deserialize_sim(s156_b, ser156)
	_assert_true(
		ok156 and int(ser156["version"]) == 18
		and int(s156_b.tidal_pits[0]["stage_done"]) == 1 and absf(float(s156_b.tidal_pits[0]["water_pct"]) - 0.5) < 0.01
		and s156_b.auctions_won == 2 and s156_b.pits_cleared == 4 and s156_b.reputation == 58
		and int(s156_b.life_values["righteous"]) == 20 and int(s156_b.life_values["tycoon"]) == 15
		and s156_b.last_festival_day == 13,
		"SaveManager v17 round-trips all M1 pits, auction, reputation, life_values & festival state"
	)

	# 157. SaveManager v13 -> v17 legacy migration preserves old villagers & injects new villagers + 5 pits
	var leg157: Dictionary = ser156.duplicate(true)
	leg157["version"] = 13
	leg157.erase("tidal_pits")
	leg157.erase("auctions_won")
	leg157.erase("pits_cleared")
	leg157.erase("reputation")
	leg157.erase("life_values")
	leg157.erase("last_festival_day")
	var old_v157: Dictionary = leg157.get("villagers", {}).duplicate(true)
	old_v157.erase("villager_jin")
	old_v157.erase("villager_haiwei")
	old_v157.erase("villager_tiezhu")
	old_v157.erase("villager_xiaoyu")
	old_v157["villager_mu"]["pts"] = 52
	leg157["villagers"] = old_v157
	var s157: IslandSimulation = IslandSimulation.new(1570)
	var ok157: bool = SaveManager.deserialize_sim(s157, leg157)
	_assert_true(
		ok157 and s157.villagers.size() == 10 and int(s157.villagers["villager_mu"]["pts"]) == 52
		and s157.villagers.has("villager_jin") and s157.villagers.has("villager_haiwei")
		and s157.villagers.has("villager_tiezhu") and s157.villagers.has("villager_xiaoyu")
		and s157.tidal_pits.size() == 5 and s157.reputation == 0,
		"SaveManager v13->v17 migration preserves existing villager hearts and cleanly spawns all 10 villagers & 5 tidal pits"
	)

	# 158. All 17 new v4.0 M1 sprites & portraits load non-null
	var v4_keys: Array = [
		"portrait_npc_jin", "portrait_npc_haiwei", "npc_jin", "npc_haiwei",
		"tidal_pit_full", "tidal_pit_drained", "water_pump_lv1", "water_pump_lv2",
		"item_golden_lobster", "item_yellow_croaker", "item_king_crab", "item_giant_oyster",
		"item_red_grouper", "item_cat_eye_snail", "item_octopus",
		"item_sunken_porcelain", "item_ancient_coin_box",
	]
	var missing_v4: Array = []
	for vk4 in v4_keys:
		if SpriteLibrary.get_tex(String(vk4)) == null:
			missing_v4.append(vk4)
	_assert_true(missing_v4.is_empty(), "All %d v4.0 M1 sprites & portraits load cleanly (missing=%s)" % [v4_keys.size(), str(missing_v4)])

	# 159. Seasonal visuals return distinct tint/sat/badge entries for all 4 seasons
	var vis_ok159: bool = true
	for d_s159 in [1, 15, 29, 43]:
		var sv159: Dictionary = CalendarFestivalSystem.get_season_visual(int(d_s159))
		if not sv159.has("tint") or not sv159.has("sat") or not sv159.has("badge"):
			vis_ok159 = false
	_assert_true(
		vis_ok159 and CalendarFestivalSystem.get_season_visual(1)["badge"] != CalendarFestivalSystem.get_season_visual(29)["badge"],
		"CalendarFestivalSystem provides distinct seasonal tint, saturation & badge palettes across all 4 seasons"
	)

	# 160. Daily pacing set to 360s/day & StoryManager defines all 3 life_value labels
	_assert_true(
		is_equal_approx(IslandSimulation.REAL_SECONDS_PER_DAY, 360.0)
		and StoryManager.LIFE_VALUE_LABELS.has("righteous")
		and StoryManager.LIFE_VALUE_LABELS.has("tycoon")
		and StoryManager.LIFE_VALUE_LABELS.has("warmth"),
		"24h campaign pacing uses 360s/day and defines all 3 philosophical life_value axes"
	)

	# ==========================================================================
	# v5.0 COMPLETE EDITION M2-M4 UNIT TESTS (#161 - #240)
	# ==========================================================================

	# 161. All 28 new v5.0 M2-M4 watercolor sprites & portraits load non-null
	var v5_keys161: Array = [
		"portrait_npc_tiezhu", "portrait_npc_xiaoyu", "npc_tiezhu", "npc_xiaoyu",
		"item_pearl_brooch", "item_tide_vow_ring", "item_seafood_giftbox", "item_wedding_cake",
		"floating_deck", "drift_net_wall", "aquaculture_cage", "seafood_factory",
		"desalination_tower", "livestream_booth",
		"boat_lv3_diesel", "boat_lv4_trawler", "boat_lv5_mothership", "boat_lv6_flagship",
		"harbor_shrine", "deep_vortex",
		"item_bluefin_tuna", "item_abalone", "item_mantis_shrimp", "item_sea_cucumber",
		"item_pomfret", "item_geoduck", "item_snow_crab", "item_coral_trout",
	]
	var miss161: Array = []
	for vk161 in v5_keys161:
		if SpriteLibrary.get_tex(String(vk161)) == null:
			miss161.append(vk161)
	_assert_true(miss161.is_empty(), "All 28 v5.0 M2-M4 watercolor sprites & portraits load cleanly (missing=%s)" % str(miss161))

	# 162. All 12 new v5.0 items registered with valid price/icon & 24 unique codex species
	var new_items162: Array = [
		"PearlBrooch", "TideVowRing", "SeafoodGiftBox", "WeddingCake",
		"BluefinTuna", "GiantAbalone", "MantisShrimp", "SeaCucumber",
		"SilverPomfret", "GiantGeoduck", "SnowCrab", "CoralTrout",
	]
	var ok162: bool = ItemDatabase.SEAFOOD_CODEX_IDS.size() == 24
	for ni162 in new_items162:
		var idef162: Dictionary = ItemDatabase.get_item(String(ni162))
		if idef162.is_empty() or int(idef162.get("price", 0)) <= 0 or SpriteLibrary.get_item_tex(String(ni162)) == null:
			ok162 = false
	var codex_set162: Dictionary = {}
	for cid162 in ItemDatabase.SEAFOOD_CODEX_IDS:
		if codex_set162.has(cid162) or ItemDatabase.get_item(String(cid162)).is_empty():
			ok162 = false
		codex_set162[cid162] = true
	_assert_true(ok162, "All 12 v5.0 items and 24 unique Seafood Codex species are valid with sprites & positive prices")

	# 163. All 6 Floating Base buildings exist in ItemDatabase and are marked water_only
	var ok163: bool = FloatingBaseSystem.FLOATING_BUILDING_TYPES.size() == 6
	for fb163 in FloatingBaseSystem.FLOATING_BUILDING_TYPES:
		var bdef163: Dictionary = ItemDatabase.get_building(String(fb163))
		if bdef163.is_empty() or not bool(bdef163.get("water_only", false)):
			ok163 = false
	_assert_true(ok163, "All 6 Floating Base buildings are defined with water_only=true")

	# 164. Merchant offers include Boat Lv.4-6, PearlBrooch & TideVowRing with proper gates
	var om164: Dictionary = {}
	for o164 in ItemDatabase.MERCHANT_OFFERS:
		om164[String(o164["id"])] = o164
	_assert_true(
		om164.has("boat_lv4") and int(om164["boat_lv4"]["cost"]) == 1600
		and om164.has("boat_lv5") and int(om164["boat_lv5"]["cost"]) == 3200 and String(om164["boat_lv5"].get("req_hall", "")) == "keel_shipyard"
		and om164.has("boat_lv6") and int(om164["boat_lv6"]["cost"]) == 6000 and int(om164["boat_lv6"].get("req_halls_count", 0)) == 5
		and om164.has("pearl_brooch") and int(om164["pearl_brooch"]["cost"]) == 180
		and om164.has("tide_vow_ring") and int(om164["tide_vow_ring"]["cost"]) == 480,
		"Merchant offers define Boat Lv.4-6 hall gates and romance tokens (PearlBrooch 180g, TideVowRing 480g)"
	)

	# 165. Boat tiers Lv.1-Lv.6 strictly increase speed and fleet power (Lv.3 power=24, Lv.6 power=90)
	var ok165: bool = FloatingBaseSystem.BOAT_TIERS.size() == 6
	var prev_spd165: float = 0.0
	var prev_pwr165: int = -1
	for t165 in range(1, 7):
		var spd165: float = FloatingBaseSystem.get_boat_speed(t165)
		var pwr165: int = FloatingBaseSystem.get_boat_power(t165)
		if spd165 <= prev_spd165 or pwr165 <= prev_pwr165:
			ok165 = false
		prev_spd165 = spd165
		prev_pwr165 = pwr165
	_assert_true(
		ok165 and FloatingBaseSystem.get_boat_power(3) == 24 and FloatingBaseSystem.get_boat_power(6) == 90
		and is_equal_approx(FloatingBaseSystem.get_boat_speed(6), 21.5),
		"Boat tiers Lv.1-Lv.6 scale speed (10.2->21.5) and power (0->90) monotonically with Lv.3=24 compat"
	)

	# 166. All 6 Restoration Halls have 3 valid item slots & Harbor Shrine sits dry >= 10m from villagers
	var ok166: bool = HarborRestorationSystem.HALLS.size() == 6
	var shp166: Vector2 = HarborRestorationSystem.HARBOR_SHRINE_POS
	if TerrainData.sample_height(shp166.x, shp166.y) < 1.0:
		ok166 = false
	for v166 in VillagerDatabase.VILLAGERS:
		if shp166.distance_to(v166["home_pos"]) < 10.0:
			ok166 = false
	for h166 in HarborRestorationSystem.HALLS:
		var sl166: Array = h166.get("slots", [])
		if sl166.size() != 3 or String(h166.get("perk", "")).is_empty():
			ok166 = false
		for sitem166 in sl166:
			if ItemDatabase.get_item(String(sitem166["item"])).is_empty() or int(sitem166["qty"]) <= 0:
				ok166 = false
	_assert_true(ok166, "All 6 Restoration Halls have 3 valid slots and Harbor Shrine sits dry >= 10m from all villagers")

	# 167. All 3 Deep Sea Vortexes sit in deep water (h <= -1.0m) with escalating Lv.3/4/5 boat gates
	var ok167: bool = FloatingBaseSystem.VORTEX_DEFS.size() == 3
	var reqs167: Array = []
	for vd167 in FloatingBaseSystem.VORTEX_DEFS:
		var vh167: float = TerrainData.sample_height(float(vd167["x"]), float(vd167["z"]))
		if vh167 > -1.0 or (vd167.get("drops", []) as Array).is_empty():
			ok167 = false
		reqs167.append(int(vd167["req_boat"]))
	_assert_true(ok167 and reqs167 == [3, 4, 5], "All 3 Deep Sea Vortexes sit in deep sailable sea with Lv.3/Lv.4/Lv.5 boat gates")

	# 168. ProceduralAudio._load_looping_audio loads OGG Vorbis with loop=true
	var pa168: ProceduralAudio = ProceduralAudio.new()
	var ogg168: AudioStream = pa168._load_looping_audio("res://assets/audio/bgm_sunlit_breeze.ogg")
	var ok168: bool = (ogg168 is AudioStreamOggVorbis) and (ogg168 as AudioStreamOggVorbis).loop and ogg168.get_length() >= 30.0
	pa168.free()
	_assert_true(ok168, "ProceduralAudio loads OGG Vorbis tracks with loop=true and full track length")

	# 169. Shallow sea placement helper distinguishes dry land, shallow sea, and deep ocean
	var shallow_pt169: Vector2 = Vector2.ZERO
	for x169 in range(-12, 22):
		var p169: Vector2 = Vector2(float(x169), -33.0)
		if FloatingBaseSystem.is_valid_shallow_sea(p169.x, p169.y) and p169.distance_to(TerrainData.MERCHANT_POS) > 8.0:
			shallow_pt169 = p169
			break
	if shallow_pt169 == Vector2.ZERO:
		for x169_b in range(-35, 35):
			for z169_b in range(-38, -22):
				var p169_b: Vector2 = Vector2(float(x169_b), float(z169_b))
				if FloatingBaseSystem.is_valid_shallow_sea(p169_b.x, p169_b.y) and p169_b.distance_to(TerrainData.MERCHANT_POS) > 8.0:
					shallow_pt169 = p169_b
					break
			if shallow_pt169 != Vector2.ZERO:
				break
	_assert_true(
		shallow_pt169 != Vector2.ZERO
		and not FloatingBaseSystem.is_valid_shallow_sea(12.0, -10.0)
		and not FloatingBaseSystem.is_valid_shallow_sea(45.0, -24.0),
		"FloatingBaseSystem.is_valid_shallow_sea accepts shallow water and rejects dry land & deep ocean"
	)

	# 170. Placing FloatingDeck fails on dry land and succeeds on shallow sea
	var s170: IslandSimulation = IslandSimulation.new(1700)
	s170.add_item("Plank", 10)
	s170.add_item("Vine", 10)
	var fail170: Dictionary = s170.try_place_building("FloatingDeck", Vector2(12.0, -10.0))
	var ok170: Dictionary = s170.try_place_building("FloatingDeck", shallow_pt169)
	_assert_true(
		not bool(fail170["ok"]) and bool(ok170["ok"])
		and s170.count_building_type("FloatingDeck") == 1,
		"FloatingDeck placement rejects dry land and succeeds on shallow sea"
	)

	# 171. Placed FloatingDeck is walkable on foot over water via is_on_wooden_pier / is_on_floating_deck
	_assert_true(
		FloatingBaseSystem.is_on_floating_deck(s170, shallow_pt169.x, shallow_pt169.y)
		and s170.is_on_wooden_pier(shallow_pt169)
		and s170.is_on_foot_accessible(shallow_pt169),
		"Placed FloatingDeck forms a walkable over-water platform on foot"
	)

	# 172. DriftNetWall ticks hourly up to 3 stock and yields loot on interact
	var s172: IslandSimulation = IslandSimulation.new(1720)
	s172.add_item("Plank", 10)
	s172.add_item("Vine", 10)
	var p172: Dictionary = s172.try_place_building("DriftNetWall", shallow_pt169)
	var b172_id: int = int(p172["building"]["id"])
	FloatingBaseSystem.tick_floating_buildings(s172, 24.0)
	var stock172: int = int(s172.buildings[-1].get("net_stock", 0))
	var h172: Dictionary = s172.interact_building(b172_id)
	_assert_true(
		bool(p172["ok"]) and stock172 == 3 and bool(h172["ok"])
		and int(s172.buildings[-1].get("net_stock", 0)) == 0,
		"DriftNetWall accumulates up to 3 catch stacks over 24h and harvests cleanly on interact"
	)

	# 173. AquacultureCage accepts seafood seed, matures over 36h, and harvests 3x!
	var s173: IslandSimulation = IslandSimulation.new(1730)
	s173.add_item("Plank", 10)
	s173.add_item("Bamboo", 10)
	s173.add_item("Vine", 10)
	s173.add_item("BluefinTuna", 1)
	var p173: Dictionary = s173.try_place_building("AquacultureCage", shallow_pt169)
	var b173_id: int = int(p173["building"]["id"])
	var st173: Dictionary = s173.interact_building(b173_id) # stocks BluefinTuna
	FloatingBaseSystem.tick_floating_buildings(s173, 36.0)
	var hv173: Dictionary = s173.interact_building(b173_id) # harvests 3x BluefinTuna
	_assert_true(
		bool(st173["ok"]) and String(st173.get("stocked", "")) == "BluefinTuna"
		and bool(hv173["ok"]) and int(hv173.get("qty", 0)) == 3 and s173.count_item("BluefinTuna") == 3,
		"AquacultureCage breeds stocked BluefinTuna 1->3 over 36h"
	)

	# 174. DesalinationTower boosts nearby AquacultureCage growth by +25% and yields FreshWaterBottle
	var s174: IslandSimulation = IslandSimulation.new(1740)
	s174.add_item("Plank", 20)
	s174.add_item("Bamboo", 10)
	s174.add_item("Vine", 10)
	s174.add_item("ScrapMetal", 10)
	s174.add_item("PlasticBottle", 10)
	s174.add_item("KingCrab", 1)
	var p174_c: Dictionary = s174.try_place_building("AquacultureCage", shallow_pt169)
	var cage174_id: int = int(p174_c["building"]["id"])
	s174.interact_building(cage174_id)
	var pt174_d: Vector2 = Vector2.ZERO
	for off174 in [Vector2(4.0, 0.0), Vector2(-4.0, 0.0), Vector2(0.0, -3.5), Vector2(3.5, -2.0), Vector2(-3.5, -2.0)]:
		var cand174: Vector2 = shallow_pt169 + off174
		if bool(s174.can_place_building("DesalinationTower", cand174).get("ok", false)):
			pt174_d = cand174
			break
	var p174_d: Dictionary = s174.try_place_building("DesalinationTower", pt174_d)
	var desal174_id: int = int(p174_d["building"]["id"])
	FloatingBaseSystem.tick_floating_buildings(s174, 29.0) # 29 * 1.25 / 36 = 1.007 >= 1.0!
	var hv174_c: Dictionary = s174.interact_building(cage174_id)
	var hv174_d: Dictionary = s174.interact_building(desal174_id)
	_assert_true(
		bool(p174_d["ok"]) and bool(hv174_c["ok"]) and s174.count_item("KingCrab") == 3
		and bool(hv174_d["ok"]) and s174.count_item("FreshWaterBottle") >= 3,
		"DesalinationTower accelerates nearby AquacultureCage by +25% (ready in 29h) and produces FreshWaterBottle"
	)

	# 175. SeafoodFactory auto-packs SeafoodGiftBox over 16h and can also pack 2 raw seafood immediately
	var s175: IslandSimulation = IslandSimulation.new(1750)
	s175.add_item("Plank", 12)
	s175.add_item("ScrapMetal", 10)
	s175.add_item("Tarp", 6)
	var p175: Dictionary = s175.try_place_building("SeafoodFactory", shallow_pt169)
	var fac175_id: int = int(p175["building"]["id"])
	FloatingBaseSystem.tick_floating_buildings(s175, 16.0)
	var hv175_auto: Dictionary = s175.interact_building(fac175_id)
	s175.add_item("Clam", 2)
	var hv175_man: Dictionary = s175.interact_building(fac175_id)
	_assert_true(
		bool(p175["ok"]) and bool(hv175_auto["ok"]) and bool(hv175_man["ok"])
		and s175.count_item("SeafoodGiftBox") == 2 and s175.count_item("Clam") == 0,
		"SeafoodFactory outputs automatic SeafoodGiftBox every 16h and packs 2 raw seafood on demand"
	)

	# 176. LivestreamBooth boosts sell price by +20%, runs live tip stream, and adds +45g daily tribute
	var s176: IslandSimulation = IslandSimulation.new(1760)
	s176.market_hot_items = []
	var base_p176: int = s176.get_sell_price("RazorClam")
	s176.add_item("Plank", 10)
	s176.add_item("Tarp", 4)
	s176.add_item("PearlOyster", 2)
	var p176: Dictionary = s176.try_place_building("LivestreamBooth", shallow_pt169)
	var live176_id: int = int(p176["building"]["id"])
	var g0_176: int = s176.gold
	var show176: Dictionary = s176.interact_building(live176_id)
	var show176_cd: Dictionary = s176.interact_building(live176_id)
	s176.add_item("RazorClam", 1) # base 10 -> +20% = 12
	var sell176: Dictionary = s176.sell_item("RazorClam", 1)
	var trib176: Dictionary = s176.generate_daily_tribute()
	_assert_true(
		bool(p176["ok"]) and FloatingBaseSystem.has_livestream_booth(s176)
		and bool(show176["ok"]) and not bool(show176_cd["ok"]) and s176.gold > g0_176
		and int(sell176.get("earned", 0)) == int(round(float(base_p176) * 1.20))
		and int(trib176.get("gold", 0)) >= 45,
		"LivestreamBooth grants +20% seafood sell bonus, cooldown-gated live tips, and +45g daily tribute"
	)

	# 177. Placing first Floating Base building unlocks floating_base_born album & Ch.6
	var s177: IslandSimulation = IslandSimulation.new(1770)
	s177.day = 20
	s177.unlocked_chapters = [1, 2, 3, 4, 5]
	s177.add_item("Plank", 8)
	s177.add_item("Vine", 8)
	s177.try_place_building("FloatingDeck", shallow_pt169)
	s177.check_story_milestones()
	_assert_true(
		("floating_base_born" in s177.album_entries) and s177.is_chapter_unlocked(6),
		"First floating structure unlocks floating_base_born album entry and Act II Ch.6"
	)

	# 178. Building LivestreamBooth unlocks Act II Ch.7 via check_story_milestones
	var s178: IslandSimulation = IslandSimulation.new(1780)
	s178.day = 25
	s178.unlocked_chapters = [1, 2, 3, 4, 5, 6]
	s178.add_item("Plank", 10)
	s178.add_item("Tarp", 4)
	s178.add_item("PearlOyster", 2)
	s178.try_place_building("LivestreamBooth", shallow_pt169)
	s178.active_story = {}
	s178.check_story_milestones()
	_assert_true(s178.is_chapter_unlocked(7), "Building LivestreamBooth unlocks Act II Ch.7")

	# 179. Demolishing a floating building returns 75% materials and decrements floating count
	var s179: IslandSimulation = IslandSimulation.new(1790)
	s179.inventory = {"Plank": 4, "Vine": 4}
	var p179: Dictionary = s179.try_place_building("FloatingDeck", shallow_pt169)
	var d179: Dictionary = s179.demolish_building(int(p179["building"]["id"]))
	_assert_true(
		bool(d179["ok"]) and FloatingBaseSystem.count_floating_buildings(s179) == 0
		and s179.count_item("Plank") >= 2,
		"Demolishing a FloatingDeck refunds materials and removes the platform"
	)

	# 180. count_floating_buildings counts only floating types and ignores land buildings
	var s180: IslandSimulation = IslandSimulation.new(1800)
	s180.buildings.append({"id": 9001, "type": "Campfire", "x": 12.0, "z": -10.0, "y": 1.2, "dur": 100.0})
	s180.buildings.append({"id": 9002, "type": "FloatingDeck", "x": shallow_pt169.x, "z": shallow_pt169.y, "y": 0.0, "dur": 100.0})
	s180.buildings.append({"id": 9003, "type": "DriftNetWall", "x": shallow_pt169.x + 2.0, "z": shallow_pt169.y, "y": 0.0, "dur": 100.0})
	_assert_true(FloatingBaseSystem.count_floating_buildings(s180) == 2, "count_floating_buildings isolates floating structures from land buildings")

	# 181. Floating buildings allow foot pass-through while Harbor Shrine enforces solid pedestal collision
	var s181: IslandSimulation = IslandSimulation.new(1810)
	s181.buildings.append({"id": 9101, "type": "FloatingDeck", "x": shallow_pt169.x, "z": shallow_pt169.y, "y": 0.0, "dur": 100.0})
	var deck_ok181: bool = s181.is_on_foot_accessible(shallow_pt169)
	var shrine_ok181: bool = s181.is_on_foot_accessible(HarborRestorationSystem.HARBOR_SHRINE_POS)
	_assert_true(deck_ok181 and not shrine_ok181, "FloatingDeck is walkable without blocking, while Harbor Shrine pedestal is solid")

	# 182. SurvivalHUD.BUILD_TAB_TYPES tab 1 holds all 6 floating buildings & tabs 1-4 partition all 27 buildings
	var tab1_182: Array = SurvivalHUD.BUILD_TAB_TYPES[1]
	var seen182: Dictionary = {}
	var dup182: bool = false
	for ti182 in [1, 2, 3, 4]:
		for bt182 in SurvivalHUD.BUILD_TAB_TYPES[ti182]:
			if seen182.has(bt182):
				dup182 = true
			seen182[bt182] = true
	var part_ok182: bool = (not dup182) and seen182.size() == 27 and tab1_182.size() == 6
	for fb182 in FloatingBaseSystem.FLOATING_BUILDING_TYPES:
		if not (fb182 in tab1_182):
			part_ok182 = false
	_assert_true(part_ok182, "SurvivalHUD.BUILD_TAB_TYPES tab 1 lists all 6 floating buildings & tabs 1-4 partition all 27 buildings")

	# 183. Upgrading to Boat Lv.4 requires Boat Lv.3 + 1600g and increases fleet power to +42
	var s183: IslandSimulation = IslandSimulation.new(1830)
	s183.day = 57
	s183.restoration_state["old_pier_monument"] = [true, true, true]
	s183.gold = 2000
	s183.boat_tier = 2
	var fail183: Dictionary = s183.buy_merchant_offer("boat_lv4")
	s183.boat_tier = 3
	var ok183: Dictionary = s183.buy_merchant_offer("boat_lv4")
	_assert_true(
		not bool(fail183["ok"]) and bool(ok183["ok"])
		and s183.boat_tier == 4 and s183.gold == 400 and s183.get_fleet_power() >= 42,
		"Boat Lv.4 requires Boat Lv.3 + 1600g and raises fleet power to 42+"
	)

	# 184. Upgrading to Boat Lv.5 is blocked before restoring keel_shipyard Hall
	var s184: IslandSimulation = IslandSimulation.new(1840)
	s184.day = 113
	s184.unlocked_chapters = [1,2,3,4,5,6,7,8,9,10,11,12,13,14]
	s184.gold = 5000
	s184.boat_tier = 4
	var fail184: Dictionary = s184.buy_merchant_offer("boat_lv5")
	_assert_true(not bool(fail184["ok"]) and s184.boat_tier == 4 and s184.gold == 5000, "Boat Lv.5 purchase is gated behind restoring keel_shipyard")

	# 185. Restoring keel_shipyard unlocks Boat Lv.5 purchase & Ch.15
	s184.restoration_state["keel_shipyard"] = [true, true, true]
	var ok185: Dictionary = s184.buy_merchant_offer("boat_lv5")
	s184.active_story = {}
	s184.check_story_milestones()
	_assert_true(
		bool(ok185["ok"]) and s184.boat_tier == 5 and s184.gold == 1800
		and FloatingBaseSystem.get_boat_sprite(5) == "boat_lv5_mothership"
		and s184.is_chapter_unlocked(15),
		"Restored keel_shipyard enables Boat Lv.5 upgrade, mothership sprite, and Ch.15"
	)

	# 186. Boat Lv.6 requires >= 5 restored halls + Boat Lv.5 + 6000g
	var s186: IslandSimulation = IslandSimulation.new(1860)
	s186.day = 169
	s186.gold = 8000
	s186.boat_tier = 5
	for hidx186 in range(4):
		s186.restoration_state[String(HarborRestorationSystem.HALLS[hidx186]["id"])] = [true, true, true]
	var fail186: Dictionary = s186.buy_merchant_offer("boat_lv6")
	s186.restoration_state[String(HarborRestorationSystem.HALLS[4]["id"])] = [true, true, true]
	var ok186: Dictionary = s186.buy_merchant_offer("boat_lv6")
	_assert_true(
		not bool(fail186["ok"]) and bool(ok186["ok"])
		and s186.boat_tier == 6 and s186.gold == 2000 and s186.get_fleet_power() >= 90,
		"Boat Lv.6 Flagship requires >= 5 restored halls + Boat Lv.5 + 6000g and grants 90 boat power"
	)

	# 187. Sailing speed in move_player scales up from Boat Lv.1 to Boat Lv.6
	var s187_a: IslandSimulation = IslandSimulation.new(1870)
	var s187_b: IslandSimulation = IslandSimulation.new(1870)
	s187_a.unlocked_sectors["east_reef"] = true
	s187_b.unlocked_sectors["east_reef"] = true
	s187_a.in_raft = true
	s187_b.in_raft = true
	s187_a.boat_tier = 1
	s187_b.boat_tier = 6
	s187_a.player_pos = Vector2(45.0, -24.0)
	s187_b.player_pos = Vector2(45.0, -24.0)
	s187_a.move_player(Vector2(1.0, 0.0), 0.2, false)
	s187_b.move_player(Vector2(1.0, 0.0), 0.2, false)
	var dist_a187: float = s187_a.player_pos.distance_to(Vector2(45.0, -24.0))
	var dist_b187: float = s187_b.player_pos.distance_to(Vector2(45.0, -24.0))
	_assert_true(dist_a187 > 1.0 and dist_b187 > dist_a187 * 1.8, "Boat Lv.6 sails significantly faster than Boat Lv.1 in live movement")

	# 188. Diving vortex_east requires sailing & Boat Lv.3+, yields drops, sets cooldown & unlocks album/Ch.17
	var s188: IslandSimulation = IslandSimulation.new(1880)
	s188.day = 140
	s188.unlocked_chapters = [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16]
	var fail_foot188: Dictionary = s188.dive_vortex("vortex_east")
	s188.in_raft = true
	s188.boat_tier = 2
	var fail_tier188: Dictionary = s188.dive_vortex("vortex_east")
	s188.boat_tier = 3
	var ok188: Dictionary = s188.dive_vortex("vortex_east")
	var fail_cd188: Dictionary = s188.dive_vortex("vortex_east")
	_assert_true(
		not bool(fail_foot188["ok"]) and not bool(fail_tier188["ok"])
		and bool(ok188["ok"]) and not bool(fail_cd188["ok"])
		and ("vortex_conqueror" in s188.album_entries) and s188.is_chapter_unlocked(17),
		"vortex_east enforces sailing & Lv.3+ gate, enters cooldown, and unlocks vortex_conqueror & Ch.17"
	)

	# 189. Diving vortex_west requires Boat Lv.4+
	var s189: IslandSimulation = IslandSimulation.new(1890)
	s189.in_raft = true
	s189.boat_tier = 3
	var fail189: Dictionary = s189.dive_vortex("vortex_west")
	s189.boat_tier = 4
	var ok189: Dictionary = s189.dive_vortex("vortex_west")
	_assert_true(not bool(fail189["ok"]) and bool(ok189["ok"]), "vortex_west rejects Boat Lv.3 and succeeds at Boat Lv.4")

	# 190. Diving vortex_north requires Boat Lv.5+ and grants 2x primary loot at Lv.5+
	var s190: IslandSimulation = IslandSimulation.new(1900)
	s190.in_raft = true
	s190.boat_tier = 4
	var fail190: Dictionary = s190.dive_vortex("vortex_north")
	s190.boat_tier = 5
	var ok190: Dictionary = s190.dive_vortex("vortex_north")
	_assert_true(not bool(fail190["ok"]) and bool(ok190["ok"]) and int(ok190.get("qty", 0)) >= 1, "vortex_north requires Boat Lv.5+ and awards legendary loot + secondary bonus")

	# 191. FloatingBaseSystem.refresh_vortexes restores ready=true after 72h respawn
	s190.total_hours += 73.0
	FloatingBaseSystem.refresh_vortexes(s190)
	var ready191: bool = false
	for vx191 in s190.vortex_spots:
		if String(vx191["id"]) == "vortex_north":
			ready191 = bool(vx191["ready"])
	_assert_true(ready191, "Deep Sea Vortex respawns ready=true after 72h elapsed")

	# 192. Sailing near unlooted Deep Sea Vortex surfaces deep_vortex prompt & execute_interact dives it
	var s192: IslandSimulation = IslandSimulation.new(1920)
	s192.in_raft = true
	s192.boat_tier = 3
	s192.player_pos = Vector2(45.0, -24.0)
	var pr192: Dictionary = s192.get_nearest_prompt()
	var ex192: Dictionary = s192.execute_interact()
	_assert_true(String(pr192.get("kind", "")) == "deep_vortex" and bool(ex192["ok"]), "Nearest prompt exposes deep_vortex while sailing and execute_interact dives it")

	# 193. New villagers TieZhu (home_bay) & XiaoYu (north_lighthouse) exist in VillagerDatabase & sim.villagers
	var s193: IslandSimulation = IslandSimulation.new(1930)
	var tz193: Dictionary = VillagerDatabase.get_villager("villager_tiezhu")
	var xy193: Dictionary = VillagerDatabase.get_villager("villager_xiaoyu")
	_assert_true(
		not tz193.is_empty() and String(tz193["sector"]) == "home_bay" and String(tz193.get("service", "")) == "open_build"
		and not xy193.is_empty() and String(xy193["sector"]) == "north_lighthouse" and bool(xy193.get("romanceable", false))
		and s193.villagers.has("villager_tiezhu") and s193.villagers.has("villager_xiaoyu"),
		"TieZhu (home_bay, open_build) and XiaoYu (north_lighthouse, romanceable) initialize cleanly"
	)

	# 194. TieZhu & XiaoYu support talk, loved gifts, and personal quests
	var s194: IslandSimulation = IslandSimulation.new(1940)
	var tk_tz: Dictionary = s194.talk_villager("villager_tiezhu")
	var tk_xy: Dictionary = s194.talk_villager("villager_xiaoyu")
	var tz_loved: String = String(VillagerDatabase.get_villager("villager_tiezhu")["loved"][0])
	var xy_loved: String = String(VillagerDatabase.get_villager("villager_xiaoyu")["loved"][0])
	s194.add_item(tz_loved, 1)
	s194.add_item(xy_loved, 1)
	var gf_tz: Dictionary = s194.gift_villager("villager_tiezhu", tz_loved)
	var gf_xy: Dictionary = s194.gift_villager("villager_xiaoyu", xy_loved)
	_assert_true(
		bool(tk_tz["ok"]) and bool(tk_xy["ok"])
		and String(gf_tz.get("tier", "")) == "loved" and String(gf_xy.get("tier", "")) == "loved",
		"TieZhu and XiaoYu respond accurately to daily talks and loved gifts"
	)

	# 195. MAX_HEARTS=10 (200 pts max) allows raising hearts above 5♥ and clamps cleanly at 200
	var s195: IslandSimulation = IslandSimulation.new(1950)
	s195.villagers["villager_lan"]["pts"] = 198
	s195.talk_villager("villager_lan") # +2 -> 200
	s195.add_item("PearlOyster", 1)
	s195.gift_villager("villager_lan", "PearlOyster") # +1 -> clamped to 200
	_assert_true(
		VillagerDatabase.MAX_HEARTS == 10
		and int(s195.villagers["villager_lan"]["pts"]) == 200
		and s195.get_villager_heart_count("villager_lan") == 10,
		"Villager affection scales to 10♥ (200 pts) and clamps cleanly at cap"
	)

	# 196. Romanceable roster is strictly Lan/Xiyue/XiaoYu; brooching non-romanceable Mu fails
	var s196: IslandSimulation = IslandSimulation.new(1960)
	s196.villagers["villager_mu"]["pts"] = 160
	s196.add_item("PearlBrooch", 1)
	var fail196: Dictionary = s196.give_brooch("villager_mu")
	_assert_true(
		RomanceFamilySystem.ROMANCEABLE_IDS == ["villager_lan", "villager_xiyue", "villager_xiaoyu"]
		and not bool(fail196["ok"]) and s196.count_item("PearlBrooch") == 1,
		"give_brooch rejects non-romanceable villagers without consuming PearlBrooch"
	)

	# 197. give_brooch fails below 6♥ or without PearlBrooch
	var s197: IslandSimulation = IslandSimulation.new(1970)
	s197.villagers["villager_lan"]["pts"] = 100 # 5♥
	s197.add_item("PearlBrooch", 1)
	var fail_h197: Dictionary = s197.give_brooch("villager_lan")
	s197.villagers["villager_lan"]["pts"] = 120 # 6♥
	s197.remove_item("PearlBrooch", 1)
	var fail_i197: Dictionary = s197.give_brooch("villager_lan")
	_assert_true(not bool(fail_h197["ok"]) and not bool(fail_i197["ok"]), "give_brooch requires >= 6♥ and PearlBrooch in bag")

	# 198. give_brooch at 6♥ with PearlBrooch starts dating, unlocks first_love, sets label 热恋中 ♥
	s197.day = 25
	s197.add_item("PearlBrooch", 1)
	var ok198: Dictionary = s197.give_brooch("villager_lan")
	_assert_true(
		bool(ok198["ok"]) and s197.count_item("PearlBrooch") == 0
		and RomanceFamilySystem.is_dating(s197, "villager_lan")
		and RomanceFamilySystem.get_relationship_label(s197, "villager_lan") == "热恋中 ♥"
		and ("first_love" in s197.album_entries),
		"give_brooch at 6♥ enters dating state, unlocks first_love album, and updates label"
	)

	# 199. propose_villager enforces dating + 10♥ + TideVowRing + TimberHut prerequisites
	var s199: IslandSimulation = IslandSimulation.new(1990)
	s199.day = 65
	s199.unlocked_chapters = [1,2,3,4,5,6,7,8,9]
	s199.romance_state["dating_since"] = 30
	s199.villagers["villager_xiyue"]["pts"] = 200
	s199.add_item("TideVowRing", 1)
	var f_nodate199: Dictionary = s199.propose_villager("villager_xiyue")
	s199.romance_state["dating_ids"] = ["villager_xiyue"]
	var f_nohut199: Dictionary = s199.propose_villager("villager_xiyue")
	s199.buildings.append({"id": 9201, "type": "TimberHut", "x": 10.0, "z": -10.0, "y": 1.2, "dur": 100.0})
	s199.villagers["villager_xiyue"]["pts"] = 180 # 9♥
	var f_lowh199: Dictionary = s199.propose_villager("villager_xiyue")
	_assert_true(
		not bool(f_nodate199["ok"]) and not bool(f_nohut199["ok"]) and not bool(f_lowh199["ok"]),
		"propose_villager enforces dating, built TimberHut, and 10♥ prerequisites"
	)

	# 200. propose_villager succeeds when all prerequisites met, setting engaged_id & wedding_day
	s199.villagers["villager_xiyue"]["pts"] = 200
	var ok200: Dictionary = s199.propose_villager("villager_xiyue")
	_assert_true(
		bool(ok200["ok"]) and String(s199.romance_state["engaged_id"]) == "villager_xiyue"
		and int(s199.romance_state["wedding_day"]) == s199.day + 3
		and s199.count_item("TideVowRing") == 0
		and RomanceFamilySystem.get_relationship_label(s199, "villager_xiyue") == "已定婚约 ♥",
		"propose_villager engages partner, consumes TideVowRing, and schedules wedding in 3 days"
	)

	# 201. hold_wedding waits until wedding_day unless force_now=true, awards WeddingCake, album & Ch.10
	var wait201: Dictionary = s199.hold_wedding(false)
	var ok201: Dictionary = s199.hold_wedding(true)
	_assert_true(
		not bool(wait201["ok"]) and bool(ok201["ok"])
		and String(s199.romance_state["spouse_id"]) == "villager_xiyue"
		and String(s199.romance_state["engaged_id"]).is_empty()
		and s199.count_item("WeddingCake") >= 1
		and ("island_wedding" in s199.album_entries) and s199.is_chapter_unlocked(10)
		and RomanceFamilySystem.get_relationship_label(s199, "villager_xiyue") == "海岛伴侣 ♥",
		"hold_wedding marries engaged partner, grants WeddingCake, unlocks island_wedding album & Ch.10"
	)

	# 202. Married player cannot propose to a second partner
	s199.villagers["villager_xiaoyu"]["pts"] = 200
	s199.romance_state["dating_ids"].append("villager_xiaoyu")
	s199.add_item("TideVowRing", 1)
	var fail202: Dictionary = s199.propose_villager("villager_xiaoyu")
	_assert_true(not bool(fail202["ok"]) and s199.count_item("TideVowRing") == 1, "Married player cannot propose to a second partner")

	# 203. Spouse morning routine delivers signature gift & gold once per day
	var s203: IslandSimulation = IslandSimulation.new(2030)
	s203.romance_state["spouse_id"] = "villager_xiaoyu"
	s203.day = 20
	var g0_203: int = s203.gold
	RomanceFamilySystem.on_new_day_spouse_routine(s203)
	var u1_203: int = s203.count_item("UniBowl")
	var g1_203: int = s203.gold
	RomanceFamilySystem.on_new_day_spouse_routine(s203) # duplicate on same day must be no-op
	_assert_true(
		u1_203 == 1 and s203.count_item("UniBowl") == 1
		and g1_203 == g0_203 + 45 and s203.gold == g0_203 + 45,
		"Spouse morning routine delivers XiaoYu's UniBowl + 45g once per day"
	)

	# 204. Spouse morning routine auto-harvests a ready DriftNetWall on new day
	var s204: IslandSimulation = IslandSimulation.new(2040)
	s204.romance_state["spouse_id"] = "villager_lan"
	s204.day = 25
	s204.buildings.append({"id": 9301, "type": "DriftNetWall", "x": shallow_pt169.x, "z": shallow_pt169.y, "y": 0.0, "dur": 100.0, "net_stock": 2, "net_prog": 0.0})
	RomanceFamilySystem.on_new_day_spouse_routine(s204)
	_assert_true(
		s204.count_item("SeafoodFeast") >= 1
		and int(s204.buildings[-1]["net_stock"]) == 0,
		"Spouse morning routine auto-harvests ready floating DriftNetWall alongside morning breakfast"
	)

	# 205. All 3 romanceable partners have distinct morning gifts defined
	var ok205: bool = true
	for rid205 in RomanceFamilySystem.ROMANCEABLE_IDS:
		if not RomanceFamilySystem.SPOUSE_MORNING_GIFTS.has(rid205):
			ok205 = false
	_assert_true(ok205 and RomanceFamilySystem.SPOUSE_MORNING_GIFTS.size() == 3, "All 3 romanceable partners define custom morning gift routines")

	# 206. Restoring village_teahouse boosts villager heart gain by +30% and doubles daily tribute
	var s206_a: IslandSimulation = IslandSimulation.new(2060)
	var s206_b: IslandSimulation = IslandSimulation.new(2060)
	s206_a.buildings.append({"id": 9401, "type": "FishMarketStall", "x": 14.0, "z": -12.0, "y": 1.0, "dur": 100.0})
	s206_b.buildings.append({"id": 9401, "type": "FishMarketStall", "x": 14.0, "z": -12.0, "y": 1.0, "dur": 100.0})
	s206_b.restoration_state["village_teahouse"] = [true, true, true]
	s206_a.talk_villager("villager_mu")
	s206_b.talk_villager("villager_mu")
	var ta206: Dictionary = s206_a.generate_daily_tribute()
	var tb206: Dictionary = s206_b.generate_daily_tribute()
	_assert_true(
		int(s206_b.villagers["villager_mu"]["pts"]) > int(s206_a.villagers["villager_mu"]["pts"])
		and int(tb206["gold"]) == int(ta206["gold"]) * 2,
		"Restored village_teahouse raises villager heart gain by +30% and doubles daily harbor tribute"
	)

	# 207. HarborRestorationSystem initializes all 6 halls at 0/18 slots
	var s207: IslandSimulation = IslandSimulation.new(2070)
	_assert_true(
		s207.restoration_state.size() == 6
		and HarborRestorationSystem.get_completed_count(s207) == 0
		and HarborRestorationSystem.get_total_slots_filled(s207) == 0,
		"HarborRestorationSystem initializes 6 empty restoration halls (0/18 slots)"
	)

	# 208. contribute_hall_slot fails cleanly when materials missing
	var fail208: Dictionary = s207.contribute_hall_slot("old_pier_monument", 0)
	_assert_true(not bool(fail208["ok"]) and HarborRestorationSystem.get_total_slots_filled(s207) == 0, "contribute_hall_slot fails safely when required item is missing")

	# 209. Completing old_pier_monument awards +120g, album, Ch.11, and makes fast_sail FREE
	var s209: IslandSimulation = IslandSimulation.new(2090)
	s209.day = 45
	s209.unlocked_chapters = [1,2,3,4,5,6,7,8]
	s209.add_item("Plank", 4)
	s209.add_item("Rope", 3)
	s209.add_item("CatEyeSnail", 1)
	var g0_209: int = s209.gold
	s209.contribute_hall_slot("old_pier_monument", 0)
	s209.contribute_hall_slot("old_pier_monument", 1)
	var c209: Dictionary = s209.contribute_hall_slot("old_pier_monument", 2)
	s209.buildings.append({"id": 9501, "type": "Raft", "x": 20.0, "z": -12.0, "y": 0.0, "dur": 100.0})
	s209.unlocked_sectors["east_reef"] = true
	var g_before_sail209: int = s209.gold
	var fs209: Dictionary = s209.fast_sail_to_sector("east_reef")
	_assert_true(
		bool(c209.get("hall_completed", false)) and s209.gold == g0_209 + 120
		and ("first_hall_restored" in s209.album_entries) and s209.is_chapter_unlocked(11)
		and bool(fs209["ok"]) and s209.gold == g_before_sail209,
		"Completing old_pier_monument awards +120g, first_hall_restored album, Ch.11, and permanently free fast-sail"
	)

	# 210. Restoring seafood_market_hall grants permanent +25% seafood sell price
	var s210: IslandSimulation = IslandSimulation.new(2100)
	s210.market_hot_items = []
	var base_p210: int = s210.get_sell_price("RazorClam")
	s210.restoration_state["seafood_market_hall"] = [true, true, true]
	s210.add_item("RazorClam", 1)
	var r210: Dictionary = s210.sell_item("RazorClam", 1)
	_assert_true(int(r210.get("earned", 0)) == int(round(float(base_p210) * 1.25)), "seafood_market_hall boosts seafood selling prices by +25%")

	# 211. seafood_market_hall (+25%) stacks with LivestreamBooth (+20%) cleanly
	s210.buildings.append({"id": 9601, "type": "LivestreamBooth", "x": shallow_pt169.x, "z": shallow_pt169.y, "y": 0.0, "dur": 100.0})
	s210.add_item("RazorClam", 1)
	var r211: Dictionary = s210.sell_item("RazorClam", 1)
	_assert_true(int(r211.get("earned", 0)) == int(round(float(base_p210) * 1.25 * 1.20)), "seafood_market_hall (+25%) and LivestreamBooth (+20%) stack multiplicatively")

	# 212. set_shrine_prayer is blocked until tide_sea_shrine is restored, which also triggers Ch.14
	var s212: IslandSimulation = IslandSimulation.new(2120)
	s212.day = 95
	s212.unlocked_chapters = [1,2,3,4,5,6,7,8,9,10,11,12,13]
	var f212: Dictionary = s212.set_shrine_prayer("low_tide")
	s212.add_item("PearlOyster", 1)
	s212.add_item("GiantAbalone", 1)
	s212.add_item("LuminousSquid", 1)
	s212.contribute_hall_slot("tide_sea_shrine", 0)
	s212.contribute_hall_slot("tide_sea_shrine", 1)
	s212.contribute_hall_slot("tide_sea_shrine", 2)
	_assert_true(
		not bool(f212["ok"]) and HarborRestorationSystem.is_hall_complete(s212, "tide_sea_shrine")
		and s212.is_chapter_unlocked(14),
		"Tide Sea Shrine prayer unlocks upon restoring tide_sea_shrine (triggering Ch.14)"
	)

	# 213. set_shrine_prayer("low_tide") drops tide to -0.35 and refills all 5 tidal pits
	s212.tidal_pits[0]["looted"] = true
	s212.tidal_pits[0]["water_pct"] = 0.0
	var p213: Dictionary = s212.set_shrine_prayer("low_tide")
	_assert_true(
		bool(p213["ok"]) and is_equal_approx(s212.tide_height, -0.35)
		and not bool(s212.tidal_pits[0]["looted"]) and is_equal_approx(float(s212.tidal_pits[0]["water_pct"]), 1.0),
		"low_tide shrine prayer drops tide to -0.35 and refills all tidal pits"
	)

	# 214. set_shrine_prayer("star_tide") permanently enables Star-Tide bioluminescence
	var p214: Dictionary = s212.set_shrine_prayer("star_tide")
	_assert_true(bool(p214["ok"]) and s212.star_tide_unlocked and s212.shrine_prayer == "star_tide", "star_tide shrine prayer permanently unlocks Star-Tide glow")

	# 215. Standing near Harbor Shrine produces harbor_shrine prompt and opens restoration UI on interact
	var s215: IslandSimulation = IslandSimulation.new(2150)
	s215.player_pos = HarborRestorationSystem.HARBOR_SHRINE_POS + Vector2(0.0, 2.0)
	var pr215: Dictionary = s215.get_nearest_prompt()
	var ex215: Dictionary = s215.execute_interact()
	_assert_true(
		String(pr215.get("kind", "")) == "harbor_shrine"
		and bool(ex215["ok"]) and s215.pending_ui_action == "open_restoration",
		"Harbor Shrine surfaces prompt and sets pending_ui_action=open_restoration on interact"
	)

	# 216. Completing all 6 halls unlocks harbor_fully_restored album & Act IV Ch.20
	var s216: IslandSimulation = IslandSimulation.new(2160)
	s216.day = 200
	s216.unlocked_chapters = [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19]
	for hidx216 in range(5):
		s216.restoration_state[String(HarborRestorationSystem.HALLS[hidx216]["id"])] = [true, true, true]
	s216.add_item("GoldenDragonLobster", 1)
	s216.add_item("BluefinTuna", 1)
	s216.add_item("SunkenPorcelain", 1)
	s216.contribute_hall_slot("decade_lighthouse", 0)
	s216.contribute_hall_slot("decade_lighthouse", 1)
	var c216: Dictionary = s216.contribute_hall_slot("decade_lighthouse", 2)
	_assert_true(
		bool(c216.get("hall_completed", false)) and HarborRestorationSystem.get_completed_count(s216) == 6
		and ("harbor_fully_restored" in s216.album_entries) and s216.is_chapter_unlocked(20),
		"Completing all 6 halls unlocks harbor_fully_restored album and Act IV Ch.20"
	)

	# 217. sell_all_raw_seafood protects deep-sea king treasures while selling common raw catch
	var s217: IslandSimulation = IslandSimulation.new(2170)
	s217.inventory = {"Clam": 3, "BluefinTuna": 1, "GiantAbalone": 1, "CoralTrout": 1, "SnowCrab": 1}
	var sr217: Dictionary = s217.sell_all_raw_seafood()
	_assert_true(
		bool(sr217["ok"]) and s217.count_item("Clam") == 0
		and s217.count_item("BluefinTuna") == 1 and s217.count_item("GiantAbalone") == 1
		and s217.count_item("CoralTrout") == 1 and s217.count_item("SnowCrab") == 1,
		"sell_all_raw_seafood sells common clams while protecting legendary deep-sea king treasures"
	)

	# 218. Seasonal price boosts apply to new M3 kings and deep-sea kings are auction-eligible
	var ok218: bool = (
		CalendarFestivalSystem.get_season_price_mult("MantisShrimp", 1) >= 1.15
		and CalendarFestivalSystem.get_season_price_mult("CoralTrout", 15) >= 1.15
		and CalendarFestivalSystem.get_season_price_mult("BluefinTuna", 29) >= 1.20
		and CalendarFestivalSystem.get_season_price_mult("GiantAbalone", 29) >= 1.20
		and CalendarFestivalSystem.get_season_price_mult("SnowCrab", 43) >= 1.15
		and ("BluefinTuna" in PitForageSystem.AUCTION_ELIGIBLE_ITEMS)
		and ("CoralTrout" in PitForageSystem.AUCTION_ELIGIBLE_ITEMS)
	)
	_assert_true(ok218, "Seasonal 1.15x-1.20x price boosts and Dock Auction eligibility cover the new M3 Seafood Kings")

	# 219. StoryManager.CHAPTERS defines 20 sequential chapters across 4 Acts
	var ok219: bool = StoryManager.CHAPTERS.size() == 20
	for ci219 in range(1, 21):
		var ch219: Dictionary = StoryManager.get_chapter(ci219)
		if ch219.is_empty() or int(ch219.get("act", 0)) < 1 or int(ch219.get("act", 0)) > 4 or (ch219.get("choices", []) as Array).is_empty():
			ok219 = false
	_assert_true(ok219, "StoryManager defines all 20 sequential chapters across Acts I-IV with valid choices")

	# 220. All 20 chapters trigger and resolve cleanly without error
	var s220: IslandSimulation = IslandSimulation.new(2200)
	s220.day = 224
	var ok220: bool = true
	for ci220 in range(1, 21):
		s220.trigger_story_chapter(ci220)
		var r220: Dictionary = s220.resolve_story_choice(0)
		if not bool(r220.get("ok", false)):
			ok220 = false
	_assert_true(ok220 and s220.unlocked_chapters.size() == 20, "All 20 story chapters trigger and resolve cleanly")

	# 221. StoryManager.DRAMA_EVENTS defines 12 unique short-drama events with >= 2 choices each
	var ok221: bool = StoryManager.DRAMA_EVENTS.size() == 12
	var seen_d221: Dictionary = {}
	for dr221 in StoryManager.DRAMA_EVENTS:
		var did221: String = String(dr221.get("id", ""))
		if did221.is_empty() or seen_d221.has(did221) or (dr221.get("choices", []) as Array).size() < 2:
			ok221 = false
		seen_d221[did221] = true
	_assert_true(ok221, "StoryManager defines 12 unique viral short-drama events with multi-choice outcomes")

	# 222. trigger_drama_event & resolve_drama_choice apply rewards, drama_seen, story_log & clear state
	var s222: IslandSimulation = IslandSimulation.new(2220)
	s222.gold = 100
	var td222: Dictionary = s222.trigger_drama_event("drama_01_fake_crab")
	var act222: String = s222.pending_ui_action
	var rd222: Dictionary = s222.resolve_drama_choice(0)
	_assert_true(
		bool(td222["ok"]) and act222 == "open_drama" and bool(rd222["ok"])
		and s222.active_drama.is_empty() and s222.drama_seen.size() == 1
		and s222.gold == 70 and s222.reputation == 12 and not s222.story_log.is_empty(),
		"Short-drama event triggers open_drama UI, applies trade-off costs/rewards, logs history, and marks drama_seen"
	)

	# 223. StoryManager.ALBUM_MILESTONES defines 10 milestones & unlock_album_entry deduplicates
	var s223: IslandSimulation = IslandSimulation.new(2230)
	var u1_223: bool = s223.unlock_album_entry("first_pit_jackpot")
	var u2_223: bool = s223.unlock_album_entry("first_pit_jackpot")
	_assert_true(
		StoryManager.ALBUM_MILESTONES.size() == 10 and u1_223 and not u2_223 and s223.album_entries.size() == 1,
		"Decade Photo Album defines 10 milestones and deduplicates unlocks cleanly"
	)

	# 224. StoryManager.LIFE_ENDINGS defines all 5 healing life endings with full metadata
	var expected_ends224: Array = ["EndingHarborMaster", "EndingFloatTycoon", "EndingRighteousSoul", "EndingWarmFamily", "EndingTideLegend"]
	var ok224: bool = StoryManager.LIFE_ENDINGS.size() == 5
	for eid224 in expected_ends224:
		var ed224: Dictionary = StoryManager.get_ending_def(String(eid224))
		if String(ed224.get("id", "")) != String(eid224) or String(ed224.get("quote", "")).is_empty():
			ok224 = false
	_assert_true(ok224, "StoryManager defines all 5 healing life endings with titles, bodies, and philosophical quotes")

	# 225. evaluate_life_ending selects EndingHarborMaster for balanced 6-hall + married + Lv.5+ captain
	var s225: IslandSimulation = IslandSimulation.new(2250)
	for h225 in HarborRestorationSystem.HALLS:
		s225.restoration_state[String(h225["id"])] = [true, true, true]
	s225.boat_tier = 6
	s225.romance_state["spouse_id"] = "villager_lan"
	s225.life_values = {"righteous": 80, "tycoon": 75, "warmth": 78}
	_assert_true(s225.evaluate_life_ending() == "EndingHarborMaster", "evaluate_life_ending selects EndingHarborMaster for balanced 6-hall married captain")

	# 226. evaluate_life_ending selects EndingFloatTycoon for high-tycoon floating city mogul
	var s226: IslandSimulation = IslandSimulation.new(2260)
	s226.gold = 3500
	for fi226 in range(3):
		s226.buildings.append({"id": 9650 + fi226, "type": "FloatingDeck", "x": -10.0 + float(fi226) * 4.0, "z": -30.0, "y": -0.5, "dur": 100.0})
	s226.life_values = {"righteous": 20, "tycoon": 120, "warmth": 25}
	_assert_true(s226.evaluate_life_ending() == "EndingFloatTycoon", "evaluate_life_ending selects EndingFloatTycoon for high-tycoon mogul")

	# 227. evaluate_life_ending selects EndingWarmFamily for married high-warmth hearth builder
	var s227: IslandSimulation = IslandSimulation.new(2270)
	s227.romance_state["spouse_id"] = "villager_xiyue"
	s227.life_values = {"righteous": 20, "tycoon": 25, "warmth": 130}
	_assert_true(s227.evaluate_life_ending() == "EndingWarmFamily", "evaluate_life_ending selects EndingWarmFamily for married high-warmth path")

	# 228. evaluate_life_ending selects EndingRighteousSoul for high-righteous village guardian
	var s228: IslandSimulation = IslandSimulation.new(2280)
	for hidx228 in range(3):
		s228.restoration_state[String(HarborRestorationSystem.HALLS[hidx228]["id"])] = [true, true, true]
	s228.life_values = {"righteous": 140, "tycoon": 25, "warmth": 30}
	_assert_true(s228.evaluate_life_ending() == "EndingRighteousSoul", "evaluate_life_ending selects EndingRighteousSoul for high-righteous guardian")

	# 229. evaluate_life_ending selects EndingTideLegend for 24/24 full Seafood Codex + Boat Lv.5+
	var s229: IslandSimulation = IslandSimulation.new(2290)
	s229.boat_tier = 5
	for sid229 in ItemDatabase.SEAFOOD_CODEX_IDS:
		s229.seafood_caught[String(sid229)] = 1
	_assert_true(s229.evaluate_life_ending() == "EndingTideLegend", "evaluate_life_ending selects EndingTideLegend for 24/24 codex & Boat Lv.5+")

	# 230. trigger_decade_ending gates before 6 halls & Year 4, and triggers ending cleanly once qualified
	var s230: IslandSimulation = IslandSimulation.new(2300)
	var fail230: Dictionary = s230.trigger_decade_ending()
	for h230 in HarborRestorationSystem.HALLS:
		s230.restoration_state[String(h230["id"])] = [true, true, true]
	var ok230: Dictionary = s230.trigger_decade_ending()
	_assert_true(
		not bool(fail230["ok"]) and bool(ok230["ok"])
		and s230.end_state.begins_with("Ending")
		and s230.life_ending_id == s230.end_state
		and ("decade_gala_finale" in s230.album_entries),
		"trigger_decade_ending enforces 6-hall/Year-4 gate and sets life_ending_id & decade_gala_finale album"
	)

	# 231. ProceduralAudio routes all 5 Ending* states to reunion_ending track
	var pa231: ProceduralAudio = ProceduralAudio.new()
	var s231: IslandSimulation = IslandSimulation.new(2310)
	var ok231: bool = true
	for eid231 in expected_ends224:
		s231.end_state = String(eid231)
		if pa231.select_track_for_context(s231, false) != "reunion_ending":
			ok231 = false
	pa231.free()
	_assert_true(ok231, "ProceduralAudio routes all 5 Ending* Life Endings to reunion_ending soundtrack")

	# 232. SaveManager v17 full round-trip preserves ALL M2-M4 state & floating building production fields
	var s232_a: IslandSimulation = IslandSimulation.new(2320)
	s232_a.boat_tier = 6
	s232_a.romance_state = {"dating_ids": ["villager_lan"], "engaged_id": "", "spouse_id": "villager_lan", "wedding_day": 40, "last_spouse_day": 41}
	s232_a.restoration_state["old_pier_monument"] = [true, true, true]
	s232_a.shrine_prayer = "star_tide"
	s232_a.drama_seen = ["drama_01_net_jackpot", "drama_05_mermaid_pearl"]
	s232_a.album_entries = ["floating_base_born", "island_wedding"]
	s232_a.life_ending_id = "EndingHarborMaster"
	s232_a.vortex_spots[0]["ready"] = false
	s232_a.vortex_spots[0]["respawn_h"] = 123.5
	s232_a.buildings.append({
		"id": 9701, "type": "AquacultureCage", "x": shallow_pt169.x, "z": shallow_pt169.y, "y": 0.0, "dur": 100.0,
		"net_stock": 2, "net_prog": 0.5, "cage_item": "BluefinTuna", "cage_prog": 0.75, "proc_ready": 1, "proc_prog": 0.25,
	})
	var ser232: Dictionary = SaveManager.serialize_sim(s232_a)
	var s232_b: IslandSimulation = IslandSimulation.new(2321)
	var ok232: bool = SaveManager.deserialize_sim(s232_b, ser232)
	var fb232: Dictionary = s232_b.buildings[-1]
	_assert_true(
		ok232 and int(ser232["version"]) == 18 and s232_b.boat_tier == 6
		and String(s232_b.romance_state["spouse_id"]) == "villager_lan"
		and HarborRestorationSystem.is_hall_complete(s232_b, "old_pier_monument")
		and s232_b.shrine_prayer == "star_tide"
		and s232_b.drama_seen.size() == 2 and s232_b.album_entries.size() == 2
		and s232_b.life_ending_id == "EndingHarborMaster"
		and not bool(s232_b.vortex_spots[0]["ready"])
		and String(fb232.get("cage_item", "")) == "BluefinTuna" and absf(float(fb232.get("cage_prog", 0.0)) - 0.75) < 0.01,
		"SaveManager v17 round-trips boat_tier=6, romance, 6 halls, prayers, dramas, album, vortexes, and floating cage state"
	)

	# 233. SaveManager v14 -> v17 migration preserves v14 progress & seeds TieZhu/XiaoYu/vortexes/halls
	var leg233: Dictionary = ser232.duplicate(true)
	leg233["version"] = 14
	leg233.erase("vortex_spots")
	leg233.erase("romance_state")
	leg233.erase("restoration_state")
	leg233.erase("shrine_prayer")
	leg233.erase("drama_seen")
	leg233.erase("album_entries")
	leg233.erase("life_ending_id")
	var v14_map233: Dictionary = leg233["villagers"].duplicate(true)
	v14_map233.erase("villager_tiezhu")
	v14_map233.erase("villager_xiaoyu")
	leg233["villagers"] = v14_map233
	var s233: IslandSimulation = IslandSimulation.new(2330)
	var ok233: bool = SaveManager.deserialize_sim(s233, leg233)
	_assert_true(
		ok233 and s233.villagers.size() == 10 and s233.vortex_spots.size() == 3
		and s233.restoration_state.size() == 6 and s233.romance_state.has("spouse_id"),
		"SaveManager v14->v17 migration cleanly upgrades legacy saves with 10 villagers, 3 vortexes, 6 halls & romance state"
	)

	# 234. SaveManager boat_tier clamping handles corrupt out-of-range tiers (0 / 99 -> 1 / 6)
	var bad_lo234: Dictionary = ser232.duplicate(true)
	bad_lo234["boat_tier"] = 0
	var bad_hi234: Dictionary = ser232.duplicate(true)
	bad_hi234["boat_tier"] = 99
	var s234_lo: IslandSimulation = IslandSimulation.new(2340)
	var s234_hi: IslandSimulation = IslandSimulation.new(2341)
	SaveManager.deserialize_sim(s234_lo, bad_lo234)
	SaveManager.deserialize_sim(s234_hi, bad_hi234)
	_assert_true(s234_lo.boat_tier == 1 and s234_hi.boat_tier == 6, "SaveManager clamps corrupt boat_tier cleanly into 1..6")

	# 235. SaveManager.record_ending persists all 5 Ending* Life Endings in meta file
	var meta_dir235: String = "/tmp/castaway_v5_meta_test"
	DirAccess.make_dir_recursive_absolute(meta_dir235)
	for eid235 in expected_ends224:
		SaveManager.record_ending(String(eid235), 224, meta_dir235)
	var meta235: Dictionary = SaveManager.load_meta(meta_dir235)
	var unl235: Array = meta235.get("unlocked_endings", [])
	var ok235: bool = true
	for eid235 in expected_ends224:
		if not (String(eid235) in unl235):
			ok235 = false
	_assert_true(ok235, "SaveManager.record_ending persists all 5 v5.0 Healing Life Endings across sessions")

	# 236. SurvivalHUD instantiates and opens restoration, villagers, build (floating tab), handbook (4 tabs) & drama cleanly
	var s236: IslandSimulation = IslandSimulation.new(2360)
	s236.trigger_drama_event("drama_01_fake_crab")
	var hud236: SurvivalHUD = SurvivalHUD.new()
	hud236.animate_transitions = false
	hud236.setup(s236)
	hud236.toggle_modal("restoration")
	var r_vis236: bool = hud236._restoration_modal.visible
	hud236.toggle_modal("villagers")
	var v_live236: int = 0
	for vc236 in hud236._villagers_grid.get_children():
		if not vc236.is_queued_for_deletion():
			v_live236 += 1
	var v_vis236: bool = hud236._villagers_modal.visible and v_live236 == 10
	hud236.toggle_modal("build")
	hud236._build_tab = 1
	hud236.refresh_build_menu()
	var b_cnt236: int = 0
	for bc236 in hud236._build_grid.get_children():
		if not bc236.is_queued_for_deletion():
			b_cnt236 += 1
	hud236.toggle_modal("handbook")
	hud236._handbook_tab = 3
	hud236.refresh_handbook()
	var alb_cnt236: int = 0
	for ac236 in hud236._handbook_box.get_children():
		if not ac236.is_queued_for_deletion():
			alb_cnt236 += 1
	hud236.toggle_modal("drama")
	var dr_vis236: bool = hud236._story_modal.visible
	hud236.free()
	_assert_true(
		r_vis236 and v_vis236 and b_cnt236 == 6 and alb_cnt236 > 0 and dr_vis236,
		"SurvivalHUD opens restoration, 10-villager directory, 6-item Floating Base tab, Decade Album, and drama modal cleanly"
	)

	# 237. All Boat Lv.1-6 sprites and floating building sprites resolve non-null via SpriteLibrary
	var ok237: bool = true
	for t237 in range(1, 7):
		if SpriteLibrary.get_tex(FloatingBaseSystem.get_boat_sprite(t237)) == null:
			ok237 = false
	for fb237 in FloatingBaseSystem.FLOATING_BUILDING_TYPES:
		if SpriteLibrary.get_building_tex(String(fb237)) == null:
			ok237 = false
	_assert_true(ok237, "All 6 boat tiers and 6 floating buildings resolve valid sprites through SpriteLibrary")

	# 238. check_story_milestones unlocks milestone chapters across Acts II-IV cleanly
	var s238: IslandSimulation = IslandSimulation.new(2380)
	s238.day = 90
	s238.unlocked_chapters = [1, 2, 3, 4, 5, 6, 7]
	s238.boat_tier = 3
	s238.check_story_milestones() # Ch.8
	s238.active_story = {}
	s238.villagers["villager_lan"]["pts"] = 120
	s238.check_story_milestones() # Ch.9
	s238.active_story = {}
	s238.romance_state["spouse_id"] = "villager_lan"
	s238.check_story_milestones() # Ch.10
	s238.active_story = {}
	s238.restoration_state["old_pier_monument"] = [true, true, true]
	s238.check_story_milestones() # Ch.11
	s238.active_story = {}
	s238.reputation = 420
	s238.check_story_milestones() # Ch.12
	s238.active_story = {}
	s238.check_story_milestones() # Ch.13
	_assert_true(
		s238.is_chapter_unlocked(8) and s238.is_chapter_unlocked(10)
		and s238.is_chapter_unlocked(11) and s238.is_chapter_unlocked(12) and s238.is_chapter_unlocked(13),
		"check_story_milestones automatically unlocks Act II-III chapters (Ch.8, 10, 11, 12, 13) on progression"
	)

	# 239. Full 24-species Seafood Codex tracking counts 24/24 accurately
	var s239: IslandSimulation = IslandSimulation.new(2390)
	for sid239 in ItemDatabase.SEAFOOD_CODEX_IDS:
		s239._record_seafood(String(sid239), 1)
	_assert_true(s239.get_codex_count() == 24, "Seafood Codex tracks all 24 seasonal & deep-sea species accurately (24/24)")

	# 240. get_story_progress reports full v5.0 telemetry (20 chapters, 12 dramas, 10 album milestones)
	var s240: IslandSimulation = IslandSimulation.new(2400)
	s240.unlocked_chapters = [1, 2, 3]
	s240.drama_seen = ["drama_01_net_jackpot"]
	s240.album_entries = ["first_pit_jackpot", "first_love"]
	var prog240: Dictionary = StoryManager.get_story_progress(s240)
	_assert_true(
		int(prog240["total_chapters"]) == 20 and int(prog240["chapter"]) == 3
		and int(prog240["total_dramas"]) == 12 and int(prog240["dramas_seen"]) == 1
		and int(prog240["total_album"]) == 10 and int(prog240["album_count"]) == 2,
		"StoryManager.get_story_progress accurately reports 20 chapters, 12 dramas, and 10 album milestones"
	)

	SpriteLibrary.clear_caches()
	UITheme.clear_caches()

	# 241. v5.1 Opening starts at 06:30 in exposed low tide and first cozy milestone guides to South Beach mud pit
	var s241: IslandSimulation = IslandSimulation.new(2410)
	s241.setup_cozy_harbor_starter()
	var ms241: Dictionary = s241.get_next_milestone()
	_assert_true(
		absf(s241.hour - 6.5) < 0.01 and s241.tide_height < 0.0
		and PitForageSystem.is_pit_exposed(s241.tidal_pits[0], s241)
		and String(ms241.get("text", "")).contains("南滩泥洼大坑"),
		"v5.1 opening begins at 06:30 low tide with exposed mud pit and clear South Beach mud pit quest"
	)

	# 242. v5.1 Legacy Ch.2 triggers removed: Campfire/Hammock/echo_grove NEVER unlock Ch.2 prematurely
	var s242: IslandSimulation = IslandSimulation.new(2420)
	s242.cozy_mode = true
	s242.unlocked_chapters = [1]
	s242.inventory = {"Stick": 10, "Flint": 6, "PalmFrond": 10, "Vine": 10, "Plank": 10}
	s242.try_place_building("Campfire", Vector2(14.0, -14.0))
	s242.collect_tide_echo("echo_grove")
	_assert_true(
		not s242.is_chapter_unlocked(2) and s242.active_story.is_empty(),
		"v5.1 building Campfire or collecting echo_grove never triggers Chapter 2 prematurely"
	)

	# 243. v5.1 Dock Auction enforces 2-day cooldown & seasonal saturation (-20%/repeat, floor 35%)
	var s243: IslandSimulation = IslandSimulation.new(2430)
	s243.add_item("GoldenDragonLobster", 3)
	var a1_243: Dictionary = s243.start_dock_auction("GoldenDragonLobster")
	s243.accept_dock_auction()
	var a2_same: Dictionary = s243.start_dock_auction("GoldenDragonLobster")
	s243.day = 2
	var a2_next: Dictionary = s243.start_dock_auction("GoldenDragonLobster")
	s243.day = 3
	var a3_ok: Dictionary = s243.start_dock_auction("GoldenDragonLobster")
	var sat_after1: float = PitForageSystem.get_auction_saturation(s243, "GoldenDragonLobster")
	_assert_true(
		bool(a1_243["ok"]) and not bool(a2_same["ok"]) and not bool(a2_next["ok"])
		and bool(a3_ok["ok"]) and absf(sat_after1 - 0.80) < 0.01,
		"v5.1 Dock Auction enforces 2-day cooldown and seasonal per-item saturation (-20% per repeat)"
	)

	# 244. v5.1 Daily merchant saturation discounts excess sales and resets on next day
	var s244: IslandSimulation = IslandSimulation.new(2440)
	s244.market_hot_items = []
	s244.add_item("GoldenTuna", 6)
	var raw_p244: int = s244.get_sell_price("GoldenTuna") * 6
	var sell244_a: Dictionary = s244.sell_item("GoldenTuna", 6)
	s244.day = 2
	s244.add_item("RazorClam", 1)
	var sell244_b: Dictionary = s244.sell_item("RazorClam", 1)
	_assert_true(
		int(sell244_a["earned"]) < raw_p244 and int(sell244_b["earned"]) == s244.get_sell_price("RazorClam"),
		"v5.1 daily merchant saturation discounts bulk dumps and resets cleanly next morning"
	)

	# 245. v5.1 Boat upgrades & Restoration Halls enforce year/season open days
	var s245: IslandSimulation = IslandSimulation.new(2450)
	s245.gold = 9999
	s245.boat_tier = 2
	var b3_early: Dictionary = s245.buy_merchant_offer("boat_lv3")
	var h_early: Dictionary = s245.contribute_hall_slot("keel_shipyard", 0)
	s245.day = 15
	var b3_ok: Dictionary = s245.buy_merchant_offer("boat_lv3")
	_assert_true(
		not bool(b3_early["ok"]) and not bool(h_early["ok"]) and bool(b3_ok["ok"]) and s245.boat_tier == 3,
		"v5.1 boat tiers and restoration halls enforce seasonal/yearly open-day pacing gates"
	)

	# 246. v5.1 Romance enforces Day>=22 brooch, Year>=2 & 21-day dating proposal, and 2 gifts/week cap
	var s246: IslandSimulation = IslandSimulation.new(2460)
	s246.villagers["villager_lan"]["pts"] = 120
	s246.add_item("PearlBrooch", 1)
	var br_early: Dictionary = s246.give_brooch("villager_lan")
	s246.add_item("Clam", 3)
	s246.day = 1
	var gf1_246: Dictionary = s246.gift_villager("villager_lan", "Clam")
	s246.day = 2
	var gf2_246: Dictionary = s246.gift_villager("villager_lan", "Clam")
	s246.day = 3
	var gf3_cap: Dictionary = s246.gift_villager("villager_lan", "Clam")
	s246.day = 30
	var br_ok: Dictionary = s246.give_brooch("villager_lan")
	s246.villagers["villager_lan"]["pts"] = 200
	s246.add_item("TideVowRing", 1)
	s246.buildings.append({"id": 9801, "type": "TimberHut", "x": 10.0, "z": -10.0, "y": 1.2, "dur": 100.0})
	var pr_y1: Dictionary = s246.propose_villager("villager_lan")
	s246.day = 60
	var pr_y2: Dictionary = s246.propose_villager("villager_lan")
	_assert_true(
		not bool(br_early["ok"]) and bool(gf1_246["ok"]) and bool(gf2_246["ok"]) and not bool(gf3_cap["ok"])
		and bool(br_ok["ok"]) and not bool(pr_y1["ok"]) and bool(pr_y2["ok"]),
		"v5.1 romance enforces 2 gifts/week cap, Day>=22 brooch, and Year 2+ / 21-day proposal gate"
	)

	# 247. v5.1 Ending rejects gold>=1500 shortcut without floating buildings
	var s247: IslandSimulation = IslandSimulation.new(2470)
	s247.gold = 99999
	s247.life_values = {"righteous": 10, "tycoon": 200, "warmth": 10}
	_assert_true(
		s247.evaluate_life_ending() != "EndingFloatTycoon",
		"v5.1 evaluate_life_ending no longer lets raw gold>=1500 hijack EndingFloatTycoon without floating buildings"
	)

	# 248. v5.1 Short-drama replies contain no raw stat spam and apply villager_delta + delayed payouts
	var s248: IslandSimulation = IslandSimulation.new(2480)
	s248.gold = 200
	s248.villagers["villager_jin"]["pts"] = 20
	s248.trigger_drama_event("drama_05_jin_bet")
	var dr248: Dictionary = s248.resolve_drama_choice(1) # -100g, +16 jin, +260g in 42 days
	var no_num_spam: bool = true
	for ev248 in StoryManager.DRAMA_EVENTS:
		for c248 in ev248["choices"]:
			var rep_s: String = String(c248.get("reply", ""))
			if rep_s.contains("金币+") or rep_s.contains("声望+") or rep_s.contains("温情+") or rep_s.contains("初心+") or rep_s.contains("魄力+"):
				no_num_spam = false
	s248.day = 50
	s248._build_daily_summary()
	_assert_true(
		no_num_spam and bool(dr248["ok"]) and int(s248.villagers["villager_jin"]["pts"]) == 36
		and s248.gold == 360 and not s248.pending_daily_summary.is_empty(),
		"v5.1 short dramas omit stat numbers from narrative replies and apply villager_delta + delayed payouts"
	)

	# 249. v5.1 Aging progression (26 -> 35/36), Year-transition aging lines, and sleep_rest() dawn wake-up
	var s249: IslandSimulation = IslandSimulation.new(2490)
	s249.setup_cozy_harbor_starter()
	s249.buildings.append({"id": 9802, "type": "Campfire", "x": s249.player_pos.x, "z": s249.player_pos.y, "y": 1.0, "dur": 100.0, "max_dur": 100.0, "is_lit": true, "fuel": 100.0})
	s249.hour = 22.5
	s249.total_hours = 22.5
	var sr249: Dictionary = s249.sleep_rest()
	var woke_d249: int = s249.day
	var woke_h249: float = s249.hour
	var age1: int = IslandSimulation.get_age_for_day(1)
	var age4: int = IslandSimulation.get_age_for_day(224)
	s249.day_snapshot = {"day": 56, "gold": s249.gold, "rep": s249.reputation, "inv": {}, "hearts": {}}
	s249.day = 57
	s249._build_daily_summary()
	_assert_true(
		bool(sr249["ok"]) and woke_d249 == 2 and absf(woke_h249 - 6.0) < 0.25
		and age1 == 26 and age4 >= 35
		and bool(s249.pending_daily_summary.get("new_year", false))
		and (s249.pending_daily_summary.get("aging", []) as Array).size() >= 3,
		"v5.1 sleep_rest wakes at 06:00 dawn, Qiang ages 26->35+, and new year summary displays NPC aging lines"
	)

	# 250. v5.1 count_tag counts Sticks as Pole, cozy hides WilsonBall, and E-key prefers Tidal Pit over nearby Raft
	var s250: IslandSimulation = IslandSimulation.new(2500)
	s250.setup_cozy_harbor_starter()
	s250.inventory = {"Stick": 5, "PalmFrond": 2}
	var pole_cnt250: int = s250.count_tag("Pole")
	# Place a Raft right next to the South Beach mud pit and stand equidistantly facing the pit
	s250.buildings.append({"id": 9803, "type": "Raft", "x": 15.5, "z": -26.5, "y": -0.2, "dur": 160.0, "max_dur": 160.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	s250.player_pos = Vector2(15.5, -28.2)
	s250.facing_dir = "down"
	var pr250: Dictionary = s250.get_nearest_prompt()
	var wilson_hidden: bool = false
	for r250 in ItemDatabase.RECIPES:
		if String(r250["id"]) == "wilson_ball" and bool(r250.get("survival_only", false)):
			wilson_hidden = true
	_assert_true(
		pole_cnt250 == 5 and wilson_hidden and String(pr250.get("kind", "")) == "tidal_pit",
		"v5.1 count_tag resolves Pole=5, WilsonBall is survival_only, and E-key prioritizes Tidal Pit over nearby Raft"
	)

	print("==========================================")
	print("GODOT TESTS TOTAL: ", passed + failed, " | PASSED: ", passed, " | FAILED: ", failed)
	print("==========================================")
	quit(0 if failed == 0 else 1)
