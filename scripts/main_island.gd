class_name MainIsland
extends Node2D

var sim: IslandSimulation
var terrain_view: IslandTerrainView
var terrain_overlay: TerrainOverlay
var entities_root: Node2D
var fx_layer: WorldFXLayer
var weather_overlay: WeatherOverlay
var hud: SurvivalHUD
var audio_synth: ProceduralAudio
var cam: Camera2D

var _node_props: Dictionary = {}
var _drift_props: Dictionary = {}
var _building_props: Dictionary = {}
var _crab_props: Dictionary = {}
var _fish_props: Dictionary = {}
var _echo_props: Dictionary = {}
var _forage_props: Dictionary = {}
var _fishing_props: Dictionary = {}
var _crew_props: Dictionary = {}
var _outpost_props: Dictionary = {}
var _spout_props: Dictionary = {}
var _villager_props: Dictionary = {}
var _pit_props: Dictionary = {}
var _vortex_props: Dictionary = {}
var _shrine_prop: WorldPropNode
var _hot_spring_prop: WorldPropNode
var _board_prop: WorldPropNode
var _treasure_prop: WorldPropNode
var _merchant_prop: WorldPropNode
var _patrol_prop: WorldPropNode
var _player_prop: WorldPropNode
var _cat_prop: WorldPropNode
var _shipwreck_prop: WorldPropNode
var _lighthouse_prop: WorldPropNode
var _totem_prop: WorldPropNode
var _event_prop: WorldPropNode
var _seagull_prop: WorldPropNode
var _ghost_prop: WorldPropNode

var build_mode: bool = false
var demolish_mode: bool = false
var build_type: String = "Campfire"
var ghost_xz: Vector2 = Vector2(16.0, -12.0)

var _click_target_xz: Vector2 = Vector2.INF
var _auto_interact_on_arrive: bool = false
var _step_timer: float = 0.0
var _oar_count: int = 0
var _chime_timer: float = 9.0
var _gull_timer: float = 16.0
var _fog_warn_cd: float = 0.0
var _last_end_state: String = "Playing"
var cam_zoom: float = 1.28
var timelapse_active: bool = false
var timelapse_elapsed: float = 0.0
var _anim_time: float = 0.0
var _capture_dir: String = ""
var _capture_running: bool = false
var _last_bgm_id: String = ""
var _audio_unlocked: bool = false
var _cam_shake: float = 0.0
var _timing_action: Dictionary = {}
var _welcome_delay: float = -1.0
var _welcome_shown: bool = false
var _sail_key_cd: float = 0.0
var _key_last_ms: Dictionary = {}


func _ready() -> void:
	sim = IslandSimulation.new(20261222)
	sim.setup_cozy_harbor_starter()

	# 1. Camera2D for smooth 2.5D zoom, follow, and typhoon shake
	cam = Camera2D.new()
	cam.enabled = true
	cam.zoom = Vector2(cam_zoom, cam_zoom)
	cam.position = TerrainData.world_to_25d(sim.player_pos.x, 0.5, sim.player_pos.y)
	add_child(cam)

	# 2. Ocean + GPU Shader Smooth 6-Island Archipelago Terrain
	terrain_view = IslandTerrainView.new()
	terrain_view.z_index = -10
	terrain_view.setup(sim)
	add_child(terrain_view)

	# 3. Ground Details + Dashed Cyan High-Tide Flood Ring
	terrain_overlay = TerrainOverlay.new()
	terrain_overlay.z_index = -2
	terrain_overlay.terrain_view = terrain_view
	add_child(terrain_overlay)

	# 4. Native Godot Y-Sorted 2.5D Entities Root
	entities_root = Node2D.new()
	entities_root.name = "EntitiesRoot"
	entities_root.y_sort_enabled = true
	add_child(entities_root)

	_shipwreck_prop = _make_prop("shipwreck", {})
	_shipwreck_prop.position = TerrainData.world_to_25d(74.0, 0.5, -4.0)
	_lighthouse_prop = _make_prop("lighthouse", {})
	_lighthouse_prop.position = TerrainData.world_to_25d(
		TerrainData.LIGHTHOUSE_POS.x,
		TerrainData.sample_height(TerrainData.LIGHTHOUSE_POS.x, TerrainData.LIGHTHOUSE_POS.y),
		TerrainData.LIGHTHOUSE_POS.y
	)
	_totem_prop = _make_prop("totem", {})
	_totem_prop.position = TerrainData.world_to_25d(
		TerrainData.TOTEM_POS.x,
		TerrainData.sample_height(TerrainData.TOTEM_POS.x, TerrainData.TOTEM_POS.y),
		TerrainData.TOTEM_POS.y
	)
	_hot_spring_prop = _make_prop("hot_spring", {})
	_hot_spring_prop.position = TerrainData.world_to_25d(
		TerrainData.HOT_SPRING_POS.x,
		TerrainData.sample_height(TerrainData.HOT_SPRING_POS.x, TerrainData.HOT_SPRING_POS.y),
		TerrainData.HOT_SPRING_POS.y
	)
	_hot_spring_prop.visible = sim.is_sector_unlocked("spring_isle")
	_board_prop = _make_prop("village_board", {})
	_board_prop.position = TerrainData.world_to_25d(16.8, TerrainData.sample_height(16.8, -14.8), -14.8)
	_shrine_prop = _make_prop("harbor_shrine", {})
	_shrine_prop.position = TerrainData.world_to_25d(
		HarborRestorationSystem.HARBOR_SHRINE_POS.x,
		TerrainData.sample_height(HarborRestorationSystem.HARBOR_SHRINE_POS.x, HarborRestorationSystem.HARBOR_SHRINE_POS.y),
		HarborRestorationSystem.HARBOR_SHRINE_POS.y
	)
	_merchant_prop = _make_prop("merchant", {})
	_merchant_prop.position = TerrainData.world_to_25d(TerrainData.MERCHANT_POS.x, sim.tide_height, TerrainData.MERCHANT_POS.y)
	_patrol_prop = _make_prop("patrol_boat", {"flip": false})
	_patrol_prop.visible = false
	_event_prop = _make_prop("event", {})
	_event_prop.visible = false
	_player_prop = _make_prop("player", {})
	_cat_prop = _make_prop("cat", sim.cat_state)
	_treasure_prop = _make_prop("buried_treasure", {})
	_treasure_prop.z_index = -1
	_treasure_prop.visible = false
	_seagull_prop = _make_prop("seagull", {"flip": false})
	_seagull_prop.z_index = 20
	_ghost_prop = _make_prop("building", {"id": -1, "type": build_type, "is_lit": true})
	_ghost_prop.is_ghost = true
	_ghost_prop.visible = false
	_ghost_prop.z_index = 15
	_spawn_ground_decor()

	# 5. World-Space Diegetic FX Layer
	fx_layer = WorldFXLayer.new()
	fx_layer.z_index = 40
	fx_layer.setup(sim)
	add_child(fx_layer)

	# 6. Weather & Dynamic Night Firelight Cutout CanvasLayer
	var weather_layer: CanvasLayer = CanvasLayer.new()
	weather_layer.layer = 5
	add_child(weather_layer)
	weather_overlay = WeatherOverlay.new()
	weather_overlay.sim = sim
	weather_overlay.cam = cam
	weather_layer.add_child(weather_overlay)

	# 7. Minimalist Iconic HUD CanvasLayer
	var hud_layer: CanvasLayer = CanvasLayer.new()
	hud_layer.layer = 10
	add_child(hud_layer)
	hud = SurvivalHUD.new()
	hud.setup(sim)
	hud_layer.add_child(hud)
	_connect_hud_signals()

	# 8. Adaptive Stereo BGM & Foley Audio Director
	audio_synth = ProceduralAudio.new()
	add_child(audio_synth)

	_sync_all_entities()

	# Check CLI screenshot capture flag (--capture-shots=<dir>)
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--capture-shots="):
			_capture_dir = arg.substr("--capture-shots=".length())
			break
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-shots="):
			_capture_dir = arg.substr("--capture-shots=".length())
			break
	if not _capture_dir.is_empty():
		_capture_running = true
		hud.animate_transitions = false
		audio_synth.request_track("sunlit_breeze", true)
		call_deferred("_run_automated_capture")
	else:
		var ap: Dictionary = SaveManager.load_audio_prefs(hud.save_dir_override)
		audio_synth.set_volumes(float(ap["bgm"]), float(ap["ambient"]), float(ap["sfx"]))
		if bool(ap.get("muted", false)):
			audio_synth.toggle_mute()
		audio_synth.request_track("sunlit_breeze", true)
		hud.set_title_visible(true)


func _connect_hud_signals() -> void:
	hud.speed_cycled.connect(func() -> void:
		sim.time_scale = 2.0 if sim.time_scale < 1.5 else (5.0 if sim.time_scale < 3.0 else 1.0)
	)
	hud.mute_toggled.connect(func() -> void:
		audio_synth.toggle_mute()
		if not _capture_running:
			SaveManager.save_audio_prefs(audio_synth.get_volumes(), hud.save_dir_override)
	)
	hud.audio_volumes_changed.connect(func(bgm: float, amb: float, sfx: float) -> void:
		audio_synth.set_volumes(bgm, amb, sfx)
		if not _capture_running:
			SaveManager.save_audio_prefs(audio_synth.get_volumes(), hud.save_dir_override)
	)
	hud.story_replay_requested.connect(func(ch_num: int) -> void:
		if sim.replay_story_chapter(ch_num):
			_drain_fx_events()
	)
	hud.photo_mode_toggled.connect(func(enabled: bool) -> void:
		if enabled:
			fx_layer.current_prompt = {}
		audio_synth.play_sfx("ui_click")
	)
	hud.echo_conch_requested.connect(func() -> void:
		sim.use_echo_conch()
		_drain_fx_events()
	)
	hud.hotbar_used.connect(func(item_id: String) -> void:
		var r: Dictionary = sim.use_item(item_id)
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._inv_modal != null and hud._inv_modal.visible:
			hud.refresh_inventory()
	)
	hud.quick_sleep.connect(func() -> void:
		var r: Dictionary = sim.sleep_rest()
		audio_synth.play_sfx("pickup" if r["ok"] else "warn")
	)
	hud.craft_requested.connect(func(rid: String) -> void:
		var r: Dictionary = sim.craft_recipe(rid)
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		hud.refresh_inventory()
	)
	hud.build_selected.connect(func(bt: String) -> void:
		build_type = bt
		build_mode = true
		demolish_mode = false
		ghost_xz = sim.player_pos + Vector2(2.4, 1.6)
	)
	hud.demolish_mode_requested.connect(func() -> void:
		build_mode = false
		demolish_mode = true
		sim.set_toast("已进入拆除回收模式 · 左键点击建筑返还 75% 材料", false)
		audio_synth.play_sfx("ui_click")
	)
	hud.recall_boat_requested.connect(func() -> void:
		var r: Dictionary = sim.recall_raft_to_harbor()
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._fleet_modal.visible:
			hud.refresh_fleet()
		if hud._handbook_modal.visible:
			hud.refresh_handbook()
	)
	hud.cabin_room_selected.connect(func(room_id: String) -> void:
		var r: Dictionary = sim.explore_cabin_room(room_id)
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		hud.refresh_cabin_modal()
	)
	hud.event_choice_selected.connect(func(choice_idx: int) -> void:
		sim.resolve_active_event(choice_idx)
		_drain_fx_events()
	)
	hud.story_choice_selected.connect(func(choice_idx: int) -> void:
		sim.resolve_story_choice(choice_idx)
		_drain_fx_events()
	)
	hud.sell_item_requested.connect(func(item_id: String, qty: int) -> void:
		var r: Dictionary = sim.sell_item(item_id, qty)
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._merchant_modal.visible:
			hud.refresh_merchant()
	)
	hud.sell_all_raw_requested.connect(func() -> void:
		var r: Dictionary = sim.sell_all_raw_seafood()
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._merchant_modal.visible:
			hud.refresh_merchant()
	)
	hud.deliver_order_requested.connect(func(order_id: String) -> void:
		var r: Dictionary = sim.deliver_harbor_order(order_id)
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._merchant_modal.visible:
			hud.refresh_merchant()
	)
	hud.buy_offer_requested.connect(func(offer_id: String) -> void:
		var r: Dictionary = sim.buy_merchant_offer(offer_id)
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._merchant_modal.visible:
			hud.refresh_merchant()
	)
	hud.unlock_sector_requested.connect(func(sector_id: String) -> void:
		var r: Dictionary = sim.unlock_sector(sector_id, true)
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._merchant_modal.visible:
			hud.refresh_merchant()
		if hud._handbook_modal.visible:
			hud.refresh_handbook()
	)
	hud.recruit_crew_requested.connect(func(crew_id: String) -> void:
		var r: Dictionary = sim.recruit_crew(crew_id)
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._fleet_modal.visible:
			hud.refresh_fleet()
	)
	hud.conquer_outpost_requested.connect(func(outpost_id: String) -> void:
		var r: Dictionary = sim.conquer_outpost(outpost_id)
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._fleet_modal.visible:
			hud.refresh_fleet()
	)
	hud.collect_tribute_requested.connect(func() -> void:
		var r: Dictionary = sim.collect_harbor_tribute()
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._fleet_modal.visible:
			hud.refresh_fleet()
	)
	hud.expedition_start_requested.connect(func(exp_id: String) -> void:
		var r: Dictionary = sim.start_expedition(exp_id)
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._fleet_modal.visible:
			hud.refresh_fleet()
	)
	hud.expedition_claim_requested.connect(func() -> void:
		var r: Dictionary = sim.claim_expedition()
		_drain_fx_events()
		if not r["ok"]:
			audio_synth.play_sfx("warn")
		if hud._fleet_modal.visible:
			hud.refresh_fleet()
	)
	hud.cozy_mode_toggled.connect(func(enabled: bool) -> void:
		sim.cozy_mode = enabled
		if enabled:
			sim.setup_cozy_harbor_starter()
		sim.recalc_env()
		audio_synth.play_sfx("chime" if enabled else "pickup")
		hud.refresh_title_meta()
		_rebuild_entity_caches()
	)
	hud.quick_sail_requested.connect(func() -> void:
		var r: Dictionary = sim.quick_board_or_dock()
		_drain_fx_events()
		if not bool(r.get("ok", false)):
			audio_synth.play_sfx("warn")
	)
	hud.fast_sail_sector_requested.connect(func(sector_id: String) -> void:
		var r: Dictionary = sim.fast_sail_to_sector(sector_id)
		_drain_fx_events()
		if bool(r.get("ok", false)):
			hud.close_all_modals()
			cam.position = TerrainData.world_to_25d(sim.player_pos.x, maxf(0.0, TerrainData.sample_height(sim.player_pos.x, sim.player_pos.y)), sim.player_pos.y)
		else:
			audio_synth.play_sfx("warn")
	)
	hud.villager_talk_requested.connect(func(vid: String) -> void:
		var r: Dictionary = sim.talk_villager(vid)
		_drain_fx_events()
		if hud._villager_modal.visible:
			hud.show_villager_result(vid, String(r.get("line", "")), r.get("events", []))
	)
	hud.villager_gift_requested.connect(func(vid: String, item_id: String) -> void:
		var r: Dictionary = sim.gift_villager(vid, item_id)
		_drain_fx_events()
		if not bool(r.get("ok", false)):
			audio_synth.play_sfx("warn")
		if hud._villager_modal.visible:
			hud.show_villager_result(vid, String(r.get("reply", r.get("msg", ""))), r.get("events", []))
	)
	hud.villager_quest_requested.connect(func(vid: String) -> void:
		var r: Dictionary = sim.complete_villager_quest(vid)
		_drain_fx_events()
		if not bool(r.get("ok", false)):
			audio_synth.play_sfx("warn")
		if hud._villager_modal.visible:
			hud.show_villager_result(vid, String(r.get("msg", "")), r.get("events", []))
	)
	hud.villager_service_requested.connect(func(vid: String) -> void:
		var vdef: Dictionary = VillagerDatabase.get_villager(vid)
		var svc: String = String(vdef.get("service", ""))
		match svc:
			"hot_spring":
				var hr: Dictionary = sim.use_hot_spring()
				_drain_fx_events()
				if not bool(hr.get("ok", false)):
					audio_synth.play_sfx("warn")
				if hud._villager_modal.visible:
					hud.show_villager_result(vid, String(hr.get("msg", "")), [])
			"open_merchant":
				hud.toggle_modal("merchant")
			"open_craft":
				hud.toggle_modal("inventory")
			"open_fleet":
				hud.toggle_modal("fleet")
			"open_sea_chart":
				hud.toggle_modal("chart")
			"open_build":
				hud.toggle_modal("build")
			"open_restoration":
				hud.toggle_modal("restoration")
			"open_auction":
				var ar: Dictionary = sim.start_dock_auction()
				_drain_fx_events()
				if not bool(ar.get("ok", false)):
					audio_synth.play_sfx("warn")
	)
	hud.auction_open_requested.connect(func() -> void:
		var ar: Dictionary = sim.start_dock_auction()
		_drain_fx_events()
		if not bool(ar.get("ok", false)):
			audio_synth.play_sfx("warn")
	)
	hud.auction_tactic_requested.connect(func(move_id: String) -> void:
		var tr: Dictionary = sim.auction_tactic(move_id)
		_drain_fx_events()
		if not bool(tr.get("ok", false)):
			audio_synth.play_sfx("warn")
		if hud._auction_modal != null and hud._auction_modal.visible:
			hud.refresh_auction_modal()
	)
	hud.auction_accept_requested.connect(func() -> void:
		var cr: Dictionary = sim.accept_dock_auction()
		hud.close_all_modals()
		_drain_fx_events()
		if not bool(cr.get("ok", false)):
			audio_synth.play_sfx("warn")
	)
	hud.festival_claim_requested.connect(func() -> void:
		var fr: Dictionary = sim.claim_today_festival()
		_drain_fx_events()
		if not bool(fr.get("ok", false)):
			audio_synth.play_sfx("warn")
		if hud._handbook_modal != null and hud._handbook_modal.visible:
			hud.refresh_handbook()
	)
	hud.hall_contribute_requested.connect(func(hall_id: String, slot_idx: int) -> void:
		var cr: Dictionary = sim.contribute_hall_slot(hall_id, slot_idx)
		_drain_fx_events()
		if not bool(cr.get("ok", false)):
			audio_synth.play_sfx("warn")
		if hud._restoration_modal != null and hud._restoration_modal.visible:
			hud.refresh_restoration_modal()
	)
	hud.shrine_prayer_requested.connect(func(mode: String) -> void:
		var pr: Dictionary = sim.set_shrine_prayer(mode)
		_drain_fx_events()
		if not bool(pr.get("ok", false)):
			audio_synth.play_sfx("warn")
		if hud._restoration_modal != null and hud._restoration_modal.visible:
			hud.refresh_restoration_modal()
	)
	hud.romance_brooch_requested.connect(func(vid: String) -> void:
		var br: Dictionary = sim.give_brooch(vid)
		_drain_fx_events()
		if not bool(br.get("ok", false)):
			audio_synth.play_sfx("warn")
		if hud._villager_modal != null and hud._villager_modal.visible:
			hud.show_villager_result(vid, String(br.get("msg", "")), [])
	)
	hud.romance_propose_requested.connect(func(vid: String) -> void:
		var pr: Dictionary = sim.propose_villager(vid)
		_drain_fx_events()
		if not bool(pr.get("ok", false)):
			audio_synth.play_sfx("warn")
		if hud._villager_modal != null and hud._villager_modal.visible:
			hud.show_villager_result(vid, String(pr.get("msg", "")), [])
	)
	hud.wedding_hold_requested.connect(func() -> void:
		var wr: Dictionary = sim.hold_wedding(true)
		_drain_fx_events()
		if not bool(wr.get("ok", false)):
			audio_synth.play_sfx("warn")
		if hud._villager_modal != null and hud._villager_modal.visible:
			hud.refresh_villager_modal(hud._v_current_id)
	)
	hud.decade_ending_requested.connect(func() -> void:
		var er: Dictionary = sim.trigger_decade_ending()
		_drain_fx_events()
		if not bool(er.get("ok", false)):
			audio_synth.play_sfx("warn")
	)
	hud.drama_trigger_requested.connect(func(drama_id: String) -> void:
		var dr: Dictionary = sim.trigger_drama_event(drama_id)
		_drain_fx_events()
		if not bool(dr.get("ok", false)):
			audio_synth.play_sfx("warn")
	)
	hud.drama_choice_selected.connect(func(choice_idx: int) -> void:
		sim.resolve_drama_choice(choice_idx)
		_drain_fx_events()
	)
	hud.save_slot_requested.connect(func(slot_id: int) -> void:
		var sr: Dictionary = SaveManager.save_slot(sim, slot_id, hud.save_dir_override)
		if sr["ok"]:
			audio_synth.play_sfx("pickup")
			hud.show_save_indicator("✓ 已保存至存档 %d" % slot_id)
	)
	hud.load_slot_requested.connect(func(slot_id: int) -> void:
		var lr: Dictionary = SaveManager.load_slot(sim, slot_id, hud.save_dir_override)
		if lr["ok"]:
			build_mode = false
			_click_target_xz = Vector2.INF
			_last_end_state = sim.end_state
			_rebuild_entity_caches()
			audio_synth.play_sfx("pickup")
			hud.show_save_indicator("✓ 已读取存档 %d" % slot_id)
		else:
			audio_synth.play_sfx("warn")
	)
	hud.continue_game_requested.connect(func() -> void:
		_audio_unlocked = true
		audio_synth.ensure_playing()
		var sid: int = 0 if bool(SaveManager.get_slot_summary(0, hud.save_dir_override).get("exists", false)) else 1
		var lr: Dictionary = SaveManager.load_slot(sim, sid, hud.save_dir_override)
		if lr["ok"]:
			_last_end_state = sim.end_state
			_rebuild_entity_caches()
			audio_synth.play_sfx("pickup")
			hud.show_save_indicator("✓ 已载入第 %d 天" % sim.day)
	)
	hud.timelapse_requested.connect(func() -> void:
		timelapse_active = true
		timelapse_elapsed = 0.0
	)
	hud.sandbox_requested.connect(func() -> void:
		sim.end_state = "Playing"
		_last_end_state = "Playing"
	)
	hud.restart_requested.connect(func() -> void:
		timelapse_active = false
		build_mode = false
		_click_target_xz = Vector2.INF
		_timing_action.clear()
		_welcome_shown = false
		_welcome_delay = 0.45 if not _capture_running else -1.0
		var was_cozy: bool = sim.cozy_mode
		sim.init_new_game()
		if was_cozy:
			sim.setup_cozy_harbor_starter()
		_last_end_state = "Playing"
		_rebuild_entity_caches()
	)
	hud.start_game_requested.connect(func() -> void:
		_audio_unlocked = true
		audio_synth.ensure_playing()
		audio_synth.play_sfx("pickup")
		if not _capture_running and not _welcome_shown and sim.day == 1 and sim.seafood_caught.is_empty():
			_welcome_delay = 0.45
	)


var _static_y_cache: Dictionary = {}


func _exit_tree() -> void:
	if is_instance_valid(audio_synth):
		audio_synth.shutdown()
	SpriteLibrary.clear_caches()
	UITheme.clear_caches()


func _make_prop(cat: String, d: Dictionary) -> WorldPropNode:
	var p: WorldPropNode = WorldPropNode.new()
	p.category = cat
	p.data = d
	p.sim = sim
	p.cam = cam
	entities_root.add_child(p)
	return p


func _spawn_ground_decor() -> void:
	var ferns: Array = [
		[15.0, -7.0, 1.05], [7.0, -18.5, 0.95], [16.5, -2.5, 0.90], [2.0, -13.0, 1.10],
		[22.0, -6.5, 0.95], [-4.0, -10.0, 1.05], [13.5, 5.5, 1.0], [5.5, 14.0, 0.95],
		[-12.0, -8.0, 1.1], [-22.0, -3.0, 1.0], [18.5, 11.0, 0.95], [1.0, -4.0, 0.9],
		[19.0, -19.0, 0.85], [6.5, -5.0, 0.92], [11.0, -16.5, 0.88],
		[21.0, -68.5, 1.0], [27.0, -76.0, 0.95], [-26.0, 69.0, 0.92],
		[18.5, -73.5, 0.96], [29.5, -71.5, 1.02], [23.0, -66.8, 0.90],
		[-17.2, 70.5, 0.95], [-27.8, 73.5, 1.00], [-21.5, 67.8, 0.90],
		[-66.5, -26.5, 1.00], [-70.5, -29.5, 0.96], [-67.0, -31.5, 0.94],
	]
	var hibiscus: Array = [
		[17.2, -11.8, 1.0], [4.0, -15.5, 0.95], [10.5, -4.2, 0.92], [-2.5, 3.0, 1.05],
		[15.5, 14.0, 0.95], [-10.0, -19.0, 1.0], [21.5, 6.0, 0.90], [-18.0, 4.0, 0.95],
		[67.2, 5.2, 0.92], [20.5, -73.0, 1.05], [27.5, -69.5, 1.0],
		[19.2, -68.2, 0.98], [28.8, -74.8, 1.04], [25.5, -65.5, 0.92],
		[-18.8, 68.5, 0.96], [-25.2, 69.8, 0.94],
		[-65.0, -28.0, 0.98], [-69.8, -26.2, 1.02],
	]
	var shells: Array = [
		[25.5, -14.0, 1.0], [23.2, -21.0, 0.95], [29.0, -11.5, 1.05], [27.0, 4.5, 0.95],
		[33.5, 2.5, 1.0], [45.0, 3.8, 0.90], [56.5, 1.2, 0.92], [62.0, -5.0, 1.0],
		[77.0, 5.5, 0.95], [79.0, -6.5, 1.0], [12.0, -29.0, 1.0], [-25.0, 22.0, 0.95],
		[15.5, -65.0, 1.0], [32.0, -70.0, 1.05], [24.0, -61.5, 0.95], [-17.5, 63.0, 0.95],
		[16.8, -76.5, 0.98], [30.5, -64.5, 0.95], [21.0, -79.5, 1.00],
		[-28.5, 66.5, 0.95], [-14.8, 69.5, 0.98], [-23.0, 62.5, 1.00],
		[-61.5, -27.5, 0.98], [-73.5, -29.0, 0.95], [-68.0, -22.0, 1.00],
	]
	var basalts: Array = [
		[-21.5, 18.0, 1.15], [-9.5, 22.0, 1.05], [-23.0, 10.5, 1.0], [-7.5, 8.5, 0.92],
		[-17.5, 21.5, 1.10], [-13.5, 6.5, 0.88], [76.5, 7.2, 0.95], [66.0, -7.8, 0.90],
		[-29.5, 76.0, 1.12], [-15.5, 74.5, 1.08], [-25.5, 80.5, 1.15],
		[16.0, -70.5, 0.96], [31.2, -75.2, 1.02], [-16.0, 78.2, 1.08], [-29.2, 71.0, 1.05],
		[-72.0, -25.5, 1.04], [-64.5, -32.2, 0.96],
	]

	var seed_idx: int = 1
	for item in ferns:
		_add_decor_prop("fern", float(item[0]), float(item[1]), float(item[2]), seed_idx)
		seed_idx += 1
	for item in hibiscus:
		_add_decor_prop("hibiscus", float(item[0]), float(item[1]), float(item[2]), seed_idx)
		seed_idx += 1
	for item in shells:
		_add_decor_prop("shells", float(item[0]), float(item[1]), float(item[2]), seed_idx)
		seed_idx += 1
	for item in basalts:
		_add_decor_prop("basalt", float(item[0]), float(item[1]), float(item[2]), seed_idx)
		seed_idx += 1


func _add_decor_prop(kind: String, wx: float, wz: float, sc: float, s_idx: int) -> void:
	var p2: Vector2 = Vector2(wx, wz)
	if p2.distance_to(TerrainData.PLAYER_SPAWN) < 1.65:
		return
	for n in sim.nodes:
		if p2.distance_to(Vector2(float(n["x"]), float(n["z"]))) < 1.65:
			return
	for e in sim.tide_echoes:
		if p2.distance_to(Vector2(float(e["x"]), float(e["z"]))) < 1.65:
			return
	for fs in sim.forage_spots:
		if p2.distance_to(Vector2(float(fs["x"]), float(fs["z"]))) < 1.65:
			return
	var wy: float = TerrainData.sample_height(wx, wz)
	var p: WorldPropNode = _make_prop("decor", {"kind": kind, "scale": sc, "flip": (s_idx % 2 == 1), "seed": float(s_idx) * 0.9})
	p.position = TerrainData.world_to_25d(wx, wy, wz)
	if kind == "shells":
		p.z_index = -1


func _rebuild_entity_caches() -> void:
	for p in _node_props.values():
		p.queue_free()
	for p in _drift_props.values():
		p.queue_free()
	for p in _building_props.values():
		p.queue_free()
	for p in _crab_props.values():
		p.queue_free()
	for p in _fish_props.values():
		p.queue_free()
	for p in _echo_props.values():
		p.queue_free()
	for p in _forage_props.values():
		p.queue_free()
	for p in _fishing_props.values():
		p.queue_free()
	for p in _crew_props.values():
		p.queue_free()
	for p in _outpost_props.values():
		p.queue_free()
	for p in _spout_props.values():
		p.queue_free()
	for p in _villager_props.values():
		p.queue_free()
	for p in _pit_props.values():
		p.queue_free()
	for p in _vortex_props.values():
		p.queue_free()
	_node_props.clear()
	_drift_props.clear()
	_building_props.clear()
	_crab_props.clear()
	_fish_props.clear()
	_echo_props.clear()
	_forage_props.clear()
	_fishing_props.clear()
	_crew_props.clear()
	_outpost_props.clear()
	_spout_props.clear()
	_villager_props.clear()
	_pit_props.clear()
	_vortex_props.clear()
	_sync_all_entities()


func _drain_fx_events() -> void:
	while not sim.fx_events.is_empty():
		var ev: Dictionary = sim.fx_events.pop_front()
		var kind: String = ev.get("kind", "loot")
		var wx: float = float(ev.get("wx", sim.player_pos.x))
		var wz: float = float(ev.get("wz", sim.player_pos.y))
		var item_id: String = ev.get("item", "")
		var amt: int = int(ev.get("amt", 0))
		var sfx: String = ev.get("sfx", "")
		if not sfx.is_empty():
			var streak_v: int = int(ev.get("streak", 0))
			var pitch_m: float = (1.0 + minf(0.35, float(maxi(0, streak_v - 1)) * 0.07)) if sfx == "crit" else 1.0
			audio_synth.play_sfx(sfx, pitch_m)
		if kind == "crit":
			_cam_shake = maxf(_cam_shake, 5.2)
		elif kind == "hurt":
			_cam_shake = maxf(_cam_shake, 6.0)
		elif sfx == "coin":
			_cam_shake = maxf(_cam_shake, 2.8)
		elif kind == "clink":
			_cam_shake = maxf(_cam_shake, 2.6)
		elif kind == "chop":
			_cam_shake = maxf(_cam_shake, 2.2)
		elif kind == "splash":
			_cam_shake = maxf(_cam_shake, 2.0)
		if kind == "echo_dir":
			fx_layer.spawn_echo_wave(wx, wz, float(ev.get("angle", 0.0)), bool(ev.get("has_target", false)))
			continue
		elif kind == "echo":
			fx_layer.spawn_echo_wave(wx, wz, 0.0, false)
			continue
		elif kind == "heart":
			fx_layer.spawn_heart_bubble(wx, wz, item_id)
			continue
		elif kind == "page":
			continue
		fx_layer.spawn_burst(kind, wx, wz)
		if amt != 0:
			fx_layer.spawn_loot_popup(wx, wz, item_id, amt, amt < 0)
			if amt > 0 and not item_id.is_empty():
				for _oi in range(mini(amt, 3)):
					fx_layer.spawn_loot_orb(wx, wz, item_id)
		var d2: Vector2 = TerrainData.world_to_25d(wx, 0.0, wz) - TerrainData.world_to_25d(sim.player_pos.x, 0.0, sim.player_pos.y)
		if d2.length() > 2.0 and not sim.in_raft:
			_player_prop.trigger_lunge(d2)
			if kind in ["chop", "clink"]:
				_player_prop.trigger_action("chop", d2)
				fx_layer.spawn_tool_arc(wx, wz, kind)
			elif kind in ["splash", "crit"]:
				_player_prop.trigger_action("dig", d2)
				fx_layer.spawn_tool_arc(wx, wz, "dig")
		for p in _node_props.values():
			if absf(float(p.data.get("x", -999.0)) - wx) < 0.8 and absf(float(p.data.get("z", -999.0)) - wz) < 0.8:
				p.trigger_shake(0.32)

	if sim.pending_ui_action.is_empty() and not sim.pending_daily_summary.is_empty() and not hud.is_any_modal_open() and not hud.is_title_visible() and sim.active_story.is_empty():
		var sm_d: Dictionary = sim.pending_daily_summary
		sim.pending_daily_summary = {}
		hud.open_daily_summary(sm_d)
	elif sim.pending_ui_action.is_empty() and sim.pending_daily_summary.is_empty() and not sim.active_drama.is_empty() and not hud.is_any_modal_open() and not hud.is_title_visible() and sim.active_story.is_empty():
		sim.pending_ui_action = "open_drama"
	if not sim.pending_ui_action.is_empty():
		var act: String = sim.pending_ui_action
		sim.pending_ui_action = ""
		if act == "open_cabin":
			if hud._cabin_modal.visible:
				hud.refresh_cabin_modal()
			else:
				hud.toggle_modal("cabin")
		elif act == "open_event":
			if hud._event_modal.visible:
				hud.refresh_event_modal()
			else:
				hud.toggle_modal("event")
		elif act == "open_story" or act == "open_drama":
			if hud._story_modal.visible:
				hud.refresh_story_modal()
			else:
				hud.toggle_modal("drama" if act == "open_drama" else "story")
		elif act == "open_merchant":
			if hud._merchant_modal.visible:
				hud.refresh_merchant()
			else:
				hud.toggle_modal("merchant")
		elif act == "open_fleet":
			if hud._fleet_modal.visible:
				hud.refresh_fleet()
			else:
				hud.toggle_modal("fleet")
		elif act == "open_villager":
			if hud._villager_modal.visible:
				hud.refresh_villager_modal(sim.active_villager_id)
			else:
				hud.open_villager_modal(sim.active_villager_id)
		elif act == "open_villagers":
			if hud._villagers_modal.visible:
				hud.refresh_villagers_directory()
			else:
				hud.toggle_modal("villagers")
		elif act == "open_auction":
			if hud._auction_modal != null and hud._auction_modal.visible:
				hud.refresh_auction_modal()
			else:
				hud.open_auction_modal()
		elif act == "open_restoration":
			if hud._restoration_modal != null and hud._restoration_modal.visible:
				hud.refresh_restoration_modal()
			else:
				hud.toggle_modal("restoration")


func _trigger_interact() -> void:
	if not _timing_action.is_empty():
		_resolve_timing_action(false)
		return
	var pr: Dictionary = sim.get_nearest_prompt()
	var kind: String = String(pr.get("kind", ""))
	if not _capture_running and kind in ["forage", "fishing_spot"]:
		var sid: int = int(pr.get("id", -1))
		var can_time: bool = true
		if kind == "fishing_spot":
			for fg in sim.fishing_spots:
				if int(fg["id"]) == sid:
					if int(fg.get("tier", 1)) >= 3 and sim.boat_tier < 2 and not sim.has_equip("FishingNet"):
						can_time = false
					break
		if can_time:
			var wx: float = float(pr.get("wx", sim.player_pos.x))
			var wz: float = float(pr.get("wz", sim.player_pos.y))
			_timing_action = {
				"kind": kind, "id": sid, "wx": wx, "wz": wz,
				"t": 0.0, "speed": 1.15 if kind == "forage" else 1.32,
				"pos": 0.0, "max_t": 2.4,
			}
			_click_target_xz = Vector2.INF
			_auto_interact_on_arrive = false
			var ld: Vector2 = TerrainData.world_to_25d(wx, 0.0, wz) - TerrainData.world_to_25d(sim.player_pos.x, 0.0, sim.player_pos.y)
			if ld.length() > 2.0 and not sim.in_raft:
				_player_prop.trigger_lunge(ld)
			if audio_synth != null:
				audio_synth.play_sfx("splash", 1.12)
			return
	var r: Dictionary = sim.execute_interact()
	_drain_fx_events()
	if not r["ok"] and not r.get("msg", "").is_empty():
		audio_synth.play_sfx("warn")


func _resolve_timing_action(expired: bool) -> void:
	if _timing_action.is_empty():
		return
	var kind: String = String(_timing_action.get("kind", ""))
	var sid: int = int(_timing_action.get("id", -1))
	var pos_u: float = float(_timing_action.get("pos", 0.0))
	_timing_action.clear()
	var quality: int = 0
	if not expired:
		var dist_c: float = absf(pos_u - 0.5)
		if dist_c <= 0.075:
			quality = 2
		elif dist_c <= 0.185:
			quality = 1
	var r: Dictionary = sim.forage_spot(sid, quality) if kind == "forage" else sim.fish_offshore_spot(sid, quality)
	_drain_fx_events()
	if not bool(r.get("ok", false)) and not String(r.get("msg", "")).is_empty():
		audio_synth.play_sfx("warn")


func _input(event: InputEvent) -> void:
	if _capture_running:
		return
	if not _audio_unlocked and audio_synth != null and ((event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed)):
		_audio_unlocked = true
		audio_synth.ensure_playing()
	if hud.is_title_visible() or sim.end_state != "Playing":
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		if _key_debounced(KEY_TAB, 320):
			hud.toggle_modal("inventory")
			build_mode = false
			demolish_mode = false
			_click_target_xz = Vector2.INF
		get_viewport().set_input_as_handled()


func _key_debounced(kc: int, window_ms: int = 320) -> bool:
	var now: int = Time.get_ticks_msec()
	var prev: int = int(_key_last_ms.get(kc, -10000))
	if now - prev < window_ms:
		return false
	_key_last_ms[kc] = now
	return true


func _unhandled_input(event: InputEvent) -> void:
	if _capture_running or hud.is_title_visible():
		return
	if sim.end_state != "Playing":
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
			if _key_debounced(KEY_M, 260):
				audio_synth.toggle_mute()
				SaveManager.save_audio_prefs(audio_synth.get_volumes(), hud.save_dir_override)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = event.keycode if event.keycode != KEY_NONE else event.physical_keycode
		if hud.is_any_modal_open():
			match kc:
				KEY_ESCAPE:
					if _key_debounced(KEY_ESCAPE, 200):
						hud.close_all_modals()
						build_mode = false
						demolish_mode = false
						_click_target_xz = Vector2.INF
						get_viewport().set_input_as_handled()
				KEY_I:
					if _key_debounced(KEY_I, 320):
						hud.toggle_modal("inventory")
						get_viewport().set_input_as_handled()
				KEY_B:
					if _key_debounced(KEY_B, 320):
						hud.toggle_modal("build")
						get_viewport().set_input_as_handled()
				KEY_G:
					if _key_debounced(KEY_G, 320):
						hud.toggle_modal("chart")
						get_viewport().set_input_as_handled()
				KEY_L:
					if _key_debounced(KEY_L, 320):
						hud.toggle_modal("fleet")
						get_viewport().set_input_as_handled()
				KEY_N:
					if _key_debounced(KEY_N, 320):
						hud.toggle_modal("villagers")
						get_viewport().set_input_as_handled()
				KEY_K:
					if _key_debounced(KEY_K, 320):
						hud.toggle_modal("restoration")
						get_viewport().set_input_as_handled()
				KEY_H, KEY_J:
					if _key_debounced(KEY_H, 320):
						hud.toggle_modal("handbook")
						get_viewport().set_input_as_handled()
				KEY_M:
					if _key_debounced(KEY_M, 260):
						audio_synth.toggle_mute()
						SaveManager.save_audio_prefs(audio_synth.get_volumes(), hud.save_dir_override)
						get_viewport().set_input_as_handled()
			return
		match kc:
			KEY_TAB, KEY_I:
				if _key_debounced(KEY_I, 320):
					hud.toggle_modal("inventory")
					build_mode = false
					demolish_mode = false
					get_viewport().set_input_as_handled()
			KEY_B:
				if _key_debounced(KEY_B, 320):
					hud.toggle_modal("build")
					get_viewport().set_input_as_handled()
			KEY_X:
				if _key_debounced(KEY_X, 260):
					demolish_mode = not demolish_mode
					if demolish_mode:
						build_mode = false
						hud.close_all_modals()
						sim.set_toast("已进入拆除回收模式 · 左键点击建筑返还 75% 材料", false)
					audio_synth.play_sfx("ui_click")
					get_viewport().set_input_as_handled()
			KEY_G:
				if _key_debounced(KEY_G, 320):
					hud.toggle_modal("chart")
					get_viewport().set_input_as_handled()
			KEY_L:
				if _key_debounced(KEY_L, 320):
					hud.toggle_modal("fleet")
					get_viewport().set_input_as_handled()
			KEY_N:
				if _key_debounced(KEY_N, 320):
					hud.toggle_modal("villagers")
					get_viewport().set_input_as_handled()
			KEY_K:
				if _key_debounced(KEY_K, 320):
					hud.toggle_modal("restoration")
					get_viewport().set_input_as_handled()
			KEY_V:
				if _key_debounced(KEY_V, 420) and _sail_key_cd <= 0.0:
					_sail_key_cd = 0.25
					var qr: Dictionary = sim.quick_board_or_dock()
					_drain_fx_events()
					if not bool(qr.get("ok", false)):
						audio_synth.play_sfx("warn")
					get_viewport().set_input_as_handled()
			KEY_H, KEY_J:
				if _key_debounced(KEY_H, 320):
					hud.toggle_modal("handbook")
					get_viewport().set_input_as_handled()
			KEY_F:
				sim.use_echo_conch()
				_drain_fx_events()
			KEY_F5:
				var sr: Dictionary = SaveManager.save_slot(sim, 0, hud.save_dir_override)
				if sr["ok"]:
					audio_synth.play_sfx("pickup")
					hud.show_save_indicator("✓ 快速存档")
			KEY_E, KEY_SPACE:
				_trigger_interact()
			KEY_R:
				var rs: Dictionary = sim.sleep_rest()
				audio_synth.play_sfx("pickup" if rs["ok"] else "warn")
			KEY_1:
				hud.trigger_hotbar_key(0)
			KEY_2:
				hud.trigger_hotbar_key(1)
			KEY_3:
				hud.trigger_hotbar_key(2)
			KEY_4:
				hud.trigger_hotbar_key(3)
			KEY_5:
				hud.trigger_hotbar_key(4)
			KEY_6:
				hud.trigger_hotbar_key(5)
			KEY_M:
				audio_synth.toggle_mute()
				if not _capture_running:
					SaveManager.save_audio_prefs(audio_synth.get_volumes(), hud.save_dir_override)
			KEY_P:
				hud.toggle_photo_mode()
			KEY_ESCAPE:
				if hud.photo_mode:
					hud.set_photo_mode(false)
				hud.close_all_modals()
				build_mode = false
				demolish_mode = false
				_click_target_xz = Vector2.INF
				_timing_action.clear()
	elif event is InputEventMouseButton and event.pressed:
		if hud.is_any_modal_open():
			return
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_zoom = clampf(cam_zoom + 0.12, 0.50, 2.2)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_zoom = clampf(cam_zoom - 0.12, 0.50, 2.2)
		elif event.button_index == MOUSE_BUTTON_RIGHT and (build_mode or demolish_mode):
			build_mode = false
			demolish_mode = false
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if hud.is_point_over_hud(hud.get_global_mouse_position()):
				return
			if not _timing_action.is_empty():
				_resolve_timing_action(false)
				return
			if hud._audio_popover != null and hud._audio_popover.visible:
				hud.toggle_audio_popover(0)
			var click_xz: Vector2 = TerrainData.screen_world_to_xz_elevated(get_global_mouse_position())
			if build_mode:
				ghost_xz = click_xz
				var r: Dictionary = sim.try_place_building(build_type, ghost_xz)
				_drain_fx_events()
				if not r["ok"]:
					audio_synth.play_sfx("warn")
				elif build_type in ["Raft", "SignalBeacon", "ArchipelagoMonument", "CrewBarracks", "SeafoodKitchen", "CargoWarehouse"]:
					build_mode = false
				else:
					var bdef_chk: Dictionary = ItemDatabase.get_building(build_type)
					if not bdef_chk.is_empty() and not bool(sim.resolve_reqs(bdef_chk["costs"], bdef_chk["tags"]).get("ok", false)):
						build_mode = false
			elif demolish_mode:
				var target_b: Dictionary = sim.find_building_at(click_xz, 3.0)
				if target_b.is_empty():
					sim.set_toast("附近没有可拆除的建筑（右键/X 退出拆除模式）", true)
					audio_synth.play_sfx("warn")
				else:
					var dr: Dictionary = sim.demolish_building(int(target_b["id"]))
					_drain_fx_events()
					if not dr["ok"]:
						audio_synth.play_sfx("warn")
			else:
				var pr: Dictionary = sim.get_nearest_prompt()
				if not pr.is_empty() and pr.has("wx") and click_xz.distance_to(Vector2(float(pr["wx"]), float(pr["wz"]))) <= 3.8:
					_trigger_interact()
				else:
					var fog_c: Dictionary = sim.can_enter_position(click_xz)
					if not bool(fog_c.get("ok", true)):
						sim.set_toast(String(fog_c.get("msg", "")), true)
						audio_synth.play_sfx("warn")
					elif sim.in_raft and TerrainData.is_sailable(click_xz.x, click_xz.y, sim.tide_height):
						_click_target_xz = click_xz
						_auto_interact_on_arrive = _has_interactable_near(click_xz)
						fx_layer.show_move_target(click_xz.x, click_xz.y)
					elif not sim.in_raft:
						var has_int: bool = _has_interactable_near(click_xz)
						var dest: Vector2 = click_xz if sim.is_on_foot_accessible(click_xz) else sim.find_walkable_approach(click_xz)
						if dest != Vector2.INF:
							_click_target_xz = dest
							_auto_interact_on_arrive = has_int
							fx_layer.show_move_target(dest.x, dest.y)
	elif event is InputEventMouseMotion and build_mode:
		ghost_xz = TerrainData.screen_world_to_xz_elevated(get_global_mouse_position())


func _has_interactable_near(xz: Vector2) -> bool:
	if not sim.active_event.is_empty() and xz.distance_to(Vector2(float(sim.active_event["x"]), float(sim.active_event["z"]))) <= 3.6:
		return true
	if xz.distance_to(TerrainData.MERCHANT_POS) <= 5.5:
		return true
	if xz.distance_to(HarborRestorationSystem.HARBOR_SHRINE_POS) <= 3.8:
		return true
	if xz.distance_to(Vector2(16.8, -14.8)) <= 2.8:
		return true
	if sim.is_sector_unlocked("spring_isle") and xz.distance_to(TerrainData.HOT_SPRING_POS) <= 4.4:
		return true
	for vdef in VillagerDatabase.VILLAGERS:
		if not sim.is_sector_unlocked(String(vdef["sector"])):
			continue
		var vs: Dictionary = sim.villagers.get(String(vdef["id"]), {})
		if not vs.is_empty() and xz.distance_to(Vector2(float(vs["x"]), float(vs["z"]))) <= 3.0:
			return true
	if sim.has_patrol_boat() and xz.distance_to(sim.get_patrol_boat_pos()) <= 4.5:
		return true
	for op in ItemDatabase.OUTPOSTS:
		if xz.distance_to(Vector2(float(op["x"]), float(op["z"]))) <= 4.2:
			return true
	for ci in range(ItemDatabase.CREW_ROSTER.size()):
		var cid_s: String = String(ItemDatabase.CREW_ROSTER[ci]["id"])
		if bool(sim.crew_members.get(cid_s, false)):
			var cp: Vector2 = IslandSimulation.CREW_CAMP_SPOTS[ci % IslandSimulation.CREW_CAMP_SPOTS.size()]
			if xz.distance_to(cp) <= 2.6:
				return true
	if not sim.buried_treasure.is_empty() and xz.distance_to(Vector2(float(sim.buried_treasure["x"]), float(sim.buried_treasure["z"]))) <= 2.8:
		return true
	for sp in sim.sand_spouts:
		if xz.distance_to(Vector2(float(sp["x"]), float(sp["z"]))) <= 2.6:
			return true
	for fs in sim.forage_spots:
		if sim.is_forage_spot_exposed(fs) and xz.distance_to(Vector2(float(fs["x"]), float(fs["z"]))) <= 2.6:
			return true
	for pit in sim.tidal_pits:
		if PitForageSystem.is_pit_exposed(pit, sim) and xz.distance_to(Vector2(float(pit["x"]), float(pit["z"]))) <= 3.2:
			return true
	for fg in sim.fishing_spots:
		if bool(fg.get("alive", true)) and xz.distance_to(Vector2(float(fg["x"]), float(fg["z"]))) <= 4.2:
			return true
	for vx in sim.vortex_spots:
		if bool(vx.get("ready", true)) and xz.distance_to(Vector2(float(vx["x"]), float(vx["z"]))) <= 5.0:
			return true
	if not sim.cat_state.is_empty() and xz.distance_to(Vector2(float(sim.cat_state.get("x", 16.5)), float(sim.cat_state.get("z", -16.0)))) <= 2.6:
		return true
	for e in sim.tide_echoes:
		if not bool(e.get("found", false)) and xz.distance_to(Vector2(float(e["x"]), float(e["z"]))) <= 2.8:
			return true
	if xz.distance_to(TerrainData.SHIPWRECK_HATCH_POS) <= 3.5 or xz.distance_to(TerrainData.LIGHTHOUSE_POS) <= 4.0 or xz.distance_to(TerrainData.TOTEM_POS) <= 3.0:
		return true
	for d in sim.drift_items:
		if xz.distance_to(Vector2(float(d["x"]), float(d["z"]))) <= 2.4:
			return true
	for c in sim.crabs:
		if bool(c["alive"]) and xz.distance_to(Vector2(float(c["x"]), float(c["z"]))) <= 2.4:
			return true
	for b in sim.buildings:
		if xz.distance_to(Vector2(float(b["x"]), float(b["z"]))) <= 3.0:
			return true
	for n in sim.nodes:
		if int(n["ch"]) > 0 and xz.distance_to(Vector2(float(n["x"]), float(n["z"]))) <= 2.6:
			return true
	return false


func _process(delta: float) -> void:
	_anim_time += delta
	if not _capture_running:
		if hud.is_title_visible():
			var ang: float = _anim_time * 0.18
			cam.position = TerrainData.world_to_25d(14.0 + cos(ang) * 8.0, 0.8, -10.0 + sin(ang) * 6.0)
			cam.zoom = Vector2(1.12, 1.12)
		elif timelapse_active:
			timelapse_elapsed += delta
			var t: float = clampf(timelapse_elapsed / 15.0, 0.0, 1.0)
			var ang: float = t * TAU
			var focus_xz: Vector2 = Vector2(12.0 + cos(ang) * 24.0, sin(ang) * 18.0)
			cam.position = TerrainData.world_to_25d(focus_xz.x, 0.0, focus_xz.y)
			cam.zoom = Vector2.ONE * lerpf(0.45, 0.78, sin(t * PI))
			if timelapse_elapsed >= 15.0:
				timelapse_active = false
		elif sim.end_state == "Playing" and not hud.is_any_modal_open():
			_process_player_movement(delta)
			sim.tick(delta)
			_drain_fx_events()
			if sim.day > sim.last_autosave_day:
				sim.last_autosave_day = sim.day
				SaveManager.save_slot(sim, 0, hud.save_dir_override)
				hud.show_save_indicator("✓ 清晨自动存档")
			_sail_key_cd = maxf(0.0, _sail_key_cd - delta)
			if _welcome_delay >= 0.0:
				_welcome_delay -= delta
				if _welcome_delay <= 0.0:
					_welcome_delay = -1.0
					_welcome_shown = true
					var mu_v: Dictionary = sim.villagers.get("villager_mu", {})
					if not mu_v.is_empty():
						mu_v["bubble_text"] = "强哥！南滩大坑退潮啦，先去盘坑，再按[V]出海~"
						mu_v["bubble_timer"] = 8.5
					if sim.day == 1 and not sim.is_chapter_unlocked(1) and sim.active_story.is_empty():
						sim.trigger_story_chapter(1)
					if audio_synth != null:
						audio_synth.play_sfx("chime")
			if not _timing_action.is_empty():
				_timing_action["t"] = float(_timing_action["t"]) + delta
				_timing_action["pos"] = 0.5 + 0.5 * sin(float(_timing_action["t"]) * float(_timing_action["speed"]) * PI - PI * 0.5)
				if float(_timing_action["t"]) >= float(_timing_action["max_t"]):
					_resolve_timing_action(true)
			var target_pos: Vector2 = TerrainData.world_to_25d(sim.player_pos.x, maxf(0.0, TerrainData.sample_height(sim.player_pos.x, sim.player_pos.y)), sim.player_pos.y)
			if sim.weather == "Typhoon":
				target_pos += Vector2(randf_range(-3.6, 3.6), randf_range(-2.6, 2.6))
			cam.position = cam.position.lerp(target_pos, clampf(delta * 8.0, 0.0, 1.0))
			cam.zoom = cam.zoom.lerp(Vector2(cam_zoom, cam_zoom), clampf(delta * 10.0, 0.0, 1.0))
		else:
			_click_target_xz = Vector2.INF
			_timing_action.clear()
			sim.is_moving = false
		if _cam_shake > 0.05:
			cam.offset = Vector2(randf_range(-_cam_shake, _cam_shake), randf_range(-_cam_shake * 0.75, _cam_shake * 0.75))
			_cam_shake = maxf(0.0, _cam_shake - delta * 18.0)
		else:
			cam.offset = Vector2.ZERO
			_cam_shake = 0.0
		if sim.end_state != _last_end_state:
			_last_end_state = sim.end_state
			if sim.end_state in ["EscapedVictory", "RaftVoyageVictory", "RadioRescueVictory", "HarborLordVictory"] or sim.end_state.begins_with("Ending"):
				SaveManager.record_ending(sim.end_state, sim.day, hud.save_dir_override)

	terrain_view.show_flood_ring = build_mode
	_sync_all_entities()
	if build_mode and not hud.is_any_modal_open():
		ghost_xz = TerrainData.screen_world_to_xz_elevated(get_global_mouse_position())
	var ghost_check: Dictionary = sim.can_place_building(build_type, ghost_xz) if build_mode else {}
	if build_mode:
		_ghost_prop.visible = true
		_ghost_prop.data = {"id": -1, "type": build_type, "is_lit": true}
		_ghost_prop.position = TerrainData.world_to_25d(ghost_xz.x, TerrainData.sample_height(ghost_xz.x, ghost_xz.y), ghost_xz.y)
		if not ghost_check.get("ok", false):
			_ghost_prop.ghost_color = Color("#f23b3b")
		elif ghost_check.get("warn", false):
			_ghost_prop.ghost_color = Color("#f5b824")
		else:
			_ghost_prop.ghost_color = Color("#3bf274")
	else:
		_ghost_prop.visible = false

	var prompt: Dictionary = sim.get_nearest_prompt()
	var hud_clean: bool = (not hud.is_title_visible() and not hud.photo_mode)
	fx_layer.current_prompt = prompt if (hud_clean and not demolish_mode and _timing_action.is_empty()) else {}
	fx_layer.timing_state = _timing_action if hud_clean else {}
	fx_layer.objective_target = sim.get_objective_target() if (hud_clean and not hud.is_any_modal_open()) else {}
	fx_layer.build_mode = build_mode
	fx_layer.demolish_mode = demolish_mode
	if hud_clean and not build_mode and not demolish_mode and not hud.is_any_modal_open() and not hud.is_point_over_hud(hud.get_global_mouse_position()):
		var h_xz: Vector2 = TerrainData.screen_world_to_xz_elevated(get_global_mouse_position())
		if _has_interactable_near(h_xz):
			var hy_h: float = maxf(TerrainData.sample_height(h_xz.x, h_xz.y), sim.tide_height)
			fx_layer.hover_pos = TerrainData.world_to_25d(h_xz.x, hy_h, h_xz.y)
		else:
			fx_layer.hover_pos = Vector2.INF
	else:
		fx_layer.hover_pos = Vector2.INF
	if demolish_mode and not hud.is_any_modal_open() and not hud.is_title_visible():
		var hover_xz: Vector2 = TerrainData.screen_world_to_xz_elevated(get_global_mouse_position())
		var tb: Dictionary = sim.find_building_at(hover_xz, 3.0)
		fx_layer.demolish_target_pos = TerrainData.world_to_25d(float(tb["x"]), float(tb["y"]), float(tb["z"])) if not tb.is_empty() else Vector2.INF
	else:
		fx_layer.demolish_target_pos = Vector2.INF
	if audio_synth != null:
		audio_synth.update_context(sim, hud.is_title_visible(), hud._story_modal.visible or hud._end_modal.visible, delta)
		var tm: Dictionary = audio_synth.get_current_track_meta()
		var cur_tid: String = audio_synth.current_track_id
		if not _last_bgm_id.is_empty() and cur_tid != _last_bgm_id and not _capture_running and not hud.is_title_visible():
			hud.show_track_whisper(String(tm["title"]), String(tm["sub"]))
		_last_bgm_id = cur_tid
		hud.set_audio_state(String(tm["title"]), String(tm["sub"]), audio_synth.bgm_volume, audio_synth.ambient_volume, audio_synth.sfx_volume, audio_synth.is_muted)
		if not _capture_running and not audio_synth.is_muted and not hud.is_title_visible():
			if sim.near_wind_chime():
				_chime_timer -= delta
				if _chime_timer <= 0.0:
					_chime_timer = randf_range(8.5, 13.5)
					audio_synth.play_sfx("wind_chime_soft")
			if sim.weather == "Sunny" and not sim.is_night():
				_gull_timer -= delta
				if _gull_timer <= 0.0:
					_gull_timer = randf_range(16.0, 24.0)
					audio_synth.play_sfx("seagull")
	hud.refresh_hud(audio_synth.is_muted, build_mode, build_type, ghost_check, prompt, timelapse_active, demolish_mode)


func _process_player_movement(delta: float) -> void:
	_fog_warn_cd = maxf(0.0, _fog_warn_cd - delta)
	var ix: float = 0.0
	var iz: float = 0.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		iz += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		iz -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		ix += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		ix -= 1.0

	var dir: Vector2 = Vector2.ZERO
	if ix != 0.0 or iz != 0.0:
		_click_target_xz = Vector2.INF
		_auto_interact_on_arrive = false
		if not _timing_action.is_empty():
			_timing_action.clear()
		dir = Vector2(ix, iz).normalized()
	elif _click_target_xz != Vector2.INF:
		var diff: Vector2 = _click_target_xz - sim.player_pos
		var stop_r: float = 2.6 if _auto_interact_on_arrive else 0.45
		if diff.length() < stop_r:
			_click_target_xz = Vector2.INF
			if _auto_interact_on_arrive:
				_auto_interact_on_arrive = false
				_trigger_interact()
		else:
			dir = diff.normalized()

	var sprinting: bool = (dir.length_squared() > 0.0001) and Input.is_key_pressed(KEY_SHIFT)
	var res: Dictionary = sim.move_player(dir, delta, sprinting)
	if not bool(res.get("moved", false)):
		_click_target_xz = Vector2.INF
		if bool(res.get("blocked_fog", false)) and _fog_warn_cd <= 0.0:
			_fog_warn_cd = 1.8
			sim.set_toast(String(res.get("fog_msg", "")), true)
			if audio_synth != null:
				audio_synth.play_sfx("warn")
		return

	if sim.in_raft:
		_step_timer += delta
		if _step_timer >= 0.22:
			_step_timer = 0.0
			_oar_count += 1
			fx_layer.spawn_wake_ripple(sim.player_pos.x, sim.player_pos.y)
			if _oar_count % 2 == 0 and audio_synth != null:
				audio_synth.play_sfx("oar")
	else:
		var in_w: bool = bool(res.get("in_water", false))
		_step_timer += delta
		if _step_timer >= (0.22 if sprinting else 0.34):
			_step_timer = 0.0
			fx_layer.spawn_step_ripple(sim.player_pos.x, sim.player_pos.y, in_w)
			if audio_synth != null:
				audio_synth.play_sfx("step_water" if in_w else "step_sand")


func _sync_all_entities() -> void:
	for n in sim.nodes:
		var nid: int = int(n["id"])
		var prop: WorldPropNode
		if not _node_props.has(nid):
			prop = _make_prop("node", n)
			prop.position = TerrainData.world_to_25d(float(n["x"]), float(n["y"]), float(n["z"]))
			_node_props[nid] = prop
		else:
			prop = _node_props[nid]
			prop.data = n
		prop.visible = (int(n["ch"]) > 0) or (n["kind"] == "PalmTree")

	var alive_drift: Dictionary = {}
	for d in sim.drift_items:
		var did: int = int(d["id"])
		alive_drift[did] = true
		var prop: WorldPropNode
		if not _drift_props.has(did):
			prop = _make_prop("drift", d)
			_drift_props[did] = prop
		else:
			prop = _drift_props[did]
			prop.data = d
		var gy: float = TerrainData.sample_height(float(d["x"]), float(d["z"]))
		var floating: bool = not (bool(d["landed"]) and gy > sim.tide_height)
		var bob: float = sin(_anim_time * 2.5 + float(d["seed"])) * 0.14 if floating else 0.0
		prop.position = TerrainData.world_to_25d(float(d["x"]), maxf(gy, sim.tide_height) + bob, float(d["z"]))
	for did in _drift_props.keys():
		if not alive_drift.has(did):
			_drift_props[did].queue_free()
			_drift_props.erase(did)

	for c in sim.crabs:
		var cid: int = int(c["id"])
		var prop: WorldPropNode
		if not _crab_props.has(cid):
			prop = _make_prop("crab", c)
			_crab_props[cid] = prop
		else:
			prop = _crab_props[cid]
			prop.data = c
		var cy: float = TerrainData.sample_height(float(c["x"]), float(c["z"]))
		prop.visible = bool(c["alive"]) and cy >= sim.tide_height - 0.15
		prop.position = TerrainData.world_to_25d(float(c["x"]), maxf(cy, sim.tide_height), float(c["z"]))

	for f in sim.fish_schools:
		var fid: int = int(f["id"])
		var prop: WorldPropNode
		if not _fish_props.has(fid):
			prop = _make_prop("fish", f)
			prop.z_index = -1
			_fish_props[fid] = prop
		else:
			prop = _fish_props[fid]
			prop.data = f
		prop.visible = bool(f["alive"])
		prop.position = TerrainData.world_to_25d(float(f["x"]), sim.tide_height - 0.05, float(f["z"]))

	var alive_b: Dictionary = {}
	for b in sim.buildings:
		var bid: int = int(b["id"])
		alive_b[bid] = true
		var prop: WorldPropNode
		if not _building_props.has(bid):
			prop = _make_prop("building", b)
			if b["type"] == "WoodenPier":
				prop.z_index = -1
			_building_props[bid] = prop
		else:
			prop = _building_props[bid]
			prop.data = b
		prop.position = TerrainData.world_to_25d(float(b["x"]), float(b["y"]), float(b["z"]))
	for bid in _building_props.keys():
		if not alive_b.has(bid):
			_building_props[bid].queue_free()
			_building_props.erase(bid)

	# Sync dynamic maritime event prop
	if not sim.active_event.is_empty():
		var ex: float = float(sim.active_event["x"])
		var ez: float = float(sim.active_event["z"])
		var ey: float = maxf(TerrainData.sample_height(ex, ez), sim.tide_height)
		_event_prop.visible = true
		_event_prop.position = TerrainData.world_to_25d(ex, ey, ez)
	else:
		_event_prop.visible = false

	var py: float = sim.tide_height if sim.in_raft else maxf(TerrainData.sample_height(sim.player_pos.x, sim.player_pos.y), sim.tide_height - 0.45)
	if not sim.in_raft and sim.is_on_wooden_pier(sim.player_pos):
		py = maxf(py, sim.tide_height + 0.18)
	_player_prop.position = TerrainData.world_to_25d(sim.player_pos.x, py, sim.player_pos.y)

	# Sync orange island cat「阿橘」
	if _cat_prop != null and not sim.cat_state.is_empty():
		var cx: float = float(sim.cat_state.get("x", 16.5))
		var cz: float = float(sim.cat_state.get("z", -16.0))
		var cy: float = maxf(TerrainData.sample_height(cx, cz), sim.tide_height)
		_cat_prop.data = sim.cat_state
		_cat_prop.position = TerrainData.world_to_25d(cx, cy, cz)

	# Sync 6 glowing Tide Echo memory spots
	var alive_e: Dictionary = {}
	for e in sim.tide_echoes:
		var eid: String = String(e["id"])
		if bool(e.get("found", false)):
			continue
		alive_e[eid] = true
		var eprop: WorldPropNode
		if not _echo_props.has(eid):
			eprop = _make_prop("echo", e)
			_echo_props[eid] = eprop
		else:
			eprop = _echo_props[eid]
			eprop.data = e
		var ekey: String = "echo:" + eid
		if not _static_y_cache.has(ekey):
			_static_y_cache[ekey] = TerrainData.sample_height(float(e["x"]), float(e["z"]))
		var ey: float = maxf(float(_static_y_cache[ekey]), sim.tide_height)
		eprop.position = TerrainData.world_to_25d(float(e["x"]), ey, float(e["z"]))
	for eid in _echo_props.keys():
		if not alive_e.has(eid):
			_echo_props[eid].queue_free()
			_echo_props.erase(eid)

	# Sync M1 merchant ship, M3 allied patrol sloop, 16 intertidal forage pools, and 10 offshore fishing grounds
	if _merchant_prop != null:
		_merchant_prop.position = TerrainData.world_to_25d(TerrainData.MERCHANT_POS.x, sim.tide_height, TerrainData.MERCHANT_POS.y)
	if _patrol_prop != null:
		if sim.has_patrol_boat():
			var pp_b: Vector2 = sim.get_patrol_boat_pos()
			_patrol_prop.visible = true
			_patrol_prop.data["flip"] = (-sin(sim.patrol_angle) < 0.0)
			_patrol_prop.position = TerrainData.world_to_25d(pp_b.x, sim.tide_height, pp_b.y)
		else:
			_patrol_prop.visible = false

	var alive_fr: Dictionary = {}
	for fs in sim.forage_spots:
		var fid_s: int = int(fs["id"])
		alive_fr[fid_s] = true
		var fr_prop: WorldPropNode
		if not _forage_props.has(fid_s):
			fr_prop = _make_prop("forage", fs)
			fr_prop.z_index = -1
			_forage_props[fid_s] = fr_prop
		else:
			fr_prop = _forage_props[fid_s]
			fr_prop.data = fs
		fr_prop.visible = sim.is_forage_spot_exposed(fs)
		var fbase_y: float = float(fs.get("y", -999.0))
		if fbase_y < -900.0:
			fbase_y = TerrainData.sample_height(float(fs["x"]), float(fs["z"]))
			fs["y"] = fbase_y
		var fy: float = maxf(fbase_y, sim.tide_height)
		fr_prop.position = TerrainData.world_to_25d(float(fs["x"]), fy, float(fs["z"]))
	for fid_s in _forage_props.keys():
		if not alive_fr.has(fid_s):
			_forage_props[fid_s].queue_free()
			_forage_props.erase(fid_s)

	var alive_pit: Dictionary = {}
	for pit in sim.tidal_pits:
		var pit_id: int = int(pit["id"])
		alive_pit[pit_id] = true
		var p_prop: WorldPropNode
		if not _pit_props.has(pit_id):
			p_prop = _make_prop("tidal_pit", pit)
			p_prop.z_index = -1
			_pit_props[pit_id] = p_prop
		else:
			p_prop = _pit_props[pit_id]
			p_prop.data = pit
		p_prop.visible = sim.is_sector_unlocked(String(pit.get("sector", "home_bay")))
		var pbase_y: float = float(pit.get("y", TerrainData.sample_height(float(pit["x"]), float(pit["z"]))))
		p_prop.position = TerrainData.world_to_25d(float(pit["x"]), maxf(pbase_y, sim.tide_height - 0.12), float(pit["z"]))
	for pit_id in _pit_props.keys():
		if not alive_pit.has(pit_id):
			_pit_props[pit_id].queue_free()
			_pit_props.erase(pit_id)

	var alive_fg: Dictionary = {}
	for fg in sim.fishing_spots:
		var fg_id: int = int(fg["id"])
		alive_fg[fg_id] = true
		var fg_prop: WorldPropNode
		if not _fishing_props.has(fg_id):
			fg_prop = _make_prop("fishing_spot", fg)
			fg_prop.z_index = -1
			_fishing_props[fg_id] = fg_prop
		else:
			fg_prop = _fishing_props[fg_id]
			fg_prop.data = fg
		fg_prop.visible = bool(fg.get("alive", true))
		fg_prop.position = TerrainData.world_to_25d(float(fg["x"]), sim.tide_height - 0.04, float(fg["z"]))
	for fg_id in _fishing_props.keys():
		if not alive_fg.has(fg_id):
			_fishing_props[fg_id].queue_free()
			_fishing_props.erase(fg_id)

	var alive_vx: Dictionary = {}
	for vx in sim.vortex_spots:
		var vid_vx: String = String(vx["id"])
		alive_vx[vid_vx] = true
		var vx_prop: WorldPropNode
		if not _vortex_props.has(vid_vx):
			vx_prop = _make_prop("deep_vortex", vx)
			vx_prop.z_index = -1
			_vortex_props[vid_vx] = vx_prop
		else:
			vx_prop = _vortex_props[vid_vx]
			vx_prop.data = vx
		vx_prop.visible = bool(vx.get("ready", true))
		vx_prop.position = TerrainData.world_to_25d(float(vx["x"]), sim.tide_height - 0.06, float(vx["z"]))
	for vid_vx in _vortex_props.keys():
		if not alive_vx.has(vid_vx):
			_vortex_props[vid_vx].queue_free()
			_vortex_props.erase(vid_vx)

	# Sync M2 recruited crew NPCs around camp & 4 outer island outpost flags
	var alive_crew: Dictionary = {}
	for ci in range(ItemDatabase.CREW_ROSTER.size()):
		var cdef: Dictionary = ItemDatabase.CREW_ROSTER[ci]
		var cid: String = String(cdef["id"])
		if not bool(sim.crew_members.get(cid, false)):
			continue
		alive_crew[cid] = true
		var cp: Vector2 = IslandSimulation.CREW_CAMP_SPOTS[ci % IslandSimulation.CREW_CAMP_SPOTS.size()]
		var cprop: WorldPropNode
		if not _crew_props.has(cid):
			cprop = _make_prop("crew_npc", {"id": cid, "sprite": cdef["sprite"], "seed": float(ci) * 1.7, "flip": ci % 2 == 1, "x": cp.x, "z": cp.y})
			_crew_props[cid] = cprop
		else:
			cprop = _crew_props[cid]
			cprop.data["x"] = cp.x
			cprop.data["z"] = cp.y
		var ckey: String = "crew:" + cid
		if not _static_y_cache.has(ckey):
			_static_y_cache[ckey] = TerrainData.sample_height(cp.x, cp.y)
		var cy_c: float = maxf(float(_static_y_cache[ckey]), sim.tide_height)
		cprop.position = TerrainData.world_to_25d(cp.x, cy_c, cp.y)
	for cid in _crew_props.keys():
		if not alive_crew.has(cid):
			_crew_props[cid].queue_free()
			_crew_props.erase(cid)

	for op in ItemDatabase.OUTPOSTS:
		var oid: String = String(op["id"])
		var oprop: WorldPropNode
		if not _outpost_props.has(oid):
			oprop = _make_prop("outpost", op)
			_outpost_props[oid] = oprop
		else:
			oprop = _outpost_props[oid]
			oprop.data = op
		var ox: float = float(op["x"])
		var oz: float = float(op["z"])
		var okey: String = "op:" + oid
		if not _static_y_cache.has(okey):
			_static_y_cache[okey] = TerrainData.sample_height(ox, oz)
		var oy: float = maxf(float(_static_y_cache[okey]), sim.tide_height)
		oprop.position = TerrainData.world_to_25d(ox, oy, oz)

	# Sync dynamic bubbling beach sand-spouts & cat-sniffed buried treasure
	var alive_sp: Dictionary = {}
	for sp in sim.sand_spouts:
		var spid: int = int(sp["id"])
		alive_sp[spid] = true
		var sprop: WorldPropNode
		if not _spout_props.has(spid):
			sprop = _make_prop("sand_spout", sp)
			sprop.z_index = -1
			_spout_props[spid] = sprop
		else:
			sprop = _spout_props[spid]
			sprop.data = sp
		var spy: float = TerrainData.sample_height(float(sp["x"]), float(sp["z"]))
		sprop.visible = spy >= sim.tide_height - 0.12
		sprop.position = TerrainData.world_to_25d(float(sp["x"]), maxf(spy, sim.tide_height), float(sp["z"]))
	for spid in _spout_props.keys():
		if not alive_sp.has(spid):
			_spout_props[spid].queue_free()
			_spout_props.erase(spid)

	if _treasure_prop != null:
		if not sim.buried_treasure.is_empty():
			var btx: float = float(sim.buried_treasure["x"])
			var btz: float = float(sim.buried_treasure["z"])
			var bty: float = TerrainData.sample_height(btx, btz)
			_treasure_prop.data = sim.buried_treasure
			_treasure_prop.visible = true
			_treasure_prop.position = TerrainData.world_to_25d(btx, maxf(bty, sim.tide_height), btz)
		else:
			_treasure_prop.visible = false

	if _hot_spring_prop != null:
		_hot_spring_prop.visible = sim.is_sector_unlocked("spring_isle")

	for vdef in VillagerDatabase.VILLAGERS:
		var vid_s: String = String(vdef["id"])
		var vs_s: Dictionary = sim.villagers.get(vid_s, {})
		var vprop: WorldPropNode
		if not _villager_props.has(vid_s):
			vprop = _make_prop("villager", {"id": vid_s})
			_villager_props[vid_s] = vprop
		else:
			vprop = _villager_props[vid_s]
		var unlocked_v: bool = sim.is_sector_unlocked(String(vdef["sector"])) and not vs_s.is_empty()
		vprop.visible = unlocked_v
		if unlocked_v:
			var vx: float = float(vs_s["x"])
			var vz: float = float(vs_s["z"])
			var vy: float = maxf(TerrainData.sample_height(vx, vz), sim.tide_height)
			vprop.position = TerrainData.world_to_25d(vx, vy, vz)

	var sg_ang: float = _anim_time * 0.42
	_seagull_prop.data["flip"] = (-sin(sg_ang) > 0.0)
	_seagull_prop.position = TerrainData.world_to_25d(cos(sg_ang) * 26.0, 0.2, sin(sg_ang) * 26.0)


func _wait_frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame


func _save_shot(filename: String) -> void:
	await _wait_frames(6)
	var img: Image = get_viewport().get_texture().get_image()
	var full_path: String = _capture_dir.path_join(filename)
	var err: int = img.save_png(full_path)
	print("CAPTURED ", full_path, " err=", err, " size=", img.get_width(), "x", img.get_height())


func _run_automated_capture() -> void:
	var demo_save_dir: String = "/tmp/castaway_v3_demo_saves"
	var da: DirAccess = DirAccess.open(demo_save_dir)
	if da != null:
		da.list_dir_begin()
		var fn: String = da.get_next()
		while not fn.is_empty():
			if not da.current_is_dir():
				da.remove(fn)
			fn = da.get_next()
		da.list_dir_end()
	hud.save_dir_override = demo_save_dir
	SaveManager.record_ending("EscapedVictory", 7, demo_save_dir)
	SaveManager.record_ending("RaftVoyageVictory", 7, demo_save_dir)
	SaveManager.record_ending("RadioRescueVictory", 7, demo_save_dir)

	sim.cozy_mode = true
	sim.day = 7
	sim.hour = 15.2
	sim.total_hours = 6.0 * 24.0 + 15.2
	sim.recalc_env()
	sim.gold = 680
	sim.boat_tier = 3
	sim.unlocked_sectors = {"home_bay": true, "east_reef": true, "spring_isle": true, "south_coral": true, "west_mist": true, "north_lighthouse": true}
	sim.crew_members = {"fisher_lang": true, "captain_lao": true, "carpenter_mu": true, "vanguard_yan": true}
	sim.outposts = {"east_reef": true, "south_coral": true, "west_mist": true, "north_lighthouse": true}
	sim.harbor_tribute_gold = 240
	sim.harbor_tribute_items = {"GoldenTuna": 1, "PearlOyster": 2, "SeaUrchin": 4}
	sim.seafood_caught = {"Clam": 6, "RawFish": 5, "RazorClam": 4, "BlueCrab": 5, "SeaBream": 3, "SeaUrchin": 4, "LuminousSquid": 2, "PearlOyster": 2, "GoldenTuna": 1}
	sim.completed_expeditions = 3
	sim.patrol_angle = -0.62
	sim.active_expedition = {
		"id": "deep_escort",
		"name": "远洋商船护航",
		"sprite": "fishing_sloop",
		"start_h": sim.total_hours - 6.0,
		"end_h": sim.total_hours,
		"duration_h": 6.0,
		"reward_gold": 165,
		"rewards": [["GoldenTuna", 1], ["SeaUrchin", 2], ["LuminousSquid", 2]],
		"ready": true,
	}
	sim.buildings.append({"id": 901, "type": "Campfire", "x": 13.2, "z": -14.2, "y": TerrainData.sample_height(13.2, -14.2), "dur": 100.0, "max_dur": 100.0, "is_lit": true, "fuel": 200.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 902, "type": "CrewBarracks", "x": 7.8, "z": -10.8, "y": TerrainData.sample_height(7.8, -10.8), "dur": 200.0, "max_dur": 200.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 903, "type": "SeafoodKitchen", "x": 17.8, "z": -13.0, "y": TerrainData.sample_height(17.8, -13.0), "dur": 150.0, "max_dur": 150.0, "is_lit": true, "fuel": 200.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 904, "type": "WatchTower", "x": 13.5, "z": -7.5, "y": TerrainData.sample_height(13.5, -7.5), "dur": 190.0, "max_dur": 190.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 905, "type": "FishMarketStall", "x": 24.4, "z": -18.2, "y": TerrainData.sample_height(24.4, -18.2), "dur": 160.0, "max_dur": 160.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 906, "type": "WoodenPier", "x": 28.6, "z": -23.0, "y": TerrainData.sample_height(28.6, -23.0), "dur": 160.0, "max_dur": 160.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 907, "type": "Raft", "x": 32.0, "z": -24.8, "y": TerrainData.sample_height(32.0, -24.8), "dur": 120.0, "max_dur": 120.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 908, "type": "CargoWarehouse", "x": 21.8, "z": -9.8, "y": TerrainData.sample_height(21.8, -9.8), "dur": 210.0, "max_dur": 210.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 909, "type": "ArchipelagoMonument", "x": 16.4, "z": -18.8, "y": TerrainData.sample_height(16.4, -18.8), "dur": 260.0, "max_dur": 260.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 910, "type": "FlowerArch", "x": 21.2, "z": -19.2, "y": TerrainData.sample_height(21.2, -19.2), "dur": 130.0, "max_dur": 130.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 911, "type": "ShellFountain", "x": 11.4, "z": -19.2, "y": TerrainData.sample_height(11.4, -19.2), "dur": 170.0, "max_dur": 170.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 912, "type": "HarborLantern", "x": 25.4, "z": -21.2, "y": TerrainData.sample_height(25.4, -21.2), "dur": 120.0, "max_dur": 120.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.buildings.append({"id": 913, "type": "HarborLantern", "x": 18.8, "z": -21.8, "y": TerrainData.sample_height(18.8, -21.8), "dur": 120.0, "max_dur": 120.0, "is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0})
	sim.cat_state["x"] = 19.6
	sim.cat_state["z"] = -15.8
	sim.cat_state["dir"] = PI
	sim.cat_state["napping"] = false
	sim.inventory = {
		"EchoConch": 1, "PalmHat": 1, "WilsonBall": 1, "TideRake": 1, "FishingNet": 1,
		"Plank": 8, "Stick": 8, "Flint": 6, "PalmFrond": 8, "Rope": 6, "Tarp": 3, "Clam": 6, "WildBerry": 4,
		"UniBowl": 1, "SeafoodFeast": 1, "BerryTea": 2, "FreshWaterBottle": 3
	}

	var reset_overlays: Callable = func() -> void:
		sim.toast_timer = 0.0
		sim.toast_message = ""
		sim.memory_whisper_timer = 0.0
		sim.memory_whisper_title = ""
		sim.memory_whisper_body = ""
		sim.biome_banner_timer = 0.0
		sim.biome_banner_text = ""
		sim.active_event = {}
		sim.end_state = "Playing"
		hud._track_toast_t = 0.0
		if hud._track_toast_pill != null:
			hud._track_toast_pill.visible = false
		hud.toggle_audio_popover(0)
		hud.close_all_modals()
		hud.set_photo_mode(false)
		fx_layer._bubbles.clear()
		fx_layer._popups.clear()
		fx_layer._particles.clear()
		fx_layer._ripples.clear()

	# Shot 0: Grand Decorated Harbor Town (Monument, Warehouse, Fountain, FlowerArch, Lanterns, Cruising Patrol Sloop!)
	reset_overlays.call()
	sim.player_pos = Vector2(15.4, -17.6)
	sim.facing_left = false
	cam.position = TerrainData.world_to_25d(20.5, 0.5, -16.8)
	cam.zoom = Vector2(0.80, 0.80)
	await _save_shot("godot_m3_0_grand_harbor_decor.png")

	# Shot 1: Build Modal showing category tabs, Demolish button, and M3 Harbor Decor & Monument Buildings
	reset_overlays.call()
	hud._build_tab = 0
	hud.toggle_modal("build")
	hud.refresh_build_menu()
	await _save_shot("godot_m3_1_build_menu_m3.png")

	# Shot 2: Fleet & Expeditions Modal — Tab 2 舰队派遣 + Prosperity ★★★★★ 群岛港主
	reset_overlays.call()
	hud._fleet_tab = 2
	hud.toggle_modal("fleet")
	hud.refresh_fleet()
	await _save_shot("godot_m3_2_fleet_expeditions_tab.png")

	# Shot 3: M3 Maritime Defense Event — 红蟹海盗袭扰 (raider_skiff + modal choices!)
	reset_overlays.call()
	sim.trigger_random_event("raider_skiff")
	sim.active_event["x"] = 37.5
	sim.active_event["z"] = -19.5
	sim.in_raft = true
	sim.player_pos = Vector2(34.5, -19.5)
	cam.position = TerrainData.world_to_25d(36.0, 0.2, -19.5)
	cam.zoom = Vector2(1.05, 1.05)
	hud.toggle_modal("event")
	hud.refresh_event_modal()
	await _save_shot("godot_m3_3_raider_skiff_event.png")

	# Shot 4: M3 Sunken Treasure Bell Event (sunken_bell) shimmering on coastal reef
	reset_overlays.call()
	sim.in_raft = true
	sim.trigger_random_event("sunken_bell")
	sim.active_event["x"] = 38.2
	sim.active_event["z"] = -14.5
	sim.player_pos = Vector2(35.6, -14.8)
	cam.position = TerrainData.world_to_25d(37.2, 0.2, -14.8)
	cam.zoom = Vector2(1.14, 1.14)
	await _save_shot("godot_m3_4_sunken_bell_treasure.png")

	# Shot 5: ShellFountain & FlowerArch + ArchipelagoMonument cozy harbor promenade
	reset_overlays.call()
	sim.in_raft = false
	sim.player_pos = Vector2(12.8, -19.0)
	sim.facing_left = true
	cam.position = TerrainData.world_to_25d(16.8, 0.4, -18.2)
	cam.zoom = Vector2(1.16, 1.16)
	await _save_shot("godot_m3_5_shell_fountain_arch.png")

	# Shot 6: Starlit Night Harbor illuminated by HarborLanterns, Monument, WatchTower, Warehouse & Campfire
	reset_overlays.call()
	sim.in_raft = false
	sim.hour = 21.8
	sim.total_hours = 6.0 * 24.0 + 21.8
	sim.star_tide_unlocked = true
	sim.recalc_env()
	sim.player_pos = Vector2(16.0, -16.8)
	cam.position = TerrainData.world_to_25d(19.5, 0.4, -17.0)
	cam.zoom = Vector2(0.84, 0.84)
	await _save_shot("godot_m3_6_starlit_lantern_harbor.png")

	# Shot 7: 4th Grand Ending Certificate — 渔港盛世 · 群岛港主 (4/4 endings unlocked!)
	reset_overlays.call()
	sim.hour = 16.8
	sim.total_hours = 6.0 * 24.0 + 16.8
	sim.recalc_env()
	sim.celebrate_harbor_lord()
	SaveManager.record_ending("HarborLordVictory", 7, demo_save_dir)
	hud._last_end_render_key = ""
	cam.position = TerrainData.world_to_25d(19.0, 0.5, -16.5)
	cam.zoom = Vector2(0.86, 0.86)
	await _save_shot("godot_m3_7_harbor_lord_ending.png")

	if is_instance_valid(audio_synth):
		audio_synth.shutdown()
	await _wait_frames(1)
	SpriteLibrary.clear_caches()
	UITheme.clear_caches()
	get_tree().quit(0)
