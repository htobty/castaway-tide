class_name SurvivalHUD
extends Control

signal speed_cycled
signal mute_toggled
signal hotbar_used(item_id: String)
signal echo_conch_requested
signal quick_sleep
signal craft_requested(recipe_id: String)
signal build_selected(btype: String)
signal cabin_room_selected(room_id: String)
signal event_choice_selected(choice_idx: int)
signal story_choice_selected(choice_idx: int)
signal cozy_mode_toggled(enabled: bool)
signal save_slot_requested(slot_id: int)
signal load_slot_requested(slot_id: int)
signal continue_game_requested
signal timelapse_requested
signal sandbox_requested
signal restart_requested
signal start_game_requested
signal audio_volumes_changed(bgm: float, amb: float, sfx: float)
signal story_replay_requested(chapter_num: int)
signal photo_mode_toggled(enabled: bool)
signal sell_item_requested(item_id: String, qty: int)
signal sell_all_raw_requested
signal buy_offer_requested(offer_id: String)
signal unlock_sector_requested(sector_id: String)
signal recruit_crew_requested(crew_id: String)
signal conquer_outpost_requested(outpost_id: String)
signal collect_tribute_requested
signal expedition_start_requested(exp_id: String)
signal expedition_claim_requested
signal demolish_mode_requested
signal recall_boat_requested
signal deliver_order_requested(order_id: String)
signal quick_sail_requested
signal fast_sail_sector_requested(sector_id: String)
signal villager_talk_requested(vid: String)
signal villager_gift_requested(vid: String, item_id: String)
signal villager_quest_requested(vid: String)
signal villager_service_requested(vid: String)
signal auction_open_requested
signal auction_tactic_requested(move_id: String)
signal auction_accept_requested
signal festival_claim_requested
signal hall_contribute_requested(hall_id: String, slot_idx: int)
signal shrine_prayer_requested(mode: String)
signal romance_brooch_requested(vid: String)
signal romance_propose_requested(vid: String)
signal wedding_hold_requested
signal decade_ending_requested
signal drama_trigger_requested(drama_id: String)
signal drama_choice_selected(choice_idx: int)

var sim: IslandSimulation
var font: Font
var font_serif_bold: Font
var font_serif_reg: Font
var font_num_bold: Font
var save_dir_override: String = SaveManager.DEFAULT_DIR
var animate_transitions: bool = true
var photo_mode: bool = false
var _updating_audio_ui: bool = false

var _vitals_widget: HudWidgets.VitalsBadgesWidget
var _clock_map_widget: HudWidgets.ClockTideMinimapWidget
var _tr_vbox: VBoxContainer
var _mini_btns: HBoxContainer
var _dock_panel: PanelContainer
var _speed_btn: Button
var _mute_btn: Button
var _sail_btn: Button
var _sail_btn_lbl: Label
var _sail_banner: PanelContainer
var _sail_banner_lbl: Label
var _last_sail_banner_key: String = ""
var _save_toast_pill: PanelContainer
var _save_toast_lbl: Label
var _save_toast_t: float = 0.0

var _audio_popover: PanelContainer
var _audio_track_lbl: Label
var _audio_sub_lbl: Label
var _bgm_slider: HSlider
var _amb_slider: HSlider
var _sfx_slider: HSlider
var _bgm_val_lbl: Label
var _amb_val_lbl: Label
var _sfx_val_lbl: Label
var _audio_mute_btn: Button
var _photo_hint_pill: PanelContainer
var _biome_banner: PanelContainer
var _biome_banner_title: Label
var _biome_banner_sub: Label
var _title_music_pill: PanelContainer
var _title_music_lbl: Label
var _toast_pill: PanelContainer
var _toast_lbl: Label
var _memory_card: PanelContainer
var _memory_title_lbl: Label
var _memory_body_lbl: Label
var _track_toast_pill: PanelContainer
var _track_toast_lbl: Label
var _track_toast_t: float = 0.0
var _last_end_render_key: String = ""
var _last_ribbon_key: String = ""
var _last_build_key: String = ""
var _last_toast_warn: int = -1

var _event_ribbon: PanelContainer
var _event_lbl: Label
var _build_pill: PanelContainer
var _build_lbl: Label

var _hotbar_slots: Array = []
var _dock_root: Control
var _hint_pill: PanelContainer
var _hint_elapsed: float = 0.0

var _inv_modal: ColorRect
var _bag_grid: GridContainer
var _recipe_grid: GridContainer

var _build_modal: ColorRect
var _build_grid: GridContainer
var _build_tab: int = 0
var _build_tab_btns: Array = []

var _handbook_modal: ColorRect
var _handbook_box: VBoxContainer
var _handbook_tab: int = 0
var _hb_tab_codex_btn: Button
var _hb_tab_chart_btn: Button
var _hb_tab_story_btn: Button
var _hb_tab_album_btn: Button

var _merchant_modal: ColorRect
var _merchant_box: VBoxContainer
var _merchant_gold_lbl: Label
var _merchant_tab: int = 0
var _m_tab_sell_btn: Button
var _m_tab_shop_btn: Button
var _m_tab_chart_btn: Button

var _fleet_modal: ColorRect
var _fleet_box: VBoxContainer
var _fleet_power_lbl: Label
var _fleet_tab: int = 0
var _f_tab_crew_btn: Button
var _f_tab_outpost_btn: Button
var _f_tab_exp_btn: Button

var _cabin_modal: ColorRect
var _cabin_grid: GridContainer

var _event_modal: ColorRect
var _event_title_lbl: Label
var _event_icon_tr: TextureRect
var _event_desc_lbl: Label
var _event_choices_box: VBoxContainer

var _story_modal: ColorRect
var _story_title_lbl: Label
var _story_speaker_lbl: Label
var _story_portrait_tr: TextureRect
var _story_body_lbl: Label
var _story_choices_box: BoxContainer

var _villager_modal: ColorRect
var _v_portrait_tr: TextureRect
var _v_name_lbl: Label
var _v_title_lbl: Label
var _v_hearts_lbl: Label
var _v_dialogue_lbl: Label
var _v_quest_card: PanelContainer
var _v_quest_lbl: Label
var _v_actions_box: HBoxContainer
var _v_gift_scroll: ScrollContainer
var _v_gift_grid: GridContainer
var _v_gift_open: bool = false
var _v_current_id: String = ""
var _v_custom_dialogue: String = ""

var _villagers_modal: ColorRect
var _villagers_grid: GridContainer

var _auction_modal: ColorRect
var _auc_item_tr: TextureRect
var _auc_item_lbl: Label
var _auc_price_lbl: Label
var _auc_round_lbl: Label
var _auc_jin_lbl: Label
var _auc_haiwei_lbl: Label
var _auc_barrage_box: VBoxContainer
var _auc_moves_box: HBoxContainer
var _auc_accept_btn: Button

var _restoration_modal: ColorRect
var _daily_modal: ColorRect
var _daily_box: VBoxContainer
var _daily_title: Label
var _restoration_box: VBoxContainer
var _restoration_hdr_lbl: Label

var _save_modal: ColorRect
var _save_box: VBoxContainer

var _title_overlay: Control
var _title_cozy_btn: Button
var _title_surv_btn: Button
var _title_continue_btn: Button
var _title_new_btn: Button
var _title_endings_box: HBoxContainer

var _end_modal: Control
var _end_title: Label
var _end_closing_lbl: Label
var _end_stats: RichTextLabel
var _end_badges_box: HBoxContainer
var _btn_sandbox: Button

const HOTBAR_PRIORITY: Array = [
	"TunaSashimi", "PearlChowder", "SeafoodFeast", "UniBowl", "GrilledCrab",
	"BerryTea", "CoconutSoup",
	"CannedFood", "FreshWaterBottle", "Coconut", "CookedFish", "DriedFish",
	"WildBerry", "Bandage", "Herb", "Clam", "RawFish",
	"IronHarpoon", "StoneSpear", "FireDrill", "FlarePart", "BrassCompass", "RadioModule"
]


func setup(simulation: IslandSimulation) -> void:
	sim = simulation
	anchor_right = 1.0
	anchor_bottom = 1.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_init_font()
	_build_ui()


func _init_font() -> void:
	font_serif_bold = UITheme.get_serif_bold()
	font_serif_reg = UITheme.get_serif_reg()
	font_num_bold = UITheme.get_num_bold()
	font = font_serif_bold
	var theme_obj: Theme = Theme.new()
	theme_obj.default_font = font_serif_bold
	theme_obj.default_font_size = 13
	theme = theme_obj


func _process(delta: float) -> void:
	if _save_toast_t > 0.0:
		_save_toast_t = maxf(0.0, _save_toast_t - delta)
		if _save_toast_pill != null:
			_save_toast_pill.visible = _save_toast_t > 0.0
			_save_toast_pill.modulate.a = clampf(_save_toast_t / 0.8, 0.0, 1.0)
	if _hint_pill != null and sim != null:
		var show_h: bool = (not is_title_visible()) and (not is_any_modal_open()) and (not photo_mode) and sim.end_state == "Playing" and sim.day == 1 and _hint_elapsed < 35.0
		var done_basic: bool = sim.walk_dist > 4.0 and (sim.pits_cleared > 0 or int(sim.stats.get("harvested", 0)) > 0 or int(sim.stats.get("drift", 0)) > 0)
		if show_h and not done_basic:
			_hint_elapsed += delta
			_hint_pill.visible = true
			_hint_pill.modulate.a = clampf((35.0 - _hint_elapsed) / 2.5, 0.0, 1.0)
		else:
			_hint_pill.visible = false
	if _track_toast_t > 0.0:
		_track_toast_t = maxf(0.0, _track_toast_t - delta)
		if _track_toast_pill != null:
			var hide_now: bool = is_title_visible() or photo_mode or (_end_modal != null and _end_modal.visible)
			_track_toast_pill.visible = (_track_toast_t > 0.0) and not hide_now
			_track_toast_pill.modulate.a = clampf(_track_toast_t / 0.7, 0.0, 1.0)


func show_save_indicator(txt: String = "✓ 已存档") -> void:
	if _save_toast_lbl != null and _save_toast_pill != null:
		_save_toast_lbl.text = txt
		_save_toast_pill.visible = true
		_save_toast_pill.modulate.a = 1.0
		_save_toast_t = 2.4


func show_track_whisper(track_title: String, track_sub: String) -> void:
	if _track_toast_lbl == null or _track_toast_pill == null:
		return
	_track_toast_lbl.text = "♪ 切换配乐 · %s · %s" % [track_title, track_sub]
	_track_toast_t = 3.2
	_track_toast_pill.modulate.a = 1.0
	_track_toast_pill.visible = not is_title_visible() and not photo_mode


func _make_button(text: String, variant: String, cb: Callable, min_size: Vector2 = Vector2.ZERO, font_sz: int = 13, px: float = 14.0, py: float = 6.0) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	UITheme.style_button(btn, variant, font_sz, px, py)
	if min_size != Vector2.ZERO:
		btn.custom_minimum_size = min_size
	btn.pressed.connect(cb)
	return btn


func _make_card_button(kind: String, min_size: Vector2, cb: Callable) -> Button:
	var btn: Button = Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = min_size
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var norm: StyleBoxFlat = UITheme.parchment_card(kind, 12.0, 8.0)
	var hov: StyleBoxFlat = norm.duplicate()
	hov.bg_color = norm.bg_color.lightened(0.05)
	hov.border_color = UITheme.ACCENT_TEAL if kind == "normal" else norm.border_color.darkened(0.12)
	var prs: StyleBoxFlat = norm.duplicate()
	prs.bg_color = norm.bg_color.darkened(0.04)
	btn.add_theme_stylebox_override("normal", norm)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", prs)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.pressed.connect(cb)
	return btn


func _build_ui() -> void:
	# 1. Top-Left Frosted-Ivory Watercolor Ring Vitals + Botanical Milestone Card
	_vitals_widget = HudWidgets.VitalsBadgesWidget.new()
	_vitals_widget.sim = sim
	_vitals_widget.font = font_serif_bold
	_vitals_widget.serif_font = font_serif_bold
	_vitals_widget.num_font = font_num_bold
	_vitals_widget.position = Vector2(16, 14)
	add_child(_vitals_widget)

	# 2. Top-Right Frosted-Ivory Time/Tide Card + Bright Watercolor Sea Chart + Utility Pills
	_tr_vbox = VBoxContainer.new()
	_tr_vbox.anchor_left = 1.0
	_tr_vbox.anchor_right = 1.0
	_tr_vbox.offset_left = -336.0
	_tr_vbox.offset_right = -16.0
	_tr_vbox.offset_top = 14.0
	_tr_vbox.offset_bottom = 224.0
	_tr_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tr_vbox.add_theme_constant_override("separation", 6)
	add_child(_tr_vbox)

	_clock_map_widget = HudWidgets.ClockTideMinimapWidget.new()
	_clock_map_widget.sim = sim
	_clock_map_widget.font = font_serif_bold
	_clock_map_widget.serif_font = font_serif_bold
	_clock_map_widget.num_font = font_num_bold
	_clock_map_widget.size_flags_horizontal = Control.SIZE_SHRINK_END
	_clock_map_widget.bake_minimap()
	_clock_map_widget.chart_clicked.connect(func() -> void: toggle_modal("chart"))
	_tr_vbox.add_child(_clock_map_widget)

	_mini_btns = HBoxContainer.new()
	_mini_btns.alignment = BoxContainer.ALIGNMENT_END
	_mini_btns.add_theme_constant_override("separation", 4)
	_speed_btn = _make_button("1x", "pill", func() -> void: speed_cycled.emit(), Vector2(34, 28), 11, 5, 3)
	_speed_btn.add_theme_font_override("font", font_num_bold)
	_speed_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_mute_btn = _make_button("♪", "pill", func() -> void: toggle_audio_popover(), Vector2(28, 28), 13, 4, 2)
	_mute_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	var rest_btn: Button = _make_button("复兴", "pill", func() -> void: toggle_modal("restoration"), Vector2(44, 28), 11, 6, 3)
	rest_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	var fleet_btn: Button = _make_button("舰队", "pill", func() -> void: toggle_modal("fleet"), Vector2(44, 28), 11, 6, 3)
	fleet_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	var villagers_btn: Button = _make_button("岛民", "pill", func() -> void: toggle_modal("villagers"), Vector2(44, 28), 11, 6, 3)
	villagers_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	var save_btn: Button = _make_button("存档", "pill", func() -> void: toggle_modal("save"), Vector2(44, 28), 11, 6, 3)
	save_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	var hb_btn: Button = _make_button("图鉴", "pill", func() -> void: toggle_modal("handbook"), Vector2(44, 28), 11, 6, 3)
	hb_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_mini_btns.add_child(_speed_btn)
	_mini_btns.add_child(_mute_btn)
	_mini_btns.add_child(rest_btn)
	_mini_btns.add_child(fleet_btn)
	_mini_btns.add_child(villagers_btn)
	_mini_btns.add_child(save_btn)
	_mini_btns.add_child(hb_btn)
	_tr_vbox.add_child(_mini_btns)

	var toast_row: HBoxContainer = HBoxContainer.new()
	toast_row.alignment = BoxContainer.ALIGNMENT_END
	toast_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_save_toast_pill = PanelContainer.new()
	_save_toast_pill.visible = false
	_save_toast_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_save_toast_pill.add_theme_stylebox_override("panel", UITheme.parchment_card("ready", 12, 4))
	_save_toast_lbl = Label.new()
	_save_toast_lbl.add_theme_font_override("font", font_serif_bold)
	_save_toast_lbl.add_theme_font_size_override("font_size", 13)
	_save_toast_lbl.add_theme_color_override("font_color", UITheme.INK_GOOD)
	_save_toast_pill.add_child(_save_toast_lbl)
	toast_row.add_child(_save_toast_pill)
	_tr_vbox.add_child(toast_row)

	# 3. Top-Center Airy Whisper Event Pill
	var tc_vbox: VBoxContainer = VBoxContainer.new()
	tc_vbox.anchor_left = 0.5
	tc_vbox.anchor_right = 0.5
	tc_vbox.offset_left = -310.0
	tc_vbox.offset_right = 310.0
	tc_vbox.offset_top = 16.0
	tc_vbox.offset_bottom = 136.0
	tc_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tc_vbox.add_theme_constant_override("separation", 6)
	add_child(tc_vbox)

	_event_ribbon = PanelContainer.new()
	_event_ribbon.visible = false
	_event_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_event_ribbon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_event_ribbon.add_theme_stylebox_override("panel", UITheme.ribbon_panel(Color.WHITE, 22, 7))
	_event_lbl = Label.new()
	_event_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_event_lbl.add_theme_font_override("font", font_serif_bold)
	_event_lbl.add_theme_font_size_override("font_size", 13)
	_event_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
	_event_ribbon.add_child(_event_lbl)
	tc_vbox.add_child(_event_ribbon)

	_sail_banner = PanelContainer.new()
	_sail_banner.visible = false
	_sail_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sail_banner.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sail_banner.add_theme_stylebox_override("panel", UITheme.parchment_card("teal", 18, 6))
	_sail_banner_lbl = Label.new()
	_sail_banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sail_banner_lbl.add_theme_font_override("font", font_serif_bold)
	_sail_banner_lbl.add_theme_font_size_override("font_size", 13)
	_sail_banner_lbl.add_theme_color_override("font_color", UITheme.INK_SEA)
	_sail_banner.add_child(_sail_banner_lbl)
	tc_vbox.add_child(_sail_banner)

	_build_pill = PanelContainer.new()
	_build_pill.visible = false
	_build_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_build_pill.add_theme_stylebox_override("panel", UITheme.parchment_card("gold", 16, 6))
	_build_lbl = Label.new()
	_build_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_lbl.add_theme_font_override("font", font_serif_bold)
	_build_lbl.add_theme_font_size_override("font_size", 13)
	_build_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
	_build_pill.add_child(_build_lbl)
	tc_vbox.add_child(_build_pill)

	# 4. Bottom-Center Frosted-Linen Hotbar Dock
	_dock_root = CenterContainer.new()
	_dock_root.anchor_left = 0.5
	_dock_root.anchor_right = 0.5
	_dock_root.anchor_top = 1.0
	_dock_root.anchor_bottom = 1.0
	_dock_root.offset_left = -420.0
	_dock_root.offset_right = 420.0
	_dock_root.offset_top = -78.0
	_dock_root.offset_bottom = -14.0
	_dock_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dock_root)

	_dock_panel = PanelContainer.new()
	_dock_panel.add_theme_stylebox_override("panel", UITheme.hotbar_dock())
	_dock_root.add_child(_dock_panel)

	# v5.1 First-30s onboarding control-hint pill above bottom hotbar
	var hint_wrap: CenterContainer = CenterContainer.new()
	hint_wrap.anchor_left = 0.5
	hint_wrap.anchor_right = 0.5
	hint_wrap.anchor_top = 1.0
	hint_wrap.anchor_bottom = 1.0
	hint_wrap.offset_left = -380.0
	hint_wrap.offset_right = 380.0
	hint_wrap.offset_top = -114.0
	hint_wrap.offset_bottom = -82.0
	hint_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint_wrap)
	_hint_pill = PanelContainer.new()
	_hint_pill.visible = false
	_hint_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_pill.add_theme_stylebox_override("panel", UITheme.parchment_card("gold", 16, 5))
	var hint_l: Label = Label.new()
	hint_l.text = "WASD / 点击移动  ·  E 互动盘坑  ·  V 出海  ·  Tab 背包  ·  H 图鉴"
	hint_l.add_theme_font_override("font", font_serif_bold)
	hint_l.add_theme_font_size_override("font_size", 13)
	hint_l.add_theme_color_override("font_color", UITheme.INK_DARK)
	_hint_pill.add_child(hint_l)
	hint_wrap.add_child(_hint_pill)

	var dock_hbox: HBoxContainer = HBoxContainer.new()
	dock_hbox.add_theme_constant_override("separation", 6)
	_dock_panel.add_child(dock_hbox)

	for idx in range(6):
		var slot_btn: Button = Button.new()
		slot_btn.focus_mode = Control.FOCUS_NONE
		slot_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		slot_btn.custom_minimum_size = Vector2(48, 48)
		slot_btn.add_theme_stylebox_override("normal", UITheme.wood_slot(false))
		slot_btn.add_theme_stylebox_override("hover", UITheme.wood_slot(true))
		slot_btn.add_theme_stylebox_override("pressed", UITheme.wood_slot(true))
		slot_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

		var icon_tr: TextureRect = TextureRect.new()
		icon_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_tr.position = Vector2(8, 8)
		icon_tr.size = Vector2(32, 32)
		icon_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(icon_tr)

		var k_lbl: Label = Label.new()
		k_lbl.text = str(idx + 1)
		k_lbl.position = Vector2(5, 2)
		k_lbl.add_theme_font_override("font", font_num_bold)
		k_lbl.add_theme_font_size_override("font_size", 10)
		k_lbl.add_theme_color_override("font_color", Color("#8A7C6A"))
		k_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(k_lbl)

		var cnt_lbl: Label = Label.new()
		cnt_lbl.position = Vector2(18, 31)
		cnt_lbl.size = Vector2(25, 14)
		cnt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		cnt_lbl.add_theme_font_override("font", font_num_bold)
		cnt_lbl.add_theme_font_size_override("font_size", 13)
		cnt_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
		cnt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(cnt_lbl)

		var slot_idx: int = idx
		slot_btn.pressed.connect(func() -> void: _on_hotbar_pressed(slot_idx))
		dock_hbox.add_child(slot_btn)
		_hotbar_slots.append({"btn": slot_btn, "tex": icon_tr, "cnt": cnt_lbl, "item_id": ""})

	var vsep_box: CenterContainer = CenterContainer.new()
	vsep_box.custom_minimum_size = Vector2(8, 38)
	var vsep: ColorRect = ColorRect.new()
	vsep.custom_minimum_size = Vector2(1, 32)
	vsep.color = Color(0.70, 0.62, 0.50, 0.40)
	vsep_box.add_child(vsep)
	dock_hbox.add_child(vsep_box)

	_sail_btn = _make_action_tile("出海", "V", SpriteLibrary.get_tex("raft_sailing"), func() -> void: quick_sail_requested.emit(), true)
	_sail_btn_lbl = _sail_btn.get_node("ShortLbl") as Label
	dock_hbox.add_child(_sail_btn)
	dock_hbox.add_child(_make_action_tile("海图", "G", SpriteLibrary.get_tex("item_compass"), func() -> void: toggle_modal("chart")))
	dock_hbox.add_child(_make_action_tile("岛民", "N", SpriteLibrary.get_tex("portrait_npc_mu"), func() -> void: toggle_modal("villagers")))
	dock_hbox.add_child(_make_action_tile("合成", "Tab", SpriteLibrary.get_tex("item_fire_drill"), func() -> void: toggle_modal("inventory")))
	dock_hbox.add_child(_make_action_tile("建造", "B", SpriteLibrary.get_tex("campfire"), func() -> void: toggle_modal("build")))

	# 5. All Cotton-Paper Notebooks, Storybook Dialogue, Postcard Ending & Editorial Title Screen
	_build_inventory_modal()
	_build_build_modal()
	_build_handbook_modal()
	_build_merchant_modal()
	_build_fleet_modal()
	_build_cabin_modal()
	_build_event_modal()
	_build_story_modal()
	_build_villager_modal()
	_build_villagers_modal()
	_build_auction_modal()
	_build_restoration_modal()
	_build_daily_modal()
	_build_save_modal()
	_build_end_modal()
	_build_title_overlay()
	_build_audio_popover()
	_build_photo_hint_pill()
	_build_biome_banner()
	_build_toast_and_memory_ui()


func _make_action_tile(short_lbl: String, key_str: String, tex: Texture2D, cb: Callable, accent_teal: bool = false) -> Button:
	var btn: Button = Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	btn.custom_minimum_size = Vector2(52, 48)
	btn.add_theme_stylebox_override("normal", UITheme.action_slot(false, accent_teal))
	btn.add_theme_stylebox_override("hover", UITheme.action_slot(true, accent_teal))
	btn.add_theme_stylebox_override("pressed", UITheme.action_slot(true, accent_teal))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.pressed.connect(cb)

	if tex != null:
		var tr: TextureRect = TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.position = Vector2(14, 5)
		tr.size = Vector2(24, 24)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(tr)

	var kl: Label = Label.new()
	kl.text = key_str
	kl.position = Vector2(4, 2)
	kl.add_theme_font_override("font", font_num_bold)
	kl.add_theme_font_size_override("font_size", 10)
	kl.add_theme_color_override("font_color", Color("#3C7E80") if accent_teal else Color("#8A7C6A"))
	kl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(kl)

	var sl: Label = Label.new()
	sl.name = "ShortLbl"
	sl.text = short_lbl
	sl.position = Vector2(0, 30)
	sl.size = Vector2(52, 15)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.add_theme_font_override("font", font_serif_bold)
	sl.add_theme_font_size_override("font_size", 11)
	sl.add_theme_color_override("font_color", Color("#235F62") if accent_teal else UITheme.INK_DARK)
	sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(sl)
	return btn


func _on_hotbar_pressed(idx: int) -> void:
	if idx < 0 or idx >= _hotbar_slots.size():
		return
	var iid: String = _hotbar_slots[idx]["item_id"]
	if not iid.is_empty():
		hotbar_used.emit(iid)


func trigger_hotbar_key(idx: int) -> void:
	_on_hotbar_pressed(idx)


func _create_modal_backdrop(title_text: String, card_w: int, card_h: int, header_icon: String = "") -> Dictionary:
	var bg: ColorRect = ColorRect.new()
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	bg.color = Color(0.10, 0.09, 0.07, 0.34)
	bg.visible = false
	bg.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			close_all_modals()
	)
	add_child(bg)

	var center: CenterContainer = CenterContainer.new()
	center.anchor_right = 1.0
	center.anchor_bottom = 1.0
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	bg.add_child(center)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(card_w, card_h)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", UITheme.journal_panel(34, 34, 26, 26))
	center.add_child(card)

	var root_v: VBoxContainer = VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	card.add_child(root_v)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	if not header_icon.is_empty():
		var htr: TextureRect = TextureRect.new()
		htr.texture = SpriteLibrary.get_tex(header_icon)
		htr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		htr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		htr.custom_minimum_size = Vector2(28, 28)
		htr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hdr.add_child(htr)

	var t_lbl: Label = Label.new()
	t_lbl.text = title_text
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t_lbl.add_theme_font_override("font", font_serif_bold)
	t_lbl.add_theme_font_size_override("font_size", 22)
	t_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
	hdr.add_child(t_lbl)
	hdr.add_child(UITheme.make_wax_close_button(func() -> void: close_all_modals()))
	root_v.add_child(hdr)
	root_v.add_child(UITheme.make_ornamental_divider())
	return {"backdrop": bg, "body": root_v, "title": t_lbl}


func _build_inventory_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("背包与手工制作", 916, 580, "item_fire_drill")
	_inv_modal = m["backdrop"]
	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 20)
	m["body"].add_child(hbox)

	var left_v: VBoxContainer = VBoxContainer.new()
	left_v.custom_minimum_size = Vector2(288, 0)
	left_v.add_theme_constant_override("separation", 8)
	hbox.add_child(left_v)

	var bag_hdr: Label = Label.new()
	bag_hdr.text = "随身行囊"
	bag_hdr.add_theme_font_override("font", font_serif_bold)
	bag_hdr.add_theme_font_size_override("font_size", 15)
	bag_hdr.add_theme_color_override("font_color", UITheme.INK_GOLD)
	left_v.add_child(bag_hdr)

	var bag_sc: ScrollContainer = ScrollContainer.new()
	bag_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_v.add_child(bag_sc)
	_bag_grid = GridContainer.new()
	_bag_grid.columns = 4
	_bag_grid.add_theme_constant_override("h_separation", 8)
	_bag_grid.add_theme_constant_override("v_separation", 8)
	bag_sc.add_child(_bag_grid)

	var vline: ColorRect = ColorRect.new()
	vline.custom_minimum_size = Vector2(1, 0)
	vline.color = Color(0.50, 0.36, 0.20, 0.35)
	hbox.add_child(vline)

	var right_v: VBoxContainer = VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 8)
	hbox.add_child(right_v)

	var rec_hdr: Label = Label.new()
	rec_hdr.text = "合成配方"
	rec_hdr.add_theme_font_override("font", font_serif_bold)
	rec_hdr.add_theme_font_size_override("font_size", 15)
	rec_hdr.add_theme_color_override("font_color", UITheme.INK_GOLD)
	right_v.add_child(rec_hdr)

	var rec_sc: ScrollContainer = ScrollContainer.new()
	rec_sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rec_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_child(rec_sc)
	_recipe_grid = GridContainer.new()
	_recipe_grid.columns = 2
	_recipe_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_recipe_grid.add_theme_constant_override("h_separation", 10)
	_recipe_grid.add_theme_constant_override("v_separation", 8)
	rec_sc.add_child(_recipe_grid)


func _build_build_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("营地与水上浮城建造图鉴", 844, 620, "floating_deck")
	_build_modal = m["backdrop"]
	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 6)
	_build_tab_btns.clear()
	var tab_defs: Array = ["全部", "水上浮城", "渔港经营", "装饰盛景", "生存航海"]
	for ti in range(tab_defs.size()):
		var t_idx: int = ti
		var tb: Button = _make_button(String(tab_defs[ti]), "teal" if ti == 0 else "wood", func() -> void:
			_build_tab = t_idx
			refresh_build_menu()
		, Vector2(88, 34), 12, 10, 4)
		top_bar.add_child(tb)
		_build_tab_btns.append(tb)
	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(sp)
	var demo_btn: Button = _make_button("拆除模式 [X]", "amber", func() -> void:
		close_all_modals()
		demolish_mode_requested.emit()
	, Vector2(122, 34), 12, 10, 4)
	top_bar.add_child(demo_btn)
	m["body"].add_child(top_bar)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m["body"].add_child(sc)
	_build_grid = GridContainer.new()
	_build_grid.columns = 2
	_build_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_build_grid.add_theme_constant_override("h_separation", 12)
	_build_grid.add_theme_constant_override("v_separation", 10)
	sc.add_child(_build_grid)


func _build_handbook_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("渔港图鉴、开拓海图与十年相册", 796, 676, "item_compass")
	_handbook_modal = m["backdrop"]
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	_hb_tab_codex_btn = _make_button("海产图鉴 (24)", "teal", func() -> void:
		_handbook_tab = 0
		refresh_handbook()
	, Vector2(132, 36), 12, 14, 5)
	_hb_tab_chart_btn = _make_button("海图拓荒", "wood", func() -> void:
		_handbook_tab = 1
		refresh_handbook()
	, Vector2(116, 36), 12, 14, 5)
	_hb_tab_story_btn = _make_button("二十章主线", "wood", func() -> void:
		_handbook_tab = 2
		refresh_handbook()
	, Vector2(124, 36), 12, 14, 5)
	_hb_tab_album_btn = _make_button("十年相册", "wood", func() -> void:
		_handbook_tab = 3
		refresh_handbook()
	, Vector2(116, 36), 12, 14, 5)
	tabs.add_child(_hb_tab_codex_btn)
	tabs.add_child(_hb_tab_chart_btn)
	tabs.add_child(_hb_tab_story_btn)
	tabs.add_child(_hb_tab_album_btn)
	m["body"].add_child(tabs)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m["body"].add_child(sc)
	_handbook_box = VBoxContainer.new()
	_handbook_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_handbook_box.add_theme_constant_override("separation", 5)
	sc.add_child(_handbook_box)

	var kb_bar: PanelContainer = PanelContainer.new()
	kb_bar.add_theme_stylebox_override("panel", UITheme.make_flat(Color("#EFE8D8"), UITheme.HAIRLINE, 1, 10, 12.0, 12.0, 6.0, 6.0))
	var kb_lbl: Label = Label.new()
	kb_lbl.text = "快捷键：WASD/点击移动 · E 互动 · V 出海/靠岸 · K 复兴殿堂 · N 岛民 · F 海螺 · G 海图 · L 舰队 · Tab 制作 · B 建造 · X 拆除 · R 休息 · H 图鉴 · M 静音 · F5 存档"
	kb_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kb_lbl.add_theme_font_override("font", font_serif_reg)
	kb_lbl.add_theme_font_size_override("font_size", 13)
	kb_lbl.add_theme_color_override("font_color", UITheme.INK_MUTED)
	kb_bar.add_child(kb_lbl)
	m["body"].add_child(kb_bar)


func _build_merchant_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("海鸥号商船 · 港口贸易", 860, 588, "merchant_ship")
	_merchant_modal = m["backdrop"]
	var top_row: HBoxContainer = HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	_m_tab_sell_btn = _make_button("卖海产", "teal", func() -> void:
		_merchant_tab = 0
		refresh_merchant()
	, Vector2(118, 36), 13, 18, 5)
	_m_tab_shop_btn = _make_button("装备与升船", "wood", func() -> void:
		_merchant_tab = 1
		refresh_merchant()
	, Vector2(142, 36), 13, 18, 5)
	_m_tab_chart_btn = _make_button("海图拓荒", "wood", func() -> void:
		_merchant_tab = 2
		refresh_merchant()
	, Vector2(124, 36), 13, 18, 5)
	top_row.add_child(_m_tab_sell_btn)
	top_row.add_child(_m_tab_shop_btn)
	top_row.add_child(_m_tab_chart_btn)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)

	var gold_pill: PanelContainer = PanelContainer.new()
	gold_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gold_pill.add_theme_stylebox_override("panel", UITheme.parchment_card("gold", 14, 5))
	_merchant_gold_lbl = Label.new()
	_merchant_gold_lbl.text = "持有：0 金"
	_merchant_gold_lbl.add_theme_font_override("font", font_num_bold)
	_merchant_gold_lbl.add_theme_font_size_override("font_size", 13)
	_merchant_gold_lbl.add_theme_color_override("font_color", Color("#7A5314"))
	gold_pill.add_child(_merchant_gold_lbl)
	top_row.add_child(gold_pill)
	m["body"].add_child(top_row)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m["body"].add_child(sc)
	_merchant_box = VBoxContainer.new()
	_merchant_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_merchant_box.add_theme_constant_override("separation", 8)
	sc.add_child(_merchant_box)


func _build_fleet_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("渔港舰队与群岛据点", 848, 592, "crew_barracks")
	_fleet_modal = m["backdrop"]
	var top_row: HBoxContainer = HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	_f_tab_crew_btn = _make_button("招募船员", "teal", func() -> void:
		_fleet_tab = 0
		refresh_fleet()
	, Vector2(118, 36), 13, 14, 5)
	_f_tab_outpost_btn = _make_button("征服据点", "wood", func() -> void:
		_fleet_tab = 1
		refresh_fleet()
	, Vector2(118, 36), 13, 14, 5)
	_f_tab_exp_btn = _make_button("舰队派遣", "wood", func() -> void:
		_fleet_tab = 2
		refresh_fleet()
	, Vector2(118, 36), 13, 14, 5)
	top_row.add_child(_f_tab_crew_btn)
	top_row.add_child(_f_tab_outpost_btn)
	top_row.add_child(_f_tab_exp_btn)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)

	var pwr_pill: PanelContainer = PanelContainer.new()
	pwr_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pwr_pill.add_theme_stylebox_override("panel", UITheme.parchment_card("gold", 14, 5))
	_fleet_power_lbl = Label.new()
	_fleet_power_lbl.text = "舰队战力：10   ·   持有：0 金"
	_fleet_power_lbl.add_theme_font_override("font", font_num_bold)
	_fleet_power_lbl.add_theme_font_size_override("font_size", 12)
	_fleet_power_lbl.add_theme_color_override("font_color", Color("#7A5314"))
	pwr_pill.add_child(_fleet_power_lbl)
	top_row.add_child(pwr_pill)
	m["body"].add_child(top_row)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m["body"].add_child(sc)
	_fleet_box = VBoxContainer.new()
	_fleet_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fleet_box.add_theme_constant_override("separation", 8)
	sc.add_child(_fleet_box)


func _build_cabin_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("沉船舱室探索", 760, 444, "shipwreck_crate")
	_cabin_modal = m["backdrop"]
	_cabin_grid = GridContainer.new()
	_cabin_grid.columns = 2
	_cabin_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cabin_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cabin_grid.add_theme_constant_override("h_separation", 14)
	_cabin_grid.add_theme_constant_override("v_separation", 14)
	m["body"].add_child(_cabin_grid)


func _build_event_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("海域奇遇", 576, 390, "item_compass")
	_event_modal = m["backdrop"]
	_event_title_lbl = m["title"]

	var top_h: HBoxContainer = HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 20)
	m["body"].add_child(top_h)

	var icon_frame: PanelContainer = PanelContainer.new()
	icon_frame.add_theme_stylebox_override("panel", UITheme.portrait_frame())
	_event_icon_tr = TextureRect.new()
	_event_icon_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_event_icon_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_event_icon_tr.custom_minimum_size = Vector2(102, 102)
	icon_frame.add_child(_event_icon_tr)
	top_h.add_child(icon_frame)

	_event_desc_lbl = Label.new()
	_event_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_event_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_event_desc_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_event_desc_lbl.add_theme_font_override("font", font_serif_reg)
	_event_desc_lbl.add_theme_font_size_override("font_size", 15)
	_event_desc_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
	_event_desc_lbl.add_theme_constant_override("line_spacing", 5)
	top_h.add_child(_event_desc_lbl)

	_event_choices_box = VBoxContainer.new()
	_event_choices_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_event_choices_box.alignment = BoxContainer.ALIGNMENT_END
	_event_choices_box.add_theme_constant_override("separation", 10)
	m["body"].add_child(_event_choices_box)


func _build_story_modal() -> void:
	_story_modal = ColorRect.new()
	_story_modal.anchor_right = 1.0
	_story_modal.anchor_bottom = 1.0
	_story_modal.color = Color(0.14, 0.12, 0.09, 0.18)
	_story_modal.visible = false
	add_child(_story_modal)

	var card: PanelContainer = PanelContainer.new()
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 1.0
	card.anchor_bottom = 1.0
	card.offset_left = -460.0
	card.offset_right = 460.0
	card.offset_top = -268.0
	card.offset_bottom = -26.0
	card.add_theme_stylebox_override("panel", UITheme.story_card_panel())
	_story_modal.add_child(card)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 24)
	card.add_child(hbox)

	var left_v: VBoxContainer = VBoxContainer.new()
	left_v.custom_minimum_size = Vector2(148, 0)
	left_v.alignment = BoxContainer.ALIGNMENT_CENTER
	left_v.add_theme_constant_override("separation", 8)
	hbox.add_child(left_v)

	var p_frame: PanelContainer = PanelContainer.new()
	p_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p_frame.add_theme_stylebox_override("panel", UITheme.portrait_frame())
	_story_portrait_tr = TextureRect.new()
	_story_portrait_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_story_portrait_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_story_portrait_tr.custom_minimum_size = Vector2(112, 112)
	p_frame.add_child(_story_portrait_tr)
	left_v.add_child(p_frame)

	var sp_pill: PanelContainer = PanelContainer.new()
	sp_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sp_pill.add_theme_stylebox_override("panel", UITheme.make_flat(Color("#EFE8D8"), Color("#DACDB5"), 1, 10, 10.0, 10.0, 3.0, 3.0))
	_story_speaker_lbl = Label.new()
	_story_speaker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story_speaker_lbl.add_theme_font_override("font", font_serif_bold)
	_story_speaker_lbl.add_theme_font_size_override("font_size", 13)
	_story_speaker_lbl.add_theme_color_override("font_color", UITheme.INK_SEA)
	sp_pill.add_child(_story_speaker_lbl)
	left_v.add_child(sp_pill)

	var right_v: VBoxContainer = VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 9)
	hbox.add_child(right_v)

	var hdr_h: HBoxContainer = HBoxContainer.new()
	_story_title_lbl = Label.new()
	_story_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_story_title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_story_title_lbl.add_theme_font_override("font", font_serif_bold)
	_story_title_lbl.add_theme_font_size_override("font_size", 15)
	_story_title_lbl.add_theme_color_override("font_color", UITheme.INK_SEA)
	hdr_h.add_child(_story_title_lbl)
	var cls_btn: Button = UITheme.make_wax_close_button(func() -> void: close_all_modals())
	cls_btn.custom_minimum_size = Vector2(30, 30)
	hdr_h.add_child(cls_btn)
	right_v.add_child(hdr_h)

	right_v.add_child(UITheme.make_ornamental_divider())

	_story_body_lbl = Label.new()
	_story_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_story_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_story_body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_story_body_lbl.add_theme_font_override("font", font_serif_reg)
	_story_body_lbl.add_theme_font_size_override("font_size", 15)
	_story_body_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
	_story_body_lbl.add_theme_constant_override("line_spacing", 7)
	right_v.add_child(_story_body_lbl)

	var ch_row: HBoxContainer = HBoxContainer.new()
	ch_row.add_theme_constant_override("separation", 12)
	right_v.add_child(ch_row)
	_story_choices_box = ch_row


func _build_villager_modal() -> void:
	_villager_modal = ColorRect.new()
	_villager_modal.anchor_right = 1.0
	_villager_modal.anchor_bottom = 1.0
	_villager_modal.color = Color(0.14, 0.12, 0.09, 0.22)
	_villager_modal.visible = false
	_villager_modal.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			close_all_modals()
	)
	add_child(_villager_modal)

	var card: PanelContainer = PanelContainer.new()
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 1.0
	card.anchor_bottom = 1.0
	card.offset_left = -460.0
	card.offset_right = 460.0
	card.offset_top = -384.0
	card.offset_bottom = -20.0
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", UITheme.story_card_panel())
	_villager_modal.add_child(card)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 22)
	card.add_child(hbox)

	var left_v: VBoxContainer = VBoxContainer.new()
	left_v.custom_minimum_size = Vector2(150, 0)
	left_v.alignment = BoxContainer.ALIGNMENT_CENTER
	left_v.add_theme_constant_override("separation", 8)
	hbox.add_child(left_v)

	var p_frame: PanelContainer = PanelContainer.new()
	p_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p_frame.add_theme_stylebox_override("panel", UITheme.portrait_frame())
	_v_portrait_tr = TextureRect.new()
	_v_portrait_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_v_portrait_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_v_portrait_tr.custom_minimum_size = Vector2(120, 120)
	p_frame.add_child(_v_portrait_tr)
	left_v.add_child(p_frame)

	var title_pill: PanelContainer = PanelContainer.new()
	title_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title_pill.add_theme_stylebox_override("panel", UITheme.make_flat(Color("#EFE8D8"), Color("#DACDB5"), 1, 10, 10.0, 10.0, 3.0, 3.0))
	_v_title_lbl = Label.new()
	_v_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_v_title_lbl.add_theme_font_override("font", font_serif_bold)
	_v_title_lbl.add_theme_font_size_override("font_size", 13)
	_v_title_lbl.add_theme_color_override("font_color", UITheme.INK_SEA)
	title_pill.add_child(_v_title_lbl)
	left_v.add_child(title_pill)

	var right_v: VBoxContainer = VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 7)
	hbox.add_child(right_v)

	var hdr_h: HBoxContainer = HBoxContainer.new()
	hdr_h.add_theme_constant_override("separation", 12)
	_v_name_lbl = Label.new()
	_v_name_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_v_name_lbl.add_theme_font_override("font", font_serif_bold)
	_v_name_lbl.add_theme_font_size_override("font_size", 18)
	_v_name_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
	hdr_h.add_child(_v_name_lbl)

	_v_hearts_lbl = Label.new()
	_v_hearts_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_v_hearts_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_v_hearts_lbl.add_theme_font_override("font", font_serif_bold)
	_v_hearts_lbl.add_theme_font_size_override("font_size", 13)
	_v_hearts_lbl.add_theme_color_override("font_color", Color("#C94A4A"))
	hdr_h.add_child(_v_hearts_lbl)

	var cls_btn: Button = UITheme.make_wax_close_button(func() -> void: close_all_modals())
	cls_btn.custom_minimum_size = Vector2(30, 30)
	hdr_h.add_child(cls_btn)
	right_v.add_child(hdr_h)

	right_v.add_child(UITheme.make_ornamental_divider())

	_v_dialogue_lbl = Label.new()
	_v_dialogue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_v_dialogue_lbl.custom_minimum_size = Vector2(0, 62)
	_v_dialogue_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_v_dialogue_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_v_dialogue_lbl.add_theme_font_override("font", font_serif_reg)
	_v_dialogue_lbl.add_theme_font_size_override("font_size", 14)
	_v_dialogue_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
	_v_dialogue_lbl.add_theme_constant_override("line_spacing", 5)
	right_v.add_child(_v_dialogue_lbl)

	_v_quest_card = PanelContainer.new()
	_v_quest_card.add_theme_stylebox_override("panel", UITheme.parchment_card("gold", 12, 6))
	_v_quest_lbl = Label.new()
	_v_quest_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_v_quest_lbl.add_theme_font_override("font", font_serif_reg)
	_v_quest_lbl.add_theme_font_size_override("font_size", 13)
	_v_quest_lbl.add_theme_color_override("font_color", UITheme.INK_BODY)
	_v_quest_card.add_child(_v_quest_lbl)
	right_v.add_child(_v_quest_card)

	_v_actions_box = HBoxContainer.new()
	_v_actions_box.add_theme_constant_override("separation", 8)
	right_v.add_child(_v_actions_box)

	_v_gift_scroll = ScrollContainer.new()
	_v_gift_scroll.visible = false
	_v_gift_scroll.custom_minimum_size = Vector2(0, 96)
	_v_gift_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_child(_v_gift_scroll)

	_v_gift_grid = GridContainer.new()
	_v_gift_grid.columns = 5
	_v_gift_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_v_gift_grid.add_theme_constant_override("h_separation", 6)
	_v_gift_grid.add_theme_constant_override("v_separation", 6)
	_v_gift_scroll.add_child(_v_gift_grid)


func open_villager_modal(vid: String) -> void:
	if _villager_modal == null or VillagerDatabase.get_villager(vid).is_empty():
		return
	close_all_modals()
	_v_current_id = vid
	_v_custom_dialogue = ""
	_v_gift_open = false
	_villager_modal.visible = true
	if animate_transitions:
		_villager_modal.modulate.a = 0.0
		create_tween().tween_property(_villager_modal, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_villager_modal.modulate.a = 1.0
	refresh_villager_modal(vid)


func show_villager_result(vid: String, line: String, events: Array = []) -> void:
	_v_current_id = vid
	var msg: String = line
	for ev in events:
		if ev is Dictionary:
			msg += "\n★ 解锁 %d♥ 剧情「%s」：%s" % [int(ev.get("hearts", 0)), String(ev.get("title", "")), String(ev.get("text", ""))]
	_v_custom_dialogue = msg
	_v_gift_open = false
	refresh_villager_modal(vid)


func refresh_villager_modal(vid: String) -> void:
	if _villager_modal == null:
		return
	var vdef: Dictionary = VillagerDatabase.get_villager(vid)
	if vdef.is_empty() or not sim.villagers.has(vid):
		return
	_v_current_id = vid
	var vs: Dictionary = sim.villagers[vid]
	_v_portrait_tr.texture = SpriteLibrary.get_tex(String(vdef.get("portrait", "")))
	var rel_lbl: String = RomanceFamilySystem.get_relationship_label(sim, vid)
	_v_name_lbl.text = "%s  [%s]" % [String(vdef.get("name", vid)), rel_lbl]
	_v_title_lbl.text = String(vdef.get("title", ""))

	var pts: int = int(vs.get("pts", 0))
	var max_pts: int = VillagerDatabase.MAX_HEARTS * VillagerDatabase.HEART_PTS_PER_HEART
	var hearts: int = sim.get_villager_heart_count(vid)
	var h_str: String = ""
	for hi in range(VillagerDatabase.MAX_HEARTS):
		h_str += "♥" if hi < hearts else "♡"
	var disc: Array = vs.get("discovered_loved", [])
	var loved_txt: String = ""
	if not disc.is_empty():
		var ln: Array = []
		for li in disc:
			ln.append(String(ItemDatabase.get_item(String(li)).get("name", li)))
		loved_txt = "  ·  最爱：%s" % " / ".join(ln)
	_v_hearts_lbl.text = "%s  %d/%d%s" % [h_str, pts, max_pts, loved_txt]

	if not _v_custom_dialogue.is_empty():
		_v_dialogue_lbl.text = _v_custom_dialogue
	else:
		var greets: Array = vdef.get("greetings", ["海风真舒服！"])
		_v_dialogue_lbl.text = String(greets[(sim.day + pts) % greets.size()])

	var q: Dictionary = vdef.get("quest", {})
	var q_done: bool = bool(vs.get("quest_done", false))
	var q_can: bool = sim.can_deliver_villager_quest(vid)
	if q.is_empty():
		_v_quest_card.visible = false
	else:
		_v_quest_card.visible = true
		var req_id: String = String(q.get("item", ""))
		var req_qty: int = int(q.get("qty", 1))
		var have_q: int = sim.count_item(req_id)
		var rname_q: String = String(ItemDatabase.get_item(req_id).get("name", req_id))
		var rew_parts: Array = ["%d金" % int(q.get("reward_gold", 0)), "增进好感"]
		var rew_item: String = String(q.get("reward_item", ""))
		var rew_qty: int = int(q.get("reward_qty", 0))
		if not rew_item.is_empty() and rew_qty > 0:
			rew_parts.append("%s×%d" % [String(ItemDatabase.get_item(rew_item).get("name", rew_item)), rew_qty])
		if q_done:
			_v_quest_card.add_theme_stylebox_override("panel", UITheme.parchment_card("ready", 12, 6))
			_v_quest_lbl.text = "✓ 心愿委托已完成：「%s」 · 谢谢你的热心相助！" % String(q.get("title", ""))
			_v_quest_lbl.add_theme_color_override("font_color", UITheme.INK_GOOD)
		else:
			_v_quest_card.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if q_can else "gold", 12, 6))
			_v_quest_lbl.text = "心愿：「%s」· %s（%s %d/%d）  奖励：%s" % [
				String(q.get("title", "")), String(q.get("desc", "")), rname_q, have_q, req_qty, " · ".join(rew_parts)
			]
			_v_quest_lbl.add_theme_color_override("font_color", UITheme.INK_GOOD if q_can else Color("#7A5314"))

	for c in _v_actions_box.get_children():
		c.queue_free()
	var talked_today: bool = int(vs.get("last_talk_day", 0)) >= sim.day
	var gifted_today: bool = int(vs.get("last_gift_day", 0)) >= sim.day
	var vid_cap: String = vid

	var talk_b: Button = _make_button("今日已聊" if talked_today else "闲聊几句", "pill" if talked_today else "teal", func() -> void:
		villager_talk_requested.emit(vid_cap)
	, Vector2(96, 34), 12, 10, 4)
	_v_actions_box.add_child(talk_b)

	var gift_b: Button = _make_button("今日已赠" if gifted_today else ("收起礼盒" if _v_gift_open else "赠送礼物"), "pill" if gifted_today else "amber", func() -> void:
		_v_gift_open = not _v_gift_open
		refresh_villager_modal(vid_cap)
	, Vector2(96, 34), 12, 10, 4)
	gift_b.disabled = gifted_today
	if gifted_today:
		gift_b.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#EFECE4"), Color("#D0C8B8"), 1, 12, 10.0, 10.0, 4.0, 4.0))
		gift_b.add_theme_color_override("font_disabled_color", UITheme.INK_MUTED)
	_v_actions_box.add_child(gift_b)

	if not q.is_empty() and not q_done:
		var q_btn: Button = _make_button("交付心愿" if q_can else "心愿未满", "teal" if q_can else "pill", func() -> void:
			villager_quest_requested.emit(vid_cap)
		, Vector2(94, 34), 12, 10, 4)
		q_btn.disabled = not q_can
		if not q_can:
			q_btn.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#EFECE4"), Color("#D0C8B8"), 1, 12, 10.0, 10.0, 4.0, 4.0))
			q_btn.add_theme_color_override("font_disabled_color", UITheme.INK_MUTED)
		_v_actions_box.add_child(q_btn)

	# Contextual Romance & Family Progression (6♥ Brooch -> 10♥ Proposal -> Wedding)
	if RomanceFamilySystem.is_romanceable(vid):
		var rs: Dictionary = sim.romance_state
		var spouse_id: String = String(rs.get("spouse_id", ""))
		var engaged_id: String = String(rs.get("engaged_id", ""))
		if engaged_id == vid and spouse_id.is_empty():
			var wed_b: Button = _make_button("♥ 举办海岛婚礼", "amber", func() -> void:
				wedding_hold_requested.emit()
			, Vector2(126, 34), 12, 10, 4)
			_v_actions_box.add_child(wed_b)
		elif spouse_id.is_empty() and engaged_id.is_empty() and RomanceFamilySystem.is_dating(sim, vid) and hearts >= 10:
			var has_ring: bool = sim.count_item("TideVowRing") > 0
			var prop_b: Button = _make_button("♥ 潮汐求婚" if has_ring else "需潮汐誓戒", "amber" if has_ring else "wood", func() -> void:
				romance_propose_requested.emit(vid_cap)
			, Vector2(106, 34), 12, 10, 4)
			_v_actions_box.add_child(prop_b)
		elif spouse_id != vid and engaged_id != vid and not RomanceFamilySystem.is_dating(sim, vid) and hearts >= 6:
			var has_br: bool = sim.count_item("PearlBrooch") > 0
			var br_b: Button = _make_button("♥ 赠珍珠贝定情" if has_br else "需定情珍珠贝", "amber" if has_br else "wood", func() -> void:
				romance_brooch_requested.emit(vid_cap)
			, Vector2(122, 34), 12, 10, 4)
			_v_actions_box.add_child(br_b)

	var svc_lbl: String = String(vdef.get("service_label", ""))
	if not svc_lbl.is_empty():
		var svc_var: String = "amber" if (String(vdef.get("service", "")) == "open_auction" and sim.has_auctionable_treasure()) else "wood"
		var svc_b: Button = _make_button(svc_lbl, svc_var, func() -> void:
			villager_service_requested.emit(vid_cap)
		, Vector2(102, 34), 12, 10, 4)
		_v_actions_box.add_child(svc_b)

	_v_actions_box.add_child(_make_button("关闭", "pill", func() -> void: close_all_modals(), Vector2(64, 34), 12, 10, 4))

	_v_gift_scroll.visible = _v_gift_open and not gifted_today
	for c in _v_gift_grid.get_children():
		c.queue_free()
	if _v_gift_scroll.visible:
		var any_item: bool = false
		for iid_raw in sim.inventory.keys():
			var iid: String = String(iid_raw)
			if iid == "EchoConch":
				continue
			var qty: int = sim.count_item(iid)
			if qty <= 0:
				continue
			any_item = true
			var is_disc_loved: bool = iid in disc
			var gbtn: Button = _make_card_button("gold" if is_disc_loved else "normal", Vector2(118, 40), func() -> void:
				villager_gift_requested.emit(vid_cap, iid)
			)
			var gh: HBoxContainer = HBoxContainer.new()
			gh.add_theme_constant_override("separation", 5)
			gh.position = Vector2(6, 5)
			gh.size = Vector2(108, 30)
			gh.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var gtr: TextureRect = TextureRect.new()
			gtr.texture = SpriteLibrary.get_item_tex(iid)
			gtr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			gtr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			gtr.custom_minimum_size = Vector2(24, 24)
			gtr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gh.add_child(gtr)
			var gl: Label = Label.new()
			var nm_g: String = String(ItemDatabase.get_item(iid).get("name", iid))
			gl.text = "%s%s×%d" % ["♥" if is_disc_loved else "", nm_g, qty]
			gl.clip_text = true
			gl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			gl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			gl.add_theme_font_override("font", font_serif_bold if is_disc_loved else font_serif_reg)
			gl.add_theme_font_size_override("font_size", 12)
			gl.add_theme_color_override("font_color", Color("#8C4A12") if is_disc_loved else UITheme.INK_DARK)
			gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gh.add_child(gl)
			gbtn.add_child(gh)
			_v_gift_grid.add_child(gbtn)
		if not any_item:
			var empty_l: Label = Label.new()
			empty_l.text = "行囊里暂时没有可赠送的物品~"
			empty_l.add_theme_font_override("font", font_serif_reg)
			empty_l.add_theme_font_size_override("font_size", 12)
			empty_l.add_theme_color_override("font_color", UITheme.INK_MUTED)
			_v_gift_grid.add_child(empty_l)


func _build_villagers_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("岛民名录与浪漫羁绊（全10位）", 884, 620, "portrait_npc_mu")
	_villagers_modal = m["backdrop"]
	var sub_l: Label = Label.new()
	sub_l.text = "每天可闲聊一次 · 每周最多赠礼两次 · 感情细水长流，第2年春起可携「潮汐誓约戒」求婚"
	sub_l.add_theme_font_override("font", font_serif_reg)
	sub_l.add_theme_font_size_override("font_size", 12)
	sub_l.add_theme_color_override("font_color", UITheme.INK_MUTED)
	m["body"].add_child(sub_l)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m["body"].add_child(sc)

	_villagers_grid = GridContainer.new()
	_villagers_grid.columns = 2
	_villagers_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_villagers_grid.add_theme_constant_override("h_separation", 14)
	_villagers_grid.add_theme_constant_override("v_separation", 12)
	sc.add_child(_villagers_grid)


func refresh_villagers_directory() -> void:
	if _villagers_grid == null:
		return
	for c in _villagers_grid.get_children():
		c.queue_free()
	var cur_sec: String = TerrainData.get_sector_for_pos(sim.player_pos.x, sim.player_pos.y)
	var has_boat: bool = sim.count_building_type("Raft") > 0
	for vdef in VillagerDatabase.VILLAGERS:
		var vid: String = String(vdef["id"])
		var vs: Dictionary = sim.villagers.get(vid, {})
		var sec_id: String = String(vdef["sector"])
		var unlocked: bool = sim.is_sector_unlocked(sec_id)
		var sec_name: String = String(TerrainData.SEA_SECTORS.get(sec_id, {}).get("name", sec_id))
		var pts: int = int(vs.get("pts", 0))
		var hearts: int = sim.get_villager_heart_count(vid)
		var rel_lbl: String = RomanceFamilySystem.get_relationship_label(sim, vid)
		var is_rom: bool = RomanceFamilySystem.is_romanceable(vid)
		var talked: bool = int(vs.get("last_talk_day", 0)) >= sim.day
		var gifted: bool = int(vs.get("last_gift_day", 0)) >= sim.day
		var q: Dictionary = vdef.get("quest", {})
		var q_done: bool = bool(vs.get("quest_done", false))
		var q_can: bool = sim.can_deliver_villager_quest(vid)

		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if q_can else ("normal" if unlocked else "locked"), 14, 10))
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		card.add_child(hb)

		var p_frame: PanelContainer = PanelContainer.new()
		p_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		p_frame.add_theme_stylebox_override("panel", UITheme.portrait_frame())
		var ptr: TextureRect = TextureRect.new()
		ptr.texture = SpriteLibrary.get_tex(String(vdef.get("portrait", "")))
		ptr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ptr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ptr.custom_minimum_size = Vector2(64, 64)
		if not unlocked:
			ptr.modulate = Color(0.68, 0.72, 0.75, 0.85)
		p_frame.add_child(ptr)
		hb.add_child(p_frame)

		var rv: VBoxContainer = VBoxContainer.new()
		rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rv.add_theme_constant_override("separation", 3)
		hb.add_child(rv)

		var nr: HBoxContainer = HBoxContainer.new()
		nr.add_theme_constant_override("separation", 6)
		var nm: Label = Label.new()
		nm.text = "%s · %s" % [String(vdef["name"]), String(vdef["title"])]
		nm.add_theme_font_override("font", font_serif_bold)
		nm.add_theme_font_size_override("font_size", 13)
		nm.add_theme_color_override("font_color", UITheme.INK_DARK if unlocked else UITheme.INK_MUTED)
		nr.add_child(nm)
		var hl: Label = Label.new()
		hl.text = "♥%d/10 · %s" % [hearts, rel_lbl]
		hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		hl.add_theme_font_override("font", font_serif_bold)
		hl.add_theme_font_size_override("font_size", 12)
		hl.add_theme_color_override("font_color", Color("#C94A4A") if is_rom else Color("#A55C32"))
		nr.add_child(hl)
		rv.add_child(nr)

		var loc_l: Label = Label.new()
		loc_l.text = "%s · %s  |  %s · %s  |  %d/200" % [
			sec_name, "已开拓" if unlocked else "◇ 迷雾未开拓",
			"今日已聊" if talked else "待聊天", "已赠礼" if gifted else "可赠礼", pts
		]
		loc_l.add_theme_font_override("font", font_serif_reg)
		loc_l.add_theme_font_size_override("font_size", 13)
		loc_l.add_theme_color_override("font_color", UITheme.INK_SEA if unlocked else UITheme.INK_MUTED)
		rv.add_child(loc_l)

		var disc: Array = vs.get("discovered_loved", [])
		var fav_l: Label = Label.new()
		if disc.is_empty():
			fav_l.text = "已知最爱：多聊天或试送礼物即可发现~" + ("（可攻略♥）" if is_rom else "")
		else:
			var fn: Array = []
			for li in disc:
				fn.append(String(ItemDatabase.get_item(String(li)).get("name", li)))
			fav_l.text = "已知最爱：%s" % " / ".join(fn)
		fav_l.clip_text = true
		fav_l.add_theme_font_override("font", font_serif_reg)
		fav_l.add_theme_font_size_override("font_size", 13)
		fav_l.add_theme_color_override("font_color", UITheme.INK_BODY)
		rv.add_child(fav_l)

		var bt_row: HBoxContainer = HBoxContainer.new()
		bt_row.add_theme_constant_override("separation", 6)
		var q_l: Label = Label.new()
		q_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		q_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		q_l.clip_text = true
		if q_done:
			q_l.text = "✓ 心愿已达成"
			q_l.add_theme_color_override("font_color", UITheme.INK_GOOD)
		elif not q.is_empty():
			var req_id: String = String(q["item"])
			q_l.text = "心愿：%s（%d/%d）" % [String(q["title"]), sim.count_item(req_id), int(q["qty"])]
			q_l.add_theme_color_override("font_color", UITheme.INK_GOOD if q_can else UITheme.INK_GOLD)
		q_l.add_theme_font_override("font", font_serif_bold if q_can else font_serif_reg)
		q_l.add_theme_font_size_override("font_size", 13)
		bt_row.add_child(q_l)

		var vid_cap: String = vid
		var sec_cap: String = sec_id
		if unlocked:
			if sec_cap == cur_sec and not sim.in_raft:
				bt_row.add_child(_make_button("去聊天", "amber" if q_can else "teal", func() -> void:
					open_villager_modal(vid_cap)
				, Vector2(88, 28), 11, 8, 2))
			elif has_boat:
				bt_row.add_child(_make_button("◆ 扬帆拜访", "teal", func() -> void:
					fast_sail_sector_requested.emit(sec_cap)
				, Vector2(96, 28), 11, 8, 2))
			else:
				bt_row.add_child(_make_button("去聊天", "teal", func() -> void:
					open_villager_modal(vid_cap)
				, Vector2(88, 28), 11, 8, 2))
		else:
			bt_row.add_child(_make_button("去海图", "wood", func() -> void:
				toggle_modal("chart")
			, Vector2(82, 28), 11, 8, 2))
		rv.add_child(bt_row)
		_villagers_grid.add_child(card)


func _build_save_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("航海日志存档", 620, 444, "drift_bottle")
	_save_modal = m["backdrop"]
	_save_box = VBoxContainer.new()
	_save_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_save_box.add_theme_constant_override("separation", 10)
	m["body"].add_child(_save_box)


func _build_end_modal() -> void:
	_end_modal = Control.new()
	_end_modal.anchor_right = 1.0
	_end_modal.anchor_bottom = 1.0
	_end_modal.visible = false
	add_child(_end_modal)

	var scrim_grad: Gradient = Gradient.new()
	scrim_grad.colors = PackedColorArray([Color(0.08, 0.12, 0.18, 0.48), Color(0.08, 0.12, 0.18, 0.16), Color(0.08, 0.12, 0.18, 0.0)])
	scrim_grad.offsets = PackedFloat32Array([0.0, 0.45, 0.72])
	var scrim_tex: GradientTexture2D = GradientTexture2D.new()
	scrim_tex.gradient = scrim_grad
	scrim_tex.width = 256
	scrim_tex.height = 4
	scrim_tex.fill_from = Vector2(0.0, 0.5)
	scrim_tex.fill_to = Vector2(1.0, 0.5)
	var scrim_tr: TextureRect = TextureRect.new()
	scrim_tr.texture = scrim_tex
	scrim_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim_tr.stretch_mode = TextureRect.STRETCH_SCALE
	scrim_tr.anchor_right = 1.0
	scrim_tr.anchor_bottom = 1.0
	scrim_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_end_modal.add_child(scrim_tr)

	var card: PanelContainer = PanelContainer.new()
	card.anchor_top = 0.5
	card.anchor_bottom = 0.5
	card.offset_left = 72.0
	card.offset_right = 582.0
	card.offset_top = -196.0
	card.offset_bottom = 196.0
	card.add_theme_stylebox_override("panel", UITheme.postcard_panel())
	_end_modal.add_child(card)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	var stamp: Control = UITheme.PostmarkStamp.new()
	vbox.add_child(stamp)

	_end_title = Label.new()
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_title.add_theme_font_override("font", font_serif_bold)
	_end_title.add_theme_font_size_override("font_size", 26)
	vbox.add_child(_end_title)

	_end_closing_lbl = Label.new()
	_end_closing_lbl.name = "ClosingLine"
	_end_closing_lbl.text = "海风终于把这封跨越二十年的信送到了。"
	_end_closing_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_closing_lbl.add_theme_font_override("font", font_serif_reg)
	_end_closing_lbl.add_theme_font_size_override("font_size", 13)
	_end_closing_lbl.add_theme_color_override("font_color", UITheme.INK_MUTED)
	vbox.add_child(_end_closing_lbl)

	vbox.add_child(UITheme.make_ornamental_divider())

	_end_stats = RichTextLabel.new()
	_end_stats.bbcode_enabled = true
	_end_stats.fit_content = true
	_end_stats.scroll_active = false
	_end_stats.add_theme_font_override("normal_font", font_serif_reg)
	_end_stats.add_theme_font_override("bold_font", font_num_bold)
	_end_stats.add_theme_font_size_override("normal_font_size", 14)
	_end_stats.add_theme_font_size_override("bold_font_size", 14)
	_end_stats.add_theme_color_override("default_color", UITheme.INK_BODY)
	vbox.add_child(_end_stats)

	_end_badges_box = HBoxContainer.new()
	_end_badges_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_end_badges_box.add_theme_constant_override("separation", 8)
	vbox.add_child(_end_badges_box)

	var btns: HBoxContainer = HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 10)
	btns.add_child(_make_button("15s 回放", "teal", func() -> void: timelapse_requested.emit(), Vector2(124, 40), 13, 18, 6))
	_btn_sandbox = _make_button("继续沙盒", "wood", func() -> void: sandbox_requested.emit(), Vector2(124, 40), 13, 18, 6)
	btns.add_child(_btn_sandbox)
	btns.add_child(_make_button("重新启程", "crimson", func() -> void: restart_requested.emit(), Vector2(124, 40), 13, 18, 6))
	vbox.add_child(btns)


func _build_title_overlay() -> void:
	_title_overlay = Control.new()
	_title_overlay.anchor_right = 1.0
	_title_overlay.anchor_bottom = 1.0
	_title_overlay.visible = false
	add_child(_title_overlay)

	# Silky editorial left-to-right warm ivory-mist scrim leaving the right 62% sunlit!
	var grad: Gradient = Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.980, 0.960, 0.910, 0.90),
		Color(0.980, 0.960, 0.910, 0.76),
		Color(0.980, 0.960, 0.910, 0.0),
	])
	grad.offsets = PackedFloat32Array([0.0, 0.30, 0.56])
	var gtex: GradientTexture2D = GradientTexture2D.new()
	gtex.gradient = grad
	gtex.width = 256
	gtex.height = 4
	gtex.fill_from = Vector2(0.0, 0.5)
	gtex.fill_to = Vector2(1.0, 0.5)

	var scrim: TextureRect = TextureRect.new()
	scrim.texture = gtex
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	scrim.anchor_right = 1.0
	scrim.anchor_bottom = 1.0
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_overlay.add_child(scrim)

	var col: VBoxContainer = VBoxContainer.new()
	col.anchor_top = 0.5
	col.anchor_bottom = 0.5
	col.offset_left = 78.0
	col.offset_right = 660.0
	col.offset_top = -238.0
	col.offset_bottom = 238.0
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 12)
	_title_overlay.add_child(col)

	var eyebrow_h: HBoxContainer = HBoxContainer.new()
	eyebrow_h.add_theme_constant_override("separation", 7)
	var conch_tr: TextureRect = TextureRect.new()
	conch_tr.texture = SpriteLibrary.get_tex("item_echo_conch")
	conch_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	conch_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	conch_tr.custom_minimum_size = Vector2(18, 18)
	conch_tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	eyebrow_h.add_child(conch_tr)
	var sub_lbl: Label = Label.new()
	sub_lbl.text = "QIANG'S COASTAL LIFE  ·  完整版 v5.1"
	sub_lbl.add_theme_font_override("font", font_serif_bold)
	sub_lbl.add_theme_font_size_override("font_size", 13)
	sub_lbl.add_theme_color_override("font_color", Color("#786B5B"))
	eyebrow_h.add_child(sub_lbl)
	col.add_child(eyebrow_h)

	var title_lbl: Label = Label.new()
	title_lbl.text = "强 哥 的 一 生"
	title_lbl.add_theme_font_override("font", UITheme.get_serif_display())
	title_lbl.add_theme_font_size_override("font_size", 54)
	title_lbl.add_theme_color_override("font_color", Color("#26201A"))
	col.add_child(title_lbl)

	var rule_bar: ColorRect = ColorRect.new()
	rule_bar.custom_minimum_size = Vector2(56, 2)
	rule_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rule_bar.color = UITheme.ACCENT_TEAL
	col.add_child(rule_bar)

	var tagline_lbl: Label = Label.new()
	tagline_lbl.text = "潮起十年渔港梦 · 盘坑盲盒 · 水上浮城 · 浪漫成家 · 渔港复兴"
	tagline_lbl.add_theme_font_override("font", font_serif_reg)
	tagline_lbl.add_theme_font_size_override("font_size", 14)
	tagline_lbl.add_theme_color_override("font_color", Color("#5C5145"))
	col.add_child(tagline_lbl)

	var sp1: Control = Control.new()
	sp1.custom_minimum_size = Vector2(0, 6)
	col.add_child(sp1)

	# Segmented Mode Switcher Capsule
	var seg_track: PanelContainer = PanelContainer.new()
	seg_track.custom_minimum_size = Vector2(264, 0)
	seg_track.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	seg_track.add_theme_stylebox_override("panel", UITheme.segmented_track())
	var mode_row: HBoxContainer = HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 4)
	_title_cozy_btn = _make_button("★ 悠闲渔港", "teal", func() -> void: cozy_mode_toggled.emit(true), Vector2(126, 34), 12, 12, 4)
	_title_surv_btn = _make_button("◇ 荒野求生", "ghost", func() -> void: cozy_mode_toggled.emit(false), Vector2(126, 34), 12, 12, 4)
	_title_cozy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_surv_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_row.add_child(_title_cozy_btn)
	mode_row.add_child(_title_surv_btn)
	seg_track.add_child(mode_row)
	col.add_child(seg_track)

	var sp2: Control = Control.new()
	sp2.custom_minimum_size = Vector2(0, 2)
	col.add_child(sp2)

	# Clean Vertical Menu Stack
	var menu_v: VBoxContainer = VBoxContainer.new()
	menu_v.custom_minimum_size = Vector2(264, 0)
	menu_v.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	menu_v.add_theme_constant_override("separation", 10)

	_title_continue_btn = _make_button("继续旅程", "teal", func() -> void:
		set_title_visible(false)
		continue_game_requested.emit()
	, Vector2(264, 46), 15, 22, 8)
	menu_v.add_child(_title_continue_btn)

	_title_new_btn = _make_button("开启强哥的渔村人生", "wood", func() -> void:
		set_title_visible(false)
		start_game_requested.emit()
	, Vector2(264, 42), 14, 22, 7)
	menu_v.add_child(_title_new_btn)

	menu_v.add_child(_make_button("读取航海日志", "wood", func() -> void:
		set_title_visible(false)
		toggle_modal("save")
	, Vector2(264, 42), 14, 22, 7))
	col.add_child(menu_v)

	var sp3: Control = Control.new()
	sp3.custom_minimum_size = Vector2(0, 6)
	col.add_child(sp3)

	_title_endings_box = HBoxContainer.new()
	_title_endings_box.add_theme_constant_override("separation", 8)
	col.add_child(_title_endings_box)

	# Delicate bottom-right live music whisper on editorial title screen
	_title_music_pill = PanelContainer.new()
	_title_music_pill.anchor_left = 1.0
	_title_music_pill.anchor_right = 1.0
	_title_music_pill.anchor_top = 1.0
	_title_music_pill.anchor_bottom = 1.0
	_title_music_pill.offset_left = -268.0
	_title_music_pill.offset_right = -24.0
	_title_music_pill.offset_top = -50.0
	_title_music_pill.offset_bottom = -20.0
	_title_music_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_music_pill.add_theme_stylebox_override("panel", UITheme.make_flat(Color(0.980, 0.960, 0.918, 0.88), UITheme.HAIRLINE, 1, 14, 14.0, 14.0, 5.0, 5.0, 6, 2.0, 0.12))
	_title_music_lbl = Label.new()
	_title_music_lbl.text = "♪ 晴日微风 · Sunlit Breeze"
	_title_music_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_music_lbl.add_theme_font_override("font", font_serif_reg)
	_title_music_lbl.add_theme_font_size_override("font_size", 13)
	_title_music_lbl.add_theme_color_override("font_color", UITheme.INK_BODY)
	_title_music_pill.add_child(_title_music_lbl)
	_title_overlay.add_child(_title_music_pill)


func _make_styled_slider(init_val: float, cb: Callable) -> HSlider:
	var sl: HSlider = HSlider.new()
	sl.focus_mode = Control.FOCUS_NONE
	sl.min_value = 0.0
	sl.max_value = 100.0
	sl.step = 1.0
	sl.value = clampf(init_val * 100.0, 0.0, 100.0)
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.custom_minimum_size = Vector2(118, 18)

	var rail: StyleBoxFlat = UITheme.make_flat(Color("#E5DBC7"), Color(0, 0, 0, 0), 0, 3, 0, 0, 3, 3)
	var fill: StyleBoxFlat = UITheme.make_flat(UITheme.ACCENT_TEAL, Color(0, 0, 0, 0), 0, 3, 0, 0, 3, 3)
	var fill_hl: StyleBoxFlat = UITheme.make_flat(UITheme.ACCENT_TEAL.lightened(0.08), Color(0, 0, 0, 0), 0, 3, 0, 0, 3, 3)
	sl.add_theme_stylebox_override("slider", rail)
	sl.add_theme_stylebox_override("grabber_area", fill)
	sl.add_theme_stylebox_override("grabber_area_highlight", fill_hl)
	var dot_img: Image = Image.create(14, 14, false, Image.FORMAT_RGBA8)
	for y in range(14):
		for x in range(14):
			var d: float = Vector2(float(x) - 6.5, float(y) - 6.5).length()
			if d <= 5.2:
				dot_img.set_pixel(x, y, UITheme.ACCENT_TEAL)
			elif d <= 6.5:
				dot_img.set_pixel(x, y, UITheme.PAPER_IVORY)
			else:
				dot_img.set_pixel(x, y, Color(0, 0, 0, 0))
	var dot_tex: ImageTexture = ImageTexture.create_from_image(dot_img)
	sl.add_theme_icon_override("grabber", dot_tex)
	sl.add_theme_icon_override("grabber_highlight", dot_tex)
	sl.value_changed.connect(cb)
	return sl


func _build_audio_popover() -> void:
	_audio_popover = PanelContainer.new()
	_audio_popover.anchor_left = 1.0
	_audio_popover.anchor_right = 1.0
	_audio_popover.offset_left = -284.0
	_audio_popover.offset_right = -16.0
	_audio_popover.offset_top = 178.0
	_audio_popover.offset_bottom = 398.0
	_audio_popover.visible = false
	_audio_popover.add_theme_stylebox_override("panel", UITheme.make_flat(Color(0.984, 0.969, 0.933, 0.97), UITheme.HAIRLINE, 1, 14, 16.0, 16.0, 12.0, 12.0, 12, 5.0, 0.18))
	add_child(_audio_popover)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 9)
	_audio_popover.add_child(vb)

	var hdr_h: HBoxContainer = HBoxContainer.new()
	hdr_h.add_theme_constant_override("separation", 6)
	var dot: ColorRect = ColorRect.new()
	dot.custom_minimum_size = Vector2(7, 7)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.color = UITheme.ACCENT_TEAL
	hdr_h.add_child(dot)
	var eye_l: Label = Label.new()
	eye_l.text = "正在播放 · 原声配乐"
	eye_l.add_theme_font_override("font", font_serif_reg)
	eye_l.add_theme_font_size_override("font_size", 12)
	eye_l.add_theme_color_override("font_color", UITheme.INK_MUTED)
	hdr_h.add_child(eye_l)
	vb.add_child(hdr_h)

	var track_v: VBoxContainer = VBoxContainer.new()
	track_v.add_theme_constant_override("separation", 1)
	_audio_track_lbl = Label.new()
	_audio_track_lbl.text = "♪ 晴日微风"
	_audio_track_lbl.add_theme_font_override("font", font_serif_bold)
	_audio_track_lbl.add_theme_font_size_override("font_size", 15)
	_audio_track_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
	track_v.add_child(_audio_track_lbl)
	_audio_sub_lbl = Label.new()
	_audio_sub_lbl.text = "Sunlit Breeze"
	_audio_sub_lbl.add_theme_font_override("font", font_num_bold)
	_audio_sub_lbl.add_theme_font_size_override("font_size", 13)
	_audio_sub_lbl.add_theme_color_override("font_color", UITheme.INK_SEA)
	track_v.add_child(_audio_sub_lbl)
	vb.add_child(track_v)

	var sep: ColorRect = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = UITheme.HAIRLINE
	vb.add_child(sep)

	var on_sl_change := func(_v: float) -> void:
		if _updating_audio_ui:
			return
		var bgm_f: float = float(_bgm_slider.value) / 100.0
		var amb_f: float = float(_amb_slider.value) / 100.0
		var sfx_f: float = float(_sfx_slider.value) / 100.0
		_bgm_val_lbl.text = "%d%%" % int(round(_bgm_slider.value))
		_amb_val_lbl.text = "%d%%" % int(round(_amb_slider.value))
		_sfx_val_lbl.text = "%d%%" % int(round(_sfx_slider.value))
		audio_volumes_changed.emit(bgm_f, amb_f, sfx_f)

	var rows: Array = [
		["配乐", 0.72, "bgm"],
		["海浪", 0.65, "amb"],
		["音效", 0.80, "sfx"],
	]
	for item in rows:
		var rh: HBoxContainer = HBoxContainer.new()
		rh.add_theme_constant_override("separation", 8)
		var lb: Label = Label.new()
		lb.text = String(item[0])
		lb.custom_minimum_size = Vector2(36, 0)
		lb.add_theme_font_override("font", font_serif_bold)
		lb.add_theme_font_size_override("font_size", 12)
		lb.add_theme_color_override("font_color", UITheme.INK_BODY)
		rh.add_child(lb)
		var sl: HSlider = _make_styled_slider(float(item[1]), on_sl_change)
		rh.add_child(sl)
		var vl: Label = Label.new()
		vl.text = "%d%%" % int(round(float(item[1]) * 100.0))
		vl.custom_minimum_size = Vector2(34, 0)
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		vl.add_theme_font_override("font", font_num_bold)
		vl.add_theme_font_size_override("font_size", 12)
		vl.add_theme_color_override("font_color", UITheme.INK_MUTED)
		rh.add_child(vl)
		vb.add_child(rh)
		match String(item[2]):
			"bgm":
				_bgm_slider = sl
				_bgm_val_lbl = vl
			"amb":
				_amb_slider = sl
				_amb_val_lbl = vl
			"sfx":
				_sfx_slider = sl
				_sfx_val_lbl = vl

	var btn_h: HBoxContainer = HBoxContainer.new()
	btn_h.add_theme_constant_override("separation", 8)
	_audio_mute_btn = _make_button("静音 [M]", "wood", func() -> void: mute_toggled.emit(), Vector2(0, 30), 11, 10, 4)
	_audio_mute_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var photo_btn: Button = _make_button("拍照模式 [P]", "teal", func() -> void: toggle_photo_mode(), Vector2(0, 30), 11, 10, 4)
	photo_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_h.add_child(_audio_mute_btn)
	btn_h.add_child(photo_btn)
	vb.add_child(btn_h)


func _build_photo_hint_pill() -> void:
	_photo_hint_pill = PanelContainer.new()
	_photo_hint_pill.anchor_left = 1.0
	_photo_hint_pill.anchor_right = 1.0
	_photo_hint_pill.anchor_top = 1.0
	_photo_hint_pill.anchor_bottom = 1.0
	_photo_hint_pill.offset_left = -226.0
	_photo_hint_pill.offset_right = -20.0
	_photo_hint_pill.offset_top = -48.0
	_photo_hint_pill.offset_bottom = -18.0
	_photo_hint_pill.visible = false
	_photo_hint_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photo_hint_pill.add_theme_stylebox_override("panel", UITheme.make_flat(Color(0.980, 0.960, 0.918, 0.88), UITheme.HAIRLINE, 1, 14, 14.0, 14.0, 5.0, 5.0, 6, 2.0, 0.14))
	var lbl: Label = Label.new()
	lbl.text = "★ 拍照模式 · 按 P 或 ESC 退出"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", font_serif_bold)
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", UITheme.INK_BODY)
	_photo_hint_pill.add_child(lbl)
	add_child(_photo_hint_pill)


func _build_biome_banner() -> void:
	var wrap: CenterContainer = CenterContainer.new()
	wrap.anchor_left = 0.0
	wrap.anchor_right = 1.0
	wrap.offset_top = 20.0
	wrap.offset_bottom = 104.0
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wrap)

	_biome_banner = PanelContainer.new()
	_biome_banner.visible = false
	_biome_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = UITheme.make_flat(Color(0.984, 0.969, 0.933, 0.96), UITheme.HAIRLINE, 1, 14, 28.0, 28.0, 10.0, 10.0, 12, 4.0, 0.16)
	sb.border_width_top = 3
	sb.border_color = UITheme.ACCENT_TEAL
	_biome_banner.add_theme_stylebox_override("panel", sb)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	_biome_banner_title = Label.new()
	_biome_banner_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_biome_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_biome_banner_title.add_theme_font_override("font", font_serif_bold)
	_biome_banner_title.add_theme_font_size_override("font_size", 17)
	_biome_banner_title.add_theme_color_override("font_color", Color("#2A6D70"))
	vb.add_child(_biome_banner_title)
	_biome_banner_sub = Label.new()
	_biome_banner_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_biome_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_biome_banner_sub.add_theme_font_override("font", font_serif_reg)
	_biome_banner_sub.add_theme_font_size_override("font_size", 12)
	_biome_banner_sub.add_theme_color_override("font_color", UITheme.INK_MUTED)
	vb.add_child(_biome_banner_sub)
	_biome_banner.add_child(vb)
	wrap.add_child(_biome_banner)


func _build_toast_and_memory_ui() -> void:
	# 1. Bottom-Center Floating Toast Pill (shows all sim.toast_message / log_event feedback!)
	var t_wrap: CenterContainer = CenterContainer.new()
	t_wrap.anchor_left = 0.0
	t_wrap.anchor_right = 1.0
	t_wrap.anchor_top = 1.0
	t_wrap.anchor_bottom = 1.0
	t_wrap.offset_top = -126.0
	t_wrap.offset_bottom = -86.0
	t_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t_wrap)

	_toast_pill = PanelContainer.new()
	_toast_pill.visible = false
	_toast_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_pill.add_theme_stylebox_override("panel", UITheme.make_flat(Color(0.984, 0.969, 0.933, 0.95), UITheme.ACCENT_TEAL, 1, 14, 18.0, 18.0, 6.0, 6.0, 8, 3.0, 0.14))
	_toast_lbl = Label.new()
	_toast_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.add_theme_font_override("font", font_serif_bold)
	_toast_lbl.add_theme_font_size_override("font_size", 12)
	_toast_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
	_toast_pill.add_child(_toast_lbl)
	t_wrap.add_child(_toast_pill)

	# 2. Top-Center Poetic Tide-Echo Memory Whisper Card (warm gold top accent border)
	var m_wrap: CenterContainer = CenterContainer.new()
	m_wrap.anchor_left = 0.0
	m_wrap.anchor_right = 1.0
	m_wrap.offset_top = 18.0
	m_wrap.offset_bottom = 132.0
	m_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(m_wrap)

	_memory_card = PanelContainer.new()
	_memory_card.visible = false
	_memory_card.custom_minimum_size = Vector2(540, 0)
	_memory_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var msb: StyleBoxFlat = UITheme.make_flat(Color(0.988, 0.973, 0.938, 0.96), UITheme.HAIRLINE, 1, 14, 24.0, 24.0, 11.0, 11.0, 12, 4.0, 0.16)
	msb.border_width_top = 3
	msb.border_color = UITheme.ACCENT_AMBER
	_memory_card.add_theme_stylebox_override("panel", msb)
	var mvb: VBoxContainer = VBoxContainer.new()
	mvb.alignment = BoxContainer.ALIGNMENT_CENTER
	mvb.add_theme_constant_override("separation", 4)
	_memory_title_lbl = Label.new()
	_memory_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_memory_title_lbl.add_theme_font_override("font", font_serif_bold)
	_memory_title_lbl.add_theme_font_size_override("font_size", 14)
	_memory_title_lbl.add_theme_color_override("font_color", UITheme.INK_GOLD)
	mvb.add_child(_memory_title_lbl)
	_memory_body_lbl = Label.new()
	_memory_body_lbl.custom_minimum_size = Vector2(496, 0)
	_memory_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_memory_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_memory_body_lbl.add_theme_font_override("font", font_serif_reg)
	_memory_body_lbl.add_theme_font_size_override("font_size", 12)
	_memory_body_lbl.add_theme_color_override("font_color", UITheme.INK_BODY)
	_memory_body_lbl.add_theme_constant_override("line_spacing", 3)
	mvb.add_child(_memory_body_lbl)
	_memory_card.add_child(mvb)
	m_wrap.add_child(_memory_card)

	# 3. Bottom-Right BGM Track-Change Whisper Pill
	_track_toast_pill = PanelContainer.new()
	_track_toast_pill.anchor_left = 1.0
	_track_toast_pill.anchor_right = 1.0
	_track_toast_pill.anchor_top = 1.0
	_track_toast_pill.anchor_bottom = 1.0
	_track_toast_pill.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_track_toast_pill.offset_left = -360.0
	_track_toast_pill.offset_right = -20.0
	_track_toast_pill.offset_top = -50.0
	_track_toast_pill.offset_bottom = -20.0
	_track_toast_pill.visible = false
	_track_toast_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_track_toast_pill.add_theme_stylebox_override("panel", UITheme.make_flat(Color(0.980, 0.960, 0.918, 0.90), UITheme.HAIRLINE, 1, 14, 14.0, 14.0, 5.0, 5.0, 6, 2.0, 0.12))
	_track_toast_lbl = Label.new()
	_track_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_track_toast_lbl.add_theme_font_override("font", font_serif_reg)
	_track_toast_lbl.add_theme_font_size_override("font_size", 13)
	_track_toast_lbl.add_theme_color_override("font_color", UITheme.INK_SEA)
	_track_toast_pill.add_child(_track_toast_lbl)
	add_child(_track_toast_pill)


func set_audio_state(track_title: String, track_sub: String, bgm: float, amb: float, sfx: float, muted: bool) -> void:
	if _audio_track_lbl != null:
		_audio_track_lbl.text = "♪ " + track_title
	if _audio_sub_lbl != null:
		_audio_sub_lbl.text = track_sub
	if _title_music_lbl != null:
		_title_music_lbl.text = "♪ %s · %s" % [track_title, track_sub]
	if _audio_mute_btn != null:
		_audio_mute_btn.text = "恢复声音 [M]" if muted else "静音 [M]"
	_updating_audio_ui = true
	if _bgm_slider != null and not _bgm_slider.has_focus():
		_bgm_slider.value = clampf(bgm * 100.0, 0.0, 100.0)
	if _amb_slider != null and not _amb_slider.has_focus():
		_amb_slider.value = clampf(amb * 100.0, 0.0, 100.0)
	if _sfx_slider != null and not _sfx_slider.has_focus():
		_sfx_slider.value = clampf(sfx * 100.0, 0.0, 100.0)
	if _bgm_val_lbl != null:
		_bgm_val_lbl.text = "%d%%" % int(round(bgm * 100.0))
	if _amb_val_lbl != null:
		_amb_val_lbl.text = "%d%%" % int(round(amb * 100.0))
	if _sfx_val_lbl != null:
		_sfx_val_lbl.text = "%d%%" % int(round(sfx * 100.0))
	_updating_audio_ui = false


func toggle_audio_popover(force_state: int = -1) -> void:
	if _audio_popover == null:
		return
	var target: bool = (not _audio_popover.visible) if force_state == -1 else (force_state == 1)
	_audio_popover.visible = target
	if target and animate_transitions:
		_audio_popover.modulate.a = 0.0
		create_tween().tween_property(_audio_popover, "modulate:a", 1.0, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_audio_popover.modulate.a = 1.0


func set_photo_mode(enabled: bool) -> void:
	if photo_mode == enabled:
		return
	photo_mode = enabled
	if enabled:
		close_all_modals()
		toggle_audio_popover(0)
	if _photo_hint_pill != null:
		_photo_hint_pill.visible = enabled
	photo_mode_toggled.emit(enabled)


func toggle_photo_mode() -> void:
	set_photo_mode(not photo_mode)


func _populate_ending_badges(box: HBoxContainer, unlocked: Array, _parchment_bg: bool) -> void:
	for c in box.get_children():
		c.queue_free()
	var specs: Array = [
		["EndingHarborMaster", "总舵", "archipelago_monument"],
		["EndingFloatTycoon", "浮城", "floating_deck"],
		["EndingRighteousSoul", "守义", "harbor_shrine"],
		["EndingWarmFamily", "家灯", "item_wedding_cake"],
		["EndingTideLegend", "渔王", "boat_lv6_flagship"],
	]
	for sp in specs:
		var got: bool = sp[0] in unlocked
		var badge: PanelContainer = PanelContainer.new()
		badge.add_theme_stylebox_override("panel", UITheme.make_flat(
			Color("#FBF2DF") if got else Color(0.95, 0.93, 0.88, 0.82),
			Color("#DEC189") if got else Color("#D6CBB7"),
			1, 10, 10.0, 10.0, 4.0, 4.0
		))
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 5)
		var tr: TextureRect = TextureRect.new()
		tr.texture = SpriteLibrary.get_tex(sp[2])
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(18, 18)
		tr.modulate = Color.WHITE if got else Color(0.75, 0.72, 0.68, 0.62)
		hb.add_child(tr)
		var l: Label = Label.new()
		l.text = sp[1] + (" ✓" if got else "")
		l.add_theme_font_override("font", font_serif_bold if got else font_serif_reg)
		l.add_theme_font_size_override("font_size", 12)
		l.add_theme_color_override("font_color", UITheme.INK_GOLD if got else UITheme.INK_MUTED)
		hb.add_child(l)
		badge.add_child(hb)
		box.add_child(badge)


func refresh_title_meta() -> void:
	if _title_endings_box == null:
		return
	var meta: Dictionary = SaveManager.load_meta(save_dir_override)
	var unlocked: Array = meta.get("unlocked_endings", [])
	_populate_ending_badges(_title_endings_box, unlocked, true)

	if _title_cozy_btn != null and _title_surv_btn != null and sim != null:
		UITheme.style_button(_title_cozy_btn, "teal" if sim.cozy_mode else "ghost", 12, 12, 4)
		UITheme.style_button(_title_surv_btn, "amber" if not sim.cozy_mode else "ghost", 12, 12, 4)

	var best_sum: Dictionary = SaveManager.get_slot_summary(0, save_dir_override)
	if not bool(best_sum.get("exists", false)):
		best_sum = SaveManager.get_slot_summary(1, save_dir_override)
	if bool(best_sum.get("exists", false)):
		_title_continue_btn.visible = true
		_title_continue_btn.text = "继续旅程 (D%d %s)" % [int(best_sum["day"]), String(best_sum["clock"])]
		UITheme.style_button(_title_new_btn, "wood", 14, 22, 7)
	else:
		_title_continue_btn.visible = false
		UITheme.style_button(_title_new_btn, "teal", 15, 22, 8)


func _set_hud_chrome_visible(vis: bool) -> void:
	if _vitals_widget != null:
		_vitals_widget.visible = vis
	if _tr_vbox != null:
		_tr_vbox.visible = vis
	if _dock_root != null:
		_dock_root.visible = vis
	if not vis and _audio_popover != null:
		_audio_popover.visible = false


func set_title_visible(vis: bool) -> void:
	if _title_overlay != null:
		_title_overlay.visible = vis
		if vis:
			photo_mode = false
			if _photo_hint_pill != null:
				_photo_hint_pill.visible = false
			refresh_title_meta()
	_set_hud_chrome_visible(not vis)


func is_title_visible() -> bool:
	return _title_overlay != null and _title_overlay.visible


func is_point_over_hud(screen_pos: Vector2) -> bool:
	if is_title_visible() or is_any_modal_open():
		return true
	if _vitals_widget != null and _vitals_widget.visible and _vitals_widget.get_global_rect().has_point(screen_pos):
		return true
	if _tr_vbox != null and _tr_vbox.visible:
		if _clock_map_widget != null and _clock_map_widget.visible and _clock_map_widget.get_global_rect().has_point(screen_pos):
			return true
		if _mini_btns != null and _mini_btns.visible and _mini_btns.get_global_rect().has_point(screen_pos):
			return true
	if _dock_root != null and _dock_root.visible and _dock_panel != null and _dock_panel.visible and _dock_panel.get_global_rect().has_point(screen_pos):
		return true
	if _audio_popover != null and _audio_popover.visible and _audio_popover.get_global_rect().has_point(screen_pos):
		return true
	return false


func close_all_modals() -> void:
	_inv_modal.visible = false
	_build_modal.visible = false
	_handbook_modal.visible = false
	_merchant_modal.visible = false
	_fleet_modal.visible = false
	_cabin_modal.visible = false
	_event_modal.visible = false
	_story_modal.visible = false
	_save_modal.visible = false
	if _villager_modal != null:
		_villager_modal.visible = false
	if _villagers_modal != null:
		_villagers_modal.visible = false
	if _auction_modal != null:
		_auction_modal.visible = false
	if _restoration_modal != null:
		_restoration_modal.visible = false
	if _daily_modal != null:
		_daily_modal.visible = false
	toggle_audio_popover(0)


func is_any_modal_open() -> bool:
	return _inv_modal.visible or _build_modal.visible or _handbook_modal.visible or _merchant_modal.visible or _fleet_modal.visible or _cabin_modal.visible or _event_modal.visible or _story_modal.visible or _save_modal.visible or (_villager_modal != null and _villager_modal.visible) or (_villagers_modal != null and _villagers_modal.visible) or (_auction_modal != null and _auction_modal.visible) or (_restoration_modal != null and _restoration_modal.visible) or (_daily_modal != null and _daily_modal.visible)


func toggle_modal(which: String) -> void:
	if which == "chart":
		if _handbook_modal.visible and _handbook_tab != 1:
			_handbook_tab = 1
			refresh_handbook()
			return
		var opening_c: bool = not (_handbook_modal.visible and _handbook_tab == 1)
		close_all_modals()
		if opening_c:
			_handbook_tab = 1
			_handbook_modal.visible = true
			if animate_transitions:
				_handbook_modal.modulate.a = 0.0
				create_tween().tween_property(_handbook_modal, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			else:
				_handbook_modal.modulate.a = 1.0
			refresh_handbook()
		return
	if which == "handbook":
		if _handbook_modal.visible and _handbook_tab != 0:
			_handbook_tab = 0
			refresh_handbook()
			return
	var target: Control = null
	match which:
		"inventory":
			target = _inv_modal
		"build":
			target = _build_modal
		"handbook":
			target = _handbook_modal
		"merchant":
			target = _merchant_modal
		"fleet":
			target = _fleet_modal
		"cabin":
			target = _cabin_modal
		"event":
			target = _event_modal
		"story", "drama":
			target = _story_modal
		"save":
			target = _save_modal
		"villagers":
			target = _villagers_modal
		"auction":
			target = _auction_modal
		"restoration":
			target = _restoration_modal
	if target == null:
		return
	var opening: bool = not target.visible
	close_all_modals()
	if opening:
		if which == "handbook":
			_handbook_tab = 0
		target.visible = true
		if animate_transitions:
			target.modulate.a = 0.0
			create_tween().tween_property(target, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		else:
			target.modulate.a = 1.0
		match which:
			"inventory":
				refresh_inventory()
			"build":
				refresh_build_menu()
			"handbook":
				refresh_handbook()
			"merchant":
				refresh_merchant()
			"fleet":
				refresh_fleet()
			"cabin":
				refresh_cabin_modal()
			"event":
				refresh_event_modal()
			"story", "drama":
				refresh_story_modal()
			"save":
				refresh_save_modal()
			"villagers":
				refresh_villagers_directory()
			"auction":
				refresh_auction_modal()
			"restoration":
				refresh_restoration_modal()


func _build_daily_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("清晨 · 海风小记", 620, 0, "item_echo_conch")
	_daily_modal = m["backdrop"]
	_daily_title = m["title"]
	_daily_box = VBoxContainer.new()
	_daily_box.add_theme_constant_override("separation", 8)
	m["body"].add_child(_daily_box)


func _daily_line(txt: String, col: Color, sz: int = 15, bold: bool = false) -> void:
	var l: Label = Label.new()
	l.text = txt
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(540, 0)
	l.add_theme_font_override("font", font_serif_bold if bold else font_serif_reg)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	_daily_box.add_child(l)


func open_daily_summary(sm: Dictionary) -> void:
	if _daily_modal == null or sm.is_empty():
		return
	for c in _daily_box.get_children():
		c.queue_free()
	var new_year: bool = bool(sm.get("new_year", false))
	_daily_title.text = ("光阴流转 · 第 %d 年" % int(sm.get("year", 1))) if new_year else "清晨 · 海风小记"
	_daily_line("%s   ·   强哥 %d 岁" % [String(sm.get("date", "")), int(sm.get("age", 26))], UITheme.INK_SEA, 16, true)
	if new_year:
		_daily_line("又是一年潮起潮落。你在码头站了一会儿，发现身边的人都在悄悄变老——", UITheme.INK_DARK, 15)
		for al in sm.get("aging", []):
			_daily_line("• " + String(al), UITheme.INK_MUTED, 15)
		_daily_box.add_child(UITheme.make_ornamental_divider())
	var gd: int = int(sm.get("gold_delta", 0))
	var rd: int = int(sm.get("rep_delta", 0))
	_daily_line("昨日账本：金币 %s%d   ·   声望 %s%d" % ["+" if gd >= 0 else "", gd, "+" if rd >= 0 else "", rd], UITheme.INK_GOOD if gd >= 0 else UITheme.INK_WARN, 15, true)
	var gained: Array = sm.get("gained", [])
	if not gained.is_empty():
		_daily_line("收获：" + "、".join(gained), UITheme.INK_DARK, 14)
	var hu: Array = sm.get("heart_up", [])
	var hdn: Array = sm.get("heart_down", [])
	if not hu.is_empty():
		_daily_line("♥ 更亲近了：" + "、".join(hu), UITheme.INK_GOOD, 14)
	if not hdn.is_empty():
		_daily_line("♡ 有些疏远：" + "、".join(hdn), UITheme.INK_WARN, 14)
	for po in sm.get("payouts", []):
		_daily_line("◆ " + String(po), UITheme.INK_GOLD, 15, true)
	_daily_box.add_child(UITheme.make_ornamental_divider())
	_daily_line("今日：%s   ·   下次退潮 %s" % [String(sm.get("weather", "")), String(sm.get("low_tide", "--:--"))], UITheme.INK_SEA, 15, true)
	if not String(sm.get("festival_today", "")).is_empty():
		_daily_line("★ 今天是「%s」，去码头和乡亲们一起热闹热闹吧！" % String(sm["festival_today"]), UITheme.INK_GOLD, 15, true)
	elif not String(sm.get("festival_up", "")).is_empty():
		_daily_line("☆ 「%s」就快到了。" % String(sm["festival_up"]), UITheme.INK_MUTED, 14)
	if bool(sm.get("has_drama", false)):
		_daily_line("码头那边好像吵吵嚷嚷的，出什么事了……", UITheme.INK_WARN, 14)
	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	var go_btn: Button = _make_button("出门赶海 →", "teal", func() -> void:
		close_all_modals()
	, Vector2(150, 36), 15, 12, 4)
	btn_row.add_child(go_btn)
	_daily_box.add_child(btn_row)
	close_all_modals()
	_daily_modal.visible = true
	if animate_transitions:
		_daily_modal.modulate.a = 0.0
		create_tween().tween_property(_daily_modal, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_daily_modal.modulate.a = 1.0


func _build_restoration_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("老渔港复兴殿堂 · 六大馆室修复", 904, 636, "harbor_shrine")
	_restoration_modal = m["backdrop"]
	_restoration_hdr_lbl = Label.new()
	_restoration_hdr_lbl.add_theme_font_override("font", font_serif_bold)
	_restoration_hdr_lbl.add_theme_font_size_override("font_size", 13)
	_restoration_hdr_lbl.add_theme_color_override("font_color", UITheme.INK_SEA)
	m["body"].add_child(_restoration_hdr_lbl)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m["body"].add_child(sc)
	_restoration_box = VBoxContainer.new()
	_restoration_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_restoration_box.add_theme_constant_override("separation", 10)
	sc.add_child(_restoration_box)


func refresh_restoration_modal() -> void:
	if _restoration_box == null or sim == null:
		return
	for c in _restoration_box.get_children():
		c.queue_free()
	var restored_cnt: int = HarborRestorationSystem.get_completed_count(sim)
	var shrine_ready: bool = HarborRestorationSystem.is_hall_complete(sim, "tide_sea_shrine")
	var prayer_id: String = String(sim.shrine_prayer)
	var prayer_txt: String = "未祈愿"
	if prayer_id == "low_tide":
		prayer_txt = "大退潮盲盒祈愿（已显灵）"
	elif prayer_id == "star_tide":
		prayer_txt = "荧光星潮夜祈愿（已显灵）"
	_restoration_hdr_lbl.text = "已修复馆室：%d / %d  ·  当前海神祈潮：%s  ·  [K] 随时查看" % [
		restored_cnt, HarborRestorationSystem.HALLS.size(), prayer_txt
	]

	# Top Action Card: Sea Shrine Prayers + Decade Finale
	var pray_card: PanelContainer = PanelContainer.new()
	pray_card.add_theme_stylebox_override("panel", UITheme.parchment_card("teal" if shrine_ready else "normal", 14, 10))
	var pray_h: HBoxContainer = HBoxContainer.new()
	pray_h.add_theme_constant_override("separation", 10)
	var pray_l: Label = Label.new()
	pray_l.text = "潮汐海神祠祈愿（即刻控潮显灵）：" if shrine_ready else "潮汐海神祠祈愿（修复「潮汐海神祠」后开启控潮）："
	pray_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pray_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pray_l.add_theme_font_override("font", font_serif_bold)
	pray_l.add_theme_font_size_override("font_size", 12)
	pray_l.add_theme_color_override("font_color", UITheme.INK_SEA if shrine_ready else UITheme.INK_MUTED)
	pray_h.add_child(pray_l)
	var p1_btn: Button = _make_button("大退潮祈愿", "amber" if prayer_id == "low_tide" else ("teal" if shrine_ready else "pill"), func() -> void:
		shrine_prayer_requested.emit("low_tide")
	, Vector2(118, 32), 11, 10, 4)
	p1_btn.disabled = not shrine_ready
	pray_h.add_child(p1_btn)
	var p2_btn: Button = _make_button("荧光星潮祈愿", "amber" if prayer_id == "star_tide" else ("teal" if shrine_ready else "pill"), func() -> void:
		shrine_prayer_requested.emit("star_tide")
	, Vector2(128, 32), 11, 10, 4)
	p2_btn.disabled = not shrine_ready
	pray_h.add_child(p2_btn)
	if restored_cnt >= 6 or CalendarFestivalSystem.get_year(sim.day) >= 4:
		var fin_btn: Button = _make_button("★ 十年灯火大典", "amber", func() -> void:
			close_all_modals()
			decade_ending_requested.emit()
		, Vector2(138, 32), 11, 10, 4)
		pray_h.add_child(fin_btn)
	pray_card.add_child(pray_h)
	_restoration_box.add_child(pray_card)

	# 2-Column Grid of 6 Restoration Halls
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	_restoration_box.add_child(grid)

	for hdef in HarborRestorationSystem.HALLS:
		var hid: String = String(hdef["id"])
		var done_arr: Array = sim.restoration_state.get(hid, [false, false, false])
		var completed: bool = HarborRestorationSystem.is_hall_complete(sim, hid)
		var slots: Array = hdef.get("slots", [])
		var filled_cnt: int = 0
		for v in done_arr:
			if bool(v):
				filled_cnt += 1

		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if completed else "normal", 14, 10))
		var cv: VBoxContainer = VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6)
		card.add_child(cv)

		var hdr_row: HBoxContainer = HBoxContainer.new()
		hdr_row.add_theme_constant_override("separation", 8)
		var h_nm: Label = Label.new()
		h_nm.text = "%s · %s" % [String(hdef["name"]), String(hdef.get("subtitle", ""))]
		h_nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h_nm.add_theme_font_override("font", font_serif_bold)
		h_nm.add_theme_font_size_override("font_size", 14)
		h_nm.add_theme_color_override("font_color", UITheme.INK_GOOD if completed else UITheme.INK_DARK)
		hdr_row.add_child(h_nm)
		var h_prog: Label = Label.new()
		var hall_open: bool = HarborRestorationSystem.is_hall_open(sim, hid)
		h_prog.text = "✓ 已复兴" if completed else ("%d / %d" % [filled_cnt, slots.size()] if hall_open else "◇ 未开放")
		h_prog.add_theme_font_override("font", font_serif_bold)
		h_prog.add_theme_font_size_override("font_size", 12)
		h_prog.add_theme_color_override("font_color", UITheme.INK_GOOD if completed else UITheme.INK_GOLD)
		hdr_row.add_child(h_prog)
		cv.add_child(hdr_row)

		var rew_l: Label = Label.new()
		rew_l.text = "永久特权：%s（奖励 +%d 金）" % [String(hdef.get("perk", "")), int(hdef.get("reward_gold", 0))]
		rew_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rew_l.add_theme_font_override("font", font_serif_reg)
		rew_l.add_theme_font_size_override("font_size", 13)
		rew_l.add_theme_color_override("font_color", UITheme.INK_SEA if completed else UITheme.INK_MUTED)
		cv.add_child(rew_l)
		if not hall_open:
			var lk_l: Label = Label.new()
			lk_l.text = "荒草没膝，乡亲们约好 %s 一起动工。" % HarborRestorationSystem.get_hall_open_text(hid)
			lk_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lk_l.add_theme_font_override("font", font_serif_reg)
			lk_l.add_theme_font_size_override("font_size", 13)
			lk_l.add_theme_color_override("font_color", UITheme.INK_MUTED)
			cv.add_child(lk_l)
			card.modulate = Color(1, 1, 1, 0.72)
			grid.add_child(card)
			continue

		for si in range(slots.size()):
			var sl: Dictionary = slots[si]
			var req_id: String = String(sl["item"])
			var req_qty: int = int(sl["qty"])
			var sl_done: bool = si < done_arr.size() and bool(done_arr[si])
			var have: int = sim.count_item(req_id)
			var can_give: bool = (not sl_done) and have >= req_qty
			var item_nm: String = String(ItemDatabase.get_item(req_id).get("name", req_id))

			var srow: HBoxContainer = HBoxContainer.new()
			srow.add_theme_constant_override("separation", 8)
			var str_ic: TextureRect = TextureRect.new()
			str_ic.texture = SpriteLibrary.get_item_tex(req_id)
			str_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			str_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			str_ic.custom_minimum_size = Vector2(24, 24)
			str_ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			srow.add_child(str_ic)

			var sl_lbl: Label = Label.new()
			sl_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sl_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sl_lbl.text = "%s ×%d  (%d/%d)" % [item_nm, req_qty, req_qty if sl_done else mini(have, req_qty), req_qty]
			sl_lbl.add_theme_font_override("font", font_serif_bold if can_give else font_serif_reg)
			sl_lbl.add_theme_font_size_override("font_size", 13)
			sl_lbl.add_theme_color_override("font_color", UITheme.INK_GOOD if sl_done else (UITheme.INK_DARK if can_give else UITheme.INK_MUTED))
			srow.add_child(sl_lbl)

			if sl_done:
				var ok_l: Label = Label.new()
				ok_l.text = "✓ 已供奉"
				ok_l.add_theme_font_override("font", font_serif_bold)
				ok_l.add_theme_font_size_override("font_size", 13)
				ok_l.add_theme_color_override("font_color", UITheme.INK_GOOD)
				srow.add_child(ok_l)
			else:
				var hid_cap: String = hid
				var si_cap: int = si
				var gb: Button = _make_button("供奉", "teal" if can_give else "pill", func() -> void:
					hall_contribute_requested.emit(hid_cap, si_cap)
				, Vector2(68, 28), 13, 8, 2)
				gb.disabled = not can_give
				if not can_give:
					gb.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#EFECE4"), Color("#D0C8B8"), 1, 10, 8.0, 8.0, 2.0, 2.0))
					gb.add_theme_color_override("font_disabled_color", UITheme.INK_MUTED)
				srow.add_child(gb)
			cv.add_child(srow)
		grid.add_child(card)


func _build_auction_modal() -> void:
	var m: Dictionary = _create_modal_backdrop("东南码头 · 珍品现场竞价", 840, 504, "portrait_npc_haiwei")
	_auction_modal = m["backdrop"]
	var body: VBoxContainer = m["body"]
	body.add_theme_constant_override("separation", 8)

	# 3-Column Confrontation Stage: Jin (Left) vs Item Showcase (Center) vs Haiwei (Right)
	var stage: HBoxContainer = HBoxContainer.new()
	stage.add_theme_constant_override("separation", 12)
	body.add_child(stage)

	# Left: Da Jinlian (Lowball Fish Broker)
	var jin_card: PanelContainer = PanelContainer.new()
	jin_card.custom_minimum_size = Vector2(240, 206)
	jin_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	jin_card.add_theme_stylebox_override("panel", UITheme.parchment_card("normal", 12, 10))
	var jin_v: VBoxContainer = VBoxContainer.new()
	jin_v.add_theme_constant_override("separation", 6)
	var jin_hdr: HBoxContainer = HBoxContainer.new()
	jin_hdr.add_theme_constant_override("separation", 8)
	var jin_tr: TextureRect = TextureRect.new()
	jin_tr.texture = SpriteLibrary.get_tex("portrait_npc_jin")
	jin_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	jin_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	jin_tr.custom_minimum_size = Vector2(54, 54)
	jin_hdr.add_child(jin_tr)
	var jin_meta: VBoxContainer = VBoxContainer.new()
	jin_meta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var jin_nm: Label = Label.new()
	jin_nm.text = "大金链"
	jin_nm.add_theme_font_override("font", font_serif_bold)
	jin_nm.add_theme_font_size_override("font_size", 15)
	jin_nm.add_theme_color_override("font_color", Color("#9B4228"))
	jin_meta.add_child(jin_nm)
	var jin_sub: Label = Label.new()
	jin_sub.text = "势利表哥 · 压价鱼贩"
	jin_sub.add_theme_font_override("font", font_serif_reg)
	jin_sub.add_theme_font_size_override("font_size", 13)
	jin_sub.add_theme_color_override("font_color", UITheme.INK_MUTED)
	jin_meta.add_child(jin_sub)
	jin_hdr.add_child(jin_meta)
	jin_v.add_child(jin_hdr)
	_auc_jin_lbl = Label.new()
	_auc_jin_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_auc_jin_lbl.add_theme_font_override("font", font_serif_reg)
	_auc_jin_lbl.add_theme_font_size_override("font_size", 12)
	_auc_jin_lbl.add_theme_color_override("font_color", UITheme.INK_BODY)
	_auc_jin_lbl.add_theme_constant_override("line_spacing", 3)
	jin_v.add_child(_auc_jin_lbl)
	jin_card.add_child(jin_v)
	stage.add_child(jin_card)

	# Center: Rare Catch Pedestal & Live Highest Bid Counter
	var mid_card: PanelContainer = PanelContainer.new()
	mid_card.custom_minimum_size = Vector2(248, 206)
	mid_card.add_theme_stylebox_override("panel", UITheme.parchment_card("gold", 14, 10))
	var mid_v: VBoxContainer = VBoxContainer.new()
	mid_v.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_v.add_theme_constant_override("separation", 5)
	_auc_item_tr = TextureRect.new()
	_auc_item_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_auc_item_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_auc_item_tr.custom_minimum_size = Vector2(72, 72)
	_auc_item_tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mid_v.add_child(_auc_item_tr)
	_auc_item_lbl = Label.new()
	_auc_item_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_auc_item_lbl.add_theme_font_override("font", font_serif_bold)
	_auc_item_lbl.add_theme_font_size_override("font_size", 15)
	_auc_item_lbl.add_theme_color_override("font_color", UITheme.INK_DARK)
	mid_v.add_child(_auc_item_lbl)
	_auc_price_lbl = Label.new()
	_auc_price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_auc_price_lbl.add_theme_font_override("font", font_serif_bold)
	_auc_price_lbl.add_theme_font_size_override("font_size", 18)
	_auc_price_lbl.add_theme_color_override("font_color", Color("#9B5812"))
	mid_v.add_child(_auc_price_lbl)
	_auc_round_lbl = Label.new()
	_auc_round_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_auc_round_lbl.add_theme_font_override("font", font_num_bold)
	_auc_round_lbl.add_theme_font_size_override("font_size", 13)
	_auc_round_lbl.add_theme_color_override("font_color", UITheme.INK_SEA)
	mid_v.add_child(_auc_round_lbl)
	mid_card.add_child(mid_v)
	stage.add_child(mid_card)

	# Right: Sister Haiwei (Generous Seafood House Boss)
	var hw_card: PanelContainer = PanelContainer.new()
	hw_card.custom_minimum_size = Vector2(240, 206)
	hw_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hw_card.add_theme_stylebox_override("panel", UITheme.parchment_card("teal", 12, 10))
	var hw_v: VBoxContainer = VBoxContainer.new()
	hw_v.add_theme_constant_override("separation", 6)
	var hw_hdr: HBoxContainer = HBoxContainer.new()
	hw_hdr.add_theme_constant_override("separation", 8)
	var hw_tr: TextureRect = TextureRect.new()
	hw_tr.texture = SpriteLibrary.get_tex("portrait_npc_haiwei")
	hw_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hw_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hw_tr.custom_minimum_size = Vector2(54, 54)
	hw_hdr.add_child(hw_tr)
	var hw_meta: VBoxContainer = VBoxContainer.new()
	hw_meta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var hw_nm: Label = Label.new()
	hw_nm.text = "海味姐"
	hw_nm.add_theme_font_override("font", font_serif_bold)
	hw_nm.add_theme_font_size_override("font_size", 15)
	hw_nm.add_theme_color_override("font_color", UITheme.INK_SEA)
	hw_meta.add_child(hw_nm)
	var hw_sub: Label = Label.new()
	hw_sub.text = "海味楼掌柜 · 高价识货"
	hw_sub.add_theme_font_override("font", font_serif_reg)
	hw_sub.add_theme_font_size_override("font_size", 13)
	hw_sub.add_theme_color_override("font_color", UITheme.INK_MUTED)
	hw_meta.add_child(hw_sub)
	hw_hdr.add_child(hw_meta)
	hw_v.add_child(hw_hdr)
	_auc_haiwei_lbl = Label.new()
	_auc_haiwei_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_auc_haiwei_lbl.add_theme_font_override("font", font_serif_reg)
	_auc_haiwei_lbl.add_theme_font_size_override("font_size", 12)
	_auc_haiwei_lbl.add_theme_color_override("font_color", UITheme.INK_BODY)
	_auc_haiwei_lbl.add_theme_constant_override("line_spacing", 3)
	hw_v.add_child(_auc_haiwei_lbl)
	hw_card.add_child(hw_v)
	stage.add_child(hw_card)

	# Middle: Fixed-height Live Dock Crowd Barrage Strip (latest 3 lines -> zero layout shift!)
	var brg_card: PanelContainer = PanelContainer.new()
	brg_card.custom_minimum_size = Vector2(0, 74)
	brg_card.clip_contents = true
	brg_card.add_theme_stylebox_override("panel", UITheme.parchment_card("normal", 14, 7))
	_auc_barrage_box = VBoxContainer.new()
	_auc_barrage_box.add_theme_constant_override("separation", 3)
	brg_card.add_child(_auc_barrage_box)
	body.add_child(brg_card)

	# Bottom: 3 Tactical Counter-Moves + Hammer Accept Button
	var move_hdr: Label = Label.new()
	move_hdr.text = "亮出绝活反击压价（最多三轮，每次抬价 + 赚声望）"
	move_hdr.add_theme_font_override("font", font_serif_bold)
	move_hdr.add_theme_font_size_override("font_size", 12)
	move_hdr.add_theme_color_override("font_color", UITheme.INK_GOLD)
	body.add_child(move_hdr)

	_auc_moves_box = HBoxContainer.new()
	_auc_moves_box.add_theme_constant_override("separation", 10)
	body.add_child(_auc_moves_box)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 10)
	foot.add_child(_make_button("暂不出售", "wood", func() -> void: close_all_modals(), Vector2(108, 38), 13, 14, 5))
	_auc_accept_btn = _make_button("◆ 成交落锤！", "teal", func() -> void:
		auction_accept_requested.emit()
	, Vector2(210, 40), 14, 18, 6)
	foot.add_child(_auc_accept_btn)
	body.add_child(foot)


func open_auction_modal() -> void:
	if _auction_modal == null:
		return
	close_all_modals()
	_auction_modal.visible = true
	if animate_transitions:
		_auction_modal.modulate.a = 0.0
		create_tween().tween_property(_auction_modal, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_auction_modal.modulate.a = 1.0
	refresh_auction_modal()


func refresh_auction_modal() -> void:
	if _auction_modal == null:
		return
	var auc: Dictionary = sim.active_auction
	if auc.is_empty():
		close_all_modals()
		return
	var iid: String = String(auc.get("item_id", ""))
	var iname: String = String(auc.get("item_name", iid))
	var base_p: int = maxi(1, int(auc.get("base_price", 100)))
	var cur_bid: int = int(auc.get("current_bid", base_p))
	var rnd: int = int(auc.get("round", 1))
	var max_r: int = int(auc.get("max_rounds", 3))
	var mult: float = float(cur_bid) / float(base_p)
	var used: Array = auc.get("used_moves", [])

	_auc_item_tr.texture = SpriteLibrary.get_item_tex(iid)
	_auc_item_lbl.text = "%s（市价 %d 金）" % [iname, base_p]
	_auc_price_lbl.text = "当前最高价：%d 金（%.2f×）" % [cur_bid, mult]
	_auc_round_lbl.text = "竞价回合：%d / %d" % [mini(rnd, max_r), max_r] if rnd <= max_r else "★ 三轮竞价已达顶峰！快落锤成交！"
	_auc_jin_lbl.text = String(auc.get("jin_line", ""))
	_auc_haiwei_lbl.text = String(auc.get("haiwei_line", ""))
	_auc_accept_btn.text = "◆ 成交落锤！（+%d 金）" % cur_bid

	for c in _auc_barrage_box.get_children():
		c.queue_free()
	var brg: Array = auc.get("barrage", [])
	var show_brg: Array = brg.slice(maxi(0, brg.size() - 3))
	for line in show_brg:
		var bl: Label = Label.new()
		bl.text = "· " + String(line)
		bl.add_theme_font_override("font", font_serif_reg)
		bl.add_theme_font_size_override("font_size", 13)
		bl.add_theme_color_override("font_color", UITheme.INK_SEA)
		_auc_barrage_box.add_child(bl)

	for c in _auc_moves_box.get_children():
		c.queue_free()
	var moves: Array = [
		["show_live", "亮出活体重量", "amber"],
		["call_haiwei", "请海味姐掌眼", "teal"],
		["reveal_origin", "揭秘盘坑出处", "wood"],
	]
	for mv in moves:
		var mid: String = String(mv[0])
		var mtitle: String = String(mv[1])
		var mvar: String = String(mv[2])
		var is_used: bool = (mid in used) or (rnd > max_r)
		var btn: Button = _make_button(("✓ " + mtitle) if (mid in used) else mtitle, "wood" if is_used else mvar, func() -> void:
			auction_tactic_requested.emit(mid)
		, Vector2(0, 36), 13, 12, 5)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = is_used
		if is_used:
			btn.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#ECE6DA"), Color("#C9BEA9"), 1, 12, 12.0, 12.0, 5.0, 5.0))
			btn.add_theme_color_override("font_disabled_color", Color("#6A5E50"))
		_auc_moves_box.add_child(btn)


func _add_cost_chip(parent: HBoxContainer, tex: Texture2D, txt: String, ok: bool) -> void:
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 3)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if tex != null:
		var tr: TextureRect = TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(18, 18)
		tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(tr)
	var l: Label = Label.new()
	l.text = txt
	l.add_theme_font_override("font", font_num_bold)
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", UITheme.INK_GOOD if ok else UITheme.INK_WARN)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(l)
	parent.add_child(hb)


func _tag_icon_tex(tag_name: String) -> Texture2D:
	match tag_name:
		"Pole":
			return SpriteLibrary.get_tex("item_stick")
		"Rope":
			return SpriteLibrary.get_tex("item_rope")
		"Sharp":
			return SpriteLibrary.get_tex("item_flint")
		_:
			return SpriteLibrary.get_tex("item_palm_frond")


func refresh_inventory() -> void:
	for c in _bag_grid.get_children():
		c.queue_free()
	const CONSUMABLE_IDS: Array = [
		"TunaSashimi", "PearlChowder", "SeafoodFeast", "UniBowl", "GrilledCrab", "BerryTea", "CoconutSoup",
		"CannedFood", "FreshWaterBottle", "Coconut", "CookedFish", "DriedFish",
		"WildBerry", "Bandage", "Herb", "Clam", "RawFish",
		"RazorClam", "BlueCrab", "SeaBream", "SeaUrchin", "LuminousSquid", "PearlOyster", "GoldenTuna",
	]
	for item_id in sim.inventory.keys():
		var cnt: int = int(sim.inventory[item_id])
		if cnt <= 0:
			continue
		var def: Dictionary = ItemDatabase.get_item(item_id)
		var is_use: bool = item_id in CONSUMABLE_IDS
		var tile: Button = Button.new()
		tile.custom_minimum_size = Vector2(62, 70)
		var norm_sb: StyleBoxFlat = UITheme.parchment_slot(4)
		var hov_sb: StyleBoxFlat = norm_sb.duplicate()
		hov_sb.border_color = UITheme.ACCENT_TEAL if is_use else norm_sb.border_color
		hov_sb.bg_color = norm_sb.bg_color.lightened(0.04)
		tile.add_theme_stylebox_override("normal", norm_sb)
		tile.add_theme_stylebox_override("hover", hov_sb)
		tile.add_theme_stylebox_override("pressed", hov_sb)
		tile.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var tip_parts: Array = [String(def.get("name", item_id))]
		if float(def.get("hyd", 0.0)) != 0.0:
			tip_parts.append("水分 %+d" % int(def["hyd"]))
		if float(def.get("hun", 0.0)) != 0.0:
			tip_parts.append("饱腹 %+d" % int(def["hun"]))
		if float(def.get("san", 0.0)) != 0.0:
			tip_parts.append("心情 %+d" % int(def["san"]))
		if float(def.get("hp", 0.0)) != 0.0:
			tip_parts.append("生命 %+d" % int(def["hp"]))
		if float(def.get("heal", 0.0)) > 0.0:
			tip_parts.append("止血 -%d" % int(def["heal"]))
		var b_key: String = String(def.get("buff", ""))
		if not b_key.is_empty():
			tip_parts.append("%s %dh" % ["赶海幸运" if b_key == "forage_luck" else "满帆丰收", int(def.get("buff_h", 6.0))])
		if int(def.get("price", 0)) > 0:
			tip_parts.append("售 %d 金" % sim.get_sell_price(item_id))
		if is_use:
			tip_parts.append("（点击使用）")
		elif bool(def.get("equip", false)):
			tip_parts.append("（随身装备）")
		tile.tooltip_text = " · ".join(tip_parts)
		if is_use:
			var uid: String = item_id
			tile.pressed.connect(func() -> void:
				hotbar_used.emit(uid)
				refresh_inventory()
			)
		var vb: VBoxContainer = VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 2)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tr: TextureRect = TextureRect.new()
		tr.texture = SpriteLibrary.get_item_tex(item_id)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(34, 34)
		tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(tr)
		var nm_str: String = String(def.get("name", item_id))
		var nl: Label = Label.new()
		nl.text = ("%s ×%d" % [nm_str.left(4), cnt]) if cnt > 1 else nm_str
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.add_theme_font_override("font", font_serif_bold)
		nl.add_theme_font_size_override("font_size", 12)
		nl.add_theme_color_override("font_color", UITheme.INK_DARK)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(nl)
		tile.add_child(vb)
		_bag_grid.add_child(tile)

	for c in _recipe_grid.get_children():
		c.queue_free()
	for r in ItemDatabase.RECIPES:
		if sim.cozy_mode and bool(r.get("survival_only", false)):
			continue
		var out_def: Dictionary = ItemDatabase.get_item(String(r["out"]))
		var owned: bool = bool(out_def.get("equip", false)) and sim.has_equip(String(r["out"]))
		var req: Dictionary = sim.resolve_reqs(r["exact"], r["tags"])
		var can: bool = (not owned) and req["ok"] and (not r.get("need_fire", false) or sim.near_lit_fire()) and (not r.get("need_rack", false) or sim.near_rack()) and (not r.get("need_tea", false) or sim.near_tea_source()) and (not r.get("need_kitchen", false) or sim.near_kitchen()) and (not r.get("need_kitchen_or_fire", false) or sim.near_kitchen() or sim.near_lit_fire())
		var rid: String = r["id"]
		var card_kind: String = "locked" if owned else ("ready" if can else "normal")
		var btn: Button = _make_card_button(card_kind, Vector2(246, 76), func() -> void: craft_requested.emit(rid))
		btn.disabled = owned
		if owned:
			btn.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#ECF0E8"), Color("#B0C4B6"), 1, 12, 10.0, 10.0, 6.0, 6.0))

		var hb: HBoxContainer = HBoxContainer.new()
		hb.set_anchors_preset(Control.PRESET_FULL_RECT)
		hb.offset_left = 10; hb.offset_right = -10; hb.offset_top = 6; hb.offset_bottom = -6
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_theme_constant_override("separation", 10)
		btn.add_child(hb)

		var otr: TextureRect = TextureRect.new()
		otr.texture = SpriteLibrary.get_item_tex(r["out"])
		otr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		otr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		otr.custom_minimum_size = Vector2(38, 38)
		otr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		otr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(otr)

		var info_v: VBoxContainer = VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.alignment = BoxContainer.ALIGNMENT_CENTER
		info_v.add_theme_constant_override("separation", 2)
		info_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(info_v)

		var title_row: HBoxContainer = HBoxContainer.new()
		title_row.add_theme_constant_override("separation", 6)
		title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var clean_title: String = String(r["name"]).split(" (")[0].split(" x")[0]
		var title_l: Label = Label.new()
		title_l.text = clean_title
		title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_l.add_theme_font_override("font", font_serif_bold)
		title_l.add_theme_font_size_override("font_size", 13)
		title_l.add_theme_color_override("font_color", UITheme.INK_GOOD if owned else (UITheme.INK_DARK if can else UITheme.INK_BODY))
		title_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_row.add_child(title_l)
		if owned:
			var own_l: Label = Label.new()
			own_l.text = "✓ 已拥有"
			own_l.add_theme_font_override("font", font_serif_bold)
			own_l.add_theme_font_size_override("font_size", 12)
			own_l.add_theme_color_override("font_color", UITheme.INK_GOOD)
			own_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			title_row.add_child(own_l)
		info_v.add_child(title_row)

		var eff_l: Label = Label.new()
		eff_l.text = String(r.get("effect", r.get("desc", "")))
		eff_l.add_theme_font_override("font", font_serif_reg)
		eff_l.add_theme_font_size_override("font_size", 13)
		eff_l.add_theme_color_override("font_color", UITheme.INK_MUTED)
		eff_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_v.add_child(eff_l)

		var chips_h: HBoxContainer = HBoxContainer.new()
		chips_h.add_theme_constant_override("separation", 7)
		chips_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for pair in r["exact"]:
			var have: int = sim.count_item(pair[0])
			var need: int = int(pair[1])
			_add_cost_chip(chips_h, SpriteLibrary.get_item_tex(pair[0]), "%d/%d" % [have, need], have >= need)
		for treq in r["tags"]:
			var t_have: int = sim.count_tag(String(treq[0]))
			var t_need: int = int(treq[1])
			_add_cost_chip(chips_h, _tag_icon_tex(treq[0]), "%s %d/%d" % [treq[2], t_have, t_need], t_have >= t_need)
		if r.get("need_fire", false):
			_add_cost_chip(chips_h, SpriteLibrary.get_tex("campfire"), "火", sim.near_lit_fire())
		elif r.get("need_rack", false):
			_add_cost_chip(chips_h, SpriteLibrary.get_tex("drying_rack"), "架", sim.near_rack())
		elif r.get("need_tea", false):
			_add_cost_chip(chips_h, SpriteLibrary.get_tex("cozy_tea_stove"), "灶", sim.near_tea_source())
		elif r.get("need_kitchen", false):
			_add_cost_chip(chips_h, SpriteLibrary.get_tex("seafood_kitchen"), "料理台", sim.near_kitchen())
		elif r.get("need_kitchen_or_fire", false):
			_add_cost_chip(chips_h, SpriteLibrary.get_tex("seafood_kitchen"), "灶/火", sim.near_kitchen() or sim.near_lit_fire())
		info_v.add_child(chips_h)

		_recipe_grid.add_child(btn)


const BUILD_TAB_TYPES: Dictionary = {
	1: ["FloatingDeck", "DriftNetWall", "AquacultureCage", "SeafoodFactory", "DesalinationTower", "LivestreamBooth"],
	2: ["SeafoodKitchen", "WoodenPier", "FishMarketStall", "CrewBarracks", "WatchTower", "CargoWarehouse", "ArchipelagoMonument"],
	3: ["HarborLantern", "FlowerArch", "ShellFountain", "Hammock", "WindChime", "TeaStove"],
	4: ["Campfire", "LeanToShelter", "TimberHut", "WaterStill", "TideFishTrap", "DryingRack", "Raft", "SignalBeacon"],
}


func refresh_build_menu() -> void:
	for ti in range(_build_tab_btns.size()):
		UITheme.style_button(_build_tab_btns[ti], "teal" if ti == _build_tab else "wood", 12, 12, 4)
	for c in _build_grid.get_children():
		c.queue_free()
	var allowed: Array = BUILD_TAB_TYPES.get(_build_tab, [])
	for btype in ItemDatabase.BUILDING_ORDER:
		if _build_tab != 0 and not (btype in allowed):
			continue
		var d: Dictionary = ItemDatabase.get_building(btype)
		var req: Dictionary = sim.resolve_reqs(d["costs"], d["tags"])
		var mon_locked: bool = (btype == "ArchipelagoMonument" and sim.outposts.size() < 4)
		var can: bool = bool(req["ok"]) and (not mon_locked)
		var bt: String = btype
		var btn: Button = _make_card_button("locked" if mon_locked else ("ready" if can else "normal"), Vector2(354, 100), func() -> void:
			close_all_modals()
			build_selected.emit(bt)
		)

		var hb: HBoxContainer = HBoxContainer.new()
		hb.set_anchors_preset(Control.PRESET_FULL_RECT)
		hb.offset_left = 12; hb.offset_right = -12; hb.offset_top = 8; hb.offset_bottom = -8
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_theme_constant_override("separation", 12)
		btn.add_child(hb)

		var btr: TextureRect = TextureRect.new()
		btr.texture = SpriteLibrary.get_building_tex(btype)
		btr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		btr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		btr.custom_minimum_size = Vector2(58, 58)
		btr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(btr)

		var iv: VBoxContainer = VBoxContainer.new()
		iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		iv.alignment = BoxContainer.ALIGNMENT_CENTER
		iv.add_theme_constant_override("separation", 3)
		iv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(iv)

		var nl: Label = Label.new()
		nl.text = d["name"]
		nl.add_theme_font_override("font", font_serif_bold)
		nl.add_theme_font_size_override("font_size", 15)
		nl.add_theme_color_override("font_color", UITheme.INK_WARN if mon_locked else (UITheme.INK_DARK if can else UITheme.INK_BODY))
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		iv.add_child(nl)

		var dl: Label = Label.new()
		dl.text = String(d.get("desc", ""))
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_override("font", font_serif_reg)
		dl.add_theme_font_size_override("font_size", 13)
		dl.add_theme_color_override("font_color", UITheme.INK_MUTED)
		dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		iv.add_child(dl)

		var chips_h: HBoxContainer = HBoxContainer.new()
		chips_h.add_theme_constant_override("separation", 8)
		chips_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if mon_locked:
			_add_cost_chip(chips_h, SpriteLibrary.get_tex("outpost_flag_wild"), "据点 %d/4" % sim.outposts.size(), false)
		for pair in d["costs"]:
			var have: int = sim.count_item(pair[0])
			var need: int = int(pair[1])
			_add_cost_chip(chips_h, SpriteLibrary.get_item_tex(pair[0]), "%d/%d" % [have, need], have >= need)
		for treq in d["tags"]:
			var t_have_b: int = sim.count_tag(String(treq[0]))
			var t_need_b: int = int(treq[1])
			_add_cost_chip(chips_h, _tag_icon_tex(treq[0]), "%s %d/%d" % [treq[2], t_have_b, t_need_b], t_have_b >= t_need_b)
		iv.add_child(chips_h)

		_build_grid.add_child(btn)


func _populate_sea_chart_cards(container: VBoxContainer) -> void:
	var unlocked_cnt: int = 0
	for sid_c in TerrainData.SEA_SECTOR_ORDER:
		if sim.is_sector_unlocked(String(sid_c)):
			unlocked_cnt += 1
	var hdr_c: PanelContainer = PanelContainer.new()
	hdr_c.add_theme_stylebox_override("panel", UITheme.parchment_card("teal", 14, 8))
	var hdr_h: HBoxContainer = HBoxContainer.new()
	hdr_h.add_theme_constant_override("separation", 10)
	hdr_c.add_child(hdr_h)
	var hdr_l: Label = Label.new()
	hdr_l.text = "群岛海图开拓进度：%d / %d 片海域   ·   当前持有：%d 金" % [unlocked_cnt, TerrainData.SEA_SECTOR_ORDER.size(), sim.gold]
	hdr_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr_l.add_theme_font_override("font", font_serif_bold)
	hdr_l.add_theme_font_size_override("font_size", 12)
	hdr_l.add_theme_color_override("font_color", UITheme.INK_DARK)
	hdr_h.add_child(hdr_l)
	var can_recall_c: bool = sim.count_building_type("Raft") > 0 and not sim.in_raft
	var rec_btn_c: Button = _make_button("召回渔船", "amber" if can_recall_c else "pill", func() -> void:
		recall_boat_requested.emit()
	, Vector2(118, 30), 11, 10, 3)
	rec_btn_c.disabled = not can_recall_c
	if not can_recall_c:
		rec_btn_c.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#ECF0E8"), Color("#B0C4B6"), 1, 10, 10.0, 10.0, 4.0, 4.0))
		rec_btn_c.add_theme_color_override("font_disabled_color", UITheme.INK_MUTED)
	hdr_h.add_child(rec_btn_c)
	container.add_child(hdr_c)

	for sid in TerrainData.SEA_SECTOR_ORDER:
		var sid_s: String = String(sid)
		var sec: Dictionary = TerrainData.SEA_SECTORS[sid_s]
		var unlocked: bool = sim.is_sector_unlocked(sid_s)
		var cost: int = int(sec.get("cost", 0))
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if unlocked else "normal", 14, 6))
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		card.add_child(hb)

		var lv: VBoxContainer = VBoxContainer.new()
		lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lv.add_theme_constant_override("separation", 2)
		hb.add_child(lv)

		var title_r: HBoxContainer = HBoxContainer.new()
		title_r.add_theme_constant_override("separation", 8)
		var nm: Label = Label.new()
		nm.text = String(sec.get("name", sid_s))
		nm.add_theme_font_override("font", font_serif_bold)
		nm.add_theme_font_size_override("font_size", 14)
		nm.add_theme_color_override("font_color", UITheme.INK_GOOD if unlocked else UITheme.INK_DARK)
		title_r.add_child(nm)

		var badge: PanelContainer = PanelContainer.new()
		badge.add_theme_stylebox_override("panel", UITheme.make_flat(Color("#E6F1E6") if unlocked else Color("#F3EAD7"), Color("#9ABEA0") if unlocked else Color("#D4C29E"), 1, 8, 8.0, 8.0, 1.0, 1.0))
		var bl: Label = Label.new()
		bl.text = "✓ 已开拓" if unlocked else "◇ 迷雾封锁"
		bl.add_theme_font_override("font", font_serif_bold)
		bl.add_theme_font_size_override("font_size", 13)
		bl.add_theme_color_override("font_color", UITheme.INK_GOOD if unlocked else UITheme.INK_GOLD)
		badge.add_child(bl)
		title_r.add_child(badge)

		var nid_c: String = String(sec.get("npc_id", ""))
		if not nid_c.is_empty():
			var vd_c: Dictionary = VillagerDatabase.get_villager(nid_c)
			if not vd_c.is_empty():
				var n_badge: PanelContainer = PanelContainer.new()
				n_badge.add_theme_stylebox_override("panel", UITheme.make_flat(Color("#F7EFE3"), Color("#DEC5A4"), 1, 8, 7.0, 7.0, 1.0, 1.0))
				var nbl: Label = Label.new()
				nbl.text = "%s · %s %d♥" % [String(vd_c["name"]), String(vd_c["title"]), sim.get_villager_heart_count(nid_c)]
				nbl.add_theme_font_override("font", font_serif_bold)
				nbl.add_theme_font_size_override("font_size", 13)
				nbl.add_theme_color_override("font_color", Color("#7A5314"))
				n_badge.add_child(nbl)
				title_r.add_child(n_badge)
		lv.add_child(title_r)

		var dl: Label = Label.new()
		dl.text = String(sec.get("desc", ""))
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_override("font", font_serif_reg)
		dl.add_theme_font_size_override("font_size", 13)
		dl.add_theme_color_override("font_color", UITheme.INK_BODY)
		lv.add_child(dl)

		var sp_row: HBoxContainer = HBoxContainer.new()
		sp_row.add_theme_constant_override("separation", 5)
		var sp_lbl: Label = Label.new()
		sp_lbl.text = "特产："
		sp_lbl.add_theme_font_override("font", font_serif_reg)
		sp_lbl.add_theme_font_size_override("font_size", 13)
		sp_lbl.add_theme_color_override("font_color", UITheme.INK_MUTED)
		sp_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sp_row.add_child(sp_lbl)
		for sp_id in sec.get("species", []):
			var slot: PanelContainer = PanelContainer.new()
			slot.add_theme_stylebox_override("panel", UITheme.parchment_slot(1))
			var tr: TextureRect = TextureRect.new()
			tr.texture = SpriteLibrary.get_item_tex(String(sp_id))
			if String(sp_id) == "SeaBream":
				tr.modulate = Color(0.86, 1.02, 1.18, 1.0)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(20, 20)
			tr.tooltip_text = String(ItemDatabase.get_item(String(sp_id)).get("name", sp_id))
			slot.add_child(tr)
			sp_row.add_child(slot)
			var sn: Label = Label.new()
			sn.text = String(ItemDatabase.get_item(String(sp_id)).get("name", sp_id))
			sn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sn.add_theme_font_override("font", font_serif_reg)
			sn.add_theme_font_size_override("font_size", 12)
			sn.add_theme_color_override("font_color", UITheme.INK_BODY)
			sp_row.add_child(sn)
		lv.add_child(sp_row)

		var right_v: VBoxContainer = VBoxContainer.new()
		right_v.alignment = BoxContainer.ALIGNMENT_CENTER
		right_v.custom_minimum_size = Vector2(138, 0)
		hb.add_child(right_v)
		if unlocked:
			var has_boat: bool = sim.count_building_type("Raft") > 0
			var target_sail_sid: String = sid_s
			var sail_b: Button = _make_button("◆ 扬帆前往" if has_boat else "需先造渔船", "teal" if has_boat else "pill", func() -> void:
				fast_sail_sector_requested.emit(target_sail_sid)
			, Vector2(128, 32), 11, 10, 4)
			sail_b.disabled = not has_boat
			if not has_boat:
				sail_b.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#ECF0E8"), Color("#B0C4B6"), 1, 12, 10.0, 10.0, 4.0, 4.0))
				sail_b.add_theme_color_override("font_disabled_color", UITheme.INK_MUTED)
			right_v.add_child(sail_b)
		else:
			var target_sid: String = sid_s
			var can_buy: bool = sim.gold >= cost
			var ul_btn: Button = _make_button("开拓 · %d 金" % cost, "amber" if can_buy else "wood", func() -> void:
				unlock_sector_requested.emit(target_sid)
			, Vector2(128, 32), 11, 10, 4)
			right_v.add_child(ul_btn)
		container.add_child(card)


func refresh_merchant() -> void:
	if _merchant_box == null:
		return
	for c in _merchant_box.get_children():
		c.queue_free()
	if _merchant_gold_lbl != null:
		_merchant_gold_lbl.text = "持有：%d 金" % sim.gold
	if _m_tab_sell_btn != null:
		UITheme.style_button(_m_tab_sell_btn, "teal" if _merchant_tab == 0 else "wood", 13, 18, 5)
	if _m_tab_shop_btn != null:
		UITheme.style_button(_m_tab_shop_btn, "teal" if _merchant_tab == 1 else "wood", 13, 18, 5)
	if _m_tab_chart_btn != null:
		UITheme.style_button(_m_tab_chart_btn, "teal" if _merchant_tab == 2 else "wood", 13, 18, 5)

	if _merchant_tab == 0:
		var hot_card: PanelContainer = PanelContainer.new()
		hot_card.add_theme_stylebox_override("panel", UITheme.parchment_card("gold", 16, 10))
		var hot_h: HBoxContainer = HBoxContainer.new()
		hot_h.add_theme_constant_override("separation", 10)
		hot_card.add_child(hot_h)
		var hot_v: VBoxContainer = VBoxContainer.new()
		hot_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hot_v.add_theme_constant_override("separation", 4)
		var ht: Label = Label.new()
		ht.text = "今日热销收购（×1.5 高价）· 第 %d 天行情" % sim.day
		ht.add_theme_font_override("font", font_serif_bold)
		ht.add_theme_font_size_override("font_size", 13)
		ht.add_theme_color_override("font_color", Color("#7A5314"))
		hot_v.add_child(ht)
		var hot_names: HBoxContainer = HBoxContainer.new()
		hot_names.add_theme_constant_override("separation", 10)
		for hid in sim.market_hot_items:
			var hs: String = String(hid)
			var h_chip: HBoxContainer = HBoxContainer.new()
			h_chip.add_theme_constant_override("separation", 4)
			var htr: TextureRect = TextureRect.new()
			htr.texture = SpriteLibrary.get_item_tex(hs)
			htr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			htr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			htr.custom_minimum_size = Vector2(22, 22)
			h_chip.add_child(htr)
			var hl: Label = Label.new()
			hl.text = "%s (%d金)" % [String(ItemDatabase.get_item(hs).get("name", hs)), sim.get_sell_price(hs)]
			hl.add_theme_font_override("font", font_serif_bold)
			hl.add_theme_font_size_override("font_size", 12)
			hl.add_theme_color_override("font_color", UITheme.INK_DARK)
			h_chip.add_child(hl)
			hot_names.add_child(h_chip)
		hot_v.add_child(hot_names)
		hot_h.add_child(hot_v)
		var sell_all_btn: Button = _make_button("一键清仓生鲜", "teal", func() -> void:
			sell_all_raw_requested.emit()
		, Vector2(142, 38), 13, 14, 5)
		sell_all_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hot_h.add_child(sell_all_btn)
		_merchant_box.add_child(hot_card)

		# v4.0 M1 Dock Auction Banner when carrying rare sea kings or sunken antiques
		if sim.has_auctionable_treasure():
			var auc_card: PanelContainer = PanelContainer.new()
			auc_card.add_theme_stylebox_override("panel", UITheme.parchment_card("ready", 14, 9))
			var auc_h: HBoxContainer = HBoxContainer.new()
			auc_h.add_theme_constant_override("separation", 10)
			auc_card.add_child(auc_h)
			var atr: TextureRect = TextureRect.new()
			atr.texture = SpriteLibrary.get_tex("portrait_npc_haiwei")
			atr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			atr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			atr.custom_minimum_size = Vector2(44, 44)
			auc_h.add_child(atr)
			var av: VBoxContainer = VBoxContainer.new()
			av.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			av.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			av.add_theme_constant_override("separation", 2)
			var at_l: Label = Label.new()
			at_l.text = "海味姐：强哥！你包里有稀世海王/古董盲盒，别贱卖，来码头开拍！"
			at_l.add_theme_font_override("font", font_serif_bold)
			at_l.add_theme_font_size_override("font_size", 13)
			at_l.add_theme_color_override("font_color", UITheme.INK_GOOD)
			av.add_child(at_l)
			var as_l: Label = Label.new()
			as_l.text = "三轮亮货竞价打脸大金链 · 最高可拍出 2.25× 市价 + 渔港声望！"
			as_l.add_theme_font_override("font", font_serif_reg)
			as_l.add_theme_font_size_override("font_size", 12)
			as_l.add_theme_color_override("font_color", UITheme.INK_BODY)
			av.add_child(as_l)
			auc_h.add_child(av)
			var auc_btn: Button = _make_button("◆ 珍品现场竞价", "amber", func() -> void:
				auction_open_requested.emit()
			, Vector2(142, 38), 13, 12, 5)
			auc_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			auc_h.add_child(auc_btn)
			_merchant_box.add_child(auc_card)

		# Daily Harbor Orders Bounty Board (3 fresh orders/day + 50g full-sweep bonus!)
		if not sim.daily_orders.is_empty():
			var ord_hdr: HBoxContainer = HBoxContainer.new()
			ord_hdr.add_theme_constant_override("separation", 8)
			var oh_lbl: Label = Label.new()
			var done_cnt: int = 0
			for od in sim.daily_orders:
				if bool(od.get("done", false)):
					done_cnt += 1
			oh_lbl.text = "★ 今日港口悬赏委托 (%d/%d)  ·  全完成额外奖 +50 金" % [done_cnt, sim.daily_orders.size()]
			oh_lbl.add_theme_font_override("font", font_serif_bold)
			oh_lbl.add_theme_font_size_override("font_size", 13)
			oh_lbl.add_theme_color_override("font_color", Color("#2A6D70") if not sim.daily_orders_bonus_claimed else Color("#7A5314"))
			ord_hdr.add_child(oh_lbl)
			_merchant_box.add_child(ord_hdr)

			for ord in sim.daily_orders:
				var oid_s: String = String(ord.get("id", ""))
				var is_done: bool = bool(ord.get("done", false))
				var can_del: bool = sim.can_deliver_order(ord)
				var prog_v: int = mini(sim.get_order_progress(ord), int(ord.get("qty", 1)))
				var need_v: int = int(ord.get("qty", 1))
				var bi_s: String = String(ord.get("bonus_item", ""))
				var bi_name: String = String(ItemDatabase.get_item(bi_s).get("name", bi_s)) if not bi_s.is_empty() else ""
				var ocard: PanelContainer = PanelContainer.new()
				ocard.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if can_del else ("gold" if is_done else "normal"), 12, 7))
				var oh: HBoxContainer = HBoxContainer.new()
				oh.add_theme_constant_override("separation", 10)
				ocard.add_child(oh)

				var oicon_f: PanelContainer = PanelContainer.new()
				oicon_f.add_theme_stylebox_override("panel", UITheme.parchment_slot(4))
				var oitr: TextureRect = TextureRect.new()
				oitr.texture = SpriteLibrary.get_item_tex(String(ord.get("item", "Clam")))
				oitr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				oitr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				oitr.custom_minimum_size = Vector2(32, 32)
				oicon_f.add_child(oitr)
				oh.add_child(oicon_f)

				var ov: VBoxContainer = VBoxContainer.new()
				ov.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				ov.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				ov.add_theme_constant_override("separation", 2)
				var ot_l: Label = Label.new()
				ot_l.text = "%s · %s" % [String(ord.get("title", "")), String(ord.get("patron", ""))]
				ot_l.add_theme_font_override("font", font_serif_bold)
				ot_l.add_theme_font_size_override("font_size", 13)
				ot_l.add_theme_color_override("font_color", UITheme.INK_DARK)
				ov.add_child(ot_l)
				var os_l: Label = Label.new()
				os_l.text = "需 %s ×%d (%d/%d)   ·   赏 %d金%s" % [
					String(ord.get("item_label", ord.get("item", ""))), need_v, prog_v, need_v,
					int(ord.get("reward_gold", 0)),
					(" + %s×%d" % [bi_name, int(ord.get("bonus_qty", 0))]) if not bi_name.is_empty() else ""
				]
				os_l.add_theme_font_override("font", font_serif_reg)
				os_l.add_theme_font_size_override("font_size", 12)
				os_l.add_theme_color_override("font_color", Color("#1F6246") if can_del else UITheme.INK_MUTED)
				ov.add_child(os_l)
				oh.add_child(ov)

				if is_done:
					var dlbl: Label = Label.new()
					dlbl.text = "已交付 ✓"
					dlbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					dlbl.add_theme_font_override("font", font_serif_bold)
					dlbl.add_theme_font_size_override("font_size", 12)
					dlbl.add_theme_color_override("font_color", UITheme.INK_GOOD)
					oh.add_child(dlbl)
				elif can_del:
					var dbtn: Button = _make_button("交付领赏", "teal", func() -> void:
						deliver_order_requested.emit(oid_s)
					, Vector2(106, 34), 12, 12, 4)
					dbtn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
					dbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					oh.add_child(dbtn)
				else:
					var plbl: Label = Label.new()
					plbl.text = "进度 %d/%d" % [prog_v, need_v]
					plbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					plbl.add_theme_font_override("font", font_num_bold)
					plbl.add_theme_font_size_override("font_size", 13)
					plbl.add_theme_color_override("font_color", UITheme.INK_MUTED)
					oh.add_child(plbl)

				_merchant_box.add_child(ocard)

		var any_sellable: bool = false
		for iid in sim.inventory.keys():
			var cnt: int = int(sim.inventory[iid])
			if cnt <= 0:
				continue
			var price: int = sim.get_sell_price(String(iid))
			if price <= 0:
				continue
			any_sellable = true
			var iid_s: String = String(iid)
			var def: Dictionary = ItemDatabase.get_item(iid_s)
			var is_hot: bool = iid_s in sim.market_hot_items
			var row: PanelContainer = PanelContainer.new()
			row.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if is_hot else "normal", 14, 8))
			var rh: HBoxContainer = HBoxContainer.new()
			rh.add_theme_constant_override("separation", 12)
			row.add_child(rh)

			var icon_f: PanelContainer = PanelContainer.new()
			icon_f.add_theme_stylebox_override("panel", UITheme.parchment_slot(4))
			var itr: TextureRect = TextureRect.new()
			itr.texture = SpriteLibrary.get_item_tex(iid_s)
			itr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			itr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			itr.custom_minimum_size = Vector2(36, 36)
			icon_f.add_child(itr)
			rh.add_child(icon_f)

			var mid_v: VBoxContainer = VBoxContainer.new()
			mid_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			mid_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			mid_v.add_theme_constant_override("separation", 2)
			var name_r: HBoxContainer = HBoxContainer.new()
			name_r.add_theme_constant_override("separation", 8)
			var nm_l: Label = Label.new()
			nm_l.text = "%s  ×%d" % [String(def.get("name", iid_s)), cnt]
			nm_l.add_theme_font_override("font", font_serif_bold)
			nm_l.add_theme_font_size_override("font_size", 14)
			nm_l.add_theme_color_override("font_color", UITheme.INK_DARK)
			name_r.add_child(nm_l)
			if is_hot:
				var hp_pill: PanelContainer = PanelContainer.new()
				hp_pill.add_theme_stylebox_override("panel", UITheme.make_flat(Color("#F9E9BE"), Color("#D6994B"), 1, 8, 7.0, 7.0, 1.0, 1.0))
				var hpl: Label = Label.new()
				hpl.text = "今日热销 ×1.5"
				hpl.add_theme_font_override("font", font_serif_bold)
				hpl.add_theme_font_size_override("font_size", 12)
				hpl.add_theme_color_override("font_color", Color("#7A5314"))
				hp_pill.add_child(hpl)
				name_r.add_child(hp_pill)
			mid_v.add_child(name_r)
			var sub_l: Label = Label.new()
			sub_l.text = "单价 %d 金/份   ·   全部可卖 %d 金" % [price, price * cnt]
			sub_l.add_theme_font_override("font", font_num_bold)
			sub_l.add_theme_font_size_override("font_size", 13)
			sub_l.add_theme_color_override("font_color", UITheme.INK_MUTED)
			mid_v.add_child(sub_l)
			rh.add_child(mid_v)

			var b1: Button = _make_button("卖 1", "wood", func() -> void:
				sell_item_requested.emit(iid_s, 1)
			, Vector2(68, 32), 12, 10, 4)
			b1.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var ba: Button = _make_button("全卖 (%d)" % (price * cnt), "amber" if is_hot else "teal", func() -> void:
				sell_item_requested.emit(iid_s, cnt)
			, Vector2(108, 32), 12, 10, 4)
			ba.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			rh.add_child(b1)
			rh.add_child(ba)
			_merchant_box.add_child(row)

		if not any_sellable:
			var emp: PanelContainer = PanelContainer.new()
			emp.add_theme_stylebox_override("panel", UITheme.parchment_card("normal", 20, 26))
			var el: Label = Label.new()
			el.text = "背包暂无可售海产或料理——退潮去沙滩赶海，或乘船出海撒网吧！"
			el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			el.add_theme_font_override("font", font_serif_reg)
			el.add_theme_font_size_override("font_size", 14)
			el.add_theme_color_override("font_color", UITheme.INK_MUTED)
			emp.add_child(el)
			_merchant_box.add_child(emp)
		return

	if _merchant_tab == 1:
		var grid: GridContainer = GridContainer.new()
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 10)
		_merchant_box.add_child(grid)
		for offer in ItemDatabase.MERCHANT_OFFERS:
			var oid: String = String(offer["id"])
			var kind: String = String(offer.get("kind", "bundle"))
			var cost: int = int(offer.get("cost", 0))
			var owned: bool = (kind == "equip" and sim.has_equip(String(offer["item"]))) or (kind == "boat" and sim.boat_tier >= int(offer["tier"]))
			var lock_txt: String = ""
			if kind == "boat" and not owned:
				lock_txt = sim.get_boat_lock_reason(int(offer["tier"]))
			var boat_locked: bool = not lock_txt.is_empty()
			var card: PanelContainer = PanelContainer.new()
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.add_theme_stylebox_override("panel", UITheme.parchment_card("locked" if owned else ("ready" if (not boat_locked and sim.gold >= cost) else "normal"), 14, 10))
			var hb: HBoxContainer = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 12)
			card.add_child(hb)

			var icon_f: PanelContainer = PanelContainer.new()
			icon_f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			icon_f.add_theme_stylebox_override("panel", UITheme.parchment_slot(5))
			var itr: TextureRect = TextureRect.new()
			itr.texture = SpriteLibrary.get_tex(String(offer.get("sprite", "merchant_ship")))
			itr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			itr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			itr.custom_minimum_size = Vector2(46, 46)
			icon_f.add_child(itr)
			hb.add_child(icon_f)

			var iv: VBoxContainer = VBoxContainer.new()
			iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			iv.add_theme_constant_override("separation", 4)
			var nl: Label = Label.new()
			nl.text = String(offer.get("name", oid))
			nl.add_theme_font_override("font", font_serif_bold)
			nl.add_theme_font_size_override("font_size", 14)
			nl.add_theme_color_override("font_color", UITheme.INK_GOOD if owned else UITheme.INK_DARK)
			iv.add_child(nl)
			var dl: Label = Label.new()
			dl.text = String(offer.get("desc", ""))
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dl.add_theme_font_override("font", font_serif_reg)
			dl.add_theme_font_size_override("font_size", 13)
			dl.add_theme_color_override("font_color", UITheme.INK_MUTED)
			iv.add_child(dl)

			var btn_row: HBoxContainer = HBoxContainer.new()
			btn_row.alignment = BoxContainer.ALIGNMENT_END
			if owned:
				var ob: Button = _make_button("✓ 已拥有" if kind == "equip" else "✓ 已达成", "pill", func() -> void: pass, Vector2(108, 30), 11, 10, 3)
				ob.disabled = true
				ob.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#ECF0E8"), Color("#B0C4B6"), 1, 10, 10.0, 10.0, 4.0, 4.0))
				ob.add_theme_color_override("font_disabled_color", UITheme.INK_GOOD)
				btn_row.add_child(ob)
			elif boat_locked:
				var nb: Button = _make_button(lock_txt, "wood", func() -> void: pass, Vector2(160, 30), 12, 10, 3)
				nb.disabled = true
				nb.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#F0EBE0"), Color("#CFC3AE"), 1, 10, 10.0, 10.0, 4.0, 4.0))
				nb.add_theme_color_override("font_disabled_color", UITheme.INK_MUTED)
				btn_row.add_child(nb)
			else:
				var buy_id: String = oid
				var bb: Button = _make_button("购买 · %d 金" % cost, "amber" if sim.gold >= cost else "wood", func() -> void:
					buy_offer_requested.emit(buy_id)
				, Vector2(118, 30), 11, 10, 3)
				btn_row.add_child(bb)
			iv.add_child(btn_row)
			hb.add_child(iv)
			grid.add_child(card)
		return

	_populate_sea_chart_cards(_merchant_box)


func refresh_fleet() -> void:
	if _fleet_box == null:
		return
	for c in _fleet_box.get_children():
		c.queue_free()
	var cur_p: int = sim.get_fleet_power()
	var pros: Dictionary = sim.get_harbor_prosperity()
	if _fleet_power_lbl != null:
		_fleet_power_lbl.text = "%s %s · 战力 %d · %d 金" % ["★".repeat(int(pros["stars"])), String(pros["title"]), cur_p, sim.gold]
	if _f_tab_crew_btn != null:
		UITheme.style_button(_f_tab_crew_btn, "teal" if _fleet_tab == 0 else "wood", 13, 14, 5)
	if _f_tab_outpost_btn != null:
		UITheme.style_button(_f_tab_outpost_btn, "teal" if _fleet_tab == 1 else "wood", 13, 14, 5)
	if _f_tab_exp_btn != null:
		var exp_tag: String = "舰队派遣 ●" if sim.is_expedition_ready() else "舰队派遣"
		_f_tab_exp_btn.text = exp_tag
		UITheme.style_button(_f_tab_exp_btn, "teal" if _fleet_tab == 2 else ("amber" if sim.is_expedition_ready() else "wood"), 13, 14, 5)

	# Top Harbor Tribute Collection Banner
	var has_trib: bool = sim.harbor_tribute_gold > 0 or not sim.harbor_tribute_items.is_empty()
	var trib_card: PanelContainer = PanelContainer.new()
	trib_card.add_theme_stylebox_override("panel", UITheme.parchment_card("gold" if has_trib else "teal", 16, 9))
	var th: HBoxContainer = HBoxContainer.new()
	th.add_theme_constant_override("separation", 12)
	trib_card.add_child(th)
	var tv: VBoxContainer = VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 2)
	var tl: Label = Label.new()
	if has_trib:
		var item_parts: Array = []
		for tk in sim.harbor_tribute_items.keys():
			item_parts.append("%s×%d" % [String(ItemDatabase.get_item(String(tk)).get("name", tk)), int(sim.harbor_tribute_items[tk])])
		tl.text = "待领取港口与据点收益：+%d 金%s" % [sim.harbor_tribute_gold, (" · " + "、".join(item_parts)) if not item_parts.is_empty() else ""]
	else:
		var wh_bonus: int = mini(2, sim.count_building_type("CargoWarehouse")) * 35
		tl.text = "渔港战力 %d · 繁荣度 %d（%s）%s" % [cur_p, int(pros["score"]), String(pros["title"]), (" · 货栈增收+%d%%" % wh_bonus) if wh_bonus > 0 else ""]
	tl.add_theme_font_override("font", font_serif_bold)
	tl.add_theme_font_size_override("font_size", 13)
	tl.add_theme_color_override("font_color", Color("#7A5314") if has_trib else UITheme.INK_DARK)
	tv.add_child(tl)
	var tsub: Label = Label.new()
	tsub.text = "每日清晨由船员、海鲜小铺、海港货栈与已收复外岛自动产出，可在此一键领取。"
	tsub.add_theme_font_override("font", font_serif_reg)
	tsub.add_theme_font_size_override("font_size", 13)
	tsub.add_theme_color_override("font_color", UITheme.INK_MUTED)
	tv.add_child(tsub)
	th.add_child(tv)
	var can_recall_f: bool = sim.count_building_type("Raft") > 0 and not sim.in_raft
	var rec_btn_f: Button = _make_button("召回渔船", "teal" if can_recall_f else "pill", func() -> void:
		recall_boat_requested.emit()
	, Vector2(114, 34), 11, 10, 4)
	rec_btn_f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rec_btn_f.disabled = not can_recall_f
	if not can_recall_f:
		rec_btn_f.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#ECF0E8"), Color("#B0C4B6"), 1, 12, 10.0, 10.0, 4.0, 4.0))
		rec_btn_f.add_theme_color_override("font_disabled_color", UITheme.INK_MUTED)
	th.add_child(rec_btn_f)
	var col_btn: Button = _make_button("收取收益" if has_trib else "暂无待领", "amber" if has_trib else "pill", func() -> void:
		collect_tribute_requested.emit()
	, Vector2(116, 34), 12, 12, 4)
	col_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not has_trib:
		col_btn.disabled = true
		col_btn.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#ECF0E8"), Color("#B0C4B6"), 1, 12, 10.0, 10.0, 4.0, 4.0))
		col_btn.add_theme_color_override("font_disabled_color", UITheme.INK_MUTED)
	th.add_child(col_btn)
	_fleet_box.add_child(trib_card)

	if _fleet_tab == 0:
		var grid: GridContainer = GridContainer.new()
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 10)
		_fleet_box.add_child(grid)
		for c in ItemDatabase.CREW_ROSTER:
			var cid: String = String(c["id"])
			var hired: bool = bool(sim.crew_members.get(cid, false))
			var cost: int = int(c.get("cost", 0))
			var card: PanelContainer = PanelContainer.new()
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if hired else ("normal" if sim.gold < cost else "gold"), 14, 10))
			var hb: HBoxContainer = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 12)
			card.add_child(hb)

			var icon_f: PanelContainer = PanelContainer.new()
			icon_f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			icon_f.add_theme_stylebox_override("panel", UITheme.parchment_slot(4))
			var ctr: TextureRect = TextureRect.new()
			ctr.texture = SpriteLibrary.get_tex(String(c.get("sprite", "crew_fisher")))
			ctr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ctr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ctr.custom_minimum_size = Vector2(54, 64)
			icon_f.add_child(ctr)
			hb.add_child(icon_f)

			var iv: VBoxContainer = VBoxContainer.new()
			iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			iv.add_theme_constant_override("separation", 4)
			var nl: Label = Label.new()
			nl.text = "%s   [战力 +%d]" % [String(c["name"]), int(c["power"])]
			nl.add_theme_font_override("font", font_serif_bold)
			nl.add_theme_font_size_override("font_size", 14)
			nl.add_theme_color_override("font_color", UITheme.INK_GOOD if hired else UITheme.INK_DARK)
			iv.add_child(nl)
			var dl: Label = Label.new()
			dl.text = String(c.get("desc", ""))
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dl.add_theme_font_override("font", font_serif_reg)
			dl.add_theme_font_size_override("font_size", 13)
			dl.add_theme_color_override("font_color", UITheme.INK_MUTED)
			iv.add_child(dl)

			var bot_r: HBoxContainer = HBoxContainer.new()
			bot_r.alignment = BoxContainer.ALIGNMENT_END
			if hired:
				var hb_b: Button = _make_button("✓ 已入队", "pill", func() -> void: pass, Vector2(106, 30), 11, 10, 3)
				hb_b.disabled = true
				hb_b.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#ECF0E8"), Color("#B0C4B6"), 1, 10, 10.0, 10.0, 4.0, 4.0))
				hb_b.add_theme_color_override("font_disabled_color", UITheme.INK_GOOD)
				bot_r.add_child(hb_b)
			else:
				var recruit_id: String = cid
				var rb: Button = _make_button("招募 · %d 金" % cost, "amber" if sim.gold >= cost else "wood", func() -> void:
					recruit_crew_requested.emit(recruit_id)
				, Vector2(118, 30), 11, 10, 3)
				bot_r.add_child(rb)
			iv.add_child(bot_r)
			hb.add_child(iv)
			grid.add_child(card)
		return

	if _fleet_tab == 2:
		# Tab 2: 舰队派遣 (M3 Timed Fleet Expeditions)
		if not sim.active_expedition.is_empty():
			var ready_e: bool = sim.is_expedition_ready()
			var rem_h: float = maxf(0.0, float(sim.active_expedition.get("end_h", sim.total_hours)) - sim.total_hours)
			var act_c: PanelContainer = PanelContainer.new()
			act_c.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if ready_e else "teal", 16, 10))
			var ah: HBoxContainer = HBoxContainer.new()
			ah.add_theme_constant_override("separation", 12)
			act_c.add_child(ah)
			var av: VBoxContainer = VBoxContainer.new()
			av.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var al: Label = Label.new()
			al.text = ("✓ 远征凯旋 · 「%s」已携宝归港！" % String(sim.active_expedition["name"])) if ready_e else ("◆ 舰队航行中 · 「%s」（剩余 %.1f 小时）" % [String(sim.active_expedition["name"]), rem_h])
			al.add_theme_font_override("font", font_serif_bold)
			al.add_theme_font_size_override("font_size", 14)
			al.add_theme_color_override("font_color", UITheme.INK_GOOD if ready_e else UITheme.INK_SEA)
			av.add_child(al)
			var asub: Label = Label.new()
			asub.text = "预计带回：+%d 金及珍稀海产/建材（已累计完成 %d 次远洋派遣）" % [int(sim.active_expedition.get("reward_gold", 0)), sim.completed_expeditions]
			asub.add_theme_font_override("font", font_serif_reg)
			asub.add_theme_font_size_override("font_size", 13)
			asub.add_theme_color_override("font_color", UITheme.INK_BODY)
			av.add_child(asub)
			ah.add_child(av)
			if ready_e:
				var cl_b: Button = _make_button("领取战利品", "amber", func() -> void:
					expedition_claim_requested.emit()
				, Vector2(126, 36), 12, 12, 4)
				ah.add_child(cl_b)
			_fleet_box.add_child(act_c)

		for ed in ItemDatabase.EXPEDITIONS:
			var eid_s: String = String(ed["id"])
			var req_pe: int = int(ed["req_power"])
			var fee_e: int = int(ed.get("cost_gold", 0))
			var ready_cond: bool = sim.active_expedition.is_empty() and (not sim.crew_members.is_empty()) and cur_p >= req_pe
			var can_go: bool = ready_cond and sim.gold >= fee_e
			var card_e: PanelContainer = PanelContainer.new()
			card_e.add_theme_stylebox_override("panel", UITheme.parchment_card("gold" if can_go else "normal", 14, 9))
			var eh: HBoxContainer = HBoxContainer.new()
			eh.add_theme_constant_override("separation", 12)
			card_e.add_child(eh)

			var ef: PanelContainer = PanelContainer.new()
			ef.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			ef.add_theme_stylebox_override("panel", UITheme.parchment_slot(4))
			var etr: TextureRect = TextureRect.new()
			etr.texture = SpriteLibrary.get_tex(String(ed.get("sprite", "patrol_sloop")))
			etr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			etr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			etr.custom_minimum_size = Vector2(48, 48)
			ef.add_child(etr)
			eh.add_child(ef)

			var ev: VBoxContainer = VBoxContainer.new()
			ev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ev.add_theme_constant_override("separation", 3)
			var enm: Label = Label.new()
			var fee_txt: String = ("   ·   补给 %d金" % fee_e) if fee_e > 0 else ""
			enm.text = "%s   ·   需战力 %d   ·   耗时 %.1fh%s" % [String(ed["name"]), req_pe, float(ed["duration_h"]), fee_txt]
			enm.add_theme_font_override("font", font_serif_bold)
			enm.add_theme_font_size_override("font_size", 14)
			enm.add_theme_color_override("font_color", UITheme.INK_DARK)
			ev.add_child(enm)
			var rew_parts: Array = ["+%d金" % int(ed["reward_gold"])]
			for rp in ed["rewards"]:
				rew_parts.append("%s×%d" % [String(ItemDatabase.get_item(String(rp[0])).get("name", rp[0])), int(rp[1])])
			var edl: Label = Label.new()
			edl.text = "%s   回报：%s" % [String(ed["desc"]), " · ".join(rew_parts)]
			edl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			edl.add_theme_font_override("font", font_serif_reg)
			edl.add_theme_font_size_override("font_size", 13)
			edl.add_theme_color_override("font_color", UITheme.INK_BODY)
			ev.add_child(edl)
			eh.add_child(ev)

			var target_eid: String = eid_s
			var btn_txt: String = "派遣舰队" if can_go else ("航行中" if not sim.active_expedition.is_empty() else ("需船员" if sim.crew_members.is_empty() else ("金币不足" if ready_cond else "战力不足")))
			var eb: Button = _make_button(btn_txt, "amber" if can_go else "wood", func() -> void:
				expedition_start_requested.emit(target_eid)
			, Vector2(118, 34), 11, 10, 4)
			eb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			eh.add_child(eb)
			_fleet_box.add_child(card_e)
		return

	# Tab 1: 征服据点 (4 Outer Island Outposts)
	for op in ItemDatabase.OUTPOSTS:
		var oid: String = String(op["id"])
		var sec_id: String = String(op["sector"])
		var conquered: bool = bool(sim.outposts.get(oid, false))
		var sec_open: bool = sim.is_sector_unlocked(sec_id)
		var req_p: int = int(op["req_power"])
		var can_conq: bool = (not conquered) and sec_open and cur_p >= req_p
		var card_o: PanelContainer = PanelContainer.new()
		card_o.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if conquered else ("gold" if can_conq else "normal"), 14, 8))
		var oh: HBoxContainer = HBoxContainer.new()
		oh.add_theme_constant_override("separation", 12)
		card_o.add_child(oh)

		var flag_f: PanelContainer = PanelContainer.new()
		flag_f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		flag_f.add_theme_stylebox_override("panel", UITheme.parchment_slot(4))
		var ftr: TextureRect = TextureRect.new()
		ftr.texture = SpriteLibrary.get_tex("outpost_flag_ally" if conquered else "outpost_flag_wild")
		ftr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ftr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ftr.custom_minimum_size = Vector2(40, 48)
		flag_f.add_child(ftr)
		oh.add_child(flag_f)

		var ov: VBoxContainer = VBoxContainer.new()
		ov.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ov.add_theme_constant_override("separation", 3)
		var onm: Label = Label.new()
		onm.text = "%s   ·   推荐战力 %d" % [String(op["name"]), req_p]
		onm.add_theme_font_override("font", font_serif_bold)
		onm.add_theme_font_size_override("font_size", 14)
		onm.add_theme_color_override("font_color", UITheme.INK_GOOD if conquered else UITheme.INK_DARK)
		ov.add_child(onm)
		var odl: Label = Label.new()
		odl.text = String(op["desc"])
		odl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		odl.add_theme_font_override("font", font_serif_reg)
		odl.add_theme_font_size_override("font_size", 13)
		odl.add_theme_color_override("font_color", UITheme.INK_BODY)
		ov.add_child(odl)
		oh.add_child(ov)

		var rv: VBoxContainer = VBoxContainer.new()
		rv.alignment = BoxContainer.ALIGNMENT_CENTER
		rv.custom_minimum_size = Vector2(138, 0)
		if conquered:
			var cb: Button = _make_button("✓ 已收复", "pill", func() -> void: pass, Vector2(128, 32), 11, 10, 4)
			cb.disabled = true
			cb.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#ECF0E8"), Color("#B0C4B6"), 1, 12, 10.0, 10.0, 4.0, 4.0))
			cb.add_theme_color_override("font_disabled_color", UITheme.INK_GOOD)
			rv.add_child(cb)
		elif not sec_open:
			var lb_s: Button = _make_button("需先开拓海域", "wood", func() -> void: pass, Vector2(128, 32), 11, 10, 4)
			lb_s.disabled = true
			lb_s.add_theme_stylebox_override("disabled", UITheme.make_flat(Color("#F0EBE0"), Color("#CFC3AE"), 1, 12, 10.0, 10.0, 4.0, 4.0))
			lb_s.add_theme_color_override("font_disabled_color", UITheme.INK_MUTED)
			rv.add_child(lb_s)
		else:
			var target_oid: String = oid
			var cqb: Button = _make_button("派遣远征" if can_conq else "战力不足(%d/%d)" % [cur_p, req_p], "amber" if can_conq else "wood", func() -> void:
				conquer_outpost_requested.emit(target_oid)
			, Vector2(128, 34), 11, 10, 4)
			rv.add_child(cqb)
		oh.add_child(rv)
		_fleet_box.add_child(card_o)


func refresh_handbook() -> void:
	for c in _handbook_box.get_children():
		c.queue_free()
	if _hb_tab_codex_btn != null:
		UITheme.style_button(_hb_tab_codex_btn, "teal" if _handbook_tab == 0 else "wood", 13, 14, 5)
	if _hb_tab_chart_btn != null:
		UITheme.style_button(_hb_tab_chart_btn, "teal" if _handbook_tab == 1 else "wood", 13, 14, 5)
	if _hb_tab_story_btn != null:
		UITheme.style_button(_hb_tab_story_btn, "teal" if _handbook_tab == 2 else "wood", 13, 14, 5)
	if _hb_tab_album_btn != null:
		UITheme.style_button(_hb_tab_album_btn, "teal" if _handbook_tab == 3 else "wood", 13, 14, 5)

	if _handbook_tab == 0:
		var found_cnt: int = sim.get_codex_count()
		var sum_card: PanelContainer = PanelContainer.new()
		sum_card.add_theme_stylebox_override("panel", UITheme.parchment_card("teal", 14, 7))
		var sum_l: Label = Label.new()
		sum_l.text = "已收录海产 %d / %d 种   ·   持有金币 %d 金   ·   船只 Lv.%d" % [found_cnt, ItemDatabase.SEAFOOD_CODEX_IDS.size(), sim.gold, sim.boat_tier]
		sum_l.add_theme_font_override("font", font_serif_bold)
		sum_l.add_theme_font_size_override("font_size", 13)
		sum_l.add_theme_color_override("font_color", UITheme.INK_DARK)
		sum_card.add_child(sum_l)
		_handbook_box.add_child(sum_card)

		var c_grid: GridContainer = GridContainer.new()
		c_grid.columns = 3
		c_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c_grid.add_theme_constant_override("h_separation", 10)
		c_grid.add_theme_constant_override("v_separation", 7)
		_handbook_box.add_child(c_grid)
		for sp_id in ItemDatabase.SEAFOOD_CODEX_IDS:
			var iid: String = String(sp_id)
			var def: Dictionary = ItemDatabase.get_item(iid)
			var cnt: int = int(sim.seafood_caught.get(iid, 0))
			var caught: bool = cnt > 0
			var rarity: int = int(def.get("rarity", 1))
			var stars: String = "★".repeat(rarity)
			var card: PanelContainer = PanelContainer.new()
			card.custom_minimum_size = Vector2(204, 126)
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.add_theme_stylebox_override("panel", UITheme.parchment_card("gold" if (caught and rarity >= 3) else ("ready" if caught else "locked"), 10, 7))
			var vb: VBoxContainer = VBoxContainer.new()
			vb.alignment = BoxContainer.ALIGNMENT_CENTER
			vb.add_theme_constant_override("separation", 2)
			card.add_child(vb)

			var tr: TextureRect = TextureRect.new()
			tr.texture = SpriteLibrary.get_item_tex(iid)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(44, 44)
			tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			if not caught:
				tr.modulate = Color(0.18, 0.16, 0.14, 0.85)
			elif iid == "SeaBream":
				tr.modulate = Color(0.86, 1.02, 1.18, 1.0)
			else:
				tr.modulate = Color.WHITE
			vb.add_child(tr)

			var nm: Label = Label.new()
			nm.text = String(def.get("name", iid)) if caught else "？？？"
			nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nm.add_theme_font_override("font", font_serif_bold)
			nm.add_theme_font_size_override("font_size", 14)
			nm.add_theme_color_override("font_color", UITheme.INK_DARK if caught else UITheme.INK_MUTED)
			vb.add_child(nm)

			var meta: Label = Label.new()
			var rec_w: float = float(sim.seafood_records.get(iid, 0.0))
			if caught and rec_w > 0.0:
				meta.text = "%s · %d金 · 已捕%d · 纪录%.1fkg" % [stars, int(def.get("price", 0)), cnt, rec_w]
			elif caught:
				meta.text = "%s · %d金 · 已捕 %d" % [stars, int(def.get("price", 0)), cnt]
			else:
				meta.text = "%s · 未发现" % stars
			meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			meta.add_theme_font_override("font", font_num_bold)
			meta.add_theme_font_size_override("font_size", 13)
			var meta_col: Color = Color("#9B6B16") if (caught and rec_w > 0.0) else (Color("#A8731A") if rarity >= 3 else (UITheme.INK_GOOD if caught else UITheme.INK_MUTED))
			meta.add_theme_color_override("font_color", meta_col)
			vb.add_child(meta)

			var tip_l: Label = Label.new()
			tip_l.text = String(def.get("tip", ""))
			tip_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tip_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tip_l.add_theme_font_override("font", font_serif_reg)
			tip_l.add_theme_font_size_override("font_size", 13)
			tip_l.add_theme_color_override("font_color", UITheme.INK_MUTED)
			vb.add_child(tip_l)
			c_grid.add_child(card)
		return

	if _handbook_tab == 1:
		_populate_sea_chart_cards(_handbook_box)
		return

	if _handbook_tab == 3:
		_populate_decade_album_tab(_handbook_box)
		return

	var prog: Dictionary = StoryManager.get_story_progress(sim)
	var hdr_card: PanelContainer = PanelContainer.new()
	hdr_card.add_theme_stylebox_override("panel", UITheme.parchment_card("teal", 14, 9))
	var hdr_v: VBoxContainer = VBoxContainer.new()
	hdr_v.add_theme_constant_override("separation", 4)
	var hdr_l: Label = Label.new()
	hdr_l.text = "《强哥的一生 · 潮起十年渔港梦》  章节 %d / %d   ·   短剧 %d / %d   ·   复兴 %d/6" % [
		int(prog["chapter"]), int(prog["total_chapters"]),
		int(prog["dramas_seen"]), int(prog["total_dramas"]),
		HarborRestorationSystem.get_completed_count(sim)
	]
	hdr_l.add_theme_font_override("font", font_serif_bold)
	hdr_l.add_theme_font_size_override("font_size", 13)
	hdr_l.add_theme_color_override("font_color", UITheme.INK_DARK)
	hdr_v.add_child(hdr_l)

	var lv: Dictionary = sim.life_values
	var val_l: Label = Label.new()
	val_l.text = "人生底色：守义初心 %d   ·   商海魄力 %d   ·   烟火温情 %d   ·   渔港声望 %d" % [
		int(lv.get("righteous", 0)), int(lv.get("tycoon", 0)), int(lv.get("warmth", 0)), sim.reputation
	]
	val_l.add_theme_font_override("font", font_serif_reg)
	val_l.add_theme_font_size_override("font_size", 12)
	val_l.add_theme_color_override("font_color", UITheme.INK_SEA)
	hdr_v.add_child(val_l)
	hdr_card.add_child(hdr_v)
	_handbook_box.add_child(hdr_card)

	# 4-Season Calendar & Festival Card
	var cal_info: Dictionary = sim.get_calendar_info()
	var s_id: String = String(cal_info.get("season_id", "Spring"))
	var fest_today: Dictionary = cal_info.get("festival_today", {})
	var cal_card: PanelContainer = PanelContainer.new()
	cal_card.add_theme_stylebox_override("panel", UITheme.parchment_card("gold" if not fest_today.is_empty() else "normal", 14, 9))
	var cal_h: HBoxContainer = HBoxContainer.new()
	cal_h.add_theme_constant_override("separation", 10)
	var cal_v: VBoxContainer = VBoxContainer.new()
	cal_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cal_v.add_theme_constant_override("separation", 3)
	var cal_t: Label = Label.new()
	cal_t.text = "四季年历 · %s" % String(cal_info.get("long", ""))
	cal_t.add_theme_font_override("font", font_serif_bold)
	cal_t.add_theme_font_size_override("font_size", 13)
	cal_t.add_theme_color_override("font_color", UITheme.INK_GOLD)
	cal_v.add_child(cal_t)
	var cal_b: Label = Label.new()
	cal_b.text = "时令加成：%s" % String(CalendarFestivalSystem.SEASON_BONUS_DESC.get(s_id, ""))
	cal_b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cal_b.add_theme_font_override("font", font_serif_reg)
	cal_b.add_theme_font_size_override("font_size", 12)
	cal_b.add_theme_color_override("font_color", UITheme.INK_BODY)
	cal_v.add_child(cal_b)
	cal_h.add_child(cal_v)
	if not fest_today.is_empty():
		var claimed: bool = (sim.last_festival_day >= sim.day)
		var fbtn: Button = _make_button("✓ 今日庆典已参与" if claimed else ("★ 参与「%s」" % String(fest_today["name"])), "wood" if claimed else "amber", func() -> void:
			festival_claim_requested.emit()
		, Vector2(156, 36), 12, 12, 4)
		fbtn.disabled = claimed
		fbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cal_h.add_child(fbtn)
	cal_card.add_child(cal_h)
	_handbook_box.add_child(cal_card)

	var last_act: int = 0
	for ch in StoryManager.CHAPTERS:
		var act_n: int = int(ch.get("act", 1))
		if act_n != last_act:
			last_act = act_n
			var act_l: Label = Label.new()
			act_l.text = String(StoryManager.ACT_TITLES.get(act_n, "第 %d 幕" % act_n))
			act_l.add_theme_font_override("font", font_serif_bold)
			act_l.add_theme_font_size_override("font_size", 13)
			act_l.add_theme_color_override("font_color", UITheme.INK_GOLD)
			_handbook_box.add_child(act_l)
		var cn: int = int(ch["chapter_num"])
		var unlocked: bool = sim.is_chapter_unlocked(cn)
		var row: PanelContainer = PanelContainer.new()
		row.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if unlocked else "locked", 14, 7))
		var rh: HBoxContainer = HBoxContainer.new()
		rh.add_theme_constant_override("separation", 10)
		var lb: Label = Label.new()
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.text = "%s  %s — %s" % ["✓" if unlocked else "◇", ch["title"], ch["summary"] if unlocked else "继续经营浮城、结交岛民与复兴老渔港即可解锁…"]
		lb.add_theme_font_override("font", font_serif_bold if unlocked else font_serif_reg)
		lb.add_theme_font_size_override("font_size", 12)
		lb.add_theme_color_override("font_color", UITheme.INK_GOOD if unlocked else UITheme.INK_MUTED)
		rh.add_child(lb)
		if unlocked:
			var ch_idx: int = cn
			var replay_btn: Button = _make_button("重读", "pill", func() -> void:
				close_all_modals()
				story_replay_requested.emit(ch_idx)
			, Vector2(56, 26), 11, 10, 2)
			replay_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			rh.add_child(replay_btn)
		row.add_child(rh)
		_handbook_box.add_child(row)

	var sec2: Label = Label.new()
	sec2.text = "潮汐回声（%d / %d）" % [int(prog["echoes_found"]), int(prog["total_echoes"])]
	sec2.add_theme_font_override("font", font_serif_bold)
	sec2.add_theme_font_size_override("font_size", 14)
	sec2.add_theme_color_override("font_color", UITheme.INK_SEA)
	_handbook_box.add_child(sec2)

	for e in sim.tide_echoes:
		var found: bool = bool(e.get("found", false))
		var row_e: PanelContainer = PanelContainer.new()
		row_e.add_theme_stylebox_override("panel", UITheme.parchment_card("gold" if found else "normal", 14, 8))
		var vb_e: VBoxContainer = VBoxContainer.new()
		vb_e.add_theme_constant_override("separation", 3)
		var title_e: Label = Label.new()
		title_e.text = "%s  %s（%s）" % ["★" if found else "○", e["title"], e["island"]]
		title_e.add_theme_font_override("font", font_serif_bold)
		title_e.add_theme_font_size_override("font_size", 12)
		title_e.add_theme_color_override("font_color", UITheme.INK_SEA if found else UITheme.INK_DARK)
		vb_e.add_child(title_e)
		if found:
			var mem_l: Label = Label.new()
			mem_l.text = String(e["memory"])
			mem_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			mem_l.add_theme_font_override("font", font_serif_reg)
			mem_l.add_theme_font_size_override("font_size", 12)
			mem_l.add_theme_color_override("font_color", UITheme.INK_BODY)
			vb_e.add_child(mem_l)
		row_e.add_child(vb_e)
		_handbook_box.add_child(row_e)


func _populate_decade_album_tab(box: VBoxContainer) -> void:
	var lv: Dictionary = sim.life_values
	var spouse_id: String = String(sim.romance_state.get("spouse_id", ""))
	var sp_name: String = String(VillagerDatabase.get_villager(spouse_id).get("name", "暂未成家")) if not spouse_id.is_empty() else "暂未成家"
	var pred_id: String = sim.evaluate_life_ending()
	var pred_name: String = String(StoryManager.get_ending_def(pred_id).get("title", "终章 · 十年灯火总舵主"))

	var top_card: PanelContainer = PanelContainer.new()
	top_card.add_theme_stylebox_override("panel", UITheme.parchment_card("gold", 14, 10))
	var tv: VBoxContainer = VBoxContainer.new()
	tv.add_theme_constant_override("separation", 5)
	var th: HBoxContainer = HBoxContainer.new()
	th.add_theme_constant_override("separation", 10)
	var tl: Label = Label.new()
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.text = "《强哥十年人生相册》 · %d岁 · 留影 %d / %d   ·   海岛伴侣：%s" % [sim.get_qiang_age(), sim.album_entries.size(), StoryManager.ALBUM_MILESTONES.size(), sp_name]
	tl.add_theme_font_override("font", font_serif_bold)
	tl.add_theme_font_size_override("font_size", 14)
	tl.add_theme_color_override("font_color", UITheme.INK_DARK)
	th.add_child(tl)
	var drama_btn: Button = _make_button("★ 重温赶海短剧 (%d/12)" % sim.drama_seen.size(), "amber", func() -> void:
		close_all_modals()
		drama_trigger_requested.emit("")
	, Vector2(178, 32), 11, 10, 4)
	th.add_child(drama_btn)
	tv.add_child(th)

	var vl: Label = Label.new()
	var show_pred: bool = CalendarFestivalSystem.get_year(sim.day) >= 4 or HarborRestorationSystem.get_completed_count(sim) >= 6
	var end_hint: String = ("终章倾向：%s" % pred_name) if show_pred else "终章尚未揭晓 · 岁月仍在书写中"
	vl.text = "守义初心 %d   ·   商海魄力 %d   ·   烟火温情 %d   |   %s" % [
		int(lv.get("righteous", 0)), int(lv.get("tycoon", 0)), int(lv.get("warmth", 0)), end_hint
	]
	vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vl.add_theme_font_override("font", font_serif_reg)
	vl.add_theme_font_size_override("font_size", 12)
	vl.add_theme_color_override("font_color", UITheme.INK_SEA)
	tv.add_child(vl)
	top_card.add_child(tv)
	box.add_child(top_card)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for m in StoryManager.ALBUM_MILESTONES:
		var mid: String = String(m["id"])
		var got: bool = mid in sim.album_entries
		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if got else "locked", 12, 8))
		var ch: HBoxContainer = HBoxContainer.new()
		ch.add_theme_constant_override("separation", 10)
		var itr: TextureRect = TextureRect.new()
		itr.texture = SpriteLibrary.get_tex(String(m.get("icon", "item_echo_conch")))
		itr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		itr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		itr.custom_minimum_size = Vector2(44, 44)
		itr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		itr.modulate = Color.WHITE if got else Color(0.28, 0.25, 0.22, 0.65)
		ch.add_child(itr)
		var cv: VBoxContainer = VBoxContainer.new()
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cv.add_theme_constant_override("separation", 2)
		var ct: Label = Label.new()
		ct.text = ("★ " if got else "◇ ") + String(m["title"])
		ct.add_theme_font_override("font", font_serif_bold)
		ct.add_theme_font_size_override("font_size", 13)
		ct.add_theme_color_override("font_color", UITheme.INK_GOOD if got else UITheme.INK_MUTED)
		cv.add_child(ct)
		var cc: Label = Label.new()
		cc.text = String(m["caption"]) if got else "完成对应海岛人生里程碑后洗印收录"
		cc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cc.add_theme_font_override("font", font_serif_reg)
		cc.add_theme_font_size_override("font_size", 12)
		cc.add_theme_color_override("font_color", UITheme.INK_BODY if got else UITheme.INK_MUTED)
		cv.add_child(cc)
		ch.add_child(cv)
		card.add_child(ch)
		grid.add_child(card)

	var end_sec: Label = Label.new()
	end_sec.text = "五大治愈人生终章收藏（达成复兴 6/6 或第 4 年可在 [K] 复兴殿堂开启十年大典）"
	end_sec.add_theme_font_override("font", font_serif_bold)
	end_sec.add_theme_font_size_override("font_size", 12)
	end_sec.add_theme_color_override("font_color", UITheme.INK_GOLD)
	box.add_child(end_sec)
	var meta_a: Dictionary = SaveManager.load_meta(save_dir_override)
	var unlocked_a: Array = meta_a.get("unlocked_endings", [])
	var end_row: HBoxContainer = HBoxContainer.new()
	end_row.add_theme_constant_override("separation", 6)
	_populate_ending_badges(end_row, unlocked_a, true)
	box.add_child(end_row)


func refresh_cabin_modal() -> void:
	for c in _cabin_grid.get_children():
		c.queue_free()
	var order: Array = ["deck", "captain", "engine", "hold"]
	for rid in order:
		var r: Dictionary = sim.cabin_rooms.get(rid, {})
		var unlocked: bool = bool(r.get("unlocked", false))
		var searched: bool = bool(r.get("searched", false))
		var kind: String = "ready" if searched else ("gold" if unlocked else "locked")

		var card: PanelContainer = PanelContainer.new()
		card.custom_minimum_size = Vector2(328, 152)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.parchment_card(kind, 16, 12))
		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 8)
		card.add_child(vb)

		var hdr: HBoxContainer = HBoxContainer.new()
		var nl: Label = Label.new()
		nl.text = r.get("name", rid)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.add_theme_font_override("font", font_serif_bold)
		nl.add_theme_font_size_override("font_size", 16)
		nl.add_theme_color_override("font_color", UITheme.INK_DARK if unlocked else UITheme.INK_MUTED)
		hdr.add_child(nl)
		var st_l: Label = Label.new()
		st_l.text = "✓ 已搜空" if searched else ("可探索" if unlocked else "◇ 未解锁")
		st_l.add_theme_font_override("font", font_serif_bold)
		st_l.add_theme_font_size_override("font_size", 12)
		st_l.add_theme_color_override("font_color", UITheme.INK_GOOD if searched else (UITheme.INK_GOLD if unlocked else UITheme.INK_MUTED))
		hdr.add_child(st_l)
		vb.add_child(hdr)

		var dl: Label = Label.new()
		dl.text = r.get("desc", "")
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_override("font", font_serif_reg)
		dl.add_theme_font_size_override("font_size", 12)
		dl.add_theme_color_override("font_color", UITheme.INK_BODY if unlocked else UITheme.INK_MUTED)
		vb.add_child(dl)

		var bot: HBoxContainer = HBoxContainer.new()
		bot.size_flags_vertical = Control.SIZE_EXPAND_FILL
		bot.alignment = BoxContainer.ALIGNMENT_END
		bot.add_theme_constant_override("separation", 8)
		var prev_row: HBoxContainer = HBoxContainer.new()
		prev_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prev_row.size_flags_vertical = Control.SIZE_SHRINK_END
		prev_row.add_theme_constant_override("separation", 6)
		for iid in r.get("preview", []):
			var slot: PanelContainer = PanelContainer.new()
			slot.add_theme_stylebox_override("panel", UITheme.parchment_slot(3))
			var tr: TextureRect = TextureRect.new()
			tr.texture = SpriteLibrary.get_item_tex(iid)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(28, 28)
			tr.modulate = Color(0.84, 0.80, 0.76, 0.86) if (not unlocked or searched) else Color.WHITE
			slot.add_child(tr)
			prev_row.add_child(slot)
		bot.add_child(prev_row)

		if unlocked and not searched:
			var room_key: String = rid
			var eb: Button = _make_button("探索 (0.5h)", "teal", func() -> void: cabin_room_selected.emit(room_key), Vector2(128, 36), 12, 20, 5)
			eb.size_flags_vertical = Control.SIZE_SHRINK_END
			bot.add_child(eb)
		vb.add_child(bot)

		_cabin_grid.add_child(card)


func refresh_event_modal() -> void:
	for c in _event_choices_box.get_children():
		c.queue_free()
	var ev: Dictionary = sim.active_event
	if ev.is_empty():
		close_all_modals()
		return
	_event_title_lbl.text = ev.get("title", "海域奇遇")
	_event_icon_tr.texture = SpriteLibrary.get_tex(ev.get("sprite", "lifeboat_event"))
	_event_desc_lbl.text = ev.get("desc", "")
	var choices: Array = ev.get("choices", [])
	for i in range(choices.size()):
		var ch: Dictionary = choices[i]
		var idx: int = i
		var variant: String = "choice_teal" if i == 0 else "choice_amber"
		var btn: Button = _make_button("●  %s  —  %s" % [ch.get("label", "选择"), ch.get("hint", "")], variant, func() -> void:
			event_choice_selected.emit(idx)
			close_all_modals()
		, Vector2(0, 44), 13, 18, 8)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_event_choices_box.add_child(btn)


func refresh_story_modal() -> void:
	for c in _story_choices_box.get_children():
		c.queue_free()
	var is_drama: bool = sim.active_story.is_empty() and not sim.active_drama.is_empty()
	var st: Dictionary = sim.active_drama if is_drama else sim.active_story
	if st.is_empty():
		close_all_modals()
		return
	_story_title_lbl.text = String(st.get("title", "海风物语"))
	_story_speaker_lbl.text = String(st.get("speaker", ""))
	_story_portrait_tr.texture = SpriteLibrary.get_tex(String(st.get("portrait", "item_echo_conch")))
	_story_body_lbl.text = String(st.get("body", ""))
	var choices: Array = st.get("choices", [])
	for i in range(choices.size()):
		var ch: Dictionary = choices[i]
		var idx: int = i
		var variant: String = "choice_teal" if i == 0 else "choice_amber"
		var reply_txt: String = String(ch.get("reply", ""))
		var btn: Button = _make_button("●  %s" % String(ch.get("label", "继续倾听")), variant, func() -> void:
			if is_drama:
				drama_choice_selected.emit(idx)
			else:
				story_choice_selected.emit(idx)
			if not reply_txt.is_empty():
				_story_body_lbl.text = reply_txt
				for old_b in _story_choices_box.get_children():
					old_b.queue_free()
				if is_drama and not sim.toast_message.is_empty():
					var dl: Label = Label.new()
					dl.text = sim.toast_message
					dl.add_theme_font_override("font", font_serif_reg)
					dl.add_theme_font_size_override("font_size", 13)
					dl.add_theme_color_override("font_color", UITheme.INK_WARN if sim.toast_warn else UITheme.INK_SEA)
					_story_choices_box.add_child(dl)
				var ok_b: Button = _make_button("收起 →", "teal", func() -> void: close_all_modals(), Vector2(140, 38), 14, 16, 6)
				_story_choices_box.add_child(ok_b)
			else:
				close_all_modals()
		, Vector2(0, 42), 14, 18, 6)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_story_choices_box.add_child(btn)


func refresh_save_modal() -> void:
	for c in _save_box.get_children():
		c.queue_free()
	var biome_names: Dictionary = {
		"Beach": "海岸沙滩", "PalmGrove": "椰林草地", "Jungle": "热带丛林",
		"VolcanicHighland": "火山高地", "OuterReef": "沉船礁岛", "Sandbar": "潮汐沙洲",
		"NorthLighthouse": "北灯塔礁岛", "SouthCoralAtoll": "南珊瑚环礁", "WestMistReef": "西迷雾环礁",
		"AzureSpringIsle": "苍青温泉岛",
		"DeepWater": "远海航行", "Intertidal": "浅海潮间带",
	}
	for slot_id in range(4):
		var s: Dictionary = SaveManager.get_slot_summary(slot_id, save_dir_override)
		var exists: bool = bool(s.get("exists", false))
		var row: PanelContainer = PanelContainer.new()
		row.add_theme_stylebox_override("panel", UITheme.parchment_card("gold" if exists else "locked", 16, 10))
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		row.add_child(hb)

		var info_v: VBoxContainer = VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_l: Label = Label.new()
		name_l.text = "自动存档" if slot_id == 0 else ("存档位 %d" % slot_id)
		name_l.add_theme_font_override("font", font_serif_bold)
		name_l.add_theme_font_size_override("font_size", 15)
		name_l.add_theme_color_override("font_color", UITheme.INK_DARK if exists else UITheme.INK_MUTED)
		info_v.add_child(name_l)

		var sub_l: Label = Label.new()
		if exists:
			sub_l.text = "第 %d 天 %s  ·  %s  ·  建筑 %d  ·  %s" % [
				int(s["day"]), String(s["clock"]), biome_names.get(s["biome"], s["biome"]), int(s["built"]), String(s["saved_at"])
			]
			sub_l.add_theme_color_override("font_color", UITheme.INK_GOOD)
		else:
			sub_l.text = "空存档位"
			sub_l.add_theme_color_override("font_color", UITheme.INK_MUTED)
		sub_l.add_theme_font_override("font", font_serif_reg)
		sub_l.add_theme_font_size_override("font_size", 12)
		info_v.add_child(sub_l)
		hb.add_child(info_v)

		var sid: int = slot_id
		if slot_id > 0:
			hb.add_child(_make_button("保存", "amber", func() -> void:
				save_slot_requested.emit(sid)
				refresh_save_modal()
			, Vector2(92, 38), 13, 20, 5))
		if exists:
			hb.add_child(_make_button("读取", "teal", func() -> void:
				load_slot_requested.emit(sid)
				close_all_modals()
			, Vector2(92, 38), 13, 20, 5))

		_save_box.add_child(row)


func refresh_hud(is_muted: bool, build_mode: bool, build_type: String, ghost_check: Dictionary, _prompt: Dictionary, timelapse_active: bool, demolish_mode: bool = false) -> void:
	if sim == null:
		return

	_speed_btn.text = "%dx" % int(sim.time_scale)
	_mute_btn.text = "×" if is_muted else "♪"
	if _sail_btn_lbl != null:
		_sail_btn_lbl.text = "靠岸" if sim.in_raft else "出海"

	var shown: Array = []
	for iid in HOTBAR_PRIORITY:
		if sim.count_item(iid) > 0 and shown.size() < 6:
			shown.append(iid)
	for iid in sim.inventory.keys():
		if sim.count_item(iid) > 0 and not (iid in shown) and shown.size() < 6:
			shown.append(iid)
	for i in range(_hotbar_slots.size()):
		var sl: Dictionary = _hotbar_slots[i]
		if i < shown.size():
			var iid: String = shown[i]
			sl["item_id"] = iid
			sl["tex"].texture = SpriteLibrary.get_item_tex(iid)
			sl["tex"].visible = true
			var q: int = sim.count_item(iid)
			sl["cnt"].text = str(q) if q > 1 else ""
		else:
			sl["item_id"] = ""
			sl["tex"].visible = false
			sl["cnt"].text = ""

	var story_open: bool = (_story_modal != null and _story_modal.visible)
	var villager_open: bool = (_villager_modal != null and _villager_modal.visible)
	var showing_end: bool = (sim.end_state != "Playing" and not timelapse_active and not is_title_visible() and not story_open)
	var hide_for_photo: bool = photo_mode and not is_title_visible() and not showing_end
	_set_hud_chrome_visible(not is_title_visible() and not showing_end and not hide_for_photo)
	if _dock_root != null and (story_open or villager_open):
		_dock_root.visible = false
	if _photo_hint_pill != null:
		_photo_hint_pill.visible = hide_for_photo

	if is_title_visible() or showing_end or hide_for_photo:
		_event_ribbon.visible = false
		_build_pill.visible = false
		if _sail_banner != null:
			_sail_banner.visible = false
		if _biome_banner != null:
			_biome_banner.visible = false
		if _toast_pill != null:
			_toast_pill.visible = false
		if _memory_card != null:
			_memory_card.visible = false
		if _track_toast_pill != null:
			_track_toast_pill.visible = false
	else:
		var toast_on: bool = (_toast_pill != null and sim.toast_timer > 0.0 and not sim.toast_message.is_empty() and not story_open)
		if _toast_pill != null:
			_toast_pill.visible = toast_on
			if toast_on:
				var warn_i: int = 1 if sim.toast_warn else 0
				if warn_i != _last_toast_warn:
					_last_toast_warn = warn_i
					var b_col: Color = UITheme.INK_WARN if sim.toast_warn else UITheme.ACCENT_TEAL
					var t_col: Color = UITheme.INK_WARN if sim.toast_warn else UITheme.INK_DARK
					_toast_pill.add_theme_stylebox_override("panel", UITheme.make_flat(Color(0.984, 0.969, 0.933, 0.95), b_col, 1, 14, 18.0, 18.0, 6.0, 6.0, 8, 3.0, 0.14))
					_toast_lbl.add_theme_color_override("font_color", t_col)
				_toast_lbl.text = sim.toast_message
				_toast_pill.modulate.a = clampf(sim.toast_timer / 0.65, 0.0, 1.0)

		var memory_on: bool = (_memory_card != null and sim.memory_whisper_timer > 0.0 and not sim.memory_whisper_title.is_empty() and not story_open and not is_any_modal_open())
		if _memory_card != null:
			_memory_card.visible = memory_on
			if memory_on:
				_memory_title_lbl.text = "★  " + sim.memory_whisper_title
				_memory_body_lbl.text = sim.memory_whisper_body
				var ma: float = clampf(sim.memory_whisper_timer / 0.85, 0.0, 1.0)
				if sim.memory_whisper_timer > 6.1:
					ma = clampf((6.5 - sim.memory_whisper_timer) / 0.4, 0.0, 1.0)
				_memory_card.modulate.a = ma

		var banner_on: bool = (not memory_on and _biome_banner != null and sim.biome_banner_timer > 0.0 and not sim.biome_banner_text.is_empty())
		if banner_on:
			_biome_banner.visible = true
			_biome_banner_title.text = "★  " + sim.biome_banner_text
			_biome_banner_sub.text = sim.biome_banner_sub
			var ba: float = clampf(sim.biome_banner_timer / 0.85, 0.0, 1.0)
			if sim.biome_banner_timer > 4.25:
				ba = clampf((4.6 - sim.biome_banner_timer) / 0.35, 0.0, 1.0)
			_biome_banner.modulate.a = ba
			_event_ribbon.visible = false
		else:
			if _biome_banner != null:
				_biome_banner.visible = false
			if memory_on:
				_event_ribbon.visible = false
			elif sim.weather == "Typhoon":
				_event_ribbon.visible = true
				if _last_ribbon_key != "typhoon":
					_last_ribbon_key = "typhoon"
					_event_ribbon.add_theme_stylebox_override("panel", UITheme.ribbon_panel(Color(0.86, 0.30, 0.24), 22, 7))
					_event_lbl.add_theme_color_override("font_color", UITheme.LIGHT_TEXT)
				_event_lbl.text = "强台风登陆 · 躲入庇护所"
			elif sim.weather == "StormWarning" and not sim.cozy_mode:
				_event_ribbon.visible = true
				if _last_ribbon_key != "warning":
					_last_ribbon_key = "warning"
					_event_ribbon.add_theme_stylebox_override("panel", UITheme.ribbon_panel(Color.WHITE, 22, 7))
					_event_lbl.add_theme_color_override("font_color", UITheme.INK_WARN)
				_event_lbl.text = "台风预警 · %.0fh 后登陆" % maxf(0.0, 120.0 - sim.total_hours)
			elif sim.cozy_mode and sim.weather == "Rain":
				_event_ribbon.visible = true
				if _last_ribbon_key != "rain":
					_last_ribbon_key = "rain"
					_event_ribbon.add_theme_stylebox_override("panel", UITheme.ribbon_panel(Color.WHITE, 22, 7))
					_event_lbl.add_theme_color_override("font_color", UITheme.INK_SEA)
				_event_lbl.text = "热带夏雨 · 荧光潮"
			elif not sim.active_event.is_empty():
				_event_ribbon.visible = true
				if _last_ribbon_key != "event":
					_last_ribbon_key = "event"
					_event_ribbon.add_theme_stylebox_override("panel", UITheme.ribbon_panel(Color.WHITE, 22, 7))
					_event_lbl.add_theme_color_override("font_color", UITheme.INK_GOLD)
				_event_lbl.text = "海域事件 · %s（见罗盘金点）" % sim.active_event["title"]
			elif sim.day == 4 and sim.is_sandbar_exposed():
				_event_ribbon.visible = true
				if _last_ribbon_key != "sandbar":
					_last_ribbon_key = "sandbar"
					_event_ribbon.add_theme_stylebox_override("panel", UITheme.ribbon_panel(Color.WHITE, 22, 7))
					_event_lbl.add_theme_color_override("font_color", UITheme.INK_SEA)
				_event_lbl.text = "大潮退去 · 东侧沙洲已连通"
			else:
				_event_ribbon.visible = false

		if sim.end_state == "Playing" and demolish_mode:
			_build_pill.visible = true
			if _last_build_key != "demolish":
				_last_build_key = "demolish"
				_build_pill.add_theme_stylebox_override("panel", UITheme.parchment_card("locked", 16, 6))
				_build_lbl.add_theme_color_override("font_color", UITheme.INK_WARN)
			_build_lbl.text = "拆除回收模式 · 左键点击建筑返还 75% 材料 · 右键/ESC 取消"
		elif sim.end_state == "Playing" and build_mode:
			_build_pill.visible = true
			var bname: String = ItemDatabase.get_building(build_type).get("name", build_type)
			if not ghost_check.get("ok", false):
				if _last_build_key != "locked":
					_last_build_key = "locked"
					_build_pill.add_theme_stylebox_override("panel", UITheme.parchment_card("locked", 16, 6))
					_build_lbl.add_theme_color_override("font_color", UITheme.INK_WARN)
				_build_lbl.text = "%s · %s" % [bname, String(ghost_check.get("reason", "不可放置"))]
			elif ghost_check.get("warn", false):
				if _last_build_key != "warn":
					_last_build_key = "warn"
					_build_pill.add_theme_stylebox_override("panel", UITheme.parchment_card("gold", 16, 6))
					_build_lbl.add_theme_color_override("font_color", UITheme.INK_WARN)
				_build_lbl.text = "! 低于高潮线(0.78m) · 涨潮将淹没"
			else:
				if _last_build_key != "ready":
					_last_build_key = "ready"
					_build_pill.add_theme_stylebox_override("panel", UITheme.parchment_card("ready", 16, 6))
					_build_lbl.add_theme_color_override("font_color", UITheme.INK_GOOD)
				_build_lbl.text = "左键放置「%s」 · 右键取消" % bname
		else:
			_build_pill.visible = false

		if _sail_banner != null:
			var show_sail_b: bool = (sim.end_state == "Playing" and sim.in_raft and not is_any_modal_open() and not build_mode and not demolish_mode and not memory_on and not banner_on)
			_sail_banner.visible = show_sail_b
			if show_sail_b and _sail_banner_lbl != null:
				var near_dock: bool = (sim.find_nearby_dock_pos(sim.player_pos) != Vector2.INF)
				var s_key: String = "dock_ready" if near_dock else "sailing"
				if _last_sail_banner_key != s_key:
					_last_sail_banner_key = s_key
					_sail_banner.add_theme_stylebox_override("panel", UITheme.parchment_card("ready" if near_dock else "teal", 18, 6))
					_sail_banner_lbl.add_theme_color_override("font_color", UITheme.INK_GOOD if near_dock else UITheme.INK_SEA)
				_sail_banner_lbl.text = "◆ 已靠岸边！按 [V] 或 [E] 登岛" if near_dock else "◆ 航行中 · WASD/点击海面开船 · 靠岸按 [V]/[E] · [G] 一键跨岛"

	# Multi-Ending Commemorative Parchment Certificate (cached so we never reload meta/rebuild badges per frame)
	if showing_end:
		_end_modal.visible = true
		var sp: Dictionary = StoryManager.get_story_progress(sim)
		var ch_done: int = int(sp["chapter"])
		var render_key: String = "%s|%d|%d|%d|%d|%s|%s|%s" % [
			sim.end_state, sim.day, sim.count_found_echoes(), ch_done,
			sim.get_discovery_count(), sim.death_reason, str(sim.cozy_mode), save_dir_override
		]
		if render_key != _last_end_render_key:
			_last_end_render_key = render_key
			var meta: Dictionary = SaveManager.load_meta(save_dir_override)
			var unlocked: Array = meta.get("unlocked_endings", [])
			var ecnt: int = unlocked.size()
			if StoryManager.LIFE_ENDINGS.has(sim.end_state):
				var le: Dictionary = StoryManager.get_ending_def(sim.end_state)
				_end_title.text = String(le.get("title", "终章 · 十年灯火总舵主"))
				_end_title.add_theme_color_override("font_color", UITheme.INK_GOLD)
				if _end_closing_lbl != null:
					_end_closing_lbl.text = "%s\n%s" % [String(le.get("body", "")), String(le.get("quote", ""))]
				_btn_sandbox.visible = true
			else:
				match sim.end_state:
					"EscapedVictory":
						_end_title.text = "求救成功 · 烽火获救"
						_end_title.add_theme_color_override("font_color", UITheme.INK_GOOD)
						if _end_closing_lbl != null:
							_end_closing_lbl.text = "升起的烽火穿过海雾，远方的船鸣为你而响。"
						_btn_sandbox.visible = true
					"RaftVoyageVictory":
						_end_title.text = "破浪远航 · 自由之海"
						_end_title.add_theme_color_override("font_color", UITheme.INK_GOLD)
						if _end_closing_lbl != null:
							_end_closing_lbl.text = "木筏越过珊瑚外海，地平线上还有新的岛屿与星光。"
						_btn_sandbox.visible = true
					"RadioRescueVictory":
						_end_title.text = "海风回响 · 久别重逢" if (sim.cozy_mode or sim.story_chapter >= 5 or sim.is_chapter_unlocked(5)) else "灯塔呼救 · 完美真结局"
						_end_title.add_theme_color_override("font_color", UITheme.INK_SEA)
						if _end_closing_lbl != null:
							_end_closing_lbl.text = "海风终于把这封跨越二十年的信送到了。"
						_btn_sandbox.visible = true
					"HarborLordVictory":
						_end_title.text = "渔港盛世 · 群岛港主"
						_end_title.add_theme_color_override("font_color", UITheme.INK_GOLD)
						if _end_closing_lbl != null:
							_end_closing_lbl.text = "四岛据点尽归麾下，你的渔港成为整片群岛最温暖的明灯。"
						_btn_sandbox.visible = true
					_:
						_end_title.text = "生存终止 · %s" % sim.death_reason
						_end_title.add_theme_color_override("font_color", UITheme.INK_WARN)
						if _end_closing_lbl != null:
							_end_closing_lbl.text = "潮汐暂歇于此，但你的漂流日记已留给下一段旅程。"
						_btn_sandbox.visible = false
			var pros_e: Dictionary = sim.get_harbor_prosperity()
			var halls_e: int = HarborRestorationSystem.get_completed_count(sim)
			_end_stats.text = "[center]%s  ·  繁荣 [b]%s[/b]  ·  殿堂 [b]%d/6[/b]  ·  图鉴 [b]%d/%d[/b]  ·  结局 [b]%d/5[/b][/center]" % [
				CalendarFestivalSystem.format_date_compact(sim.day), String(pros_e["title"]), halls_e,
				sim.get_codex_count(), ItemDatabase.SEAFOOD_CODEX_IDS.size(), ecnt
			]
			_populate_ending_badges(_end_badges_box, unlocked, true)
	else:
		_end_modal.visible = false
		_last_end_render_key = ""

