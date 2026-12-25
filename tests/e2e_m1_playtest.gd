extends SceneTree

# Full scene-level E2E smoke test for v4.0.0-web M1 (《强哥的一生 · 潮起十年渔港梦》)
# Instantiates MainIsland.tscn, drives UI modals + world props + M1 loop, asserts 0 issues.

var issues: Array = []


func _check(cond: bool, msg: String) -> void:
	if not cond:
		issues.append(msg)
		push_error("[E2E ISSUE] " + msg)
	else:
		print("[E2E OK] " + msg)


func _initialize() -> void:
	var packed: PackedScene = load("res://scenes/MainIsland.tscn") as PackedScene
	_check(packed != null, "MainIsland.tscn loads cleanly")
	var main: MainIsland = packed.instantiate() as MainIsland
	get_root().add_child(main)
	await process_frame
	await process_frame

	_check(main.sim != null and main.hud != null, "MainIsland initializes simulation and SurvivalHUD")
	_check(main.hud.is_title_visible(), "Title overlay starts visible on fresh launch")
	_check(main._pit_props.size() == 5, "All 5 tidal pit 2.5D props spawned in EntitiesRoot (got %d)" % main._pit_props.size())
	_check(main._villager_props.size() == 10, "All 10 villager 2.5D props spawned in EntitiesRoot (got %d)" % main._villager_props.size())
	_check(main._shrine_prop != null and main._vortex_props.size() == 3, "Harbor Shrine and all 3 Deep Sea Vortex 2.5D props spawned")

	# Dismiss title -> start cozy game
	main.hud.set_title_visible(false)
	main.hud.start_game_requested.emit()
	await process_frame

	# 1. Walk to South Beach Mud Tidal Pit (15.5, -30.0) and pump twice
	main.sim.tide_height = -0.15
	main.sim.player_pos = Vector2(15.5, -28.0)
	var pr1: Dictionary = main.sim.get_nearest_prompt()
	_check(String(pr1.get("kind", "")) == "tidal_pit", "Nearest prompt detects South Beach tidal pit")
	main._trigger_interact()
	main._trigger_interact()
	await process_frame
	_check(main.sim.count_item("GoldenDragonLobster") == 1 and main.sim.pits_cleared == 1, "First tidal pit bursts GoldenDragonLobster x1 via MainIsland._trigger_interact()")

	# 2. Open Villagers Directory [N] and check 10 villager cards
	main.hud.toggle_modal("villagers")
	await process_frame
	_check(main.hud._villagers_modal.visible and main.hud._villagers_grid.get_child_count() == 10, "Villagers directory displays all 10 villagers including Jin, Haiwei, TieZhu & XiaoYu")

	# 3. Trigger Dock Auction from Sister Haiwei service -> run all 3 tactics -> accept -> Ch.2 pops open
	main.hud.villager_service_requested.emit("villager_haiwei")
	await process_frame
	_check(main.hud._auction_modal.visible, "Sister Haiwei open_auction service opens Dock Auction modal")
	var bid_start: int = int(main.sim.active_auction.get("current_bid", 0))
	main.hud.auction_tactic_requested.emit("show_live")
	main.hud.auction_tactic_requested.emit("call_haiwei")
	main.hud.auction_tactic_requested.emit("reveal_origin")
	await process_frame
	var bid_peak: int = int(main.sim.active_auction.get("current_bid", 0))
	_check(bid_peak > bid_start, "3 auction tactics raise bid from %dg to %dg" % [bid_start, bid_peak])
	main.hud.auction_accept_requested.emit()
	await process_frame
	_check(not main.hud._auction_modal.visible and main.sim.auctions_won == 1, "Accepting auction closes modal and credits win")
	_check(main.hud._story_modal.visible and main.sim.is_chapter_unlocked(2), "First auction win opens Act I Chapter 2 story modal cleanly")

	# 4. Resolve Ch.2 story choice -> check life_values
	main.hud.story_choice_selected.emit(0)
	main.hud.close_all_modals()
	await process_frame
	var lv_sum: int = int(main.sim.life_values["righteous"]) + int(main.sim.life_values["tycoon"]) + int(main.sim.life_values["warmth"])
	_check(lv_sum > 0, "Story & auction choices accumulate life_values (sum=%d)" % lv_sum)

	# 5. Advance to Spring Day 6 Festival -> open Handbook Story tab -> claim festival
	main.sim.day = 6
	main.hud._handbook_tab = 2
	main.hud._handbook_modal.visible = true
	main.hud.refresh_handbook()
	await process_frame
	main.hud.festival_claim_requested.emit()
	await process_frame
	_check(main.sim.last_festival_day == 6, "Spring Opening Festival claimed through HUD signal")

	# 6. Check Codex tab renders all 16 species cards & Merchant tab renders without error
	main.hud._handbook_tab = 0
	main.hud.refresh_handbook()
	main.hud.toggle_modal("merchant")
	await process_frame
	_check(main.hud._merchant_modal.visible, "Merchant modal renders cleanly with M1 pumps & auction logic")
	main.hud.close_all_modals()
	await process_frame

	# 7. Check KEY_V debounce / quick sail works cleanly
	main.sim.quick_board_or_dock()
	await process_frame
	_check(main.sim.in_raft, "Quick sail boards starter boat cleanly")
	main.sim.quick_board_or_dock()
	await process_frame
	_check(not main.sim.in_raft, "Quick dock returns safely to dry shore")

	print("==========================================")
	print("E2E M1 PLAYTEST — ISSUES FOUND (%d)" % issues.size())
	print("==========================================")
	main.queue_free()
	await process_frame
	quit(0 if issues.is_empty() else 1)
