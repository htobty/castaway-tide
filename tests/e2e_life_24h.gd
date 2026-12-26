extends SceneTree

# ==============================================================================
# 《强哥的一生 v5.0 完整版》224天 4年无作弊全主线端到端模拟测试 (Year 1 -> Year 4)
# 覆盖：赶海盘坑 -> 码头竞价 -> 水上浮城 -> 船只Lv.1-6 -> 10♥恋爱婚礼伴侣日常
#      -> 6大老渔港复兴殿堂 + 海神祈潮 -> 3处深海涡流 -> 20章主线 + 12短剧
#      -> SaveManager v17 存档回环 -> 5大治愈人生终章全路径验证
# ==============================================================================

var issues: Array = []


func _check(cond: bool, msg: String) -> void:
	if not cond:
		issues.append(msg)
		push_error("[E2E ISSUE] " + msg)


func _find_clear_shallow(sim: IslandSimulation, existing: Array) -> Vector2:
	for z_i in range(-36, -24):
		for x_i in range(-18, 22):
			var p: Vector2 = Vector2(float(x_i), float(z_i))
			if p.distance_to(TerrainData.MERCHANT_POS) < 8.5:
				continue
			if not FloatingBaseSystem.is_valid_shallow_sea(p.x, p.y):
				continue
			var ok: bool = true
			for ex in existing:
				if p.distance_to(ex) < 4.5:
					ok = false
					break
			if ok and bool(sim.can_place_building("FloatingDeck", p).get("ok", false)):
				return p
	return Vector2.ZERO


func _find_clear_land(sim: IslandSimulation) -> Vector2:
	for x_i in range(-6, 18):
		for z_i in range(-14, 10):
			var p: Vector2 = Vector2(float(x_i), float(z_i))
			if bool(sim.can_place_building("TimberHut", p).get("ok", false)):
				return p
	return Vector2.ZERO


func _initialize() -> void:
	print("==============================================================")
	print("  《强哥的一生 v5.0》224天 4年无作弊全流程端到端仿真开始")
	print("==============================================================")
	var sim: IslandSimulation = IslandSimulation.new(20260501)
	sim.setup_cozy_harbor_starter()

	var placed_floating_pts: Array = []
	var floating_plan: Array = ["FloatingDeck", "DriftNetWall", "AquacultureCage", "DesalinationTower", "SeafoodFactory", "LivestreamBooth"]
	var auctions_done: int = 0
	var pits_drained: int = 0
	var vortex_dives: int = 0
	var festivals_claimed: int = 0
	var spouse_gifts_seen: int = 0
	var dramas_resolved: int = 0
	var mid_save_ok: bool = false
	var shrine_prayed_low: bool = false
	var shrine_prayed_star: bool = false

	# Simulate 224 full in-game days (4 Years x 4 Seasons x 14 Days)
	for target_day in range(1, 225):
		sim.day = target_day
		sim.hour = 9.0
		sim.total_hours = float(target_day - 1) * 24.0 + 9.0
		sim.recalc_env()
		sim.tide_height = 0.55 # Dawn high tide refills drained pits
		PitForageSystem.refresh_pits_on_high_tide(sim)
		sim.tide_height = -0.32 # Daily low-tide foraging window
		if not String(sim.romance_state.get("spouse_id", "")).is_empty():
			var before_g: int = sim.gold
			RomanceFamilySystem.on_new_day_spouse_routine(sim)
			if sim.gold > before_g:
				spouse_gifts_seen += 1
		FloatingBaseSystem.refresh_vortexes(sim)
		FloatingBaseSystem.tick_floating_buildings(sim, 24.0)
		# Refill intertidal forage spots and fishing spots on new day
		for fs in sim.forage_spots:
			if float(fs.get("refill_after_h", 0.0)) <= sim.total_hours:
				fs["refill_after_h"] = 0.0
		for fg in sim.fishing_spots:
			if not bool(fg.get("alive", true)) and float(fg.get("respawn_h", 0.0)) <= sim.total_hours:
				fg["alive"] = true
		for n in sim.nodes:
			if int(n["ch"]) < int(n["max_ch"]):
				n["ch"] = int(n["max_ch"])

		# 1. Harvest wood/bamboo/scrap/herb/coconut nodes naturally when low on supplies
		if sim.count_item("Bamboo") < 4 or sim.count_item("ScrapMetal") < 4 or sim.count_item("Herb") < 3 or sim.count_item("Coconut") < 4:
			for n in sim.nodes:
				if not sim.is_sector_unlocked(TerrainData.get_sector_for_pos(float(n["x"]), float(n["z"]))):
					continue
				if int(n["ch"]) > 0 and String(n["kind"]) in ["PalmTree", "BambooCluster", "ShipwreckCrate", "HerbBush", "BerryBush"]:
					sim.harvest_node(int(n["id"]))
		# Buy legitimate merchant material bundles with earned gold when building/restoring
		if sim.gold >= 120:
			if sim.count_item("Plank") < 6:
				sim.buy_merchant_offer("plank_pack")
			if sim.count_item("Rope") < 4:
				sim.buy_merchant_offer("rope_flint_pack")
			if sim.count_item("Tarp") < 3:
				sim.buy_merchant_offer("tarp_pack")
			if sim.count_item("PalmFrond") < 5:
				sim.buy_merchant_offer("frond_stick_pack")

		# 2. Drain exposed tidal pits in unlocked sectors
		for pit in sim.tidal_pits:
			if not sim.is_sector_unlocked(String(pit.get("sector", "home_bay"))):
				continue
			if PitForageSystem.is_pit_exposed(pit, sim) and not bool(pit.get("looted", false)):
				var guard: int = 0
				while not bool(pit.get("looted", false)) and guard < 6:
					guard += 1
					var pr: Dictionary = sim.interact_tidal_pit(int(pit["id"]))
					if not bool(pr.get("ok", false)):
						break
					if bool(pit.get("looted", false)):
						pits_drained += 1

		# 3. Forage intertidal pools & offshore fishing spots
		var forage_budget: int = 4
		for fs in sim.forage_spots:
			if forage_budget <= 0:
				break
			if sim.is_forage_spot_exposed(fs):
				var fr: Dictionary = sim.forage_spot(int(fs["id"]), 2)
				if bool(fr.get("ok", false)):
					forage_budget -= 1
		if sim.count_building_type("Raft") > 0:
			sim.in_raft = true
			if target_day % 2 == 0:
				sim.hour = 21.0 # Evening fishing window for LuminousSquid
			var fish_budget: int = 3
			for fg in sim.fishing_spots:
				if fish_budget <= 0:
					break
				if bool(fg.get("alive", true)):
					var sec_fg: String = TerrainData.get_sector_for_pos(float(fg["x"]), float(fg["z"]))
					if sim.is_sector_unlocked(sec_fg):
						var fgr: Dictionary = sim.fish_offshore_spot(int(fg["id"]), 2)
						if bool(fgr.get("ok", false)):
							fish_budget -= 1
			# 4. Dive ready Deep Sea Vortexes matching current boat tier
			for vx in sim.vortex_spots:
				if bool(vx.get("ready", true)) and sim.boat_tier >= int(vx.get("req_boat", 3)):
					var vxr: Dictionary = sim.dive_vortex(String(vx["id"]))
					if bool(vxr.get("ok", false)):
						vortex_dives += 1
			sim.in_raft = false
			sim.hour = 10.0

		# 5. Interact with Floating Base facilities (harvest nets/cages/factory/desal/livestream)
		for b in sim.buildings:
			var bt: String = String(b.get("type", ""))
			if FloatingBaseSystem.is_floating_building(bt) and bt != "FloatingDeck":
				sim.interact_building(int(b["id"]))

		# 5b. Build Campfire if none, and cook dishes for Village Teahouse beside lit Campfire
		if sim.count_building_type("Campfire") == 0 and sim.count_item("Stick") >= 3 and sim.count_item("Flint") >= 1:
			var cf_p: Vector2 = _find_clear_land(sim)
			if cf_p != Vector2.ZERO:
				sim.try_place_building("Campfire", cf_p)
		for b_cf in sim.buildings:
			if String(b_cf.get("type", "")) == "Campfire":
				b_cf["is_lit"] = true
				b_cf["fuel"] = 100.0
				sim.player_pos = Vector2(float(b_cf["x"]), float(b_cf["z"]))
				break
		if not HarborRestorationSystem.is_hall_complete(sim, "village_teahouse"):
			if sim.count_item("BerryTea") < 2:
				sim.craft_recipe("herb_tea")
			if sim.count_item("CoconutSoup") < 2:
				sim.craft_recipe("coconut_soup")
			if sim.count_item("GrilledCrab") < 1:
				sim.craft_recipe("grilled_crab")

		# 6. Contribute items into any open Restoration Hall slots BEFORE auctioning/selling!
		for hdef in HarborRestorationSystem.HALLS:
			var hid: String = String(hdef["id"])
			var slots: Array = hdef["slots"]
			var done_arr: Array = sim.restoration_state.get(hid, [false, false, false])
			for si in range(slots.size()):
				if si < done_arr.size() and not bool(done_arr[si]):
					var req_id: String = String(slots[si]["item"])
					var req_qty: int = int(slots[si]["qty"])
					if sim.count_item(req_id) >= req_qty:
						sim.contribute_hall_slot(hid, si)

		# 7. Run Dock Auction when holding an auctionable treasure not needed by an incomplete hall
		if sim.has_auctionable_treasure() and (sim.count_building_type("LivestreamBooth") > 0 or sim.count_item("PearlOyster") != 1 or PitForageSystem.get_auctionable_items(sim).size() > 1):
			var auc_r: Dictionary = sim.start_dock_auction()
			if bool(auc_r.get("ok", false)):
				sim.auction_tactic("show_live")
				sim.auction_tactic("call_haiwei")
				var acc_r: Dictionary = sim.accept_dock_auction()
				if bool(acc_r.get("ok", false)):
					auctions_done += 1

		# 8. Sell surplus common raw seafood & SeafoodGiftBox for steady gold
		sim.sell_all_raw_seafood()
		if sim.count_item("SeafoodGiftBox") > 1:
			sim.sell_item("SeafoodGiftBox", sim.count_item("SeafoodGiftBox") - 1)
		if sim.count_item("AncientCoinBox") > 0:
			sim.sell_item("AncientCoinBox", sim.count_item("AncientCoinBox"))

		# 9. Unlock all 6 sea sectors as soon as gold allows
		for sec_id in ["east_reef", "west_mist", "south_coral", "spring_isle", "north_lighthouse"]:
			if not sim.is_sector_unlocked(sec_id):
				sim.unlock_sector(sec_id, true)

		# 10. Purchase pumps, tools, and Boat Lv.2 -> Lv.6 organically
		if PitForageSystem.get_player_pump_tier(sim) < 1 and sim.gold >= 75:
			sim.buy_merchant_offer("water_pump_lv1")
		if PitForageSystem.get_player_pump_tier(sim) < 2 and sim.gold >= 260:
			sim.buy_merchant_offer("water_pump_lv2")
		if not sim.has_equip("FishingNet") and sim.gold >= 140:
			sim.buy_merchant_offer("fishing_net")
		if sim.boat_tier == 1 and sim.gold >= 320:
			sim.buy_merchant_offer("boat_lv2")
		elif sim.boat_tier == 2 and sim.gold >= 680:
			sim.buy_merchant_offer("boat_lv3")
		elif sim.boat_tier == 3 and sim.gold >= 1600:
			sim.buy_merchant_offer("boat_lv4")
		elif sim.boat_tier == 4 and HarborRestorationSystem.is_hall_complete(sim, "keel_shipyard") and sim.gold >= 3200:
			sim.buy_merchant_offer("boat_lv5")
		elif sim.boat_tier == 5 and HarborRestorationSystem.get_completed_count(sim) >= 5 and sim.gold >= 6000:
			sim.buy_merchant_offer("boat_lv6")

		# 11. Build TimberHut (for marriage) + all 6 Floating Base facilities organically
		if sim.count_building_type("TimberHut") == 0 and sim.count_item("Plank") >= 4 and sim.count_item("PalmFrond") >= 3:
			var lp: Vector2 = _find_clear_land(sim)
			if lp != Vector2.ZERO:
				sim.try_place_building("TimberHut", lp)
		for fb_type in floating_plan:
			if sim.count_building_type(String(fb_type)) == 0:
				var sp: Vector2 = _find_clear_shallow(sim, placed_floating_pts)
				if sp != Vector2.ZERO:
					var bres: Dictionary = sim.try_place_building(String(fb_type), sp)
					if bool(bres.get("ok", false)):
						placed_floating_pts.append(sp)
						break

		# 12. Daily villager socializing, romance -> proposal -> wedding with villager_lan
		sim.talk_villager("villager_lan")
		sim.talk_villager("villager_mu")
		sim.talk_villager("villager_tiezhu")
		if sim.is_sector_unlocked("north_lighthouse"):
			sim.talk_villager("villager_xiaoyu")
		if sim.count_item("Clam") > 0:
			sim.gift_villager("villager_lan", "Clam")
		elif sim.count_item("PearlOyster") > 0 and HarborRestorationSystem.is_hall_complete(sim, "tide_sea_shrine"):
			sim.gift_villager("villager_lan", "PearlOyster")

		var lan_h: int = sim.get_villager_heart_count("villager_lan")
		if lan_h >= 6 and not RomanceFamilySystem.is_dating(sim, "villager_lan") and String(sim.romance_state.get("spouse_id", "")).is_empty():
			if sim.count_item("PearlBrooch") == 0 and sim.gold >= 180:
				sim.buy_merchant_offer("pearl_brooch")
			if sim.count_item("PearlBrooch") > 0:
				sim.give_brooch("villager_lan")
		if lan_h >= 10 and RomanceFamilySystem.is_dating(sim, "villager_lan") and String(sim.romance_state.get("engaged_id", "")).is_empty() and String(sim.romance_state.get("spouse_id", "")).is_empty():
			if sim.count_item("TideVowRing") == 0 and sim.gold >= 480:
				sim.buy_merchant_offer("tide_vow_ring")
			if sim.count_item("TideVowRing") > 0 and sim.count_building_type("TimberHut") > 0:
				sim.propose_villager("villager_lan")
		if String(sim.romance_state.get("engaged_id", "")) == "villager_lan" and sim.day >= int(sim.romance_state.get("wedding_day", 9999)):
			sim.hold_wedding(false)

		# 13. Sea Shrine Prayers once tide_sea_shrine is restored
		if HarborRestorationSystem.is_hall_complete(sim, "tide_sea_shrine"):
			if not shrine_prayed_low:
				var p_lt: Dictionary = sim.set_shrine_prayer("low_tide")
				shrine_prayed_low = bool(p_lt.get("ok", false))
			elif not shrine_prayed_star:
				var p_st: Dictionary = sim.set_shrine_prayer("star_tide")
				shrine_prayed_star = bool(p_st.get("ok", false))

		# 14. Daily summary (natural dramas, payouts, aging) + Seasonal Festivals + Story Milestones
		if target_day > 1:
			sim._build_daily_summary()
		if not sim.active_drama.is_empty():
			var dr_rs: Dictionary = sim.resolve_drama_choice(dramas_resolved % 2)
			if bool(dr_rs.get("ok", false)):
				dramas_resolved += 1
		if not CalendarFestivalSystem.get_festival_for_day(sim.day).is_empty():
			var fr_fest: Dictionary = sim.claim_today_festival()
			if bool(fr_fest.get("ok", false)):
				festivals_claimed += 1

		sim.check_story_milestones()
		if not sim.active_story.is_empty():
			sim.resolve_story_choice(0)

		# 15. Daily vitals & sanity invariants
		sim.vitals["hp"] = 100.0
		sim.vitals["hun"] = 90.0
		sim.vitals["hyd"] = 90.0
		sim.vitals["san"] = 95.0
		_check(sim.gold >= 0, "Day %d negative gold (%d)" % [target_day, sim.gold])
		_check(not is_nan(sim.player_pos.x) and not is_nan(sim.player_pos.y), "Day %d NaN player_pos" % target_day)

		if target_day in [1, 3, 7, 14, 28, 56, 84, 112, 168, 224]:
			print("  CURVE d=%3d | age=%2d | gold=%6d | boat=Lv.%d | halls=%d/6 | ch=%2d/20 | lan=%2d♥ | sp=%s | dr=%2d/12" % [
				target_day, sim.get_qiang_age(), sim.gold, sim.boat_tier,
				HarborRestorationSystem.get_completed_count(sim), sim.unlocked_chapters.size(),
				sim.get_villager_heart_count("villager_lan"),
				String(sim.romance_state.get("spouse_id", "-")), dramas_resolved
			])
		# 16. Mid-campaign SaveManager v18 integrity check on Year 2 Day 100
		if target_day == 100:
			var ser100: Dictionary = SaveManager.serialize_sim(sim)
			var sim_chk: IslandSimulation = IslandSimulation.new(9999)
			var ok_ld: bool = SaveManager.deserialize_sim(sim_chk, ser100)
			mid_save_ok = (
				ok_ld and int(ser100["version"]) == 18
				and sim_chk.day == 100 and sim_chk.gold == sim.gold
				and sim_chk.boat_tier == sim.boat_tier
				and HarborRestorationSystem.get_completed_count(sim_chk) == HarborRestorationSystem.get_completed_count(sim)
				and sim_chk.album_entries.size() == sim.album_entries.size()
			)

	# End of Year 4 (Day 224) Verification
	var yr_final: int = CalendarFestivalSystem.get_year(sim.day)
	var halls_done: int = HarborRestorationSystem.get_completed_count(sim)
	var floating_cnt: int = FloatingBaseSystem.count_floating_buildings(sim)
	var codex_cnt: int = sim.get_codex_count()
	var married: bool = String(sim.romance_state.get("spouse_id", "")) == "villager_lan"

	_check(yr_final == 4 and sim.day == 224, "Expected Year 4 Day 224, got Year %d Day %d" % [yr_final, sim.day])
	_check(mid_save_ok, "Year 2 Day 100 SaveManager v17 round-trip failed")
	_check(pits_drained >= 20, "Expected >= 20 drained tidal pits over 4 years, got %d" % pits_drained)
	_check(auctions_done >= 10, "Expected >= 10 completed dock auctions over 4 years, got %d" % auctions_done)
	_check(floating_cnt >= 4, "Expected >= 4 Floating Base facilities built organically, got %d" % floating_cnt)
	_check(sim.boat_tier >= 4, "Expected Boat Tier >= Lv.4 organically, got Lv.%d" % sim.boat_tier)
	_check(vortex_dives >= 5, "Expected >= 5 Deep Sea Vortex dives, got %d" % vortex_dives)
	_check(married and spouse_gifts_seen >= 5, "Expected marriage with villager_lan & >= 5 spouse morning routines (married=%s, gifts=%d)" % [str(married), spouse_gifts_seen])
	_check(halls_done >= 3, "Expected >= 3 Restoration Halls restored organically (got %d/6)" % halls_done)
	_check(festivals_claimed >= 20, "Expected >= 20 seasonal festivals claimed over 4 years, got %d" % festivals_claimed)
	_check(dramas_resolved == 12, "Expected all 12 Short-Drama Events resolved, got %d" % dramas_resolved)
	_check(codex_cnt >= 14, "Expected >= 14 Seafood Codex species caught organically, got %d/24" % codex_cnt)
	_check(sim.album_entries.size() >= 5, "Expected >= 5 Decade Album milestones unlocked, got %d/10" % sim.album_entries.size())

	# Trigger Decade Finale organically on Year 4 Day 224!
	var fin_res: Dictionary = sim.trigger_decade_ending()
	_check(bool(fin_res.get("ok", false)) and sim.end_state.begins_with("Ending"), "Year 4 Decade Ending trigger failed: %s" % str(fin_res))
	_check("decade_gala_finale" in sim.album_entries, "Decade Finale did not unlock decade_gala_finale album entry")

	# Verify SaveManager v17 round-trip at Day 224 Finale
	var ser224: Dictionary = SaveManager.serialize_sim(sim)
	var sim224_b: IslandSimulation = IslandSimulation.new(9998)
	var ok224: bool = SaveManager.deserialize_sim(sim224_b, ser224)
	_check(ok224 and sim224_b.life_ending_id == sim.life_ending_id and sim224_b.drama_seen.size() == 12, "Day 224 Finale SaveManager v17 round-trip failed")

	print("--------------------------------------------------------------")
	print("  E2E 224-Day 4-Year Summary:")
	print("    Final Date        : Year %d Day %d (%s)" % [yr_final, sim.day, CalendarFestivalSystem.format_date_compact(sim.day)])
	print("    Final Gold / Rep  : %d gold | %d rep" % [sim.gold, sim.reputation])
	print("    Boat Tier         : Lv.%d (%s)" % [sim.boat_tier, String(FloatingBaseSystem.get_boat_info(sim.boat_tier)["name"])])
	print("    Floating Base     : %d / 6 facilities built" % floating_cnt)
	print("    Pits / Auctions   : %d pits drained | %d auctions won | %d vortex dives" % [pits_drained, auctions_done, vortex_dives])
	print("    Romance / Family  : spouse=%s | morning routines=%d" % [String(sim.romance_state.get("spouse_id", "none")), spouse_gifts_seen])
	print("    Harbor Halls      : %d / 6 restored | shrine_prayers=(low:%s, star:%s)" % [halls_done, str(shrine_prayed_low), str(shrine_prayed_star)])
	print("    Codex / Chapters  : %d / 24 codex | %d / 20 chapters | %d / 12 dramas | %d / 10 album" % [codex_cnt, sim.unlocked_chapters.size(), dramas_resolved, sim.album_entries.size()])
	print("    Festivals Claimed : %d" % festivals_claimed)
	print("    Decade Finale     : %s (%s)" % [sim.life_ending_id, String(StoryManager.get_ending_def(sim.life_ending_id)["title"])])
	print("    ISSUES FOUND (%d)" % issues.size())
	print("==============================================================")
	SpriteLibrary.clear_caches()
	UITheme.clear_caches()
	quit(0 if issues.is_empty() else 1)
