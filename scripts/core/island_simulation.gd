class_name IslandSimulation
extends RefCounted

const HIGH_TIDE_FLOOD_LINE: float = 0.78
const INTERACT_RANGE: float = 4.6
const REAL_SECONDS_PER_DAY: float = 360.0

var day: int = 1
var hour: float = 6.5
var total_hours: float = 6.5
var time_scale: float = 1.0

var weather: String = "Sunny"
var tide_phase: String = "Falling"
var tide_height: float = 0.05
var ambient_temp: float = 26.0
var wind_strength: float = 0.22
var rain_intensity: float = 0.0

var end_state: String = "Playing" # Playing | EscapedVictory | RaftVoyageVictory | RadioRescueVictory | Dead
var typhoon_survived: bool = false
var death_reason: String = ""

const DISCOVERY_BIOMES: Dictionary = {
	"VolcanicHighland": {"name": "西北火山高地", "sub": "登高远眺 · 烽火守望台"},
	"OuterReef": {"name": "东侧沉船礁岛", "sub": "退潮沙洲 · 白鸥号旧邮船"},
	"NorthLighthouse": {"name": "北侧灯塔礁岛", "sub": "海风长守 · 旧电台守望塔"},
	"SouthCoralAtoll": {"name": "南侧珊瑚环礁", "sub": "星潮秘境 · 荧光贝壳湾"},
	"WestMistReef": {"name": "西侧迷雾渔礁", "sub": "深海渔场 · 珍珠与金枪鱼秘境"},
	"AzureSpringIsle": {"name": "苍青温泉岛", "sub": "竹影热泉 · 铃兰婆婆的海景汤屋"},
}

var cozy_mode: bool = false
var story_chapter: int = 0
var unlocked_chapters: Array = []
var active_story: Dictionary = {}
var story_log: Array = []
var tide_echoes: Array = []
var cat_state: Dictionary = {}
var star_tide_unlocked: bool = false
var visited_biomes: Dictionary = {"Beach": true}
var biome_banner_text: String = ""
var biome_banner_sub: String = ""
var biome_banner_timer: float = 0.0
var memory_whisper_title: String = ""
var memory_whisper_body: String = ""
var memory_whisper_timer: float = 0.0

# M1 Harbor Economy, Tidal Foraging, Offshore Fishing & Sea Chart Expansion
var gold: int = 30
var boat_tier: int = 1
var unlocked_sectors: Dictionary = {"home_bay": true}
var forage_spots: Array = []
var fishing_spots: Array = []
var seafood_caught: Dictionary = {}
var seafood_records: Dictionary = {}
var market_hot_items: Array = []
var active_buffs: Dictionary = {}
var merchant_last_day: int = 1
var forage_streak: int = 0
var daily_orders: Array = []
var orders_completed: int = 0
var daily_orders_bonus_claimed: bool = false

# M2 Harbor Fleet, Crew Recruitment & Archipelago Outpost Conquest
var crew_members: Dictionary = {}
var outposts: Dictionary = {}
var harbor_tribute_gold: int = 0
var harbor_tribute_items: Dictionary = {}
var last_tribute_day: int = 1
var active_expedition: Dictionary = {}
var completed_expeditions: int = 0
var patrol_angle: float = 0.0

# v3.0 Stardew-style Villagers & Azure Hot Spring Isle
var villagers: Dictionary = {}
var active_villager_id: String = ""
var hot_spring_cd_until: float = 0.0
var barton_blessing: bool = false

# v4.0 M1 《强哥的一生》Tidal Pits, Dock Auction, Reputation, Life Values & Festivals
var tidal_pits: Array = []
var active_auction: Dictionary = {}
var auctions_won: int = 0
var last_auction_day: int = -1
var daily_merchant_sold: int = 0
var daily_merchant_day: int = 1
var _story_check_accum: float = 0.0
var next_drama_day: int = 4
var pending_payouts: Array = []
var day_snapshot: Dictionary = {}
var pending_daily_summary: Dictionary = {}
var auction_sold_counts: Dictionary = {}
var shrine_low_tide_day: int = -99
var pits_cleared: int = 0
var reputation: int = 0
var life_values: Dictionary = {"righteous": 0, "tycoon": 0, "warmth": 0}
var last_festival_day: int = 0

# v5.0 M2-M4 Floating Base, Deep Vortexes, Romance/Wedding, Harbor Restoration, 12 Dramas & Decade Album
var vortex_spots: Array = []
var romance_state: Dictionary = {}
var restoration_state: Dictionary = {}
var shrine_prayer: String = "none"
var drama_seen: Array = []
var active_drama: Dictionary = {}
var album_entries: Array = []
var life_ending_id: String = ""

var in_raft: bool = false
var raft_id: int = -1
var cabin_rooms: Dictionary = {}
var lighthouse_repaired: bool = false
var totem_activated: bool = false
var active_event: Dictionary = {}
var event_cooldown_h: float = 10.0
var events_completed: int = 0
var last_autosave_day: int = 1
var pending_ui_action: String = ""

var stats: Dictionary = {"built": 0, "crafted": 0, "drift": 0, "harvested": 0}
var vitals: Dictionary = {}
var inventory: Dictionary = {}
var player_pos: Vector2 = TerrainData.PLAYER_SPAWN
var facing_left: bool = false
var facing_dir: String = "side" # side | up
var is_sprinting: bool = false
var is_moving: bool = false
var walk_dist: float = 0.0
var move_dir: Vector2 = Vector2.ZERO

var nodes: Array = []
var drift_items: Array = []
var buildings: Array = []
var crabs: Array = []
var fish_schools: Array = []
var sand_spouts: Array = []
var buried_treasure: Dictionary = {}
var fx_events: Array = []
var event_log: Array = []
var handbook: Array = []

var _next_id: int = 1
var _drift_timer: float = 0.0
var _spout_timer: float = 14.0
var _last_tide_was_high: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var toast_message: String = ""
var toast_warn: bool = false
var toast_timer: float = 0.0


func _init(seed_val: int = 20261222) -> void:
	_rng.seed = seed_val
	init_new_game()


func emit_fx(kind: String, wx: float, wz: float, item_id: String = "", amt: int = 0, sfx: String = "", streak: int = 0) -> void:
	var ev: Dictionary = {
		"kind": kind,
		"wx": wx,
		"wz": wz,
		"item": item_id,
		"amt": amt,
		"sfx": sfx,
	}
	if streak > 0:
		ev["streak"] = streak
	fx_events.append(ev)


func _init_cabin_rooms() -> void:
	cabin_rooms = {
		"deck": {
			"name": "甲板货舱",
			"unlocked": true,
			"searched": false,
			"preview": ["CannedFood", "Tarp", "Plank"],
			"desc": "敞开的破损舱盖，散落着罐头与帆布。",
		},
		"captain": {
			"name": "船长室",
			"unlocked": false,
			"searched": false,
			"preview": ["BrassCompass", "CannedFood"],
			"desc": "倾斜的柚木海图桌抽屉微微拉开。",
		},
		"engine": {
			"name": "轮机舱",
			"unlocked": false,
			"searched": false,
			"preview": ["RadioModule", "ScrapMetal"],
			"desc": "沾满油污的应急通讯柜尚有完好铜芯。",
		},
		"hold": {
			"name": "底舱密室",
			"unlocked": false,
			"searched": false,
			"preview": ["FlarePart", "Bandage", "NylonRope"],
			"desc": "潮水浸泡的暗舱藏着最后一批应急军资。",
		},
	}


func init_new_game() -> void:
	day = 1
	hour = 6.5
	total_hours = 6.5
	time_scale = 1.0
	end_state = "Playing"
	typhoon_survived = false
	death_reason = ""
	story_chapter = 0
	unlocked_chapters = []
	active_story = {}
	story_log = []
	tide_echoes = StoryManager.build_initial_echoes()
	cat_state = {
		"x": 16.5, "z": -16.0, "home_x": 16.5, "home_z": -16.0,
		"dir": 0.4, "move_t": 2.0, "affinity": 1, "pet_cd": 0.0,
		"mood": "晒太阳", "napping": false,
		"state": "sit", "is_moving": false, "walk_dist": 0.0, "facing_left": false, "sniff_cd": 28.0,
	}
	star_tide_unlocked = false
	visited_biomes = {"Beach": true}
	biome_banner_text = ""
	biome_banner_sub = ""
	biome_banner_timer = 0.0
	memory_whisper_title = ""
	memory_whisper_body = ""
	memory_whisper_timer = 0.0
	gold = 30
	boat_tier = 1
	unlocked_sectors = {"home_bay": true}
	forage_spots = []
	fishing_spots = []
	seafood_caught = {}
	seafood_records = {}
	sand_spouts = []
	buried_treasure = {}
	_spout_timer = 14.0
	facing_dir = "side"
	market_hot_items = []
	active_buffs = {}
	merchant_last_day = 1
	forage_streak = 0
	daily_orders = []
	orders_completed = 0
	daily_orders_bonus_claimed = false
	crew_members = {}
	outposts = {}
	harbor_tribute_gold = 0
	harbor_tribute_items = {}
	last_tribute_day = 1
	active_expedition = {}
	completed_expeditions = 0
	patrol_angle = 0.0
	active_villager_id = ""
	hot_spring_cd_until = 0.0
	barton_blessing = false
	tidal_pits = []
	active_auction = {}
	auctions_won = 0
	last_auction_day = -1
	daily_merchant_sold = 0
	daily_merchant_day = 1
	next_drama_day = 4
	pending_payouts = []
	day_snapshot = {}
	pending_daily_summary = {}
	auction_sold_counts = {}
	shrine_low_tide_day = -99
	pits_cleared = 0
	reputation = 0
	life_values = {"righteous": 0, "tycoon": 0, "warmth": 0}
	last_festival_day = 0
	vortex_spots = FloatingBaseSystem.build_initial_vortexes()
	romance_state = RomanceFamilySystem.build_initial_state()
	restoration_state = HarborRestorationSystem.build_initial_state()
	shrine_prayer = "none"
	drama_seen = []
	active_drama = {}
	album_entries = []
	life_ending_id = ""
	_init_villagers()
	in_raft = false
	raft_id = -1
	lighthouse_repaired = false
	totem_activated = false
	active_event = {}
	event_cooldown_h = 10.0
	events_completed = 0
	last_autosave_day = 1
	pending_ui_action = ""
	stats = {"built": 0, "crafted": 0, "drift": 0, "harvested": 0}
	vitals = {
		"hyd": 92.0,
		"hun": 90.0,
		"nut": 78.0,
		"temp": 36.8,
		"wet": 0.0,
		"san": 92.0,
		"wound": 0.0,
		"hp": 100.0,
		"sheltered": false,
		"warmed": false,
		"in_water": false,
	}
	inventory = {
		"EchoConch": 1,
		"PlasticBottle": 1,
		"Coconut": 1,
		"Stick": 2,
		"PalmFrond": 2,
	}
	player_pos = TerrainData.PLAYER_SPAWN
	facing_left = false
	is_sprinting = false
	is_moving = false
	walk_dist = 0.0
	move_dir = Vector2.ZERO
	event_log.clear()
	fx_events.clear()
	_drift_timer = 0.0
	_last_tide_was_high = false
	_init_cabin_rooms()
	_init_handbook()
	_populate_world()
	recalc_env()
	_take_day_snapshot()
	log_event("海风轻拂醒来 · 退潮赶海，扬帆打鱼", false, false)


func _init_handbook() -> void:
	handbook = [
		{"id": "pickup_drift", "title": "文明残骸", "hint": "在沙滩打捞冲上岸的漂流塑料瓶、木板或废金属。", "ok": false},
		{"id": "craft_fire_drill", "title": "掌中星火", "hint": "用 [长杆]+棕榈叶 制作「钻木取火器」。", "ok": false},
		{"id": "build_campfire", "title": "第一堆篝火", "hint": "在高潮线(0.78m)以上建造石环篝火。", "ok": false},
		{"id": "build_shelter", "title": "遮风避雨", "hint": "建造棕榈斜棚或抗风木屋。", "ok": false},
		{"id": "build_water", "title": "淡水自由", "hint": "建造太阳能蒸馏器获取干净淡水。", "ok": false},
		{"id": "build_trap", "title": "潮汐捕鱼", "hint": "在潮间带放置潮汐鱼笼。", "ok": false},
		{"id": "outer_reef", "title": "外礁寻宝", "hint": "退潮沙洲露出时东行前往沉船礁岛回收信号弹组件。", "ok": false},
		{"id": "wilson", "title": "孤岛伙伴", "hint": "制作「威尔逊伙伴」安抚孤独理智。", "ok": false},
		{"id": "survive_typhoon", "title": "直面台风", "hint": "度过第 6 天风暴（悠闲模式为温柔夏雨）。", "ok": false},
		{"id": "escape_beacon", "title": "点燃烽火", "hint": "在西北火山高地点燃求救烽火台逃离！", "ok": false},
		{"id": "build_raft", "title": "远航木筏", "hint": "用沉船木板与编织帆布打造木筏出海。", "ok": false},
		{"id": "explore_cabin", "title": "沉船密舱", "hint": "深入东侧沉船舱室寻找罗盘与无线电核心。", "ok": false},
		{"id": "outer_atolls", "title": "双岛秘境", "hint": "乘筏探访北侧灯塔礁岛与南侧珊瑚环礁。", "ok": false},
		{"id": "cozy_camp", "title": "海风慢活", "hint": "在岛上搭起海风吊床、贝壳风铃亭或煮茶灶。", "ok": false},
		{"id": "tide_echoes", "title": "潮汐回声", "hint": "按 [F] 吹响回声海螺，收集散落四岛的海岸记忆。", "ok": false},
		{"id": "story_complete", "title": "海风寄信", "hint": "完成五幕主线剧情《未寄出的海风信》。", "ok": false},
	]


func _populate_world() -> void:
	nodes.clear()
	drift_items.clear()
	buildings.clear()
	crabs.clear()
	fish_schools.clear()
	forage_spots.clear()
	fishing_spots.clear()
	_next_id = 1

	_add_nodes("PalmTree", [[12, 8], [-10, -14], [20, -10], [-18, -6], [6, -20], [22, 12], [-6, 22], [14, 20], [-24, 2], [28, -2], [4, -10], [-2, 12], [12, -23.5], [-16, -20], [26, 18], [-26, -12]], 3)
	_add_nodes("BambooCluster", [[8, 2], [-8, -4], [14, -6], [-4, -16], [10, 15], [-12, 6], [2, 18], [20, 4]], 3)
	_add_nodes("FlintBoulder", [[-8, 10], [-15, 10], [-10, 18], [-19, 15], [-5, 4], [11.0, -19.5], [-20, -2], [-12, 22]], 3)
	_add_nodes("BerryBush", [[2, 6], [-6, -8], [10, -12], [4, 12], [-14, -10], [16, 6]], 2)
	_add_nodes("HerbTuft", [[-2, -6], [6, 10], [-10, 2], [12, -16], [-16, 6], [0, -2]], 2)
	_add_nodes("TideClamRock", [[33, 6], [34, -6], [32, -11], [-29, 16], [10, -33], [-10, -33], [32, 12], [-32, -8]], 2)
	_add_nodes("ShipwreckCrate", [[70, 3], [73, -2], [68, -4], [75, 3], [32.5, 4.5]], 2)

	# North Lighthouse Atoll resources
	_add_nodes("FlintBoulder", [[-28, 72], [-15, 71]], 3)
	_add_nodes("HerbTuft", [[-25, 67], [-18, 69]], 2)
	_add_nodes("ShipwreckCrate", [[-16, 78]], 2)
	_add_nodes("TideClamRock", [[-29, 63]], 2)

	# South Coral Atoll resources
	_add_nodes("PalmTree", [[17, -69], [31, -74], [21, -79]], 3)
	_add_nodes("BerryBush", [[29, -66]], 2)
	_add_nodes("ShipwreckCrate", [[18, -75]], 2)
	_add_nodes("TideClamRock", [[32, -65]], 2)

	# West Mist Atoll (5th island) resources
	_add_nodes("PalmTree", [[-64, -24], [-73, -31]], 3)
	_add_nodes("FlintBoulder", [[-70, -23]], 3)
	_add_nodes("ShipwreckCrate", [[-66, -34]], 2)
	_add_nodes("TideClamRock", [[-58, -28]], 2)

	# Azure Spring Isle (6th island) resources
	_add_nodes("BambooCluster", [[63, 69], [73, 68], [66, 73]], 3)
	_add_nodes("HerbTuft", [[71, 63], [64, 62]], 2)
	_add_nodes("PalmTree", [[75, 62], [61, 65]], 3)
	_add_nodes("ShipwreckCrate", [[74, 72]], 2)
	_add_nodes("TideClamRock", [[51, 67]], 2)

	_add_drift("PlasticBottle", "PlasticBottle", 1, 20.5, -16.2, true, 0.4)
	_add_drift("Driftwood", "Plank", 2, 16.8, -23.2, true, 1.9)
	_add_drift("VineBundle", "Vine", 3, -20.0, -22.0, true, 3.1)
	_add_drift("ScrapCrate", "ScrapMetal", 1, 24.0, 18.0, true, 4.5)
	_add_drift("PlasticBottle", "PlasticBottle", 1, 31.0, -8.0, true, 2.2)

	# Living beach crabs scuttling along wet beaches & outer islands (25% rare Golden Crabs!)
	var crab_homes: Array = [[26.5, -12.5], [29.0, 3.5], [22.8, -23.5], [50.0, 1.5], [64.0, -5.0], [-20.0, 62.5], [26.0, -61.5], [-60.0, -24.0]]
	for ci_idx in range(crab_homes.size()):
		var ch: Array = crab_homes[ci_idx]
		crabs.append({
			"id": _next_id,
			"x": float(ch[0]),
			"z": float(ch[1]),
			"home_x": float(ch[0]),
			"home_z": float(ch[1]),
			"dir": _rng.randf_range(0.0, TAU),
			"move_t": _rng.randf_range(0.5, 2.5),
			"alive": true,
			"respawn_h": 0.0,
			"seed": float(_next_id) * 1.37,
			"golden": (ci_idx % 4 == 1),
			"fleeing": false,
			"walk_dist": 0.0,
		})
		_next_id += 1

	# Starter bubbling beach sand-spout so players spot interactive foraging action immediately
	sand_spouts.append({
		"id": _next_id,
		"x": 21.8,
		"z": -22.5,
		"ttl": 65.0,
		"seed": 1.1,
	})
	_next_id += 1

	# Shimmering lagoon fish schools strictly in turquoise shallows (spearable with StoneSpear / IronHarpoon)
	var fish_homes: Array = [[38.5, -13.0], [39.5, 9.0], [21.0, -33.5], [47.0, -9.5], [64.0, 13.5], [-10.0, 62.0], [38.0, -71.0]]
	for fh in fish_homes:
		fish_schools.append({
			"id": _next_id,
			"cx": float(fh[0]),
			"cz": float(fh[1]),
			"x": float(fh[0]),
			"z": float(fh[1]),
			"ang": _rng.randf_range(0.0, TAU),
			"rad": _rng.randf_range(1.4, 2.2),
			"alive": true,
			"respawn_h": 0.0,
		})
		_next_id += 1

	# 18 verified intertidal foraging blind-box pools across all 6 islands & sandbar
	var f_defs: Array = [
		[20.5, -26.5, "beach_pool", 0.35, "home_bay"],
		[25.5, -24.5, "beach_pool", 0.30, "home_bay"],
		[36.4, -5.1, "beach_pool", 0.14, "home_bay"],
		[35.2, 11.4, "beach_pool", 0.28, "home_bay"],
		[21.9, 31.3, "beach_pool", 0.30, "home_bay"],
		[-33.3, -10.8, "beach_pool", 0.26, "home_bay"],
		[-5.1, -36.6, "beach_pool", 0.18, "home_bay"],
		[46.5, 2.8, "deep_bar", -0.25, "east_reef"],
		[55.5, 1.4, "deep_bar", -0.28, "east_reef"],
		[67.9, -11.3, "reef_pool", 0.24, "east_reef"],
		[32.0, -60.5, "coral_pool", 0.22, "south_coral"],
		[13.8, -77.9, "coral_pool", 0.12, "south_coral"],
		[-30.8, -18.0, "mist_pool", 0.24, "home_bay"],
		[-18.3, 32.2, "reef_pool", 0.24, "home_bay"],
		[-57.4, -17.4, "mist_pool", 0.22, "west_mist"],
		[-60.2, -35.8, "mist_pool", 0.22, "west_mist"],
		[54.0, 61.0, "spring_pool", 0.25, "spring_isle"],
		[66.0, 79.0, "spring_pool", 0.25, "spring_isle"],
	]
	for fd in f_defs:
		forage_spots.append({
			"id": _next_id,
			"x": float(fd[0]),
			"z": float(fd[1]),
			"kind": String(fd[2]),
			"min_tide_expose": float(fd[3]),
			"sector": String(fd[4]),
			"looted": false,
			"refill_after_h": 0.0,
			"seed": float(_next_id) * 0.91,
			"y": TerrainData.sample_height(float(fd[0]), float(fd[1])),
		})
		_next_id += 1

	# 12 offshore deep-water fishing grounds across all 6 sea sectors (depth <= -0.80m)
	var fish_grounds: Array = [
		[37.0, -27.0, 1, "海鸥湾浅渔场", "home_bay"],
		[10.0, -44.0, 1, "南风银鲷滩", "home_bay"],
		[-12.0, -44.0, 1, "青浪拖网道", "home_bay"],
		[54.0, 24.0, 2, "沉船外海涡流", "east_reef"],
		[84.0, -18.0, 2, "东礁海胆湾", "east_reef"],
		[46.0, -56.0, 2, "珊瑚萤光带", "south_coral"],
		[6.0, -84.0, 2, "南礁珍珠涌", "south_coral"],
		[-48.0, -16.0, 3, "翡翠迷雾渔场", "west_mist"],
		[-86.0, -14.0, 3, "金枪鱼暗流", "west_mist"],
		[6.0, 74.0, 3, "北塔深海渔场", "north_lighthouse"],
		[62.0, 46.0, 2, "温泉暖流渔场", "spring_isle"],
		[78.0, 48.0, 3, "星砂深海渔场", "spring_isle"],
	]
	for fg in fish_grounds:
		fishing_spots.append({
			"id": _next_id,
			"x": float(fg[0]),
			"z": float(fg[1]),
			"tier": int(fg[2]),
			"name": String(fg[3]),
			"sector": String(fg[4]),
			"alive": true,
			"respawn_h": 0.0,
			"seed": float(_next_id) * 1.13,
		})
		_next_id += 1

	tidal_pits = PitForageSystem.build_initial_pits()
	refresh_daily_market()


func _add_nodes(kind: String, coords: Array, max_ch: int) -> void:
	for c in coords:
		var x: float = float(c[0])
		var z: float = float(c[1])
		nodes.append({
			"id": _next_id,
			"kind": kind,
			"x": x,
			"z": z,
			"y": TerrainData.sample_height(x, z),
			"ch": max_ch,
			"max_ch": max_ch,
			"regrow_h": 0.0,
			"regrow_max_h": 0.0,
		})
		_next_id += 1


func _add_drift(kind: String, item: String, amt: int, x: float, z: float, landed: bool, seed_val: float) -> void:
	drift_items.append({
		"id": _next_id,
		"kind": kind,
		"item": item,
		"amt": amt,
		"x": x,
		"z": z,
		"landed": landed,
		"seed": seed_val,
	})
	_next_id += 1


func log_event(msg: String, warn: bool = false, good: bool = false) -> void:
	event_log.push_front({"msg": msg, "warn": warn, "good": good})
	if event_log.size() > 36:
		event_log.resize(36)
	if warn or good:
		set_toast(msg, warn)


func set_toast(msg: String, warn: bool = false) -> void:
	toast_message = msg
	toast_warn = warn
	toast_timer = 4.0


func unlock_handbook(hid: String) -> void:
	for h in handbook:
		if h["id"] == hid:
			h["ok"] = true
			return


const TIDE_PERIOD_H: float = 12.42
const TIDE_FIRST_LOW_H: float = 8.5


static func get_tide_phase_at(t_hours: float) -> float:
	# Semidiurnal lunar tide: lows drift ~50 min later each day; Day 1 low = 08:30.
	return ((t_hours - TIDE_FIRST_LOW_H) / TIDE_PERIOD_H) * TAU + PI


## Returns the absolute total_hours of the next low-tide trough at/after `from_h`.
static func get_next_low_tide_hours(from_h: float) -> float:
	var k: float = ceil((from_h - TIDE_FIRST_LOW_H) / TIDE_PERIOD_H)
	return TIDE_FIRST_LOW_H + k * TIDE_PERIOD_H


static func format_clock(t_hours: float) -> String:
	var h: float = fmod(t_hours, 24.0)
	return "%02d:%02d" % [int(floor(h)), int(floor(fmod(h, 1.0) * 60.0))]


func recalc_env() -> void:
	var prev_weather: String = weather
	if day == 1:
		weather = "Sunny"
	elif day == 2:
		weather = "Heatwave"
	elif day == 3:
		weather = "Rain"
	elif day == 4:
		weather = "Sunny"
	elif day == 5:
		weather = "Sunny" if cozy_mode else "StormWarning"
	elif day == 6:
		weather = "Rain" if cozy_mode else "Typhoon"
	elif day == 7:
		weather = "Sunny"
	else:
		var cycle: Array = ["Sunny", "Heatwave", "Sunny", "Rain", "StormWarning", "Typhoon"]
		var picked_w: String = cycle[(day - 8) % cycle.size()]
		weather = "Rain" if (cozy_mode and picked_w in ["Typhoon", "StormWarning"]) else picked_w

	if prev_weather == "Typhoon" and weather != "Typhoon" and end_state == "Playing":
		typhoon_survived = true
		unlock_handbook("survive_typhoon")
		log_event("强台风终于散去！你成功扛过了第 6 天风暴！", false, true)
	elif cozy_mode and day >= 7 and not typhoon_survived and end_state == "Playing":
		typhoon_survived = true
		unlock_handbook("survive_typhoon")
		log_event("温柔夏雨夜散去，群岛迎来了最宁静的晴日。", false, true)

	var phase: float = get_tide_phase_at(total_hours)
	var amp: float = 0.80 if day == 4 else (0.72 if weather == "Typhoon" else 0.65)
	var raw: float = cos(phase)
	var deriv: float = -sin(phase)
	tide_height = raw * amp
	if raw <= -0.35:
		tide_phase = "LowTide"
	elif raw >= 0.35:
		tide_phase = "HighTide"
	else:
		tide_phase = "Rising" if deriv >= 0.0 else "Falling"

	var diu: float = sin(((hour - 8.0) / 24.0) * TAU)
	match weather:
		"Sunny":
			ambient_temp = 26.0 + diu * 4.0
			wind_strength = 0.22
			rain_intensity = 0.0
		"Heatwave":
			ambient_temp = 32.0 + diu * 5.5
			wind_strength = 0.14
			rain_intensity = 0.0
		"Rain":
			ambient_temp = 21.0 + diu * 2.5
			wind_strength = 0.45 if not cozy_mode else 0.32
			rain_intensity = 0.78 if not cozy_mode else 0.52
		"StormWarning":
			ambient_temp = 23.0 + diu * 2.5
			wind_strength = 0.72
			rain_intensity = 0.35 if hour > 15.0 else 0.08
		_:
			ambient_temp = 17.5 + diu * 1.5
			wind_strength = 1.0
			rain_intensity = 1.0

	for fs in forage_spots:
		if bool(fs.get("looted", false)) and tide_height > float(fs.get("min_tide_expose", 0.25)) + 0.16 and total_hours >= float(fs.get("refill_after_h", 0.0)):
			fs["looted"] = false
			fs["refill_after_h"] = 0.0
	PitForageSystem.refresh_pits_on_high_tide(self)


func is_sandbar_exposed() -> bool:
	return tide_height < -0.38


func is_chapter_unlocked(ch_num: int) -> bool:
	return ch_num in unlocked_chapters


func is_night() -> bool:
	return hour < 6.0 or hour >= 19.0


func sun_elev_norm() -> float:
	if hour < 5.5 or hour > 19.5:
		return 0.0
	return sin(((hour - 5.5) / 14.0) * PI)


func weather_label() -> String:
	match weather:
		"Sunny":
			if day == 4:
				return "晴 · 大潮日"
			if day == 7:
				return "晴 · 灾后拾荒" if not cozy_mode else "晴 · 雨后初霁"
			return "晴朗"
		"Heatwave":
			return "烈日热浪"
		"Rain":
			return "热带夏雨 · 荧光潮" if (cozy_mode and day == 6) else "热带阵雨"
		"StormWarning":
			return "台风预警"
		_:
			return "强台风登陆"


func tide_label() -> String:
	match tide_phase:
		"LowTide":
			return "低潮 · 沙洲露出" if is_sandbar_exposed() else "退潮谷底"
		"HighTide":
			return "高潮警戒"
		"Rising":
			return "涨潮中"
		_:
			return "退潮 · 沙洲露出" if is_sandbar_exposed() else "退潮中"


func clock_str() -> String:
	var hh: int = int(floor(hour)) % 24
	var mm: int = int(floor(fmod(hour, 1.0) * 60.0))
	return "%02d:%02d" % [hh, mm]


func add_item(item_id: String, amt: int) -> void:
	if amt <= 0:
		return
	inventory[item_id] = int(inventory.get(item_id, 0)) + amt


func remove_item(item_id: String, amt: int) -> bool:
	var cur: int = int(inventory.get(item_id, 0))
	if cur < amt:
		return false
	cur -= amt
	if cur <= 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = cur
	return true


func count_item(item_id: String) -> int:
	return int(inventory.get(item_id, 0))


func has_equip(item_id: String) -> bool:
	return count_item(item_id) > 0


func count_tag(tag_name: String) -> int:
	var tot: int = 0
	for item_id in inventory.keys():
		var q: int = int(inventory[item_id])
		if q <= 0:
			continue
		var def: Dictionary = ItemDatabase.get_item(String(item_id))
		if bool(def.get("equip", false)):
			continue
		if tag_name in def.get("tags", []):
			tot += q
	return tot


func get_cozy_stamina() -> float:
	return clampf((float(vitals.get("hyd", 100.0)) + float(vitals.get("hun", 100.0))) * 0.5, 0.0, 100.0)


func spear_tier() -> int:
	if has_equip("IronHarpoon"):
		return 2
	if has_equip("StoneSpear"):
		return 1
	return 0


func resolve_reqs(exact: Array, tags: Array) -> Dictionary:
	var reserved: Dictionary = {}
	var used: Array = []
	for pair in exact:
		var item_id: String = pair[0]
		var need: int = int(pair[1])
		var avail: int = count_item(item_id) - int(reserved.get(item_id, 0))
		if avail < need:
			var item_def: Dictionary = ItemDatabase.get_item(item_id)
			return {"ok": false, "reason": "缺少 %s x%d" % [item_def.get("name", item_id), need - avail]}
		reserved[item_id] = int(reserved.get(item_id, 0)) + need
		used.append([item_id, need])

	for treq in tags:
		var tag_name: String = treq[0]
		var rem: int = int(treq[1])
		var tag_label: String = treq[2]
		var cands: Array = []
		for item_id in inventory.keys():
			var def: Dictionary = ItemDatabase.get_item(item_id)
			if def.get("equip", false):
				continue
			var item_tags: Array = def.get("tags", [])
			if tag_name in item_tags:
				cands.append(item_id)
		cands.sort_custom(func(a: String, b: String) -> bool:
			return int(ItemDatabase.get_item(a).get("pri", 99)) < int(ItemDatabase.get_item(b).get("pri", 99))
		)
		for cid in cands:
			if rem <= 0:
				break
			var avail2: int = count_item(cid) - int(reserved.get(cid, 0))
			if avail2 <= 0:
				continue
			var take: int = mini(avail2, rem)
			reserved[cid] = int(reserved.get(cid, 0)) + take
			used.append([cid, take])
			rem -= take
		if rem > 0:
			return {"ok": false, "reason": "缺少[%s]属性物品 x%d" % [tag_label, rem]}

	return {"ok": true, "used": used}


func near_lit_fire() -> bool:
	for b in buildings:
		if b["type"] == "Campfire" and b["is_lit"]:
			if player_pos.distance_to(Vector2(b["x"], b["z"])) <= 5.2:
				return true
	return false


func near_rack() -> bool:
	for b in buildings:
		if b["type"] == "DryingRack":
			if player_pos.distance_to(Vector2(b["x"], b["z"])) <= 5.0:
				return true
	return false


func near_kitchen() -> bool:
	for b in buildings:
		if b["type"] == "SeafoodKitchen":
			if player_pos.distance_to(Vector2(b["x"], b["z"])) <= 6.0:
				return true
	return false


func near_tea_source() -> bool:
	for b in buildings:
		if b["type"] in ["TeaStove", "SeafoodKitchen"]:
			if player_pos.distance_to(Vector2(b["x"], b["z"])) <= 6.0:
				return true
		elif b["type"] == "Campfire" and bool(b.get("is_lit", false)):
			if player_pos.distance_to(Vector2(b["x"], b["z"])) <= 5.2:
				return true
	return false


func has_buff(bid: String) -> bool:
	return float(active_buffs.get(bid, 0.0)) > 0.01


func get_buff_hours(bid: String) -> float:
	return maxf(0.0, float(active_buffs.get(bid, 0.0)))


const SEAFOOD_BASE_WEIGHT_KG: Dictionary = {
	"Clam": 0.4,
	"RazorClam": 0.5,
	"RawFish": 1.2,
	"BlueCrab": 0.9,
	"SeaBream": 1.8,
	"SeaUrchin": 0.6,
	"LuminousSquid": 1.5,
	"PearlOyster": 0.7,
	"GoldenTuna": 14.0,
}


func _record_seafood(item_id: String, amt: int) -> void:
	if item_id in ItemDatabase.SEAFOOD_CODEX_IDS:
		seafood_caught[item_id] = int(seafood_caught.get(item_id, 0)) + amt


func _record_seafood_catch(item_id: String, amt: int, quality: int = 0) -> Dictionary:
	_record_seafood(item_id, amt)
	if not (item_id in ItemDatabase.SEAFOOD_CODEX_IDS):
		return {"weight": 0.0, "is_record": false, "star_bonus": 0}
	var base_w: float = float(SEAFOOD_BASE_WEIGHT_KG.get(item_id, 1.0))
	var q_mult: float = 1.32 if quality >= 2 else (1.14 if quality == 1 else 1.0)
	var w_kg: float = snappedf(base_w * q_mult * _rng.randf_range(0.88, 1.38), 0.1)
	var prev_w: float = float(seafood_records.get(item_id, 0.0))
	var is_rec: bool = w_kg > prev_w
	if is_rec:
		seafood_records[item_id] = w_kg
	var star_bonus: int = 0
	if quality >= 2 and is_rec:
		var base_p: int = int(ItemDatabase.get_item(item_id).get("price", 10))
		star_bonus = maxi(2, int(round(float(base_p) * 0.15)))
		gold += star_bonus
	return {"weight": w_kg, "is_record": is_rec, "star_bonus": star_bonus}


func is_forage_spot_exposed(spot: Dictionary) -> bool:
	if bool(spot.get("looted", false)):
		return false
	return tide_height <= float(spot.get("min_tide_expose", 0.25))


func forage_spot(spot_id: int, quality: int = 0) -> Dictionary:
	for s in forage_spots:
		if int(s["id"]) != spot_id:
			continue
		if not is_forage_spot_exposed(s):
			set_toast("潮位尚高或已搜寻过，等下一轮退潮再来", true)
			return {"ok": false, "msg": "潮位尚高或已搜寻过"}
		s["looted"] = true
		s["refill_after_h"] = total_hours + 8.0
		var kind: String = String(s.get("kind", "beach_pool"))
		var sx: float = float(s["x"])
		var sz: float = float(s["z"])
		var has_rake: bool = has_equip("TideRake")
		var luck_buff: bool = has_buff("forage_luck")
		var spring_buff: bool = has_buff("hot_spring")
		var rare_boost: float = (0.16 if has_rake else 0.0) + (0.20 if luck_buff else 0.0) + (0.18 if spring_buff else 0.0)
		var amt: int = 1 + (1 if has_rake else 0) + (1 if (luck_buff and _rng.randf() < 0.5) else 0)
		var streak_gold: int = 0
		if quality >= 2:
			rare_boost += 0.28
			amt += 1
			forage_streak += 1
			if forage_streak >= 2:
				streak_gold = mini(10, forage_streak * 2)
				gold += streak_gold
		elif quality == 1:
			rare_boost += 0.12
		else:
			forage_streak = 0
		var roll: float = _rng.randf()
		var caught_id: String = "Clam"
		match kind:
			"deep_bar":
				if roll < 0.28 + rare_boost * 0.5:
					caught_id = "PearlOyster"
				elif roll < 0.65:
					caught_id = "SeaUrchin"
				else:
					caught_id = "BlueCrab"
			"coral_pool":
				if roll < 0.26 + rare_boost * 0.5:
					caught_id = "PearlOyster"
				elif roll < 0.68:
					caught_id = "SeaUrchin"
				else:
					caught_id = "RazorClam"
			"spring_pool":
				if roll < 0.30 + rare_boost * 0.5:
					caught_id = "PearlOyster"
				elif roll < 0.62:
					caught_id = "LuminousSquid"
				elif roll < 0.85:
					caught_id = "SeaUrchin"
				else:
					caught_id = "RazorClam"
			"reef_pool":
				if roll < 0.35 + rare_boost * 0.4:
					caught_id = "SeaUrchin"
				elif roll < 0.72:
					caught_id = "BlueCrab"
				else:
					caught_id = "RazorClam"
			"mist_pool":
				if roll < 0.24 + rare_boost * 0.5:
					caught_id = "PearlOyster"
				elif roll < 0.62:
					caught_id = "LuminousSquid"
				else:
					caught_id = "BlueCrab"
			_:
				if roll < 0.14 + rare_boost * 0.4:
					caught_id = "PearlOyster"
				elif roll < 0.48:
					caught_id = "BlueCrab"
				elif roll < 0.78:
					caught_id = "RazorClam"
				else:
					caught_id = "Clam"
		add_item(caught_id, amt)
		var rec: Dictionary = _record_seafood_catch(caught_id, amt, quality)
		var total_bonus_g: int = streak_gold + int(rec["star_bonus"])
		stats["harvested"] = int(stats["harvested"]) + amt
		vitals["san"] = clampf(float(vitals["san"]) + (6.0 if quality >= 2 else 4.0), 0.0, 100.0)
		var cname: String = ItemDatabase.get_item(caught_id).get("name", caught_id)
		var msg: String = "赶海大丰收：%s ×%d！" % [cname, amt]
		if quality >= 2:
			emit_fx("crit", sx, sz, caught_id, amt, "crit", forage_streak)
			if total_bonus_g > 0:
				msg = "★ 完美连击 ×%d！%s ×%d (+%d金)" % [maxi(1, forage_streak), cname, amt, total_bonus_g]
			else:
				msg = "★ 完美一铲！%s ×%d！" % [cname, amt]
		elif quality == 1:
			emit_fx("splash", sx, sz, caught_id, amt, "pickup")
			msg = "精准赶海：%s ×%d！" % [cname, amt]
		else:
			emit_fx("splash", sx, sz, caught_id, amt, "pickup")
		if bool(rec["is_record"]):
			msg += " · 新纪录 %.1fkg！" % float(rec["weight"])
		log_event(msg, false, true)
		return {"ok": true, "item": caught_id, "amt": amt, "quality": quality, "streak": forage_streak, "bonus_gold": total_bonus_g, "weight": float(rec["weight"]), "is_record": bool(rec["is_record"]), "msg": msg}
	return {"ok": false, "msg": "未找到赶海潮池"}


func fish_offshore_spot(spot_id: int, quality: int = 0) -> Dictionary:
	if not in_raft:
		set_toast("需要乘船出海才能在深水渔场撒网！", true)
		return {"ok": false, "msg": "需要乘船出海"}
	for fg in fishing_spots:
		if int(fg["id"]) != spot_id:
			continue
		if not bool(fg.get("alive", true)):
			set_toast("这片鱼群还在休养生息，稍后再来", true)
			return {"ok": false, "msg": "鱼群暂未恢复"}
		var tier: int = int(fg.get("tier", 1))
		if tier >= 3 and boat_tier < 2 and not has_equip("FishingNet"):
			set_toast("深海渔场需要「手抛渔网」或升级至 Lv.2 双帆渔船！", true)
			return {"ok": false, "msg": "需手抛渔网或双帆渔船"}
		fg["alive"] = false
		fg["respawn_h"] = 36.0 if tier >= 3 else 24.0
		var amt: int = 1 + (1 if has_equip("FishingNet") else 0) + (1 if has_buff("sail_bounty") else 0)
		var tier_rare: float = 0.30 if boat_tier >= 3 else (0.15 if boat_tier == 2 else 0.0)
		var streak_gold: int = 0
		if quality >= 2:
			tier_rare += 0.25
			amt += 1
			forage_streak += 1
			if forage_streak >= 2:
				streak_gold = mini(10, forage_streak * 2)
				gold += streak_gold
		elif quality == 1:
			tier_rare += 0.12
		else:
			forage_streak = 0
		var night_bonus: bool = is_night() or star_tide_unlocked
		var roll: float = _rng.randf()
		var caught_id: String = "SeaBream"
		if tier >= 3:
			if roll < 0.22 + tier_rare * 0.30:
				caught_id = "GoldenTuna"
			elif roll < (0.80 if night_bonus else 0.72):
				caught_id = "LuminousSquid"
			else:
				caught_id = "PearlOyster"
		elif tier == 2:
			if night_bonus and roll < 0.48 + tier_rare * 0.45:
				caught_id = "LuminousSquid"
			elif roll < 0.72 + tier_rare * 0.45:
				caught_id = "SeaUrchin"
			else:
				caught_id = "SeaBream"
		else:
			if roll < 0.56 + tier_rare * 0.35:
				caught_id = "SeaBream"
			elif roll < 0.86:
				caught_id = "RawFish"
			else:
				caught_id = "BlueCrab"
		add_item(caught_id, amt)
		var rec: Dictionary = _record_seafood_catch(caught_id, amt, quality)
		var total_bonus_g: int = streak_gold + int(rec["star_bonus"])
		stats["harvested"] = int(stats["harvested"]) + amt
		vitals["san"] = clampf(float(vitals["san"]) + (7.0 if quality >= 2 else 5.0), 0.0, 100.0)
		var fname: String = ItemDatabase.get_item(caught_id).get("name", caught_id)
		var msg: String = "满网起获：%s ×%d！" % [fname, amt]
		if quality >= 2:
			emit_fx("crit", float(fg["x"]), float(fg["z"]), caught_id, amt, "crit", forage_streak)
			if total_bonus_g > 0:
				msg = "★ 完美连击 ×%d！起获 %s ×%d (+%d金)" % [maxi(1, forage_streak), fname, amt, total_bonus_g]
			else:
				msg = "★ 完美收网！%s ×%d！" % [fname, amt]
		elif quality == 1:
			emit_fx("splash", float(fg["x"]), float(fg["z"]), caught_id, amt, "net_cast")
			msg = "精准撒网：%s ×%d！" % [fname, amt]
		else:
			emit_fx("splash", float(fg["x"]), float(fg["z"]), caught_id, amt, "net_cast")
		if bool(rec["is_record"]):
			msg += " · 新纪录 %.1fkg！" % float(rec["weight"])
		log_event(msg, false, true)
		return {"ok": true, "item": caught_id, "amt": amt, "quality": quality, "streak": forage_streak, "bonus_gold": total_bonus_g, "weight": float(rec["weight"]), "is_record": bool(rec["is_record"]), "msg": msg}
	return {"ok": false, "msg": "未找到渔场"}


func refresh_daily_market() -> void:
	merchant_last_day = day
	var pool: Array = ["RazorClam", "BlueCrab", "SeaBream", "SeaUrchin", "LuminousSquid", "PearlOyster", "GoldenTuna", "CookedFish", "GrilledCrab", "UniBowl", "SeafoodFeast", "TunaSashimi", "PearlChowder"]
	market_hot_items.clear()
	var picked: Array = []
	for _i in range(3):
		var tries: int = 0
		while tries < 24:
			tries += 1
			var cid: String = String(pool[_rng.randi() % pool.size()])
			if not (cid in picked):
				picked.append(cid)
				break
	market_hot_items = picked
	refresh_daily_orders()


func refresh_daily_orders() -> void:
	daily_orders.clear()
	daily_orders_bonus_claimed = false

	# Slot 1: Quick tidal foraging bounty (Day 1 accepts any raw seafood so first 60s feels immediately rewarding!)
	if day <= 1:
		daily_orders.append({
			"id": "ord_d1_forage", "title": "赶海鲜贝桶", "patron": "阿海大厨",
			"tag": "any_seafood", "item": "Clam", "item_label": "任意赶海海鲜",
			"qty": 2, "reward_gold": 42, "bonus_item": "Plank", "bonus_qty": 2, "done": false,
		})
	else:
		var s1_pool: Array = [
			["RazorClam", 2, "竹蛏鲜汤料", "码头阿婶", 44, "Plank", 2],
			["BlueCrab", 2, "青蟹宴订单", "海港酒馆", 56, "Rope", 2],
			["Clam", 3, "鲜贝煲底料", "阿海大厨", 40, "Stick", 4],
		]
		var s1: Array = s1_pool[day % s1_pool.size()]
		daily_orders.append({
			"id": "ord_d%d_1" % day, "title": String(s1[2]), "patron": String(s1[3]),
			"tag": "", "item": String(s1[0]), "item_label": String(ItemDatabase.get_item(String(s1[0])).get("name", s1[0])),
			"qty": int(s1[1]), "reward_gold": int(s1[4]), "bonus_item": String(s1[5]), "bonus_qty": int(s1[6]), "done": false,
		})

	# Slot 2: Gathering / Cooking progression order
	var has_kitchen: bool = count_building_type("SeafoodKitchen") > 0
	if day <= 1:
		daily_orders.append({
			"id": "ord_d1_coco", "title": "营地鲜果补给", "patron": "水手老周",
			"tag": "", "item": "Coconut", "item_label": "青椰子",
			"qty": 2, "reward_gold": 36, "bonus_item": "Rope", "bonus_qty": 2, "done": false,
		})
	elif has_kitchen or day >= 3:
		var s2_pool: Array = [
			["GrilledCrab", 1, "海风烧烤夜", "林湾旅人", 85, "Plank", 2],
			["CookedFish", 2, "码头热烤鱼", "守塔老伯", 68, "Flint", 2],
			["BerryTea", 1, "午后花茶约", "商船水手", 52, "Rope", 2],
			["UniBowl", 1, "金胆盖饭单", "远航大副", 130, "Tarp", 1],
		]
		var s2: Array = s2_pool[(day + 1) % s2_pool.size()]
		daily_orders.append({
			"id": "ord_d%d_2" % day, "title": String(s2[2]), "patron": String(s2[3]),
			"tag": "", "item": String(s2[0]), "item_label": String(ItemDatabase.get_item(String(s2[0])).get("name", s2[0])),
			"qty": int(s2[1]), "reward_gold": int(s2[4]), "bonus_item": String(s2[5]), "bonus_qty": int(s2[6]), "done": false,
		})
	else:
		daily_orders.append({
			"id": "ord_d%d_2" % day, "title": "椰林建材急单", "patron": "木匠老陈",
			"tag": "", "item": "PalmFrond", "item_label": "棕榈叶",
			"qty": 4, "reward_gold": 42, "bonus_item": "Flint", "bonus_qty": 2, "done": false,
		})

	# Slot 3: High-value offshore / outer-island bounty
	var s3_item: String = "BlueCrab"
	var s3_qty: int = 2
	var s3_title: String = "肥蟹尝鲜礼"
	var s3_gold: int = 68
	var s3_bonus: String = "Tarp"
	var s3_bqty: int = 1
	if is_sector_unlocked("west_mist") or is_sector_unlocked("north_lighthouse"):
		if day % 2 == 0:
			s3_item = "GoldenTuna"
			s3_qty = 1
			s3_title = "深海金枪特供"
			s3_gold = 165
			s3_bonus = "ScrapMetal"
			s3_bqty = 3
		else:
			s3_item = "LuminousSquid"
			s3_qty = 2
			s3_title = "星潮夜光鱿单"
			s3_gold = 145
			s3_bonus = "Plank"
			s3_bqty = 4
	elif is_sector_unlocked("east_reef") or is_sector_unlocked("south_coral"):
		if day % 2 == 0:
			s3_item = "PearlOyster"
			s3_qty = 1
			s3_title = "珠光生蚝急单"
			s3_gold = 105
			s3_bonus = "ScrapMetal"
			s3_bqty = 2
		else:
			s3_item = "SeaUrchin"
			s3_qty = 2
			s3_title = "紫金海胆宴"
			s3_gold = 110
			s3_bonus = "Plank"
			s3_bqty = 3
	elif count_building_type("Raft") > 0:
		s3_item = "SeaBream"
		s3_qty = 2
		s3_title = "近海银鲷货单"
		s3_gold = 78
		s3_bonus = "Plank"
		s3_bqty = 3
	daily_orders.append({
		"id": "ord_d%d_3" % day, "title": s3_title, "patron": "海鸥号船东",
		"tag": "", "item": s3_item, "item_label": String(ItemDatabase.get_item(s3_item).get("name", s3_item)),
		"qty": s3_qty, "reward_gold": s3_gold, "bonus_item": s3_bonus, "bonus_qty": s3_bqty, "done": false,
	})


func get_order_progress(ord: Dictionary) -> int:
	if bool(ord.get("done", false)):
		return int(ord.get("qty", 1))
	if String(ord.get("tag", "")) == "any_seafood":
		var total: int = 0
		for sid in ItemDatabase.SEAFOOD_CODEX_IDS:
			total += count_item(String(sid))
		return total
	return count_item(String(ord.get("item", "")))


func can_deliver_order(ord: Dictionary) -> bool:
	if ord.is_empty() or bool(ord.get("done", false)):
		return false
	return get_order_progress(ord) >= int(ord.get("qty", 1))


func has_deliverable_order() -> bool:
	for ord in daily_orders:
		if can_deliver_order(ord):
			return true
	return false


func get_best_active_order() -> Dictionary:
	for ord in daily_orders:
		if can_deliver_order(ord):
			return ord
	if day == 1 and seafood_caught.is_empty() and daily_orders.size() > 0 and not bool(daily_orders[0].get("done", false)):
		return daily_orders[0]
	var best: Dictionary = {}
	var best_r: float = -1.0
	for ord in daily_orders:
		if bool(ord.get("done", false)):
			continue
		var r: float = float(get_order_progress(ord)) / float(maxi(1, int(ord.get("qty", 1))))
		if r > best_r:
			best_r = r
			best = ord
	return best


func deliver_harbor_order(order_id: String) -> Dictionary:
	for ord in daily_orders:
		if String(ord.get("id", "")) != order_id:
			continue
		if bool(ord.get("done", false)):
			return {"ok": false, "msg": "该委托已完成"}
		var need: int = int(ord.get("qty", 1))
		if get_order_progress(ord) < need:
			set_toast("委托物品尚不足，再收集一些吧", true)
			return {"ok": false, "msg": "委托物品数量不足"}
		if String(ord.get("tag", "")) == "any_seafood":
			var order_ids: Array = ["Clam", "RawFish", "RazorClam", "BlueCrab", "SeaBream", "SeaUrchin", "LuminousSquid", "PearlOyster", "GoldenTuna"]
			var rem: int = need
			for sid in order_ids:
				if rem <= 0:
					break
				var have: int = count_item(String(sid))
				if have > 0:
					var take: int = mini(have, rem)
					remove_item(String(sid), take)
					rem -= take
		else:
			remove_item(String(ord["item"]), need)
		ord["done"] = true
		orders_completed += 1
		var rg: int = int(ord.get("reward_gold", 0))
		gold += rg
		var bi: String = String(ord.get("bonus_item", ""))
		var bq: int = int(ord.get("bonus_qty", 0))
		if not bi.is_empty() and bq > 0:
			add_item(bi, bq)
		vitals["san"] = clampf(float(vitals["san"]) + 8.0, 0.0, 100.0)
		var bname: String = String(ItemDatabase.get_item(bi).get("name", bi)) if not bi.is_empty() else ""
		var msg: String = "交付「%s」：+%d金%s！" % [String(ord["title"]), rg, (" +%s×%d" % [bname, bq]) if not bname.is_empty() else ""]
		emit_fx("crit", TerrainData.MERCHANT_POS.x, TerrainData.MERCHANT_POS.y, bi if not bi.is_empty() else String(ord["item"]), maxi(1, bq), "coin")
		var all_done: bool = not daily_orders.is_empty()
		for o2 in daily_orders:
			if not bool(o2.get("done", false)):
				all_done = false
				break
		if all_done and not daily_orders_bonus_claimed:
			daily_orders_bonus_claimed = true
			gold += 50
			msg += " · ★满单嘉奖+50金！"
			emit_fx("discover", player_pos.x, player_pos.y, "EchoConch", 0, "victory")
		log_event(msg, false, true)
		return {"ok": true, "gold": rg, "bonus_item": bi, "bonus_qty": bq, "all_done": all_done, "msg": msg}
	return {"ok": false, "msg": "未找到该港口委托"}


func get_sell_price(item_id: String) -> int:
	var def: Dictionary = ItemDatabase.get_item(item_id)
	var base: int = int(def.get("price", 0))
	if base <= 0:
		return 0
	var mult: float = CalendarFestivalSystem.get_season_price_mult(item_id, day)
	if item_id in market_hot_items:
		mult *= 1.5
	if bool(def.get("seafood", false)) or item_id == "SeafoodGiftBox":
		if HarborRestorationSystem.is_hall_complete(self, "seafood_market_hall"):
			mult *= 1.25
		mult *= (1.0 + FloatingBaseSystem.get_floating_sell_bonus(self))
	return int(round(float(base) * mult))


func _apply_merchant_saturation(raw_earn: int) -> int:
	if daily_merchant_day != day:
		daily_merchant_day = day
		daily_merchant_sold = 0
	# 商船每日仓位有限：首笔全价，满仓后按 45% / 20% 折价收货（真实渔市供需）
	var cap1: int = 75 + (boat_tier - 1) * 20
	var cap2: int = cap1 * 2
	var rem: int = raw_earn
	var out: float = 0.0
	var sold_so_far: int = daily_merchant_sold
	if sold_so_far < cap1 and rem > 0:
		var take1: int = mini(rem, cap1 - sold_so_far)
		out += float(take1)
		sold_so_far += take1
		rem -= take1
	if sold_so_far < cap2 and rem > 0:
		var take2: int = mini(rem, cap2 - sold_so_far)
		out += float(take2) * 0.35
		sold_so_far += take2
		rem -= take2
	if rem > 0:
		out += float(rem) * 0.12
		sold_so_far += rem
	daily_merchant_sold = sold_so_far
	return maxi(1 if raw_earn > 0 else 0, int(round(out)))


func sell_item(item_id: String, qty: int = 1) -> Dictionary:
	var have: int = count_item(item_id)
	var price: int = get_sell_price(item_id)
	if price <= 0:
		return {"ok": false, "msg": "商船不收购此物品"}
	if have <= 0:
		return {"ok": false, "msg": "背包数量不足"}
	var n: int = mini(have, maxi(1, qty))
	remove_item(item_id, n)
	var earn: int = _apply_merchant_saturation(price * n)
	gold += earn
	var iname: String = ItemDatabase.get_item(item_id).get("name", item_id)
	emit_fx("loot", player_pos.x, player_pos.y, item_id, -n, "coin")
	var msg: String = "出售 %s ×%d，入账 %d 金币！" % [iname, n, earn]
	log_event(msg, false, true)
	return {"ok": true, "gold": gold, "earned": earn, "sold": n, "msg": msg}


func sell_all_raw_seafood() -> Dictionary:
	const PROTECTED_AUCTION_KINGS: Array = [
		"GoldenDragonLobster", "WildYellowCroaker", "KingCrab", "GiantOyster", "RedGrouper",
		"BluefinTuna", "GiantAbalone", "SnowCrab", "CoralTrout", "GiantGeoduck", "SeaCucumber",
	]
	var total_earn: int = 0
	var total_cnt: int = 0
	var kept_kings: int = 0
	for iid in ItemDatabase.SEAFOOD_CODEX_IDS:
		var q: int = count_item(iid)
		if q <= 0:
			continue
		if iid in PROTECTED_AUCTION_KINGS:
			kept_kings += q
			continue
		var p: int = get_sell_price(iid)
		if p <= 0:
			continue
		remove_item(iid, q)
		total_earn += p * q
		total_cnt += q
	if total_cnt <= 0:
		if kept_kings > 0:
			var msg_k: String = "已保留 %d 件稀世海王（建议去码头竞价卖高价！）" % kept_kings
			set_toast(msg_k, false)
			return {"ok": false, "earned": 0, "sold": 0, "kept_kings": kept_kings, "msg": msg_k}
		set_toast("背包里没有可出售的新鲜海产", true)
		return {"ok": false, "earned": 0, "sold": 0, "msg": "无可出售海产"}
	var raw_total: int = total_earn
	total_earn = _apply_merchant_saturation(total_earn)
	gold += total_earn
	emit_fx("build", player_pos.x, player_pos.y, "", 0, "coin")
	var msg: String = "一键清仓 %d 份海产，赚得 %d 金币！" % [total_cnt, total_earn]
	if total_earn < raw_total:
		msg += "（今日商船近满仓，超额部分按折价收购）"
	if kept_kings > 0:
		msg += "（自动保留 %d 件海王留待码头竞价）" % kept_kings
	log_event(msg, false, true)
	return {"ok": true, "gold": gold, "earned": total_earn, "sold": total_cnt, "kept_kings": kept_kings, "msg": msg}


func buy_merchant_offer(offer_id: String) -> Dictionary:
	var offer: Dictionary = {}
	for o in ItemDatabase.MERCHANT_OFFERS:
		if String(o["id"]) == offer_id:
			offer = o
			break
	if offer.is_empty():
		return {"ok": false, "msg": "未知商品"}
	var kind: String = String(offer.get("kind", "bundle"))
	if kind == "equip" and has_equip(String(offer["item"])):
		set_toast("已拥有此装备，无需重复购买", true)
		return {"ok": false, "msg": "已拥有此装备"}
	if kind == "boat":
		var target_t: int = int(offer["tier"])
		if boat_tier >= target_t:
			set_toast("船只等级已达到或超过 Lv.%d" % target_t, true)
			return {"ok": false, "msg": "已拥有更高级渔船"}
		var lock_r: String = get_boat_lock_reason(target_t)
		if not lock_r.is_empty():
			set_toast("暂时造不了：%s" % lock_r, true)
			return {"ok": false, "msg": lock_r}
	var cost: int = int(offer.get("cost", 0))
	if gold < cost:
		var msg_g: String = "金币不足！需要 %d 金（当前 %d 金）" % [cost, gold]
		set_toast(msg_g, true)
		return {"ok": false, "msg": msg_g}
	gold -= cost
	if kind == "equip":
		add_item(String(offer["item"]), 1)
	elif kind == "boat":
		boat_tier = int(offer["tier"])
		if boat_tier >= 3:
			unlock_album_entry("diesel_boat_launch")
		if boat_tier >= 5 and not is_chapter_unlocked(15) and active_story.is_empty():
			trigger_story_chapter(15)
		elif boat_tier >= 3 and not is_chapter_unlocked(8) and active_story.is_empty():
			trigger_story_chapter(8)
	elif kind == "bundle":
		for pair in offer.get("bundle", []):
			add_item(String(pair[0]), int(pair[1]))
	emit_fx("build", player_pos.x, player_pos.y, "", 0, "coin")
	var msg: String = "购入「%s」（-%d 金）" % [String(offer["name"]), cost]
	if kind == "boat" and count_building_type("Raft") == 0:
		msg = "船只图纸已预升级至 Lv.%d！建成「远航木筏」后即刻生效（-%d 金）" % [boat_tier, cost]
		set_toast(msg, false)
	log_event(msg, false, true)
	return {"ok": true, "gold": gold, "boat_tier": boat_tier, "msg": msg}


# v5.1 十年造船节奏：第1年 Lv3 → 第2年 Lv4 → 第3年 Lv5 → 第4年 Lv6
const BOAT_OPEN_DAY: Dictionary = {2: 1, 3: 15, 4: 57, 5: 113, 6: 169}
const BOAT_REQ_HALLS: Dictionary = {4: 1, 6: 5}


func get_boat_lock_reason(target_t: int) -> String:
	if target_t > boat_tier + 1:
		return "需先升 Lv.%d" % (target_t - 1)
	var od: int = int(BOAT_OPEN_DAY.get(target_t, 1))
	if day < od:
		return "%s开放" % CalendarFestivalSystem.format_date_compact(od)
	var rh: int = int(BOAT_REQ_HALLS.get(target_t, 0))
	if rh > 0 and HarborRestorationSystem.get_completed_count(self) < rh:
		return "需复兴 %d 座殿堂（%d/%d）" % [rh, HarborRestorationSystem.get_completed_count(self), rh]
	if target_t == 5 and not HarborRestorationSystem.is_hall_complete(self, "keel_shipyard"):
		return "需复兴龙骨大船坞"
	return ""


func interact_merchant() -> Dictionary:
	pending_ui_action = "open_merchant"
	return {"ok": true, "ui": "open_merchant", "msg": "打开海鸥号商船"}


func is_sector_unlocked(sector_id: String) -> bool:
	if bool(unlocked_sectors.get(sector_id, false)):
		return true
	if sector_id == "east_reef" and day >= 4 and is_sandbar_exposed():
		return true
	return false


func unlock_sector(sector_id: String, pay_gold: bool = true) -> Dictionary:
	if not TerrainData.SEA_SECTORS.has(sector_id):
		return {"ok": false, "msg": "未知海域"}
	if bool(unlocked_sectors.get(sector_id, false)):
		return {"ok": false, "msg": "该海域已开拓"}
	var sec: Dictionary = TerrainData.SEA_SECTORS[sector_id]
	var cost: int = int(sec.get("cost", 0))
	if pay_gold and gold < cost:
		var msg_c: String = "金币不足！开拓「%s」需要 %d 金" % [String(sec["name"]), cost]
		set_toast(msg_c, true)
		return {"ok": false, "msg": msg_c}
	if pay_gold:
		gold -= cost
	unlocked_sectors[sector_id] = true
	biome_banner_text = "海域已开拓 · " + String(sec["name"])
	biome_banner_sub = String(sec.get("desc", ""))
	biome_banner_timer = 4.6
	vitals["san"] = clampf(float(vitals["san"]) + 10.0, 0.0, 100.0)
	emit_fx("discover", player_pos.x, player_pos.y, "", 0, "discover")
	var msg: String = "迷雾散去！已开拓「%s」海域！" % String(sec["name"])
	log_event(msg, false, true)
	return {"ok": true, "sector": sector_id, "gold": gold, "msg": msg}


func can_enter_position(xz: Vector2) -> Dictionary:
	var sid: String = TerrainData.get_sector_for_pos(xz.x, xz.y)
	if is_sector_unlocked(sid):
		return {"ok": true, "sector": sid}
	var sname: String = String(TerrainData.SEA_SECTORS[sid]["name"])
	var scost: int = int(TerrainData.SEA_SECTORS[sid]["cost"])
	return {"ok": false, "sector": sid, "msg": "前方海雾封锁！按 [G] 或去商船花费 %d 金开拓「%s」" % [scost, sname]}


const CREW_CAMP_SPOTS: Array = [
	Vector2(11.0, -15.5),
	Vector2(18.5, -7.5),
	Vector2(5.5, -14.5),
	Vector2(14.5, 3.0),
]


func is_on_wooden_pier(xz: Vector2) -> bool:
	for b in buildings:
		if String(b["type"]) == "WoodenPier":
			if xz.distance_to(Vector2(float(b["x"]), float(b["z"]))) <= 2.65:
				return true
	return FloatingBaseSystem.is_on_floating_deck(self, xz.x, xz.y)


func _in_world_walk_bounds(xz: Vector2) -> bool:
	return xz.x >= TerrainData.WORLD_MIN_X + 4.0 and xz.x <= TerrainData.WORLD_MAX_X - 4.0 and xz.y >= TerrainData.WORLD_MIN_Z + 4.0 and xz.y <= TerrainData.WORLD_MAX_Z - 4.0


func _in_world_sail_bounds(xz: Vector2) -> bool:
	return xz.x >= TerrainData.WORLD_MIN_X + 3.0 and xz.x <= TerrainData.WORLD_MAX_X - 3.0 and xz.y >= TerrainData.WORLD_MIN_Z + 3.0 and xz.y <= TerrainData.WORLD_MAX_Z - 3.0


func get_solid_obstacles(include_cat: bool = true) -> Array:
	var obs: Array = [
		{"pos": TerrainData.MERCHANT_POS, "r": 3.4, "kind": "merchant"},
		{"pos": TerrainData.LIGHTHOUSE_POS, "r": 1.65, "kind": "lighthouse"},
		{"pos": TerrainData.TOTEM_POS, "r": 1.05, "kind": "totem"},
		{"pos": Vector2(72.0, -0.5), "r": 2.7, "kind": "shipwreck"},
		{"pos": HarborRestorationSystem.HARBOR_SHRINE_POS, "r": 1.65, "kind": "harbor_shrine"},
	]
	for n in nodes:
		var kind: String = String(n["kind"])
		var ch: int = int(n["ch"])
		var nr: float = 0.0
		match kind:
			"PalmTree":
				nr = 0.62 if ch > 0 else 0.45
			"BambooCluster":
				nr = 0.75 if ch > 0 else 0.0
			"FlintBoulder":
				nr = 0.85 if ch > 0 else 0.0
			"ShipwreckCrate":
				nr = 0.85 if ch > 0 else 0.0
			"TideClamRock":
				nr = 0.70 if ch > 0 else 0.0
		if nr > 0.0:
			obs.append({"pos": Vector2(float(n["x"]), float(n["z"])), "r": nr, "kind": "node"})
	for b in buildings:
		var bt: String = String(b["type"])
		if bt in ["WoodenPier", "FlowerArch", "Raft", "TideFishTrap", "FloatingDeck", "DriftNetWall", "AquacultureCage", "SeafoodFactory", "DesalinationTower", "LivestreamBooth"]:
			continue
		var def: Dictionary = ItemDatabase.get_building(bt)
		var br: float = clampf(float(def.get("rad", 1.5)) * 0.58, 0.58, 1.45)
		obs.append({"pos": Vector2(float(b["x"]), float(b["z"])), "r": br, "kind": "building"})
	for ci in range(ItemDatabase.CREW_ROSTER.size()):
		var cdef: Dictionary = ItemDatabase.CREW_ROSTER[ci]
		if bool(crew_members.get(String(cdef["id"]), false)):
			var cp: Vector2 = CREW_CAMP_SPOTS[ci % CREW_CAMP_SPOTS.size()]
			obs.append({"pos": cp, "r": 0.78, "kind": "crew"})
	if is_sector_unlocked("spring_isle"):
		obs.append({"pos": TerrainData.HOT_SPRING_POS, "r": 1.65, "kind": "hot_spring"})
	for vdef in VillagerDatabase.VILLAGERS:
		var vid: String = String(vdef["id"])
		if not is_sector_unlocked(String(vdef["sector"])):
			continue
		var vs: Dictionary = villagers.get(vid, {})
		if not vs.is_empty():
			obs.append({"pos": Vector2(float(vs["x"]), float(vs["z"])), "r": 0.78, "kind": "villager"})
	if include_cat and not cat_state.is_empty():
		obs.append({"pos": Vector2(float(cat_state.get("x", 16.5)), float(cat_state.get("z", -16.0))), "r": 1.15, "kind": "cat"})
	return obs


func _check_solid_blocked(old_pos: Vector2, cand: Vector2, obs_list: Array) -> Dictionary:
	for o in obs_list:
		var op: Vector2 = o["pos"]
		var r: float = float(o["r"])
		var cd: float = cand.distance_to(op)
		if cd < r:
			var od: float = old_pos.distance_to(op)
			# Anti-stuck escape: allow stepping away from obstacle center even if currently inside
			if cd <= od + 0.0005:
				return o
	return {}


func move_player(raw_dir: Vector2, delta: float, sprinting: bool = false) -> Dictionary:
	if raw_dir.length_squared() < 0.0001 or delta <= 0.0:
		is_moving = false
		is_sprinting = false
		move_dir = Vector2.ZERO
		return {"moved": false, "dist": 0.0, "in_water": false, "blocked_fog": false, "fog_msg": ""}
	var dir: Vector2 = raw_dir.normalized()
	if absf(dir.x) > 0.05:
		facing_left = dir.x < 0.0
	if not in_raft and dir.y > 0.62 and absf(dir.y) > absf(dir.x) * 1.15:
		facing_dir = "up"
	else:
		facing_dir = "side"
	var old_pos: Vector2 = player_pos
	var h_now: float = TerrainData.sample_height(old_pos.x, old_pos.y)
	var grad: Vector2 = TerrainData.sample_height_grad(old_pos.x, old_pos.y)
	var gn: Vector2 = grad.normalized() if grad.length() > 0.001 else Vector2.ZERO
	var tang: Vector2 = Vector2(-gn.y, gn.x) if gn != Vector2.ZERO else Vector2.ZERO

	if in_raft:
		var base_sail: float = FloatingBaseSystem.get_boat_speed(boat_tier)
		var sail_spd: float = base_sail * (1.20 if has_buff("sail_bounty") else 1.0) * (1.25 if has_equip("SeaCharm") else 1.0) * (0.65 if weather == "Typhoon" else 1.0)
		var step_r: float = sail_spd * delta
		var max_sail_h: float = tide_height + 0.35
		var cands_r: Array = [old_pos + dir * step_r]
		if tang != Vector2.ZERO:
			var td_r: float = dir.dot(tang)
			if absf(td_r) > 0.08:
				var s_sign_r: float = signf(td_r)
				cands_r.append(old_pos + (tang * s_sign_r - gn * 0.16).normalized() * step_r * 0.88)
				cands_r.append(old_pos + (tang * s_sign_r - gn * 0.38).normalized() * step_r * 0.72)
		if absf(dir.x) > 0.05:
			cands_r.append(old_pos + Vector2(dir.x * step_r * 0.85, 0.0))
		if absf(dir.y) > 0.05:
			cands_r.append(old_pos + Vector2(0.0, dir.y * step_r * 0.85))
		cands_r.append(old_pos + dir * step_r * 0.4)
		var fog_hit_r: String = ""
		for cr in cands_r:
			if not _in_world_sail_bounds(cr):
				continue
			var fog_c: Dictionary = can_enter_position(cr)
			if not bool(fog_c.get("ok", true)):
				if fog_hit_r.is_empty():
					fog_hit_r = String(fog_c.get("msg", ""))
				continue
			var ok_s: bool = TerrainData.is_sailable(cr.x, cr.y, tide_height) or (h_now > max_sail_h and TerrainData.sample_height(cr.x, cr.y) < h_now - 0.0005)
			if ok_s and cr.distance_to(old_pos) > 0.0005:
				var md_r: float = cr.distance_to(old_pos)
				player_pos = cr
				is_moving = true
				is_sprinting = sprinting
				move_dir = (cr - old_pos).normalized()
				return {"moved": true, "dist": md_r, "in_water": true, "blocked_fog": false, "fog_msg": ""}
		is_moving = false
		is_sprinting = false
		move_dir = Vector2.ZERO
		return {"moved": false, "dist": 0.0, "in_water": true, "blocked_fog": not fog_hit_r.is_empty(), "fog_msg": fog_hit_r}

	var in_w: bool = (not is_on_wooden_pier(old_pos)) and (h_now < tide_height - 0.06)
	var spd: float = 7.4 * (1.45 if sprinting else 1.0) * (1.20 if has_buff("hot_spring") else 1.0) * (0.62 if in_w else 1.0)
	var step_w: float = spd * delta
	var min_walk_h: float = tide_height - 0.44
	var obs_list: Array = get_solid_obstacles(true)
	var cands_w: Array = [old_pos + dir * step_w]
	# Prepend circular tangent slide candidates around any nearby struck solid obstacle
	var direct_hit: Dictionary = _check_solid_blocked(old_pos, cands_w[0], obs_list)
	if not direct_hit.is_empty():
		var hp: Vector2 = direct_hit["pos"]
		var h_out: Vector2 = old_pos - hp
		if h_out.length_squared() > 0.0001:
			var out_n: Vector2 = h_out.normalized()
			var o_tan: Vector2 = Vector2(-out_n.y, out_n.x)
			var otd: float = dir.dot(o_tan)
			if absf(otd) > 0.08:
				var os: float = signf(otd)
				cands_w.insert(1, old_pos + (o_tan * os + out_n * 0.42).normalized() * step_w * 0.78)
				cands_w.insert(1, old_pos + (o_tan * os + out_n * 0.16).normalized() * step_w * 0.90)
			else:
				cands_w.insert(1, old_pos - o_tan * step_w * 0.78)
				cands_w.insert(1, old_pos + o_tan * step_w * 0.78)
	if tang != Vector2.ZERO:
		var td_w: float = dir.dot(tang)
		if absf(td_w) > 0.08:
			var s_sign_w: float = signf(td_w)
			cands_w.append(old_pos + (tang * s_sign_w + gn * 0.14).normalized() * step_w * 0.88)
			cands_w.append(old_pos + (tang * s_sign_w + gn * 0.35).normalized() * step_w * 0.72)
	if absf(dir.x) > 0.05:
		cands_w.append(old_pos + Vector2(dir.x * step_w * 0.85, 0.0))
	if absf(dir.y) > 0.05:
		cands_w.append(old_pos + Vector2(0.0, dir.y * step_w * 0.85))
	cands_w.append(old_pos + dir * step_w * 0.4)
	var fog_hit_w: String = ""
	for cw in cands_w:
		if not _in_world_walk_bounds(cw):
			continue
		if not _check_solid_blocked(old_pos, cw, obs_list).is_empty():
			continue
		var fog_cw: Dictionary = can_enter_position(cw)
		if not bool(fog_cw.get("ok", true)):
			if fog_hit_w.is_empty():
				fog_hit_w = String(fog_cw.get("msg", ""))
			continue
		var ok_w: bool = TerrainData.is_walkable(cw.x, cw.y, tide_height) or is_on_wooden_pier(cw) or (h_now < min_walk_h and TerrainData.sample_height(cw.x, cw.y) > h_now + 0.0005)
		if ok_w and cw.distance_to(old_pos) > 0.0005:
			var md_w: float = cw.distance_to(old_pos)
			player_pos = cw
			walk_dist += md_w
			is_moving = true
			is_sprinting = sprinting
			move_dir = (cw - old_pos).normalized()
			return {"moved": true, "dist": md_w, "in_water": in_w, "blocked_fog": false, "fog_msg": ""}
	is_moving = false
	is_sprinting = false
	move_dir = Vector2.ZERO
	return {"moved": false, "dist": 0.0, "in_water": in_w, "blocked_fog": not fog_hit_w.is_empty(), "fog_msg": fog_hit_w}


func is_on_foot_accessible(p: Vector2) -> bool:
	for o in get_solid_obstacles(true):
		if p.distance_to(o["pos"]) < float(o["r"]):
			return false
	return (TerrainData.is_walkable(p.x, p.y, tide_height) or is_on_wooden_pier(p)) and bool(can_enter_position(p).get("ok", true))


func find_walkable_approach(target_xz: Vector2) -> Vector2:
	if is_on_foot_accessible(target_xz):
		return target_xz
	for i in range(1, 13):
		var t: float = float(i) / 12.0
		var cand: Vector2 = target_xz.lerp(player_pos, t)
		if is_on_foot_accessible(cand):
			return cand
	for rad in [1.6, 2.4, 3.2, 4.0, 4.8]:
		var best_p: Vector2 = Vector2.INF
		var best_d: float = 99999.0
		for k in range(16):
			var a: float = float(k) * (TAU / 16.0)
			var p: Vector2 = target_xz + Vector2(cos(a), sin(a)) * float(rad)
			if is_on_foot_accessible(p):
				var dd: float = p.distance_to(player_pos)
				if dd < best_d:
					best_d = dd
					best_p = p
		if best_p != Vector2.INF:
			return best_p
	return Vector2.INF


func find_nearby_dock_pos(pos: Vector2) -> Vector2:
	var shore: Vector2 = TerrainData.find_nearby_shore(pos, tide_height, 5.8)
	if shore != Vector2.INF:
		return shore
	var best_p: Vector2 = Vector2.INF
	var best_d: float = 5.8
	for b in buildings:
		if String(b["type"]) == "WoodenPier":
			var bp: Vector2 = Vector2(float(b["x"]), float(b["z"]))
			var d: float = pos.distance_to(bp)
			if d < best_d:
				best_d = d
				best_p = bp
	return best_p


func near_watch_tower() -> bool:
	for b in buildings:
		if String(b["type"]) == "WatchTower":
			if player_pos.distance_to(Vector2(float(b["x"]), float(b["z"]))) <= 14.0:
				return true
	return false


func count_building_type(btype: String) -> int:
	var cnt: int = 0
	for b in buildings:
		if String(b["type"]) == btype:
			cnt += 1
	return cnt


func has_building(btype: String) -> bool:
	return count_building_type(btype) > 0


func get_codex_count() -> int:
	var cnt: int = 0
	for sid in ItemDatabase.SEAFOOD_CODEX_IDS:
		if int(seafood_caught.get(String(sid), 0)) > 0:
			cnt += 1
	return cnt


func get_fleet_power() -> int:
	var pwr: int = 10 + FloatingBaseSystem.get_boat_power(boat_tier) + count_building_type("WatchTower") * 12 + count_building_type("CargoWarehouse") * 10 + count_building_type("ArchipelagoMonument") * 25 + (15 if barton_blessing else 0)
	for c in ItemDatabase.CREW_ROSTER:
		if bool(crew_members.get(String(c["id"]), false)):
			pwr += int(c.get("power", 0))
	return pwr


func get_harbor_prosperity() -> Dictionary:
	var score: int = buildings.size() * 6 + crew_members.size() * 14 + outposts.size() * 18 + seafood_caught.size() * 4 + completed_expeditions * 8 + (8 if bool(crew_members.get("carpenter_mu", false)) else 0)
	var stars: int = 1
	var title: String = "荒岛初营"
	if score >= 130 or (outposts.size() >= 4 and count_building_type("ArchipelagoMonument") >= 1):
		stars = 5
		title = "群岛港主"
	elif score >= 90:
		stars = 4
		title = "珊瑚商埠"
	elif score >= 55:
		stars = 3
		title = "繁华渔港"
	elif score >= 25:
		stars = 2
		title = "渔村码头"
	return {"score": score, "stars": stars, "title": title}


func has_patrol_boat() -> bool:
	return crew_members.size() >= 2 or outposts.size() >= 1


func get_patrol_boat_pos() -> Vector2:
	if not has_patrol_boat():
		return Vector2.INF
	return Vector2(cos(patrol_angle) * 46.5, sin(patrol_angle) * 42.5)


func near_harbor_decor_bonus() -> float:
	var bonus: float = 0.0
	for b in buildings:
		var bt: String = String(b["type"])
		if bt == "HarborLantern" and player_pos.distance_to(Vector2(float(b["x"]), float(b["z"]))) <= 8.5:
			bonus = maxf(bonus, 1.2)
		elif bt == "FlowerArch" and player_pos.distance_to(Vector2(float(b["x"]), float(b["z"]))) <= 9.5:
			bonus = maxf(bonus, 1.6)
		elif bt == "ArchipelagoMonument" and player_pos.distance_to(Vector2(float(b["x"]), float(b["z"]))) <= 12.0:
			bonus = maxf(bonus, 2.2)
	return bonus


func is_expedition_ready() -> bool:
	if active_expedition.is_empty():
		return false
	return bool(active_expedition.get("ready", false)) or total_hours >= float(active_expedition.get("end_h", 999999.0))


func start_expedition(exp_id: String) -> Dictionary:
	if not active_expedition.is_empty():
		var msg_busy: String = "舰队正在执行「%s」，请待归航后再派遣！" % String(active_expedition.get("name", "远征"))
		set_toast(msg_busy, true)
		return {"ok": false, "msg": msg_busy}
	if crew_members.is_empty():
		var msg_c: String = "请先招募至少 1 名船员，再派遣远洋舰队！"
		set_toast(msg_c, true)
		return {"ok": false, "msg": msg_c}
	var edef: Dictionary = {}
	for e in ItemDatabase.EXPEDITIONS:
		if String(e["id"]) == exp_id:
			edef = e
			break
	if edef.is_empty():
		return {"ok": false, "msg": "未知远征任务"}
	var req_p: int = int(edef.get("req_power", 20))
	var cur_p: int = get_fleet_power()
	if cur_p < req_p:
		var msg_p: String = "舰队战力不足！需要 %d（当前 %d）" % [req_p, cur_p]
		set_toast(msg_p, true)
		return {"ok": false, "msg": msg_p}
	var fee: int = int(edef.get("cost_gold", 0))
	if gold < fee:
		var msg_f: String = "金币不足！派遣「%s」需补给费 %d 金" % [String(edef["name"]), fee]
		set_toast(msg_f, true)
		return {"ok": false, "msg": msg_f}
	if fee > 0:
		gold -= fee
	var dur_h: float = float(edef.get("duration_h", 3.0))
	active_expedition = {
		"id": exp_id,
		"name": String(edef["name"]),
		"sprite": String(edef.get("sprite", "patrol_sloop")),
		"start_h": total_hours,
		"end_h": total_hours + dur_h,
		"duration_h": dur_h,
		"reward_gold": int(edef.get("reward_gold", 45)),
		"rewards": edef.get("rewards", []).duplicate(true),
		"ready": false,
	}
	emit_fx("splash", player_pos.x, player_pos.y, "", 0, "oar")
	var msg: String = "舰队扬帆启航！「%s」预计 %.1f 小时后满载归来！" % [String(edef["name"]), dur_h]
	log_event(msg, false, true)
	return {"ok": true, "expedition": active_expedition, "msg": msg}


func claim_expedition() -> Dictionary:
	if active_expedition.is_empty():
		return {"ok": false, "msg": "当前没有进行中的舰队远征"}
	if not is_expedition_ready():
		var rem: float = maxf(0.1, float(active_expedition.get("end_h", total_hours)) - total_hours)
		var msg_w: String = "舰队仍在海上航行，预计还需 %.1f 小时归港" % rem
		set_toast(msg_w, true)
		return {"ok": false, "msg": msg_w}
	var ename: String = String(active_expedition.get("name", "舰队远征"))
	var got_g: int = int(active_expedition.get("reward_gold", 0))
	gold += got_g
	var got_items: Array = active_expedition.get("rewards", []).duplicate(true)
	for pair in got_items:
		var iid: String = String(pair[0])
		var q: int = int(pair[1])
		add_item(iid, q)
		if ItemDatabase.get_item(iid).get("seafood", false):
			_record_seafood(iid, q)
	active_expedition = {}
	completed_expeditions += 1
	vitals["san"] = clampf(float(vitals["san"]) + 10.0, 0.0, 100.0)
	emit_fx("discover", player_pos.x, player_pos.y, "", 0, "coin")
	var msg: String = "远征凯旋！「%s」入账 +%d 金及 %d 类珍稀海产！" % [ename, got_g, got_items.size()]
	log_event(msg, false, true)
	return {"ok": true, "gold": got_g, "rewards": got_items, "msg": msg}


func celebrate_harbor_lord() -> Dictionary:
	if outposts.size() < 4:
		var msg_o: String = "需先收复全部 4 座外岛据点（当前 %d/4）方可加冕群岛港主！" % outposts.size()
		set_toast(msg_o, true)
		return {"ok": false, "msg": msg_o}
	if count_building_type("ArchipelagoMonument") <= 0:
		var msg_m: String = "请先在渔港营地建成「群岛港主灯碑」！"
		set_toast(msg_m, true)
		return {"ok": false, "msg": msg_m}
	end_state = "HarborLordVictory"
	biome_banner_text = "渔港盛世 · 群岛港主"
	biome_banner_sub = "四岛据点归心 · 舰队扬帆蔚蓝群岛"
	biome_banner_timer = 5.5
	vitals["san"] = 100.0
	emit_fx("discover", player_pos.x, player_pos.y, "", 0, "victory")
	log_event("礼炮与海风齐鸣！你正式加冕为「群岛港主」，成就海上渔港盛世！", false, true)
	return {"ok": true, "ending": "HarborLordVictory", "msg": "渔港盛世 · 群岛港主结局达成！"}


func open_fleet_ui() -> Dictionary:
	pending_ui_action = "open_fleet"
	return {"ok": true, "ui": "open_fleet", "msg": "打开舰队与群岛据点"}


func recruit_crew(crew_id: String) -> Dictionary:
	var entry: Dictionary = {}
	for c in ItemDatabase.CREW_ROSTER:
		if String(c["id"]) == crew_id:
			entry = c
			break
	if entry.is_empty():
		return {"ok": false, "msg": "未知船员"}
	if bool(crew_members.get(crew_id, false)):
		set_toast("该船员已加入你的渔港舰队！", true)
		return {"ok": false, "msg": "已招募此船员"}
	if crew_members.size() >= 1 and count_building_type("CrewBarracks") <= 0:
		var msg_b: String = "招募第 2 位以上船员需要先在营地建造「水手营帐酒馆」！"
		set_toast(msg_b, true)
		return {"ok": false, "msg": msg_b}
	var cost: int = int(entry.get("cost", 0))
	if gold < cost:
		var msg_g: String = "金币不足！招募「%s」需要 %d 金（当前 %d 金）" % [String(entry["name"]), cost, gold]
		set_toast(msg_g, true)
		return {"ok": false, "msg": msg_g}
	gold -= cost
	crew_members[crew_id] = true
	vitals["san"] = clampf(float(vitals["san"]) + 8.0, 0.0, 100.0)
	emit_fx("build", player_pos.x, player_pos.y, "", 0, "coin")
	var msg: String = "招募「%s」加入渔港！舰队战力提升至 %d" % [String(entry["name"]), get_fleet_power()]
	log_event(msg, false, true)
	return {"ok": true, "gold": gold, "power": get_fleet_power(), "msg": msg}


func interact_outpost(outpost_id: String) -> Dictionary:
	if not bool(outposts.get(outpost_id, false)):
		var res: Dictionary = conquer_outpost(outpost_id)
		if not bool(res.get("ok", false)):
			pending_ui_action = "open_fleet"
		return res
	if harbor_tribute_gold > 0 or not harbor_tribute_items.is_empty():
		return collect_harbor_tribute()
	vitals["san"] = clampf(float(vitals["san"]) + 6.0, 0.0, 100.0)
	emit_fx("heart", player_pos.x, player_pos.y, "据点平安繁盛~", 1, "chime")
	return {"ok": true, "msg": "巡视已收复据点，海风和煦，心情 +6！"}


func interact_crew_npc(crew_id: String) -> Dictionary:
	if is_expedition_ready():
		return claim_expedition()
	if harbor_tribute_gold > 0 or not harbor_tribute_items.is_empty():
		return collect_harbor_tribute()
	var cname: String = crew_id
	for c in ItemDatabase.CREW_ROSTER:
		if String(c["id"]) == crew_id:
			cname = String(c["name"])
			break
	emit_fx("heart", player_pos.x, player_pos.y, "船长好！随时待命", 1, "pickup")
	pending_ui_action = "open_fleet"
	return {"ok": true, "ui": "open_fleet", "msg": "与「%s」交谈" % cname}


func conquer_outpost(outpost_id: String) -> Dictionary:
	var op: Dictionary = {}
	for o in ItemDatabase.OUTPOSTS:
		if String(o["id"]) == outpost_id:
			op = o
			break
	if op.is_empty():
		return {"ok": false, "msg": "未知据点"}
	if bool(outposts.get(outpost_id, false)):
		return {"ok": false, "msg": "该据点已在你麾下"}
	var sec_id: String = String(op.get("sector", ""))
	if not is_sector_unlocked(sec_id):
		var sname: String = String(TerrainData.SEA_SECTORS.get(sec_id, {}).get("name", sec_id))
		var msg_s: String = "请先在海图 [G] 开拓「%s」海域！" % sname
		set_toast(msg_s, true)
		return {"ok": false, "msg": msg_s}
	var req_p: int = int(op.get("req_power", 20))
	var cur_p: int = get_fleet_power()
	if cur_p < req_p:
		var msg_p: String = "舰队战力不足！需要 %d（当前 %d），招募船员或建瞭望塔提升战力" % [req_p, cur_p]
		set_toast(msg_p, true)
		return {"ok": false, "msg": msg_p}
	outposts[outpost_id] = true
	var bonus_g: int = int(op.get("tribute_gold", 25))
	var bonus_item: String = String(op.get("tribute_item", "Clam"))
	var bonus_qty: int = int(op.get("tribute_qty", 1))
	gold += bonus_g
	add_item(bonus_item, bonus_qty)
	if ItemDatabase.get_item(bonus_item).get("seafood", false):
		_record_seafood(bonus_item, bonus_qty)
	biome_banner_text = "据点收复 · " + String(op["name"])
	biome_banner_sub = "每日进贡 +%d 金 · %s×%d" % [bonus_g, String(ItemDatabase.get_item(bonus_item).get("name", bonus_item)), bonus_qty]
	biome_banner_timer = 5.0
	vitals["san"] = clampf(float(vitals["san"]) + 15.0, 0.0, 100.0)
	emit_fx("discover", float(op["x"]), float(op["z"]), "", 0, "victory")
	var msg: String = "大捷！收复「%s」，即刻入账 %d 金！" % [String(op["name"]), bonus_g]
	log_event(msg, false, true)
	return {"ok": true, "gold": gold, "outpost": outpost_id, "msg": msg}


func generate_daily_tribute() -> Dictionary:
	last_tribute_day = day
	var add_g: int = mini(3, count_building_type("FishMarketStall")) * 25
	add_g += mini(2, count_building_type("LivestreamBooth")) * 45
	var add_items: Dictionary = {}
	for c in ItemDatabase.CREW_ROSTER:
		if bool(crew_members.get(String(c["id"]), false)):
			add_g += int(c.get("daily_gold", 0))
			var di: String = String(c.get("daily_item", ""))
			var dq: int = int(c.get("daily_qty", 0))
			if not di.is_empty() and dq > 0:
				add_items[di] = int(add_items.get(di, 0)) + dq
	for op in ItemDatabase.OUTPOSTS:
		if bool(outposts.get(String(op["id"]), false)):
			add_g += int(op.get("tribute_gold", 0))
			var ti: String = String(op.get("tribute_item", ""))
			var tq: int = int(op.get("tribute_qty", 0))
			if not ti.is_empty() and tq > 0:
				add_items[ti] = int(add_items.get(ti, 0)) + tq
	var wh_cnt: int = mini(2, count_building_type("CargoWarehouse"))
	if wh_cnt > 0 and add_g > 0:
		add_g = int(round(float(add_g) * (1.0 + 0.35 * float(wh_cnt))))
	if HarborRestorationSystem.is_hall_complete(self, "village_teahouse") and add_g > 0:
		add_g *= 2
	if bool(crew_members.get("carpenter_mu", false)):
		for b in buildings:
			b["dur"] = minf(float(b["max_dur"]), float(b["dur"]) + 25.0)
	if add_g > 0 or not add_items.is_empty():
		harbor_tribute_gold += add_g
		for k in add_items.keys():
			harbor_tribute_items[k] = int(harbor_tribute_items.get(k, 0)) + int(add_items[k])
		log_event("清晨渔港与据点运来新一批收益（待收 +%d 金），按 [L] 或去海鲜小铺领取！" % add_g, false, true)
	return {"gold": add_g, "items": add_items}


func collect_harbor_tribute() -> Dictionary:
	if harbor_tribute_gold <= 0 and harbor_tribute_items.is_empty():
		set_toast("暂无待领取的港口与据点收益", true)
		return {"ok": false, "gold": 0, "msg": "暂无待领收益"}
	var got_g: int = harbor_tribute_gold
	var got_items: Dictionary = harbor_tribute_items.duplicate(true)
	gold += got_g
	for k in got_items.keys():
		var q: int = int(got_items[k])
		if q > 0:
			add_item(String(k), q)
			if ItemDatabase.get_item(String(k)).get("seafood", false):
				_record_seafood(String(k), q)
	harbor_tribute_gold = 0
	harbor_tribute_items.clear()
	emit_fx("build", player_pos.x, player_pos.y, "", 0, "coin")
	var msg: String = "收取港口与据点收益：+%d 金及 %d 类物资！" % [got_g, got_items.size()]
	log_event(msg, false, true)
	return {"ok": true, "gold": got_g, "items": got_items, "msg": msg}


func near_wind_chime() -> bool:
	for b in buildings:
		if b["type"] == "WindChime":
			if player_pos.distance_to(Vector2(b["x"], b["z"])) <= 10.0:
				return true
	return false


func best_shelter_factor() -> float:
	var best: float = 0.0
	for b in buildings:
		var def: Dictionary = ItemDatabase.get_building(b["type"])
		var sf: float = float(def.get("shelter", 0.0))
		if sf > best and float(b["dur"]) > 5.0:
			if player_pos.distance_to(Vector2(b["x"], b["z"])) <= 5.5:
				best = sf
	return best


func can_place_building(btype: String, pos: Vector2) -> Dictionary:
	var def: Dictionary = ItemDatabase.get_building(btype)
	var h: float = TerrainData.sample_height(pos.x, pos.y)
	var flood_warn: bool = bool(def.get("flood_sens", false)) and h < HIGH_TIDE_FLOOD_LINE
	if not bool(can_enter_position(pos).get("ok", true)):
		return {"ok": false, "warn": flood_warn, "reason": "前方海雾封锁，请先在海图 [G] 开拓该海域！"}
	if btype == "ArchipelagoMonument" and outposts.size() < 4:
		return {"ok": false, "warn": flood_warn, "reason": "需先收复全部 4 座外岛据点（当前 %d/4）" % outposts.size()}
	if def.get("water_only", false):
		if not FloatingBaseSystem.is_valid_shallow_sea(pos.x, pos.y):
			return {"ok": false, "warn": false, "reason": "「%s」必须建造在近岸浅海水面(-2.15m ~ -0.04m)" % String(def["name"])}
	elif def.get("intertidal", false):
		if h < float(def["min_y"]) or h > float(def["max_y"]):
			return {"ok": false, "warn": flood_warn, "reason": "「%s」必须放置在浅海潮间带(%.2fm ~ %.2fm)" % [String(def["name"]), float(def["min_y"]), float(def["max_y"])]}
	elif def.get("highland", false):
		if h < float(def["min_y"]):
			return {"ok": false, "warn": flood_warn, "reason": "求救烽火台必须建在西北火山岩高地(海拔 ≥ 3.0m)"}
	else:
		if h < float(def["min_y"]):
			return {"ok": false, "warn": flood_warn, "reason": "此处位于深水区，无法建造"}

	for b in buildings:
		var other_rad: float = float(ItemDatabase.get_building(b["type"])["rad"])
		if pos.distance_to(Vector2(b["x"], b["z"])) < (float(def["rad"]) + other_rad) * 0.72:
			return {"ok": false, "warn": flood_warn, "reason": "与已有建筑距离过近"}

	var req: Dictionary = resolve_reqs(def["costs"], def["tags"])
	if not req["ok"]:
		return {"ok": false, "warn": flood_warn, "reason": req["reason"]}
	return {"ok": true, "warn": flood_warn, "used": req["used"]}


func try_place_building(btype: String, pos: Vector2) -> Dictionary:
	var res: Dictionary = can_place_building(btype, pos)
	if not res["ok"]:
		set_toast(res["reason"], true)
		return {"ok": false, "msg": res["reason"]}
	for pair in res["used"]:
		remove_item(pair[0], int(pair[1]))
	var def: Dictionary = ItemDatabase.get_building(btype)
	var b: Dictionary = {
		"id": _next_id,
		"type": btype,
		"x": pos.x,
		"z": pos.y,
		"y": TerrainData.sample_height(pos.x, pos.y),
		"dur": float(def["max_dur"]),
		"max_dur": float(def["max_dur"]),
		"is_lit": btype == "Campfire" or btype == "TeaStove",
		"fuel": 240.0 if btype == "Campfire" else 0.0,
		"water": 0.0,
		"fish": 0,
		"cd_until": 0.0,
		"net_stock": 0,
		"net_prog": 0.0,
		"cage_item": "",
		"cage_prog": 0.0,
		"proc_ready": 0,
		"proc_prog": 0.0,
	}
	_next_id += 1
	buildings.append(b)
	stats["built"] = int(stats["built"]) + 1
	if FloatingBaseSystem.is_floating_building(btype):
		unlock_album_entry("floating_base_born")
		if FloatingBaseSystem.count_floating_buildings(self) == 1 and not is_chapter_unlocked(6) and active_story.is_empty():
			trigger_story_chapter(6)
		elif btype == "LivestreamBooth" and not is_chapter_unlocked(7) and active_story.is_empty():
			trigger_story_chapter(7)
	elif btype == "Campfire":
		unlock_handbook("build_campfire")
	elif btype == "LeanToShelter" or btype == "TimberHut":
		unlock_handbook("build_shelter")
	elif btype == "WaterStill":
		unlock_handbook("build_water")
	elif btype == "TideFishTrap":
		unlock_handbook("build_trap")
	elif btype == "Raft":
		unlock_handbook("build_raft")
	elif btype in ["Hammock", "WindChime", "TeaStove"]:
		unlock_handbook("cozy_camp")
	var msg: String = "建成「%s」%s" % [def["name"], "（低于高潮线！）" if res["warn"] else ""]
	emit_fx("chime" if btype == "WindChime" else "build", pos.x, pos.y, "", 0, "chime" if btype == "WindChime" else "build")
	log_event(msg, res["warn"], not res["warn"])
	return {"ok": true, "msg": msg, "building": b}


func find_building_at(xz: Vector2, max_dist: float = 2.8) -> Dictionary:
	var best: Dictionary = {}
	var best_d: float = max_dist
	for b in buildings:
		var d: float = xz.distance_to(Vector2(float(b["x"]), float(b["z"])))
		if d <= best_d:
			best_d = d
			best = b
	return best


func demolish_building(bid: int) -> Dictionary:
	if in_raft and bid == raft_id:
		var msg_s: String = "请先靠岸下船，再拆除当前航行中的船只！"
		set_toast(msg_s, true)
		return {"ok": false, "msg": msg_s}
	var idx: int = -1
	for i in range(buildings.size()):
		if int(buildings[i]["id"]) == bid:
			idx = i
			break
	if idx < 0:
		return {"ok": false, "msg": "未找到目标建筑"}
	var b: Dictionary = buildings[idx]
	var btype: String = String(b["type"])
	var def: Dictionary = ItemDatabase.get_building(btype)
	var bx: float = float(b["x"])
	var bz: float = float(b["z"])
	var refunded: Array = []
	for pair in def.get("costs", []):
		var iid: String = String(pair[0])
		var need_c: int = int(pair[1])
		var q: int = 1 if need_c == 1 else int(floor(float(need_c) * 0.75))
		if q > 0:
			add_item(iid, q)
			refunded.append([iid, q])
	for treq in def.get("tags", []):
		var tag_s: String = String(treq[0])
		var need_t: int = int(treq[1])
		var q_t: int = 1 if need_t == 1 else int(floor(float(need_t) * 0.75))
		var map_id: String = "Stick" if tag_s == "Pole" else ("Rope" if tag_s == "Rope" else ("Flint" if tag_s == "Sharp" else "PalmFrond"))
		if q_t > 0:
			add_item(map_id, q_t)
			refunded.append([map_id, q_t])
	buildings.remove_at(idx)
	if bid == raft_id:
		raft_id = -1
	emit_fx("chop", bx, bz, "", 0, "build")
	var msg: String = "已拆除「%s」，返还 75%% 建造材料" % String(def.get("name", btype))
	log_event(msg, false, true)
	return {"ok": true, "type": btype, "refunded": refunded, "msg": msg}


func recall_raft_to_harbor() -> Dictionary:
	if in_raft:
		var msg_in: String = "你当前已在船上，无需召回！"
		set_toast(msg_in, true)
		return {"ok": false, "msg": msg_in}
	var raft_b: Dictionary = {}
	for b in buildings:
		if String(b["type"]) == "Raft":
			raft_b = b
			break
	if raft_b.is_empty():
		var msg_no: String = "尚未建造「远航木筏」，请先在建造菜单 [B] 建造"
		set_toast(msg_no, true)
		return {"ok": false, "msg": msg_no}
	var target: Vector2 = Vector2(32.0, -24.8)
	for b in buildings:
		if String(b["type"]) == "WoodenPier":
			var pp: Vector2 = Vector2(float(b["x"]), float(b["z"]))
			if pp.length() < 46.0:
				var cand: Vector2 = pp + Vector2(3.2, -1.8)
				if TerrainData.is_sailable(cand.x, cand.y, tide_height):
					target = cand
					break
	raft_b["x"] = target.x
	raft_b["z"] = target.y
	raft_b["y"] = TerrainData.sample_height(target.x, target.y)
	emit_fx("splash", target.x, target.y, "", 0, "oar")
	var msg: String = "已将渔船召回主岛港湾停泊！"
	log_event(msg, false, true)
	return {"ok": true, "pos": target, "msg": msg}


func craft_recipe(rid: String) -> Dictionary:
	var r: Dictionary = ItemDatabase.get_recipe(rid)
	if r.is_empty():
		return {"ok": false, "msg": "未知配方"}
	var out_def: Dictionary = ItemDatabase.get_item(String(r["out"]))
	if bool(out_def.get("equip", false)) and has_equip(String(r["out"])):
		var msg_dup: String = "已拥有「%s」，无需重复制作" % String(out_def.get("name", r["out"]))
		set_toast(msg_dup, true)
		return {"ok": false, "msg": msg_dup}
	if r.get("need_fire", false) and not near_lit_fire():
		set_toast("需要靠近燃烧中的篝火", true)
		return {"ok": false, "msg": "需要靠近燃烧中的篝火"}
	if r.get("need_rack", false) and not near_rack():
		set_toast("需要靠近海风晾晒架", true)
		return {"ok": false, "msg": "需要靠近海风晾晒架"}
	if r.get("need_tea", false) and not near_tea_source():
		set_toast("需要靠近煮茶灶/料理台或燃烧篝火", true)
		return {"ok": false, "msg": "需要靠近煮茶灶或燃烧篝火"}
	if r.get("need_kitchen", false) and not near_kitchen():
		set_toast("需要靠近「海风海鲜料理台」制作！", true)
		return {"ok": false, "msg": "需要靠近海风海鲜料理台"}
	if r.get("need_kitchen_or_fire", false) and not (near_kitchen() or near_lit_fire()):
		set_toast("需要靠近海鲜料理台或燃烧中的篝火！", true)
		return {"ok": false, "msg": "需要靠近海鲜料理台或篝火"}
	var req: Dictionary = resolve_reqs(r["exact"], r["tags"])
	if not req["ok"]:
		set_toast(req["reason"], true)
		return {"ok": false, "msg": req["reason"]}
	for pair in req["used"]:
		remove_item(pair[0], int(pair[1]))
	add_item(r["out"], int(r["cnt"]))
	stats["crafted"] = int(stats["crafted"]) + 1
	if rid == "fire_drill":
		unlock_handbook("craft_fire_drill")
	elif rid == "wilson_ball":
		unlock_handbook("wilson")
	var out_name: String = ItemDatabase.get_item(r["out"]).get("name", r["out"])
	var msg: String = "制作：%s x%d" % [out_name, int(r["cnt"])]
	emit_fx("loot", player_pos.x, player_pos.y, r["out"], int(r["cnt"]), "chime" if r.get("need_tea", false) else "pickup")
	log_event(msg, false, true)
	return {"ok": true, "msg": msg}


func has_unsearched_cabin() -> bool:
	for k in cabin_rooms.keys():
		if not bool(cabin_rooms[k].get("searched", false)):
			return true
	return false


func count_fresh_water() -> int:
	return count_item("FreshWaterBottle") + count_item("Coconut")


func count_good_food() -> int:
	return count_item("CoconutSoup") + count_item("CannedFood") + count_item("CookedFish") + count_item("DriedFish") + count_item("WildBerry")


func count_found_echoes() -> int:
	var n: int = 0
	for e in tide_echoes:
		if bool(e.get("found", false)):
			n += 1
	return n


func get_nearest_prompt() -> Dictionary:
	# While sailing in the boat, prioritize escape, maritime events, merchant harbor, offshore fishing, and shore docking
	if in_raft:
		if can_raft_escape()["ok"]:
			return {
				"kind": "raft_escape", "id": raft_id,
				"wx": player_pos.x, "wz": player_pos.y, "wy": tide_height + 1.8,
				"short": "扬帆远航", "icon": "Raft",
				"label": "[E] 扬帆远航 · 脱离孤岛",
			}
		if not active_event.is_empty():
			var evp: Vector2 = Vector2(float(active_event["x"]), float(active_event["z"]))
			if player_pos.distance_to(evp) < INTERACT_RANGE + 1.8:
				return {
					"kind": "event", "id": int(active_event["id"]),
					"wx": evp.x, "wz": evp.y, "wy": maxf(TerrainData.sample_height(evp.x, evp.y), tide_height) + 1.6,
					"short": active_event["title"], "icon": active_event.get("sprite", "lifeboat_event"),
					"label": "[E] %s" % active_event["title"],
				}
		if player_pos.distance_to(TerrainData.MERCHANT_POS) <= 6.8:
			return {
				"kind": "merchant", "id": -1,
				"wx": TerrainData.MERCHANT_POS.x, "wz": TerrainData.MERCHANT_POS.y, "wy": tide_height + 2.4,
				"short": "海鸥商船", "icon": "merchant_ship",
				"label": "[E] 海鸥号商船（交易/升船）",
			}
		if has_patrol_boat():
			var pbp: Vector2 = get_patrol_boat_pos()
			if player_pos.distance_to(pbp) <= 5.5:
				var exp_rdy: bool = is_expedition_ready()
				return {
					"kind": "patrol_boat", "id": -1,
					"wx": pbp.x, "wz": pbp.y, "wy": tide_height + 2.0,
					"short": "领远征战利品" if exp_rdy else "护港巡逻艇",
					"icon": "patrol_sloop",
					"label": "[E] 领取舰队远征战利品！" if exp_rdy else "[E] 护港巡逻艇（舰队派遣）",
				}
		var best_vx: Dictionary = {}
		var best_vx_d: float = 6.8
		for vx in vortex_spots:
			var dvx: float = player_pos.distance_to(Vector2(float(vx["x"]), float(vx["z"])))
			if dvx < best_vx_d:
				best_vx_d = dvx
				var req_b: int = int(vx.get("req_boat", 3))
				var rdy_vx: bool = bool(vx.get("ready", true))
				best_vx = {
					"kind": "deep_vortex", "id": -1, "vortex_id": String(vx["id"]),
					"wx": float(vx["x"]), "wz": float(vx["z"]), "wy": tide_height + 1.5,
					"short": ("需Lv.%d船" % req_b) if boat_tier < req_b else ("深海打捞!" if rdy_vx else "寒流蓄能中"),
					"icon": "deep_vortex",
					"label": ("[E] 「%s」需 Lv.%d 渔船方可下网" % [String(vx["name"]), req_b]) if boat_tier < req_b else (("[E] 深潜涡流打捞 · %s" % String(vx["name"])) if rdy_vx else "[E] %s（寒流蓄能中）" % String(vx["name"])),
				}
		if not best_vx.is_empty():
			return best_vx
		var best_fg: Dictionary = {}
		var best_fg_d: float = 5.8
		for fg in fishing_spots:
			if not bool(fg.get("alive", true)):
				continue
			var dfg: float = player_pos.distance_to(Vector2(float(fg["x"]), float(fg["z"])))
			if dfg < best_fg_d:
				best_fg_d = dfg
				var locked_t3: bool = int(fg["tier"]) >= 3 and boat_tier < 2 and not has_equip("FishingNet")
				best_fg = {
					"kind": "fishing_spot", "id": int(fg["id"]),
					"wx": float(fg["x"]), "wz": float(fg["z"]), "wy": tide_height + 1.2,
					"short": "需渔网/2级船" if locked_t3 else String(fg["name"]).left(4),
					"icon": "item_golden_tuna" if int(fg["tier"]) >= 3 else "item_raw_fish",
					"label": "[E] 需手抛渔网/Lv.2渔船" if locked_t3 else "[E] 撒网捕鱼 · %s" % String(fg["name"]),
				}
		if not best_fg.is_empty():
			return best_fg
		var dock_pos: Vector2 = find_nearby_dock_pos(player_pos)
		if dock_pos != Vector2.INF:
			var on_p_d: bool = is_on_wooden_pier(dock_pos)
			return {
				"kind": "raft_dock", "id": raft_id,
				"wx": dock_pos.x, "wz": dock_pos.y, "wy": maxf(TerrainData.sample_height(dock_pos.x, dock_pos.y), tide_height) + 0.9,
				"short": "停靠栈桥" if on_p_d else "靠岸下船", "icon": "wooden_pier" if on_p_d else "Raft",
				"label": "[E] 停靠木栈桥下船" if on_p_d else "[E] 靠岸下船",
			}
		if TerrainData.is_open_sea_horizon(player_pos.x, player_pos.y):
			return {
				"kind": "raft_escape", "id": raft_id,
				"wx": player_pos.x, "wz": player_pos.y, "wy": tide_height + 1.8,
				"short": "需罗盘与补给", "icon": "BrassCompass",
				"label": "[E] 需罗盘+2淡水+2食物",
			}
		return {}

	# v5.1: Unified distance + facing-direction scoring so Raft/NPCs never hijack nearby pits or forage spots
	var face_v: Vector2 = move_dir.normalized() if move_dir.length_squared() > 0.01 else (
		Vector2(0.0, 1.0) if facing_dir == "up" else (
			Vector2(0.0, -1.0) if facing_dir == "down" else Vector2(-1.0 if facing_left else 1.0, 0.0)
		)
	)
	var pick: Dictionary = {"best": {}, "score": 9999.0}
	var try_cand := func(wx: float, wz: float, max_r: float, bias: float, cand: Dictionary) -> void:
		var d: float = player_pos.distance_to(Vector2(wx, wz))
		if d > max_r:
			return
		var align: float = 0.0
		if d > 0.15:
			align = ((Vector2(wx, wz) - player_pos) / d).dot(face_v)
		var sc: float = d - align * 0.30 + bias
		if sc < float(pick["score"]):
			pick["score"] = sc
			pick["best"] = cand

	# v5.0 Old Harbor Sea Shrine (6 Restoration Halls [K])
	var done_h: int = HarborRestorationSystem.get_completed_count(self)
	try_cand.call(HarborRestorationSystem.HARBOR_SHRINE_POS.x, HarborRestorationSystem.HARBOR_SHRINE_POS.y, 4.5, -0.25, {
		"kind": "harbor_shrine", "id": -1,
		"wx": HarborRestorationSystem.HARBOR_SHRINE_POS.x, "wz": HarborRestorationSystem.HARBOR_SHRINE_POS.y,
		"wy": TerrainData.sample_height(HarborRestorationSystem.HARBOR_SHRINE_POS.x, HarborRestorationSystem.HARBOR_SHRINE_POS.y) + 2.5,
		"short": "复兴殿堂 %d/6" % done_h, "icon": "harbor_shrine",
		"label": "[E] 老渔港海神祠 · 六大复兴殿堂 (%d/6) [K]" % done_h,
	})

	# Merchant Ship「海鸥号」anchored at SE Harbor Cove
	try_cand.call(TerrainData.MERCHANT_POS.x, TerrainData.MERCHANT_POS.y, 6.2, -0.30, {
		"kind": "merchant", "id": -1,
		"wx": TerrainData.MERCHANT_POS.x, "wz": TerrainData.MERCHANT_POS.y,
		"wy": tide_height + 2.4,
		"short": "海鸥商船", "icon": "merchant_ship",
		"label": "[E] 海鸥号商船（交易/升船）",
	})

	# Cruising Patrol Sloop near harbor
	if has_patrol_boat():
		var pbp_f: Vector2 = get_patrol_boat_pos()
		var exp_rdy_f: bool = is_expedition_ready()
		try_cand.call(pbp_f.x, pbp_f.y, 5.5, -0.20, {
			"kind": "patrol_boat", "id": -1,
			"wx": pbp_f.x, "wz": pbp_f.y,
			"wy": tide_height + 2.0,
			"short": "领远征战利品" if exp_rdy_f else "护港巡逻艇",
			"icon": "patrol_sloop",
			"label": "[E] 领取舰队远征战利品！" if exp_rdy_f else "[E] 护港巡逻艇（舰队派遣）",
		})

	# Outer Island Outpost Flags
	for op in ItemDatabase.OUTPOSTS:
		var ox: float = float(op["x"])
		var oz: float = float(op["z"])
		var oid_s: String = String(op["id"])
		var conq: bool = bool(outposts.get(oid_s, false))
		var req_p: int = int(op["req_power"])
		var can_c: bool = (not conq) and is_sector_unlocked(String(op["sector"])) and get_fleet_power() >= req_p
		try_cand.call(ox, oz, 4.4, -0.25, {
			"kind": "outpost", "id": -1, "outpost_id": oid_s,
			"wx": ox, "wz": oz,
			"wy": maxf(TerrainData.sample_height(ox, oz), tide_height) + 2.2,
			"short": ("领据点收益" if (harbor_tribute_gold > 0 or not harbor_tribute_items.is_empty()) else "巡视据点") if conq else ("收复据点" if can_c else "据点(战力%d)" % req_p),
			"icon": "outpost_flag_ally" if conq else "outpost_flag_wild",
			"label": ("[E] 巡视「%s」" % String(op["name"])) if conq else ("[E] 升旗收复「%s」" % String(op["name"]) if can_c else "[E] 「%s」需战力 %d" % [String(op["name"]), req_p]),
		})

	# Recruited Camp Crew NPCs
	for ci in range(ItemDatabase.CREW_ROSTER.size()):
		var cdef: Dictionary = ItemDatabase.CREW_ROSTER[ci]
		var cid_s: String = String(cdef["id"])
		if not bool(crew_members.get(cid_s, false)):
			continue
		var cp: Vector2 = CREW_CAMP_SPOTS[ci % CREW_CAMP_SPOTS.size()]
		var has_t: bool = harbor_tribute_gold > 0 or not harbor_tribute_items.is_empty()
		try_cand.call(cp.x, cp.y, 2.8, -0.05, {
			"kind": "crew_npc", "id": ci, "crew_id": cid_s,
			"wx": cp.x, "wz": cp.y,
			"wy": maxf(TerrainData.sample_height(cp.x, cp.y), tide_height) + 1.8,
			"short": "收收益 +%d金" % harbor_tribute_gold if has_t else String(cdef["name"]).left(4),
			"icon": String(cdef["sprite"]),
			"label": "[E] 领取船员收益 (+%d 金)" % harbor_tribute_gold if has_t else "[E] 与「%s」交谈（舰队）" % String(cdef["name"]),
		})

	# Story Villagers (on unlocked islands)
	for vdef in VillagerDatabase.VILLAGERS:
		var vid_p: String = String(vdef["id"])
		if not is_sector_unlocked(String(vdef["sector"])):
			continue
		var vs_p: Dictionary = villagers.get(vid_p, {})
		if vs_p.is_empty():
			continue
		var vp: Vector2 = Vector2(float(vs_p["x"]), float(vs_p["z"]))
		var q_ready: bool = can_deliver_villager_quest(vid_p)
		var vname: String = String(vdef["name"])
		try_cand.call(vp.x, vp.y, 3.4, -0.35 if q_ready else -0.08, {
			"kind": "villager", "id": -1, "villager_id": vid_p,
			"wx": vp.x, "wz": vp.y,
			"wy": maxf(TerrainData.sample_height(vp.x, vp.y), tide_height) + 2.0,
			"short": ("交付心愿·%s" % vname) if q_ready else vname,
			"icon": String(vdef["sprite"]),
			"label": ("[E] 交付心愿委托 · %s" % vname) if q_ready else ("[E] 与 %s 聊聊 (%d♥)" % [vname, get_villager_heart_count(vid_p)]),
		})

	# Village Bulletin Board
	var vb_pos: Vector2 = Vector2(16.8, -14.8)
	try_cand.call(vb_pos.x, vb_pos.y, 3.1, -0.05, {
		"kind": "village_board", "id": -1,
		"wx": vb_pos.x, "wz": vb_pos.y,
		"wy": maxf(TerrainData.sample_height(vb_pos.x, vb_pos.y), tide_height) + 1.9,
		"short": "岛民布告栏",
		"icon": "village_board",
		"label": "[E] 查看岛民布告栏 [N]",
	})

	# Azure Spring Isle Hot Spring Pool
	if is_sector_unlocked("spring_isle"):
		var on_cd: bool = total_hours < hot_spring_cd_until
		try_cand.call(TerrainData.HOT_SPRING_POS.x, TerrainData.HOT_SPRING_POS.y, 4.8, -0.25, {
			"kind": "hot_spring", "id": -1,
			"wx": TerrainData.HOT_SPRING_POS.x, "wz": TerrainData.HOT_SPRING_POS.y,
			"wy": maxf(TerrainData.sample_height(TerrainData.HOT_SPRING_POS.x, TerrainData.HOT_SPRING_POS.y), tide_height) + 1.6,
			"short": "温泉歇息中" if on_cd else "泡海景温泉",
			"icon": "hot_spring_pool",
			"label": "[E] 温泉蓄热中（余%.1fh）" % maxf(0.1, hot_spring_cd_until - total_hours) if on_cd else "[E] 浸泡海景温泉（回满状态+8h元气）",
		})

	# v4.0 M1 Tidal Pits (strong priority so nearby raft/NPCs never steal [E] from pits)
	for pit in tidal_pits:
		if not PitForageSystem.is_pit_exposed(pit, self):
			continue
		var px_p: float = float(pit["x"])
		var pz_p: float = float(pit["z"])
		var st_done: int = int(pit.get("stage_done", 0))
		var st_tot: int = int(pit.get("stages", 2))
		var plabel: String = String(pit.get("label", "潮汐大坑"))
		var icon_p: String = "tidal_pit_drained" if float(pit.get("water_pct", 1.0)) <= 0.45 else "tidal_pit_full"
		try_cand.call(px_p, pz_p, 4.5, -0.55, {
			"kind": "tidal_pit", "id": int(pit["id"]),
			"wx": px_p, "wz": pz_p,
			"wy": maxf(TerrainData.sample_height(px_p, pz_p), tide_height) + 1.25,
			"short": "盘大坑(%d/%d)" % [st_done, st_tot] if st_done > 0 else "盘大坑",
			"icon": icon_p,
			"label": "[E] 抽水盘大坑 · %s (%d/%d)" % [plabel, st_done, st_tot],
		})

	# Cat-sniffed buried beach treasure
	if not buried_treasure.is_empty():
		var tx_b: float = float(buried_treasure.get("x", 0.0))
		var tz_b: float = float(buried_treasure.get("z", 0.0))
		try_cand.call(tx_b, tz_b, 4.4, -0.45, {
			"kind": "buried_treasure", "id": int(buried_treasure.get("id", -1)),
			"wx": tx_b, "wz": tz_b,
			"wy": maxf(TerrainData.sample_height(tx_b, tz_b), tide_height) + 1.15,
			"short": "挖出宝藏", "icon": "item_pearl_oyster",
			"label": "[E] 挖掘阿橘发现的宝藏！",
		})

	# Dynamic bubbling beach sand-spouts
	for sp in sand_spouts:
		var spx: float = float(sp["x"])
		var spz: float = float(sp["z"])
		var spy: float = TerrainData.sample_height(spx, spz)
		if spy < tide_height - 0.12:
			continue
		try_cand.call(spx, spz, 4.0, -0.35, {
			"kind": "sand_spout", "id": int(sp["id"]),
			"wx": spx, "wz": spz,
			"wy": spy + 0.95,
			"short": "挖喷水眼", "icon": "RazorClam",
			"label": "[E] 挖沙滩喷水眼",
		})

	# Exposed intertidal foraging tidepools
	for fs in forage_spots:
		if not is_forage_spot_exposed(fs):
			continue
		var fx_s: float = float(fs["x"])
		var fz_s: float = float(fs["z"])
		var is_bar: bool = String(fs.get("kind", "")) == "deep_bar"
		try_cand.call(fx_s, fz_s, 4.2, -0.35, {
			"kind": "forage", "id": int(fs["id"]),
			"wx": fx_s, "wz": fz_s,
			"wy": maxf(TerrainData.sample_height(fx_s, fz_s), tide_height) + 1.1,
			"short": "珍稀潮池" if is_bar else "赶海挖宝",
			"icon": "forage_pool",
			"label": "[E] 赶海挖宝 · %s" % ("退潮秘池" if is_bar else "潮汐盲盒"),
		})

	# Tide Echoes
	for e in tide_echoes:
		if bool(e.get("found", false)):
			continue
		var ex: float = float(e["x"])
		var ez: float = float(e["z"])
		try_cand.call(ex, ez, INTERACT_RANGE + 0.6, -0.40, {
			"kind": "tide_echo", "id": -1, "echo_id": String(e["id"]),
			"wx": ex, "wz": ez, "wy": maxf(TerrainData.sample_height(ex, ez), tide_height) + 1.6,
			"short": "聆听回声", "icon": "EchoConch",
			"label": "[E] 聆听潮汐回声",
		})

	# Friendly Island Cat「阿橘」 (when affinity < 3)
	if not cat_state.is_empty() and int(cat_state.get("affinity", 1)) < 3:
		var cx_c: float = float(cat_state.get("x", 16.5))
		var cz_c: float = float(cat_state.get("z", -16.0))
		var feedable: bool = count_item("CookedFish") > 0 or count_item("RawFish") > 0
		try_cand.call(cx_c, cz_c, INTERACT_RANGE, -0.05, {
			"kind": "cat", "id": -1,
			"wx": cx_c, "wz": cz_c, "wy": maxf(TerrainData.sample_height(cx_c, cz_c), tide_height) + 1.6,
			"short": "喂食阿橘" if feedable else "摸摸阿橘", "icon": "island_cat",
			"label": "[E] 喂食阿橘" if feedable else "[E] 摸摸阿橘",
		})

	# Dynamic Maritime Event
	if not active_event.is_empty():
		var ev_x: float = float(active_event["x"])
		var ev_z: float = float(active_event["z"])
		try_cand.call(ev_x, ev_z, INTERACT_RANGE + 1.0, -0.35, {
			"kind": "event", "id": int(active_event["id"]),
			"wx": ev_x, "wz": ev_z, "wy": maxf(TerrainData.sample_height(ev_x, ev_z), tide_height) + 1.5,
			"short": active_event["title"], "icon": active_event.get("sprite", "lifeboat_event"),
			"label": "[E] %s" % active_event["title"],
		})

	# East Shipwreck Cabin Hatch
	if has_unsearched_cabin():
		try_cand.call(TerrainData.SHIPWRECK_HATCH_POS.x, TerrainData.SHIPWRECK_HATCH_POS.y, INTERACT_RANGE + 1.2, -0.35, {
			"kind": "cabin", "id": -1,
			"wx": TerrainData.SHIPWRECK_HATCH_POS.x, "wz": TerrainData.SHIPWRECK_HATCH_POS.y,
			"wy": TerrainData.sample_height(TerrainData.SHIPWRECK_HATCH_POS.x, TerrainData.SHIPWRECK_HATCH_POS.y) + 2.4,
			"short": "潜入船舱", "icon": "BrassCompass",
			"label": "[E] 探索沉船舱室",
		})

	# North Lighthouse Tower
	if not lighthouse_repaired:
		try_cand.call(TerrainData.LIGHTHOUSE_POS.x, TerrainData.LIGHTHOUSE_POS.y, INTERACT_RANGE + 1.2, -0.35, {
			"kind": "lighthouse", "id": -1,
			"wx": TerrainData.LIGHTHOUSE_POS.x, "wz": TerrainData.LIGHTHOUSE_POS.y,
			"wy": TerrainData.sample_height(TerrainData.LIGHTHOUSE_POS.x, TerrainData.LIGHTHOUSE_POS.y) + 3.2,
			"short": "修复电台" if has_equip("RadioModule") else "需无线电",
			"icon": "RadioModule",
			"label": "[E] 修复灯塔电台呼救",
		})

	# South Coral Atoll Totem
	if not totem_activated:
		try_cand.call(TerrainData.TOTEM_POS.x, TerrainData.TOTEM_POS.y, INTERACT_RANGE + 0.8, -0.35, {
			"kind": "totem", "id": -1,
			"wx": TerrainData.TOTEM_POS.x, "wz": TerrainData.TOTEM_POS.y,
			"wy": TerrainData.sample_height(TerrainData.TOTEM_POS.x, TerrainData.TOTEM_POS.y) + 2.2,
			"short": "珊瑚图腾", "icon": "SeaCharm",
			"label": "[E] 参拜珊瑚图腾",
		})

	for d in drift_items:
		var iname: String = ItemDatabase.get_item(d["item"]).get("name", d["item"])
		var gy: float = maxf(TerrainData.sample_height(float(d["x"]), float(d["z"])), tide_height)
		try_cand.call(float(d["x"]), float(d["z"]), INTERACT_RANGE, 0.0, {
			"kind": "drift", "id": d["id"],
			"wx": float(d["x"]), "wz": float(d["z"]), "wy": gy + 0.8,
			"short": iname, "icon": d["item"],
			"label": "[E] 打捞 %s x%d" % [iname, int(d["amt"])],
		})

	for c in crabs:
		if not bool(c["alive"]):
			continue
		var cy: float = TerrainData.sample_height(float(c["x"]), float(c["z"]))
		if cy < tide_height - 0.15:
			continue
		var is_g: bool = bool(c.get("golden", false))
		try_cand.call(float(c["x"]), float(c["z"]), INTERACT_RANGE, 0.0, {
			"kind": "crab", "id": c["id"],
			"wx": float(c["x"]), "wz": float(c["z"]), "wy": cy + 0.7,
			"short": "抓金蟹" if is_g else "抓海蟹", "icon": "beach_crab",
			"label": "[E] 抓金色招财蟹" if is_g else "[E] 抓海蟹",
		})

	for f in fish_schools:
		if not bool(f["alive"]):
			continue
		var has_sp: bool = spear_tier() > 0
		try_cand.call(float(f["x"]), float(f["z"]), INTERACT_RANGE + 1.2, 0.10, {
			"kind": "fish", "id": f["id"],
			"wx": float(f["x"]), "wz": float(f["z"]), "wy": tide_height + 0.4,
			"short": "叉鱼" if has_sp else "需鱼叉", "icon": "RawFish",
			"label": "[E] 叉鱼" if has_sp else "[E] 需石矛/铁鱼叉",
		})

	for b in buildings:
		var lbl: String = _get_building_action_label(b)
		if lbl.is_empty():
			continue
		var b_bias: float = 0.0
		if String(b.get("type", "")) == "Raft":
			b_bias = 0.75 # [V] already boards boat; never hijack nearby pits/NPCs
		elif weather == "Typhoon" and float(b["dur"]) < float(b["max_dur"]) - 1.0:
			b_bias = -0.50
		try_cand.call(float(b["x"]), float(b["z"]), INTERACT_RANGE + 0.4, b_bias, {
			"kind": "building", "id": b["id"],
			"wx": float(b["x"]), "wz": float(b["z"]), "wy": float(b["y"]) + 1.8,
			"short": _get_building_short_label(b), "icon": b["type"],
			"label": lbl,
		})

	for n in nodes:
		if int(n["ch"]) <= 0:
			continue
		var nname: String = ItemDatabase.NODE_ACTION_NAMES.get(n["kind"], "采集")
		var short_map: Dictionary = {
			"PalmTree": "砍椰树", "BambooCluster": "砍竹", "FlintBoulder": "敲燧石",
			"BerryBush": "采浆果", "HerbTuft": "采草药", "TideClamRock": "赶海", "ShipwreckCrate": "搜刮",
		}
		try_cand.call(float(n["x"]), float(n["z"]), INTERACT_RANGE, 0.05, {
			"kind": "node", "id": n["id"],
			"wx": float(n["x"]), "wz": float(n["z"]), "wy": float(n["y"]) + (2.6 if n["kind"] == "PalmTree" else 1.4),
			"short": "%s %d/%d" % [short_map.get(n["kind"], "采集"), int(n["ch"]), int(n["max_ch"])],
			"icon": n["kind"],
			"label": "[E] %s (%d/%d)" % [nname, int(n["ch"]), int(n["max_ch"])],
		})

	var best: Dictionary = pick["best"]
	# Companion cat prompt only when nothing closer is already targeted
	if best.is_empty() and not cat_state.is_empty() and int(cat_state.get("affinity", 1)) >= 3:
		var cx_f: float = float(cat_state.get("x", 16.5))
		var cz_f: float = float(cat_state.get("z", -16.0))
		if player_pos.distance_to(Vector2(cx_f, cz_f)) < INTERACT_RANGE - 0.8:
			var feedable_f: bool = count_item("CookedFish") > 0 or count_item("RawFish") > 0
			best = {
				"kind": "cat", "id": -1,
				"wx": cx_f, "wz": cz_f, "wy": maxf(TerrainData.sample_height(cx_f, cz_f), tide_height) + 1.6,
				"short": "喂食阿橘" if feedable_f else "摸摸阿橘", "icon": "island_cat",
				"label": "[E] 喂食阿橘" if feedable_f else "[E] 摸摸阿橘",
			}

	return best


func get_next_milestone() -> Dictionary:
	var has_fire: bool = false
	var has_shelter: bool = false
	var has_hut: bool = false
	var has_beacon: bool = false
	var has_raft: bool = false
	var has_cozy: bool = false
	for b in buildings:
		if b["type"] == "Campfire":
			has_fire = true
		elif b["type"] == "LeanToShelter":
			has_shelter = true
		elif b["type"] == "TimberHut":
			has_shelter = true
			has_hut = true
		elif b["type"] == "SignalBeacon":
			has_beacon = true
		elif b["type"] == "Raft":
			has_raft = true
		elif b["type"] in ["Hammock", "WindChime", "TeaStove"]:
			has_cozy = true
	if end_state != "Playing":
		return {}
	if cozy_mode:
		if is_chapter_unlocked(3) and not has_raft:
			return {"icon": "raft_sailing", "text": "浅海造木筏探双岛", "target_pos": Vector2(33.5, -15.5)}
		if has_auctionable_treasure() and auctions_won == 0:
			return {"icon": "portrait_npc_haiwei", "text": "东湾码头找大金链/海味姐竞价", "target_pos": Vector2(26.5, -8.5)}
		if pits_cleared == 0:
			var mud_ok: bool = tide_height <= float(PitForageSystem.PIT_TIERS["mud_pit"]["min_tide"])
			var q_txt: String = "去南滩泥洼大坑按[E]徒手盘坑" if mud_ok else "涨潮中 · %s 退潮后去南滩泥洼大坑" % format_clock(get_next_low_tide_hours(total_hours) - 4.0)
			return {"icon": "forage_pool", "text": q_txt, "target_pos": Vector2(15.5, -30.0) if not tidal_pits.is_empty() else get_nearest_exposed_forage_pos()}
		if seafood_caught.is_empty():
			return {"icon": "forage_pool", "text": "退潮赶海挖第一桶鲜", "target_pos": get_nearest_exposed_forage_pos()}
		if gold < 45 and not has_equip("TideRake") and not has_raft:
			return {"icon": "merchant_ship", "text": "东南港商船卖海产", "target_pos": TerrainData.MERCHANT_POS}
		if not has_raft:
			return {"icon": "raft_sailing", "text": "浅海造木筏出海打鱼", "target_pos": Vector2(33.5, -15.5)}
		if unlocked_sectors.size() < 2:
			return {"icon": "item_compass", "text": "按[G]海图开拓外海", "target_pos": TerrainData.MERCHANT_POS}
		if boat_tier < 2 and is_sector_unlocked("east_reef") and not bool(unlocked_sectors.get("spring_isle", false)) and has_raft and get_villager_heart_count("villager_xiyue") < 2:
			return {"icon": "npc_xiyue", "text": "按[V]出海东礁找汐月", "target_pos": Vector2(72.0, 7.0)}
		if boat_tier < 2:
			return {"icon": "fishing_sloop", "text": "商船升级Lv.2双帆船", "target_pos": TerrainData.MERCHANT_POS}
		var has_kitchen: bool = false
		for bk in buildings:
			if bk["type"] == "SeafoodKitchen":
				has_kitchen = true
				break
		if not has_kitchen:
			return {"icon": "seafood_kitchen", "text": "搭建海风海鲜料理台", "target_pos": Vector2.INF}
		if is_expedition_ready():
			return {"icon": "patrol_sloop", "text": "领远征战利品(+%d金)" % int(active_expedition.get("reward_gold", 0)), "target_pos": get_patrol_boat_pos() if has_patrol_boat() else Vector2.INF}
		if harbor_tribute_gold > 0:
			return {"icon": "fish_market_stall", "text": "领港口收益 +%d金" % harbor_tribute_gold, "target_pos": Vector2.INF}
		if count_building_type("CrewBarracks") == 0:
			return {"icon": "crew_barracks", "text": "建水手酒馆组建舰队", "target_pos": Vector2.INF}
		if crew_members.size() < 2:
			return {"icon": "crew_fisher", "text": "按[L]招募渔港船员", "target_pos": Vector2.INF}
		if unlocked_sectors.size() < 6:
			return {"icon": "item_golden_tuna", "text": "开拓全部六座群岛", "target_pos": TerrainData.MERCHANT_POS}
		if outposts.size() < 4:
			return {"icon": "outpost_flag_wild", "text": "远征收复外岛据点(%d/4)" % outposts.size(), "target_pos": _get_nearest_unconquered_outpost_pos()}
		if count_building_type("ArchipelagoMonument") == 0:
			return {"icon": "archipelago_monument", "text": "建造群岛港主灯碑", "target_pos": Vector2.INF}
		return {"icon": "archipelago_monument", "text": "登碑加冕群岛港主", "target_pos": Vector2.INF}
	if weather == "Typhoon":
		return {"icon": "timber_hut", "text": "守住木屋扛台风", "target_pos": Vector2.INF}
	if not has_fire:
		return {"icon": "campfire", "text": "高潮线上生篝火", "target_pos": Vector2.INF}
	if not has_shelter:
		return {"icon": "lean_to_shelter", "text": "搭建庇护所", "target_pos": Vector2.INF}
	if not has_equip("FlarePart") and not has_equip("RadioModule"):
		return {"icon": "item_flare_part", "text": "退潮东行寻沉船", "target_pos": TerrainData.SHIPWRECK_HATCH_POS}
	if not has_raft:
		return {"icon": "raft_sailing", "text": "打造木筏探群岛", "target_pos": Vector2(33.5, -15.5)}
	if not has_equip("RadioModule") and has_unsearched_cabin():
		return {"icon": "item_radio_module", "text": "深入沉船密舱", "target_pos": TerrainData.SHIPWRECK_HATCH_POS}
	if has_equip("RadioModule") and not lighthouse_repaired:
		return {"icon": "lighthouse_tower", "text": "北航修复灯塔电台", "target_pos": TerrainData.LIGHTHOUSE_POS}
	if has_equip("BrassCompass") and in_raft:
		return {"icon": "item_compass", "text": "驶向海域边界远航", "target_pos": Vector2.INF}
	if not has_hut and day <= 5:
		return {"icon": "timber_hut", "text": "造木屋备战台风", "target_pos": Vector2.INF}
	if not has_equip("FireDrill"):
		return {"icon": "item_fire_drill", "text": "制作钻木取火器", "target_pos": Vector2.INF}
	if not has_beacon:
		return {"icon": "signal_beacon", "text": "西北火山建烽火台", "target_pos": TerrainData.HIGHLAND_PEAK}
	return {"icon": "flame_burst", "text": "点燃烽火逃离孤岛", "target_pos": TerrainData.HIGHLAND_PEAK}


func get_nearest_exposed_forage_pos() -> Vector2:
	var best_p: Vector2 = Vector2.INF
	var best_d: float = 99999.0
	for fs in forage_spots:
		if not is_sector_unlocked(String(fs.get("sector", "home_bay"))):
			continue
		if not is_forage_spot_exposed(fs):
			continue
		var fp: Vector2 = Vector2(float(fs["x"]), float(fs["z"]))
		var d: float = player_pos.distance_to(fp)
		if d < best_d:
			best_d = d
			best_p = fp
	if best_p != Vector2.INF:
		return best_p
	if not forage_spots.is_empty():
		return Vector2(float(forage_spots[0]["x"]), float(forage_spots[0]["z"]))
	return Vector2.INF


func _get_nearest_unconquered_outpost_pos() -> Vector2:
	var best_p: Vector2 = Vector2.INF
	var best_d: float = 99999.0
	for op in ItemDatabase.OUTPOSTS:
		var oid: String = String(op["id"])
		if bool(outposts.get(oid, false)):
			continue
		if not is_sector_unlocked(String(op["sector"])):
			continue
		var opp: Vector2 = Vector2(float(op["x"]), float(op["z"]))
		var d: float = player_pos.distance_to(opp)
		if d < best_d:
			best_d = d
			best_p = opp
	return best_p


func get_objective_target() -> Dictionary:
	if end_state != "Playing":
		return {}
	if has_deliverable_order() and not (cozy_mode and pits_cleared == 0):
		return {"pos": TerrainData.MERCHANT_POS, "label": "交付悬赏", "urgent": true}
	if not buried_treasure.is_empty() and not in_raft:
		return {"pos": Vector2(float(buried_treasure.get("x", 0.0)), float(buried_treasure.get("z", 0.0))), "label": "阿橘宝藏", "urgent": true}
	var ms: Dictionary = get_next_milestone()
	var tp: Vector2 = ms.get("target_pos", Vector2.INF)
	if tp != Vector2.INF:
		return {"pos": tp, "label": String(ms.get("text", "")), "urgent": false}
	if not active_event.is_empty():
		return {"pos": Vector2(float(active_event["x"]), float(active_event["z"])), "label": String(active_event.get("title", "海上事件")), "urgent": true}
	var out_p: Vector2 = _get_nearest_unconquered_outpost_pos()
	if out_p != Vector2.INF:
		return {"pos": out_p, "label": "外岛据点", "urgent": false}
	return {}


func _get_building_short_label(b: Dictionary) -> String:
	var btype: String = b["type"]
	if btype == "FloatingDeck":
		return "海上浮台"
	if btype == "DriftNetWall":
		var ns: int = int(b.get("net_stock", 0))
		return "收网 x%d" % ns if ns > 0 else "拦网 %d%%" % int(round(float(b.get("net_prog", 0.0)) * 100.0))
	if btype == "AquacultureCage":
		var cp: float = float(b.get("cage_prog", 0.0))
		if cp >= 1.0:
			return "满笼起网!"
		return "养殖 %d%%" % int(round(cp * 100.0)) if not String(b.get("cage_item", "")).is_empty() else "放苗养殖"
	if btype == "SeafoodFactory":
		var pr: int = int(b.get("proc_ready", 0))
		return "领礼盒 x%d" % pr if pr > 0 else "加工礼盒"
	if btype == "DesalinationTower":
		var dw: int = int(floor(float(b.get("water", 0.0))))
		return "接淡水 x%d" % dw if dw > 0 else "淡化 %d%%" % int(round(float(b.get("water", 0.0)) * 100.0))
	if btype == "LivestreamBooth":
		return "开播带货!" if total_hours >= float(b.get("cd_until", 0.0)) else "直播亭+20%"
	if btype == "Raft":
		return "登筏出海"
	if btype == "Hammock":
		return "小憩"
	if btype == "WindChime":
		return "听风铃"
	if btype == "SeafoodKitchen":
		if count_item("GoldenTuna") >= 1 and count_item("LuminousSquid") >= 1:
			return "金枪鱼刺身"
		if count_item("PearlOyster") >= 1 and count_item("SeaUrchin") >= 1 and count_item("Coconut") >= 1:
			return "珍珠海皇煲"
		if count_item("SeaBream") >= 1 and count_item("BlueCrab") >= 1 and count_item("SeaUrchin") >= 1:
			return "海鲜拼盘"
		if count_item("SeaUrchin") >= 1 and count_item("Clam") >= 2:
			return "海胆盖饭"
		if count_item("BlueCrab") >= 1 and count_item("RazorClam") >= 1:
			return "炭烤花蟹"
		if count_item("RawFish") >= 1:
			return "烤鱼"
		if count_item("WildBerry") >= 2 and count_item("FreshWaterBottle") >= 1:
			return "煮花茶"
		return "海鲜料理"
	if btype == "CrewBarracks":
		return "领远征战利品" if is_expedition_ready() else "水手酒馆"
	if btype == "FishMarketStall":
		if is_expedition_ready():
			return "领远征战利品"
		return "收收益 +%d金" % harbor_tribute_gold if (harbor_tribute_gold > 0 or not harbor_tribute_items.is_empty()) else "海鲜小铺"
	if btype == "WatchTower":
		return "登塔远眺"
	if btype == "HarborLantern":
		return "赏港灯"
	if btype == "FlowerArch":
		return "穿花门"
	if btype == "ShellFountain":
		return "饮清泉"
	if btype == "CargoWarehouse":
		if is_expedition_ready():
			return "领远征战利品"
		return "收收益 +%d金" % harbor_tribute_gold if (harbor_tribute_gold > 0 or not harbor_tribute_items.is_empty()) else "海港货栈"
	if btype == "ArchipelagoMonument":
		return "加冕港主"
	if btype == "TeaStove":
		if count_item("WildBerry") >= 2 and count_item("FreshWaterBottle") >= 1:
			return "煮花茶"
		if count_item("Herb") >= 1 and count_item("Coconut") >= 1:
			return "煮椰茶"
		if count_item("Coconut") >= 1 and count_item("Clam") >= 2:
			return "炖椰汤"
		return "温茶灶"
	if btype == "SignalBeacon":
		return "烽火" if b["is_lit"] else "点燃"
	if btype == "WaterStill":
		return "收水 x%d" % int(floor(float(b["water"]))) if float(b["water"]) >= 1.0 else "%d%%" % int(float(b["water"]) * 100.0)
	if btype == "TideFishTrap":
		return "收鱼 x%d" % int(b["fish"]) if int(b["fish"]) > 0 else "空笼"
	if btype == "Campfire":
		if b["is_lit"]:
			if count_item("RawFish") > 0:
				return "烤鱼"
			if count_item("Clam") >= 2:
				return "烤贝"
			return "添柴"
		return "点火"
	if btype == "DryingRack" and count_item("RawFish") > 0:
		return "晾鱼"
	if float(b["dur"]) < float(b["max_dur"]) - 1.0:
		return "加固 %d%%" % int(round((float(b["dur"]) / float(b["max_dur"])) * 100.0))
	return ""


func _get_building_action_label(b: Dictionary) -> String:
	var btype: String = b["type"]
	if btype == "FloatingDeck":
		return "[E] 巡视海上浮台（水上浮城基石）"
	if btype == "DriftNetWall":
		var ns_a: int = int(b.get("net_stock", 0))
		return "[E] 收获漂流网墙物资 ×%d！" % ns_a if ns_a > 0 else "[E] 查看漂流网墙拦货进度 (%d%%)" % int(round(float(b.get("net_prog", 0.0)) * 100.0))
	if btype == "AquacultureCage":
		var cp_a: float = float(b.get("cage_prog", 0.0))
		if cp_a >= 1.0:
			return "[E] 深海网箱满笼起网（丰收 ×3）！"
		var ci_a: String = String(b.get("cage_item", ""))
		return "[E] 查看网箱养殖「%s」(%d%%)" % [String(ItemDatabase.get_item(ci_a).get("name", ci_a)), int(round(cp_a * 100.0))] if not ci_a.is_empty() else "[E] 投放生海鲜入深海网箱放苗繁殖"
	if btype == "SeafoodFactory":
		var pr_a: int = int(b.get("proc_ready", 0))
		return "[E] 领取豪华海味礼盒 ×%d（售125金）" % pr_a if pr_a > 0 else "[E] 精装 2 份生海产为「豪华海味礼盒」"
	if btype == "DesalinationTower":
		var dw_a: int = int(floor(float(b.get("water", 0.0))))
		return "[E] 接取光伏淡化塔淡水瓶 ×%d" % dw_a if dw_a > 0 else "[E] 查看光伏淡化塔（网箱+25%提速）"
	if btype == "LivestreamBooth":
		return "[E] 开启海景直播带货（领打赏金 + 全海产+20%）" if total_hours >= float(b.get("cd_until", 0.0)) else "[E] 海景直播亭（全海产售价+20%生效中）"
	if btype == "Raft":
		return "[E] 登筏出海"
	if btype == "Hammock":
		return "[E] 躺下小憩吹海风"
	if btype == "WindChime":
		return "[E] 轻拨贝壳风铃"
	if btype == "CrewBarracks":
		if is_expedition_ready():
			return "[E] 领取舰队远征战利品！"
		return "[E] 水手营帐酒馆（招募船员/远征）"
	if btype == "FishMarketStall":
		if is_expedition_ready():
			return "[E] 领取舰队远征战利品！"
		if harbor_tribute_gold > 0 or not harbor_tribute_items.is_empty():
			return "[E] 收取港口与据点收益 (+%d 金)" % harbor_tribute_gold
		return "[E] 海鲜小铺（打开商船贸易）"
	if btype == "WatchTower":
		return "[E] 登塔远眺群岛（心情+10）"
	if btype == "HarborLantern":
		return "[E] 擦亮防风港灯（心情+6）"
	if btype == "FlowerArch":
		return "[E] 漫步扶桑花门（心情+8）"
	if btype == "ShellFountain":
		return "[E] 捧饮珊瑚山泉（水分+25 心情+8）"
	if btype == "CargoWarehouse":
		if is_expedition_ready():
			return "[E] 领取舰队远征战利品！"
		if harbor_tribute_gold > 0 or not harbor_tribute_items.is_empty():
			return "[E] 货栈一键结算收益 (+%d 金)" % harbor_tribute_gold
		return "[E] 海港货栈（管理舰队与派遣）"
	if btype == "ArchipelagoMonument":
		return "[E] 登碑举行盛典 · 加冕群岛港主！"
	if btype == "SeafoodKitchen":
		if count_item("GoldenTuna") >= 1 and count_item("LuminousSquid") >= 1:
			return "[E] 烹制金枪鱼刺身拼盘"
		if count_item("PearlOyster") >= 1 and count_item("SeaUrchin") >= 1 and count_item("Coconut") >= 1:
			return "[E] 烹制翡翠珍珠海皇煲"
		if count_item("SeaBream") >= 1 and count_item("BlueCrab") >= 1 and count_item("SeaUrchin") >= 1:
			return "[E] 烹制豪华海鲜拼盘"
		if count_item("SeaUrchin") >= 1 and count_item("Clam") >= 2:
			return "[E] 烹制海胆鲜贝盖饭"
		if count_item("BlueCrab") >= 1 and count_item("RazorClam") >= 1:
			return "[E] 烹制炭烤花蟹"
		if count_item("RawFish") >= 1:
			return "[E] 料理台香煎鲜鱼"
		if count_item("WildBerry") >= 2 and count_item("FreshWaterBottle") >= 1:
			return "[E] 熬煮浆果花茶"
		return "[E] 守着暖炉闻海风"
	if btype == "TeaStove":
		if count_item("WildBerry") >= 2 and count_item("FreshWaterBottle") >= 1:
			return "[E] 熬煮浆果花茶"
		if count_item("Herb") >= 1 and count_item("Coconut") >= 1:
			return "[E] 熬煮草药椰茶"
		if count_item("Coconut") >= 1 and count_item("Clam") >= 2:
			return "[E] 炖煮椰香暖汤"
		return "[E] 烤暖茶灶"
	if btype == "SignalBeacon":
		return "求救烽火熊熊燃烧中！" if b["is_lit"] else "[E] 点燃求救烽火台（需钻木取火器）"
	if btype == "WaterStill":
		if float(b["water"]) >= 1.0:
			return "[E] 收取干净淡水 x%d" % int(floor(float(b["water"])))
		return "[E] 蒸馏器蓄水中 (%d%%)" % int(float(b["water"]) * 100.0)
	if btype == "TideFishTrap":
		if int(b["fish"]) > 0:
			return "[E] 收取潮汐鱼笼（生鱼 x%d）" % int(b["fish"])
		return "[E] 检查鱼笼（等待潮汐）"
	if btype == "Campfire":
		if b["is_lit"]:
			if count_item("RawFish") > 0:
				return "[E] 篝火直烤生鱼"
			if count_item("Clam") >= 2:
				return "[E] 篝火直烤贝类"
			return "[E] 往篝火添柴 (余%ds)" % int(float(b["fuel"]))
		return "[E] 重新点燃篝火"
	if btype == "DryingRack" and count_item("RawFish") > 0:
		return "[E] 晾晒风干鱼肉"
	if float(b["dur"]) < float(b["max_dur"]) - 1.0:
		var bname: String = ItemDatabase.get_building(btype).get("name", btype)
		return "[E] 加固%s (%d/%d)" % [bname, int(float(b["dur"])), int(float(b["max_dur"]))]
	return ""


func execute_interact(prompt: Dictionary = {}) -> Dictionary:
	var target: Dictionary = prompt if not prompt.is_empty() else get_nearest_prompt()
	if target.is_empty():
		return {"ok": false, "msg": ""}
	match target["kind"]:
		"tide_echo":
			return collect_tide_echo(String(target.get("echo_id", "")))
		"cat":
			return interact_cat()
		"drift":
			return pickup_drift(int(target["id"]))
		"node":
			return harvest_node(int(target["id"]))
		"building":
			return interact_building(int(target["id"]))
		"crab":
			return catch_crab(int(target["id"]))
		"fish":
			return spear_fish(int(target["id"]))
		"forage":
			return forage_spot(int(target["id"]))
		"sand_spout":
			return dig_sand_spout(int(target["id"]))
		"buried_treasure":
			return dig_buried_treasure()
		"fishing_spot":
			return fish_offshore_spot(int(target["id"]))
		"deep_vortex":
			return dive_vortex(String(target.get("vortex_id", "")))
		"harbor_shrine":
			pending_ui_action = "open_restoration"
			return {"ok": true, "ui": "open_restoration", "msg": "打开老渔港六大复兴殿堂"}
		"merchant":
			return interact_merchant()
		"patrol_boat":
			if is_expedition_ready():
				return claim_expedition()
			pending_ui_action = "open_fleet"
			return {"ok": true, "ui": "open_fleet", "msg": "打开舰队与派遣面板"}
		"outpost":
			return interact_outpost(String(target.get("outpost_id", "")))
		"crew_npc":
			return interact_crew_npc(String(target.get("crew_id", "")))
		"villager":
			return interact_villager(String(target.get("villager_id", "")))
		"village_board":
			pending_ui_action = "open_villagers"
			return {"ok": true, "ui": "open_villagers", "msg": "打开岛民名录与心愿簿"}
		"hot_spring":
			return use_hot_spring()
		"tidal_pit":
			return interact_tidal_pit(int(target["id"]))
		"cabin":
			pending_ui_action = "open_cabin"
			return {"ok": true, "ui": "open_cabin", "msg": "打开沉船舱室"}
		"event":
			pending_ui_action = "open_event"
			return {"ok": true, "ui": "open_event", "msg": "打开海域事件"}
		"lighthouse":
			return interact_lighthouse()
		"totem":
			return interact_totem()
		"raft_dock":
			return board_or_disembark_raft(int(target["id"]))
		"raft_escape":
			return attempt_raft_escape()
	return {"ok": false, "msg": ""}


func use_echo_conch() -> Dictionary:
	var nearest: Dictionary = {}
	var best_d: float = 9999.0
	for e in tide_echoes:
		if bool(e.get("found", false)):
			continue
		var d: float = player_pos.distance_to(Vector2(float(e["x"]), float(e["z"])))
		if d < best_d:
			best_d = d
			nearest = e
	vitals["san"] = clampf(float(vitals["san"]) + 8.0, 0.0, 100.0)
	if nearest.is_empty():
		emit_fx("echo", player_pos.x, player_pos.y, "", 0, "echo")
		log_event("回声海螺轻鸣——四岛六段记忆已全部收集！", false, true)
		return {"ok": true, "has_target": false, "msg": "六段回声已全部收集", "angle": 0.0, "dist": 0.0}
	var p_from: Vector2 = TerrainData.world_to_25d(player_pos.x, 0.0, player_pos.y)
	var p_to: Vector2 = TerrainData.world_to_25d(float(nearest["x"]), 0.0, float(nearest["z"]))
	var ang: float = (p_to - p_from).angle()
	fx_events.append({
		"kind": "echo_dir", "wx": player_pos.x, "wz": player_pos.y,
		"angle": ang, "has_target": true, "sfx": "echo", "item": "", "amt": 0,
	})
	var msg: String = "海螺回响：%s（约 %dm）" % [nearest["island"], int(round(best_d))]
	log_event(msg, false, true)
	return {"ok": true, "has_target": true, "echo_id": nearest["id"], "angle": ang, "dist": best_d, "title": nearest["title"], "msg": msg}


func collect_tide_echo(echo_id: String) -> Dictionary:
	for e in tide_echoes:
		if String(e["id"]) == echo_id:
			if bool(e.get("found", false)):
				return {"ok": false, "msg": "这段回声已经聆听过了"}
			e["found"] = true
			var fc: int = count_found_echoes()
			vitals["san"] = clampf(float(vitals["san"]) + 18.0, 0.0, 100.0)
			story_log.push_front({"kind": "echo", "title": e["title"], "text": e["memory"]})
			memory_whisper_title = String(e["title"])
			memory_whisper_body = String(e["memory"])
			memory_whisper_timer = 6.5
			unlock_handbook("tide_echoes")
			emit_fx("heart", float(e["x"]), float(e["z"]), "海螺回声 %d/6" % fc, fc, "chime")
			log_event("聆听「%s」" % e["title"], false, true)
			# Natural story chapter pacing triggered by echoes (non-skipping via unlocked_chapters)
			# v5.1: Chapter 2 is ONLY earned by the first real pit jackpot / dock auction
			# (legacy v2 echo triggers removed — they caused out-of-order "锦绣龙" popups).
			if echo_id == "echo_beach" and not is_chapter_unlocked(1):
				trigger_story_chapter(1)
			elif echo_id == "echo_shipwreck" and is_chapter_unlocked(2) and not is_chapter_unlocked(3):
				trigger_story_chapter(3)
			elif echo_id == "echo_coral":
				star_tide_unlocked = true
				if is_chapter_unlocked(3) and not is_chapter_unlocked(4):
					trigger_story_chapter(4)
			return {"ok": true, "echo_id": echo_id, "found_count": fc, "msg": e["memory"]}
	return {"ok": false, "msg": "未找到该潮汐回声"}


# v5.1 十年叙事节奏：每章最早可在第几天触发（第1年=1-56天 … 第4年=169-224天），
# 且必须按顺序推进（恋爱线第九/十章可选，可跳过）。条件未满足时剧情延后，由 check_story_milestones 每日补发。
const CHAPTER_MIN_DAY: Dictionary = {
	1: 1, 2: 1, 3: 5, 4: 9, 5: 14, 6: 18, 7: 24, 8: 30, 9: 36, 10: 64,
	11: 42, 12: 60, 13: 85, 14: 92, 15: 113, 16: 125, 17: 140, 18: 155, 19: 172, 20: 196,
}


func get_chapter_prereq(ch_num: int) -> int:
	if ch_num <= 1:
		return 0
	if ch_num == 11:
		return 8
	return ch_num - 1


func can_trigger_chapter(ch_num: int) -> bool:
	if day < int(CHAPTER_MIN_DAY.get(ch_num, 1)):
		return false
	var pre: int = get_chapter_prereq(ch_num)
	if pre > 0 and not is_chapter_unlocked(pre):
		return false
	return true


func trigger_story_chapter(ch_num: int, force: bool = false) -> Dictionary:
	var ch: Dictionary = StoryManager.get_chapter(ch_num)
	if ch.is_empty():
		return {"ok": false, "msg": "未知章节"}
	if is_chapter_unlocked(ch_num):
		return {"ok": false, "msg": "该章节已触发"}
	if not force and not can_trigger_chapter(ch_num):
		return {"ok": false, "deferred": true, "msg": "章节时机未到"}
	unlocked_chapters.append(ch_num)
	story_chapter = maxi(story_chapter, ch_num)
	active_story = ch.duplicate(true)
	pending_ui_action = "open_story"
	if ch_num == 4:
		star_tide_unlocked = true
	if ch_num >= 5:
		unlock_handbook("story_complete")
	emit_fx("page", player_pos.x, player_pos.y, "", 0, "page")
	return {"ok": true, "chapter": ch_num, "story": active_story}


func resolve_story_choice(choice_idx: int = 0) -> Dictionary:
	if active_story.is_empty():
		return {"ok": false, "msg": "当前无进行中的剧情"}
	var ch: Dictionary = active_story
	var choices: Array = ch.get("choices", [])
	var picked: Dictionary = choices[clampi(choice_idx, 0, maxi(0, choices.size() - 1))] if not choices.is_empty() else {}
	var reply: String = String(picked.get("reply", "海风温柔地回应了你的心意。"))
	if bool(ch.get("is_replay", false)):
		emit_fx("heart", player_pos.x, player_pos.y, "重温海风信", 0, "chime")
		log_event(reply, false, true)
		active_story = {}
		return {"ok": true, "replay": true, "chapter": int(ch.get("chapter_num", story_chapter)), "reply": reply}
	var san_b: float = float(picked.get("san_bonus", 15.0))
	vitals["san"] = clampf(float(vitals["san"]) + san_b, 0.0, 100.0)
	var gift_id: String = String(picked.get("gift_item", ""))
	var gift_amt: int = int(picked.get("gift_amt", 0))
	if not gift_id.is_empty() and gift_amt > 0:
		add_item(gift_id, gift_amt)
	var vkey: String = String(picked.get("value_key", ""))
	var vpts: int = int(picked.get("value_pts", 0))
	if not vkey.is_empty() and vpts != 0:
		life_values[vkey] = int(life_values.get(vkey, 0)) + vpts
	story_log.push_front({
		"kind": "chapter",
		"title": ch.get("title", ""),
		"text": ch.get("summary", ""),
	})
	emit_fx("heart", player_pos.x, player_pos.y, "心情 +%d" % int(round(san_b)), int(round(san_b)), "chime")
	log_event(reply, false, true)
	active_story = {}
	return {"ok": true, "chapter": int(ch.get("chapter_num", story_chapter)), "reply": reply, "value_key": vkey, "value_pts": vpts}


func replay_story_chapter(ch_num: int) -> bool:
	if not is_chapter_unlocked(ch_num):
		return false
	var ch: Dictionary = StoryManager.get_chapter(ch_num)
	if ch.is_empty():
		return false
	var copy_ch: Dictionary = ch.duplicate(true)
	copy_ch["is_replay"] = true
	active_story = copy_ch
	pending_ui_action = "open_story"
	emit_fx("page", player_pos.x, player_pos.y, "", 0, "page")
	return true


func check_biome_discovery() -> String:
	var b: String = TerrainData.sample_biome(player_pos.x, player_pos.y)
	if not DISCOVERY_BIOMES.has(b) or bool(visited_biomes.get(b, false)):
		return ""
	visited_biomes[b] = true
	var info: Dictionary = DISCOVERY_BIOMES[b]
	vitals["san"] = clampf(float(vitals["san"]) + 8.0, 0.0, 100.0)
	biome_banner_text = "初抵 · " + String(info["name"])
	biome_banner_sub = String(info["sub"])
	biome_banner_timer = 4.6
	emit_fx("discover", player_pos.x, player_pos.y, String(info["name"]), 0, "discover")
	log_event("抵达秘境：%s（心情 +8）" % String(info["name"]), false, false)
	return b


func get_discovery_count() -> int:
	var cnt: int = 0
	for k in DISCOVERY_BIOMES.keys():
		if bool(visited_biomes.get(k, false)):
			cnt += 1
	return cnt


func interact_cat() -> Dictionary:
	var cx: float = float(cat_state.get("x", 16.5))
	var cz: float = float(cat_state.get("z", -16.0))
	var fed: bool = false
	var feed_item: String = ""
	for cid in ["CookedFish", "RawFish"]:
		if count_item(cid) > 0:
			feed_item = cid
			break
	if not feed_item.is_empty():
		remove_item(feed_item, 1)
		cat_state["affinity"] = int(cat_state.get("affinity", 1)) + 2
		cat_state["mood"] = "超满足"
		vitals["san"] = clampf(float(vitals["san"]) + 20.0, 0.0, 100.0)
		fed = true
		emit_fx("heart", cx, cz, "喵呜~ 最喜欢你啦", 2, "purr")
		log_event("喂食阿橘！亲密度 +2，心情 +20", false, true)
	else:
		cat_state["affinity"] = int(cat_state.get("affinity", 1)) + 1
		cat_state["mood"] = "呼噜呼噜"
		vitals["san"] = clampf(float(vitals["san"]) + 12.0, 0.0, 100.0)
		emit_fx("heart", cx, cz, "呼噜呼噜~", 1, "purr")
		log_event("摸摸阿橘！亲密度 +1，心情 +12", false, true)
	if not is_chapter_unlocked(1):
		trigger_story_chapter(1)
	return {"ok": true, "fed": fed, "affinity": int(cat_state["affinity"]), "msg": "阿橘开心极了！"}


func explore_cabin_room(room_id: String) -> Dictionary:
	if not cabin_rooms.has(room_id):
		return {"ok": false, "msg": "未知舱室"}
	var room: Dictionary = cabin_rooms[room_id]
	if not bool(room.get("unlocked", false)):
		return {"ok": false, "msg": "舱门尚未解锁"}
	if bool(room.get("searched", false)):
		return {"ok": false, "msg": "该舱室已搜刮完毕"}

	room["searched"] = true
	var msg: String = ""
	match room_id:
		"deck":
			add_item("CannedFood", 2)
			add_item("Tarp", 1)
			add_item("Plank", 2)
			cabin_rooms["captain"]["unlocked"] = true
			cabin_rooms["engine"]["unlocked"] = true
			emit_fx("loot", TerrainData.SHIPWRECK_HATCH_POS.x, TerrainData.SHIPWRECK_HATCH_POS.y, "CannedFood", 2, "pickup")
			msg = "搜刮甲板：罐头×2、帆布×1、木板×2！解锁船长室与轮机舱"
		"captain":
			add_item("BrassCompass", 1)
			add_item("CannedFood", 1)
			cabin_rooms["hold"]["unlocked"] = true
			unlock_handbook("explore_cabin")
			emit_fx("build", TerrainData.SHIPWRECK_HATCH_POS.x, TerrainData.SHIPWRECK_HATCH_POS.y, "BrassCompass", 1, "victory")
			if not is_chapter_unlocked(3):
				trigger_story_chapter(3)
			msg = "找到【航海铜罗盘】与罐头×1！底舱密室已解锁"
		"engine":
			add_item("RadioModule", 1)
			add_item("ScrapMetal", 2)
			unlock_handbook("explore_cabin")
			emit_fx("build", TerrainData.SHIPWRECK_HATCH_POS.x, TerrainData.SHIPWRECK_HATCH_POS.y, "RadioModule", 1, "victory")
			msg = "拆得【无线电核心】与废金属×2！"
		"hold":
			if not has_equip("FlarePart"):
				add_item("FlarePart", 1)
			add_item("Bandage", 2)
			add_item("NylonRope", 2)
			emit_fx("build", TerrainData.SHIPWRECK_HATCH_POS.x, TerrainData.SHIPWRECK_HATCH_POS.y, "Bandage", 2, "pickup")
			msg = "底舱丰收：信号弹组件、绷带×2、尼龙绳×2！"

	total_hours += 0.5
	day = int(floor(total_hours / 24.0)) + 1
	hour = fmod(total_hours, 24.0)
	recalc_env()
	stats["harvested"] = int(stats["harvested"]) + 1
	log_event(msg, false, true)
	return {"ok": true, "room": room_id, "msg": msg}


func board_or_disembark_raft(bid: int = -1) -> Dictionary:
	if in_raft:
		var shore: Vector2 = find_nearby_dock_pos(player_pos)
		if shore == Vector2.INF:
			set_toast("附近没有可登岸的沙滩或木栈桥！", true)
			return {"ok": false, "msg": "附近没有可登岸的沙滩或木栈桥"}
		# Keep raft moored cleanly near player in water
		for b in buildings:
			if int(b["id"]) == raft_id:
				b["x"] = player_pos.x
				b["z"] = player_pos.y
				b["y"] = TerrainData.sample_height(player_pos.x, player_pos.y)
				break
		in_raft = false
		player_pos = shore
		if TerrainData.sample_biome(shore.x, shore.y) in ["NorthLighthouse", "SouthCoralAtoll"]:
			unlock_handbook("outer_atolls")
		emit_fx("splash", shore.x, shore.y, "", 0, "splash")
		log_event("木筏靠岸，踏上陆地", false, true)
		return {"ok": true, "in_raft": false, "msg": "木筏靠岸"}

	# Boarding a Raft
	var target_id: int = bid
	var target_b: Dictionary = {}
	for b in buildings:
		if b["type"] == "Raft" and (target_id == -1 or int(b["id"]) == target_id):
			target_b = b
			break
	if target_b.is_empty():
		return {"ok": false, "msg": "未找到木筏"}
	in_raft = true
	raft_id = int(target_b["id"])
	player_pos = Vector2(float(target_b["x"]), float(target_b["z"]))
	# If low tide grounded the moored raft, gently push it seaward to the nearest sailable water
	if not TerrainData.is_sailable(player_pos.x, player_pos.y, tide_height):
		var g_r: Vector2 = TerrainData.sample_height_grad(player_pos.x, player_pos.y)
		if g_r.length() > 0.001:
			var sea_d: Vector2 = -g_r.normalized()
			for dist_n in [0.6, 1.2, 1.8, 2.5]:
				var np: Vector2 = player_pos + sea_d * float(dist_n)
				if TerrainData.is_sailable(np.x, np.y, tide_height) and bool(can_enter_position(np).get("ok", true)):
					player_pos = np
					target_b["x"] = np.x
					target_b["z"] = np.y
					target_b["y"] = TerrainData.sample_height(np.x, np.y)
					break
	emit_fx("splash", player_pos.x, player_pos.y, "", 0, "splash")
	log_event("登筏出海！驶向外海岛屿或海域边界", false, true)
	return {"ok": true, "in_raft": true, "msg": "登筏出海"}


func can_raft_escape() -> Dictionary:
	if not in_raft:
		return {"ok": false, "reason": "必须乘坐远航木筏"}
	if not TerrainData.is_open_sea_horizon(player_pos.x, player_pos.y):
		return {"ok": false, "reason": "需驶至外海边界"}
	if weather == "Typhoon":
		return {"ok": false, "reason": "强台风期间无法出海远航"}
	if not has_equip("BrassCompass"):
		return {"ok": false, "reason": "需要「航海铜罗盘」"}
	if count_fresh_water() < 2:
		return {"ok": false, "reason": "至少携带 2 份淡水/椰子"}
	if count_good_food() < 2:
		return {"ok": false, "reason": "至少携带 2 份熟食/罐头"}
	return {"ok": true, "reason": ""}


func attempt_raft_escape() -> Dictionary:
	var chk: Dictionary = can_raft_escape()
	if not chk["ok"]:
		set_toast(chk["reason"], true)
		return {"ok": false, "msg": chk["reason"]}
	end_state = "RaftVoyageVictory"
	emit_fx("build", player_pos.x, player_pos.y, "BrassCompass", 1, "victory")
	log_event("乘木筏破浪驶入航道——远航结局达成！", false, true)
	return {"ok": true, "ending": "RaftVoyageVictory", "msg": "破浪远航成功！"}


func interact_lighthouse() -> Dictionary:
	if lighthouse_repaired:
		return {"ok": false, "msg": "灯塔电台已修复"}
	if weather == "Typhoon":
		set_toast("强台风中无法检修灯塔！", true)
		return {"ok": false, "msg": "强台风中无法检修灯塔"}
	if not has_equip("RadioModule"):
		set_toast("需要「无线电核心」（沉船轮机舱）！", true)
		return {"ok": false, "msg": "需要无线电核心"}
	if count_item("ScrapMetal") < 2:
		set_toast("需要废金属 ×2 修复天线！", true)
		return {"ok": false, "msg": "需要废金属 x2"}
	remove_item("ScrapMetal", 2)
	lighthouse_repaired = true
	unlock_handbook("outer_atolls")
	unlock_handbook("story_complete")
	if not is_chapter_unlocked(5):
		trigger_story_chapter(5)
	end_state = "RadioRescueVictory"
	emit_fx("build", TerrainData.LIGHTHOUSE_POS.x, TerrainData.LIGHTHOUSE_POS.y, "RadioModule", 1, "victory")
	log_event("灯塔光束划破海面，小汐回应呼救——治愈真结局达成！", false, true)
	return {"ok": true, "ending": "RadioRescueVictory", "msg": "灯塔无线电呼救成功！"}


func interact_totem() -> Dictionary:
	if totem_activated:
		return {"ok": false, "msg": "图腾已回应祈愿"}
	totem_activated = true
	star_tide_unlocked = true
	add_item("SeaCharm", 1)
	add_item("CannedFood", 1)
	vitals["san"] = clampf(float(vitals["san"]) + 30.0, 0.0, 100.0)
	unlock_handbook("outer_atolls")
	emit_fx("heal", TerrainData.TOTEM_POS.x, TerrainData.TOTEM_POS.y, "SeaCharm", 1, "victory")
	if not is_chapter_unlocked(4):
		trigger_story_chapter(4)
	log_event("唤醒【珊瑚摇篮曲】！荧光星潮夜与海神符已解锁！", false, true)
	return {"ok": true, "msg": "获得珊瑚海神符与荧光星潮夜！"}


func trigger_random_event(force_kind: String = "") -> Dictionary:
	return MaritimeEvents.spawn_event(self, force_kind)


func resolve_active_event(choice_idx: int = 0) -> Dictionary:
	return MaritimeEvents.resolve_event(self, choice_idx)


func spawn_shore_drift() -> Vector2:
	var picks: Array = [
		["PlasticBottle", "PlasticBottle", 1],
		["Driftwood", "Plank", 1],
		["VineBundle", "Vine", 2],
		["ScrapCrate", "ScrapMetal", 1],
	]
	for _attempt in range(28):
		var ang: float = _rng.randf_range(0.0, TAU)
		var r: float = _rng.randf_range(31.0, 41.0)
		var dx: float = cos(ang) * r
		var dz: float = sin(ang) * r
		var dh: float = TerrainData.sample_height(dx, dz)
		if dh >= 0.02 and dh <= 0.55 and Vector2(dx, dz).distance_to(TerrainData.MERCHANT_POS) >= 5.0:
			var pick: Array = picks[_rng.randi() % picks.size()]
			_add_drift(pick[0], pick[1], int(pick[2]), dx, dz, true, _rng.randf_range(0.0, 6.28))
			return Vector2(dx, dz)
	return Vector2.INF


func spawn_sand_spout() -> Vector2:
	if sand_spouts.size() >= 3 or tide_height > 0.35:
		return Vector2.INF
	var obs_list: Array = get_solid_obstacles(false)
	for _i in range(28):
		var ang: float = _rng.randf_range(0.0, TAU)
		var rad: float = _rng.randf_range(14.0, 32.0)
		var sx: float = cos(ang) * rad
		var sz: float = sin(ang) * rad
		var sh: float = TerrainData.sample_height(sx, sz)
		var sp_p: Vector2 = Vector2(sx, sz)
		if sh >= tide_height + 0.02 and sh <= 0.42 and sp_p.distance_to(TerrainData.MERCHANT_POS) >= 5.0:
			var clear: bool = true
			for o in obs_list:
				if sp_p.distance_to(o["pos"]) < float(o["r"]) + 0.9:
					clear = false
					break
			if not clear:
				continue
			for sp in sand_spouts:
				if sp_p.distance_to(Vector2(float(sp["x"]), float(sp["z"]))) < 4.5:
					clear = false
					break
			if clear:
				sand_spouts.append({
					"id": _next_id,
					"x": sx,
					"z": sz,
					"ttl": 55.0,
					"seed": _rng.randf_range(0.0, 6.28),
				})
				_next_id += 1
				return sp_p
	return Vector2.INF


func dig_sand_spout(sid: int) -> Dictionary:
	for i in range(sand_spouts.size()):
		var sp: Dictionary = sand_spouts[i]
		if int(sp["id"]) != sid:
			continue
		var sx: float = float(sp["x"])
		var sz: float = float(sp["z"])
		sand_spouts.remove_at(i)
		var is_pearl: bool = _rng.randf() < 0.25
		var item_id: String = "PearlOyster" if is_pearl else "RazorClam"
		var amt: int = 1 if is_pearl else 2
		add_item(item_id, amt)
		var rec: Dictionary = _record_seafood_catch(item_id, amt, 1)
		stats["harvested"] = int(stats["harvested"]) + amt
		vitals["san"] = clampf(float(vitals["san"]) + 4.0, 0.0, 100.0)
		var iname: String = ItemDatabase.get_item(item_id).get("name", item_id)
		var msg: String = "挖开喷水眼：%s ×%d！" % [iname, amt]
		if bool(rec["is_record"]):
			msg += " · 新纪录 %.1fkg！" % float(rec["weight"])
		emit_fx("crit" if is_pearl else "splash", sx, sz, item_id, amt, "crit" if is_pearl else "pickup")
		log_event(msg, false, true)
		return {"ok": true, "item": item_id, "amt": amt, "pearl": is_pearl, "msg": msg}
	return {"ok": false, "msg": ""}


func spawn_buried_treasure(near_pos: Vector2 = Vector2.INF) -> Vector2:
	if not buried_treasure.is_empty():
		return Vector2(float(buried_treasure["x"]), float(buried_treasure["z"]))
	var center: Vector2 = player_pos if near_pos == Vector2.INF else near_pos
	var obs_list: Array = get_solid_obstacles(false)
	for _i in range(36):
		var ang: float = _rng.randf_range(0.0, TAU)
		var dist: float = _rng.randf_range(5.0, 12.0)
		var tp: Vector2 = center + Vector2(cos(ang) * dist, sin(ang) * dist)
		if tp.length() >= 34.0 or tp.distance_to(TerrainData.MERCHANT_POS) < 6.0:
			continue
		var th: float = TerrainData.sample_height(tp.x, tp.y)
		if th < 0.35 or th > 1.45:
			continue
		var clear: bool = true
		for o in obs_list:
			if tp.distance_to(o["pos"]) < float(o["r"]) + 1.1:
				clear = false
				break
		if not clear:
			continue
		var r_gold: int = _rng.randi_range(28, 52)
		var r_item: String = "PearlOyster" if _rng.randf() < 0.45 else "SeaUrchin"
		buried_treasure = {
			"id": _next_id,
			"x": tp.x,
			"z": tp.y,
			"reward_gold": r_gold,
			"reward_item": r_item,
			"announced": false,
		}
		_next_id += 1
		return tp
	return Vector2.INF


func dig_buried_treasure() -> Dictionary:
	if buried_treasure.is_empty():
		return {"ok": false, "msg": ""}
	var tx: float = float(buried_treasure["x"])
	var tz: float = float(buried_treasure["z"])
	var rg: int = int(buried_treasure.get("reward_gold", 35))
	var ri: String = String(buried_treasure.get("reward_item", "PearlOyster"))
	buried_treasure.clear()
	gold += rg
	add_item(ri, 1)
	var rec: Dictionary = _record_seafood_catch(ri, 1, 2)
	stats["harvested"] = int(stats["harvested"]) + 1
	vitals["san"] = clampf(float(vitals["san"]) + 10.0, 0.0, 100.0)
	if not cat_state.is_empty():
		cat_state["sniff_cd"] = 95.0
		cat_state["state"] = "sit"
		cat_state["is_moving"] = false
		cat_state["mood"] = "超满足"
	var iname: String = ItemDatabase.get_item(ri).get("name", ri)
	var total_g: int = rg + int(rec["star_bonus"])
	var msg: String = "★ 挖出阿橘的宝藏！%s ×1 (+%d金)" % [iname, total_g]
	if bool(rec["is_record"]):
		msg += " · 新纪录 %.1fkg！" % float(rec["weight"])
	emit_fx("crit", tx, tz, ri, 1, "coin")
	emit_fx("heart", tx, tz, "喵呜！被你挖到啦！", 0, "")
	log_event(msg, false, true)
	return {"ok": true, "gold": total_g, "item": ri, "msg": msg}


func catch_crab(cid: int) -> Dictionary:
	for c in crabs:
		if int(c["id"]) == cid and bool(c["alive"]):
			c["alive"] = false
			c["fleeing"] = false
			c["respawn_h"] = 24.0
			var is_g: bool = bool(c.get("golden", false))
			if is_g:
				gold += 18
				add_item("BlueCrab", 2)
				var rec_g: Dictionary = _record_seafood_catch("BlueCrab", 2, 2)
				stats["harvested"] = int(stats["harvested"]) + 2
				var total_g: int = 18 + int(rec_g["star_bonus"])
				emit_fx("crit", float(c["x"]), float(c["z"]), "BlueCrab", 2, "coin")
				var gmsg: String = "★ 捕获金色招财蟹！肥青蟹 ×2 (+%d金)" % total_g
				if bool(rec_g["is_record"]):
					gmsg += " · 新纪录 %.1fkg！" % float(rec_g["weight"])
				log_event(gmsg, false, true)
				return {"ok": true, "golden": true, "gold": total_g, "msg": gmsg, "pinched": false}
			add_item("Clam", 2)
			_record_seafood("Clam", 2)
			stats["harvested"] = int(stats["harvested"]) + 1
			var armed: bool = has_equip("StoneKnife") or spear_tier() > 0 or cozy_mode
			emit_fx("splash", float(c["x"]), float(c["z"]), "Clam", 2, "splash")
			if not armed and _rng.randf() < 0.35:
				vitals["wound"] = clampf(float(vitals["wound"]) + 14.0, 0.0, 100.0)
				emit_fx("hurt", player_pos.x, player_pos.y, "Bandage", -14, "hurt")
				log_event("捕获海蟹（被蟹钳划伤！）", true, false)
				return {"ok": true, "golden": false, "msg": "捕获海蟹 x2（被夹伤！）", "pinched": true}
			log_event("捕获海蟹！获得贝蟹 x2", false, true)
			return {"ok": true, "golden": false, "msg": "捕获海蟹！获得贝蟹 x2", "pinched": false}
	return {"ok": false, "msg": ""}


func spear_fish(fid: int) -> Dictionary:
	for f in fish_schools:
		if int(f["id"]) == fid and bool(f["alive"]):
			var st: int = spear_tier()
			if st <= 0:
				set_toast("需制作石矛或铁鱼叉", true)
				emit_fx("warn", float(f["x"]), float(f["z"]), "", 0, "warn")
				return {"ok": false, "msg": "需制作石矛或铁鱼叉"}
			f["alive"] = false
			f["respawn_h"] = 18.0
			var yield_cnt: int = 1 if st == 1 else 2
			add_item("RawFish", yield_cnt)
			stats["harvested"] = int(stats["harvested"]) + 1
			emit_fx("splash", float(f["x"]), float(f["z"]), "RawFish", yield_cnt, "splash")
			log_event("鱼叉刺中礁鱼 x%d！" % yield_cnt, false, true)
			return {"ok": true, "msg": "鱼叉刺中礁鱼 x%d！" % yield_cnt}
	return {"ok": false, "msg": ""}


func pickup_drift(did: int) -> Dictionary:
	for i in range(drift_items.size()):
		if int(drift_items[i]["id"]) == did:
			var d: Dictionary = drift_items[i]
			drift_items.remove_at(i)
			add_item(d["item"], int(d["amt"]))
			stats["drift"] = int(stats["drift"]) + 1
			unlock_handbook("pickup_drift")
			var iname: String = ItemDatabase.get_item(d["item"]).get("name", d["item"])
			var msg: String = "打捞漂流物：获得 %s x%d" % [iname, int(d["amt"])]
			emit_fx("loot", float(d["x"]), float(d["z"]), d["item"], int(d["amt"]), "pickup")
			log_event(msg, false, true)
			return {"ok": true, "msg": msg}
	return {"ok": false, "msg": "漂流物不存在"}


func harvest_node(nid: int) -> Dictionary:
	for n in nodes:
		if int(n["id"]) == nid:
			if int(n["ch"]) <= 0:
				return {"ok": false, "msg": "该资源已采尽"}
			var bonus: int = 1 if has_equip("StoneKnife") else 0
			if n["kind"] == "TideClamRock" and tide_height > 0.35:
				set_toast("高潮淹没礁石，退潮后再来！", true)
				return {"ok": false, "msg": "高潮淹没礁石，退潮后再来赶海！"}
			n["ch"] = int(n["ch"]) - 1
			if int(n["ch"]) <= 0:
				var rg_h: float = 0.0
				match String(n["kind"]):
					"PalmTree":
						rg_h = 48.0
					"BambooCluster":
						rg_h = 36.0
					"BerryBush", "HerbTuft":
						rg_h = 28.0
					"TideClamRock":
						rg_h = 20.0
					"FlintBoulder":
						rg_h = 72.0
					_:
						rg_h = 0.0
				n["regrow_h"] = rg_h
				n["regrow_max_h"] = rg_h
			stats["harvested"] = int(stats["harvested"]) + 1
			var nx: float = float(n["x"])
			var nz: float = float(n["z"])
			var msg: String = ""
			match n["kind"]:
				"PalmTree":
					add_item("PalmFrond", 2 + bonus)
					add_item("Stick", 1 + bonus)
					add_item("Coconut", 1)
					emit_fx("chop", nx, nz, "Coconut", 1, "chop")
					emit_fx("loot", nx + 0.5, nz, "PalmFrond", 2 + bonus, "")
					msg = "采集椰树：获得棕榈叶、树枝与青椰子！"
				"BambooCluster":
					add_item("Bamboo", 2 + bonus)
					add_item("Vine", 1)
					emit_fx("chop", nx, nz, "Bamboo", 2 + bonus, "chop")
					msg = "砍伐竹丛：获得竹子 x%d、藤蔓 x1" % (2 + bonus)
				"FlintBoulder":
					add_item("Flint", 2)
					emit_fx("clink", nx, nz, "Flint", 2, "clink")
					msg = "敲击岩块：获得燧石片 x2"
				"BerryBush":
					add_item("WildBerry", 2 + bonus)
					emit_fx("chop", nx, nz, "WildBerry", 2 + bonus, "pickup")
					msg = "采摘浆果：获得野浆果 x%d" % (2 + bonus)
				"HerbTuft":
					add_item("Herb", 2)
					emit_fx("chop", nx, nz, "Herb", 2, "pickup")
					msg = "采集草药：获得止血草药 x2"
				"TideClamRock":
					add_item("Clam", 2)
					var st: int = spear_tier()
					if st > 0:
						add_item("RawFish", st)
						emit_fx("splash", nx, nz, "RawFish", st, "splash")
					else:
						emit_fx("splash", nx, nz, "Clam", 2, "splash")
					msg = "赶海收获贝类%s" % ("与海鱼！" if st > 0 else "！")
				"ShipwreckCrate":
					if not has_equip("FlarePart") and nx > 60.0:
						add_item("FlarePart", 1)
						add_item("ScrapMetal", 2)
						add_item("Plank", 2)
						add_item("NylonRope", 1)
						unlock_handbook("outer_reef")
						emit_fx("build", nx, nz, "FlarePart", 1, "victory")
						msg = "找到【求救信号弹组件】！"
					else:
						add_item("Plank", 2)
						add_item("ScrapMetal", 1)
						add_item("PlasticBottle", 1)
						emit_fx("chop", nx, nz, "Plank", 2, "build")
						msg = "搜刮沉船残骸：获得木板 x2！"
			log_event(msg, false, true)
			return {"ok": true, "msg": msg}
	return {"ok": false, "msg": "目标不存在"}


func interact_building(bid: int) -> Dictionary:
	for b in buildings:
		if int(b["id"]) == bid:
			var btype: String = b["type"]
			var bx: float = float(b["x"])
			var bz: float = float(b["z"])
			if FloatingBaseSystem.is_floating_building(btype):
				return FloatingBaseSystem.interact_floating_building(self, b)
			if btype == "WaterStill" and float(b["water"]) >= 1.0:
				var q: int = int(floor(float(b["water"])))
				b["water"] = float(b["water"]) - float(q)
				add_item("FreshWaterBottle", q)
				emit_fx("splash", bx, bz, "FreshWaterBottle", q, "pickup")
				var msg: String = "收取干净淡水瓶 x%d！" % q
				log_event(msg, false, true)
				return {"ok": true, "msg": msg}
			if btype == "TideFishTrap" and int(b["fish"]) > 0:
				var f: int = int(b["fish"])
				b["fish"] = 0
				add_item("RawFish", f)
				emit_fx("splash", bx, bz, "RawFish", f, "splash")
				var msg2: String = "收取潮汐鱼笼：生鱼 x%d！" % f
				log_event(msg2, false, true)
				return {"ok": true, "msg": msg2}
			if btype == "Campfire":
				if float(b["y"]) < tide_height + 0.12:
					set_toast("篝火正被潮水淹没！", true)
					return {"ok": false, "msg": "篝火正被潮水淹没，无法点燃！"}
				# Diegetic direct roasting when lit and holding raw food!
				if bool(b["is_lit"]) and count_item("RawFish") > 0:
					remove_item("RawFish", 1)
					add_item("CookedFish", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "CookedFish", 1, "roast")
					log_event("篝火烤熟一条鲜鱼！", false, true)
					return {"ok": true, "msg": "篝火烤熟一条鲜鱼！"}
				if bool(b["is_lit"]) and count_item("Clam") >= 2:
					remove_item("Clam", 2)
					add_item("CookedFish", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "CookedFish", 1, "roast")
					log_event("篝火烤熟鲜贝！", false, true)
					return {"ok": true, "msg": "篝火烤熟鲜贝！"}
				if remove_item("Stick", 1) or remove_item("PalmFrond", 1) or remove_item("Bamboo", 1):
					b["is_lit"] = true
					b["fuel"] = minf(480.0, float(b["fuel"]) + 60.0)
					emit_fx("roast", bx, bz, "", 0, "roast")
					log_event("添柴成功！", false, true)
					return {"ok": true, "msg": "添柴成功，篝火熊熊燃烧！"}
				set_toast("缺少燃料！", true)
				return {"ok": false, "msg": "缺少燃料！"}
			if btype == "DryingRack" and count_item("RawFish") > 0:
				remove_item("RawFish", 1)
				add_item("DriedFish", 1)
				stats["crafted"] = int(stats["crafted"]) + 1
				emit_fx("loot", bx, bz, "DriedFish", 1, "pickup")
				log_event("制成风干鱼肉！", false, true)
				return {"ok": true, "msg": "制成风干鱼肉！"}
			if btype == "Raft":
				return board_or_disembark_raft(bid)
			if btype == "Hammock":
				if weather == "Typhoon" and not cozy_mode:
					set_toast("强台风肆虐，快躲进木屋避风！", true)
					return {"ok": false, "msg": "强台风中无法在吊床小憩"}
				var woke_typhoon: bool = false
				var step_h: float = 0.25
				for _si in range(8):
					var prev_w: String = weather
					total_hours += step_h
					day = int(floor(total_hours / 24.0)) + 1
					hour = fmod(total_hours, 24.0)
					recalc_env()
					_tick_vitals_and_buildings(step_h, step_h * (REAL_SECONDS_PER_DAY / 24.0))
					if prev_w != "Typhoon" and weather == "Typhoon" and not cozy_mode:
						woke_typhoon = true
						log_event("强台风登陆将你从吊床惊醒！", true, false)
						break
					if end_state != "Playing":
						break
				if not woke_typhoon and end_state == "Playing":
					vitals["san"] = clampf(float(vitals["san"]) + 25.0, 0.0, 100.0)
					vitals["hp"] = clampf(float(vitals["hp"]) + 15.0, 0.0, 100.0)
					emit_fx("heart", bx, bz, "海风真舒服", 2, "chime")
					log_event("在海风吊床上小憩了 2 小时，心情舒畅！", false, true)
				return {"ok": true, "woke_early": woke_typhoon, "msg": "强台风将你惊醒！" if woke_typhoon else "在海风吊床上小憩了 2 小时！"}
			if btype == "WindChime":
				if total_hours < float(b.get("cd_until", 0.0)):
					var rem_w: float = float(b["cd_until"]) - total_hours
					var mw: String = "稍作歇息，约 %.1f 小时后再来感受海风" % rem_w
					set_toast(mw, true)
					return {"ok": false, "msg": mw}
				b["cd_until"] = total_hours + 4.0
				vitals["san"] = clampf(float(vitals["san"]) + 10.0, 0.0, 100.0)
				emit_fx("heart", bx, bz, "叮铃~ 心静下来了", 1, "chime")
				log_event("轻拨贝壳风铃，海风奏起清脆五声音阶。", false, true)
				return {"ok": true, "msg": "贝壳风铃清响，心情 +10！"}
			if btype == "CrewBarracks":
				if is_expedition_ready():
					return claim_expedition()
				return open_fleet_ui()
			if btype == "FishMarketStall":
				if is_expedition_ready():
					return claim_expedition()
				if harbor_tribute_gold > 0 or not harbor_tribute_items.is_empty():
					return collect_harbor_tribute()
				return interact_merchant()
			if btype == "WatchTower":
				if total_hours < float(b.get("cd_until", 0.0)):
					var rem_t: float = float(b["cd_until"]) - total_hours
					var mt: String = "稍作歇息，约 %.1f 小时后再来感受海风" % rem_t
					set_toast(mt, true)
					return {"ok": false, "msg": mt}
				b["cd_until"] = total_hours + 4.0
				vitals["san"] = clampf(float(vitals["san"]) + 10.0, 0.0, 100.0)
				emit_fx("heart", bx, bz, "海风视野开阔！", 1, "chime")
				log_event("登上港口瞭望塔远眺群岛，海风拂面，心情 +10！", false, true)
				return {"ok": true, "msg": "登塔远眺，心情 +10！"}
			if btype == "HarborLantern":
				if total_hours < float(b.get("cd_until", 0.0)):
					var rem_l: float = float(b["cd_until"]) - total_hours
					var ml: String = "稍作歇息，约 %.1f 小时后再来感受海风" % rem_l
					set_toast(ml, true)
					return {"ok": false, "msg": ml}
				b["cd_until"] = total_hours + 4.0
				vitals["san"] = clampf(float(vitals["san"]) + 6.0, 0.0, 100.0)
				emit_fx("heart", bx, bz, "港灯暖融融~", 1, "chime")
				return {"ok": true, "msg": "擦亮防风港灯，海湾一片暖意，心情 +6！"}
			if btype == "FlowerArch":
				if total_hours < float(b.get("cd_until", 0.0)):
					var rem_f: float = float(b["cd_until"]) - total_hours
					var mf: String = "稍作歇息，约 %.1f 小时后再来感受海风" % rem_f
					set_toast(mf, true)
					return {"ok": false, "msg": mf}
				b["cd_until"] = total_hours + 4.0
				vitals["san"] = clampf(float(vitals["san"]) + 8.0, 0.0, 100.0)
				emit_fx("heart", bx, bz, "扶桑花香扑面~", 1, "chime")
				return {"ok": true, "msg": "漫步扶桑海风花门下，心情 +8！"}
			if btype == "ShellFountain":
				if total_hours < float(b.get("cd_until", 0.0)):
					var rem_s: float = float(b["cd_until"]) - total_hours
					var ms: String = "山泉蓄水中，约 %.1f 小时后再来饮用" % rem_s
					set_toast(ms, true)
					return {"ok": false, "msg": ms}
				b["cd_until"] = total_hours + (3.0 if cozy_mode else 6.0)
				vitals["hyd"] = clampf(float(vitals["hyd"]) + 25.0, 0.0, 100.0)
				vitals["san"] = clampf(float(vitals["san"]) + 8.0, 0.0, 100.0)
				emit_fx("splash", bx, bz, "FreshWaterBottle", 1, "splash")
				log_event("捧饮珊瑚贝壳泉的清冽山泉：水分 +25，心情 +8！", false, true)
				return {"ok": true, "msg": "捧饮珊瑚山泉：水分 +25，心情 +8！"}
			if btype == "CargoWarehouse":
				if is_expedition_ready():
					return claim_expedition()
				if harbor_tribute_gold > 0 or not harbor_tribute_items.is_empty():
					return collect_harbor_tribute()
				return open_fleet_ui()
			if btype == "ArchipelagoMonument":
				return celebrate_harbor_lord()
			if btype == "SeafoodKitchen":
				if count_item("GoldenTuna") >= 1 and count_item("LuminousSquid") >= 1:
					remove_item("GoldenTuna", 1)
					remove_item("LuminousSquid", 1)
					add_item("TunaSashimi", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "TunaSashimi", 1, "tea_clink")
					log_event("切出晶莹丰腴的金枪鱼刺身拼盘！", false, true)
					return {"ok": true, "msg": "烹制出金枪鱼刺身拼盘！"}
				if count_item("PearlOyster") >= 1 and count_item("SeaUrchin") >= 1 and count_item("Coconut") >= 1:
					remove_item("PearlOyster", 1)
					remove_item("SeaUrchin", 1)
					remove_item("Coconut", 1)
					add_item("PearlChowder", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "PearlChowder", 1, "tea_clink")
					log_event("慢炖出浓郁鲜美的翡翠珍珠海皇煲！", false, true)
					return {"ok": true, "msg": "烹制出翡翠珍珠海皇煲！"}
				if count_item("SeaBream") >= 1 and count_item("BlueCrab") >= 1 and count_item("SeaUrchin") >= 1:
					remove_item("SeaBream", 1)
					remove_item("BlueCrab", 1)
					remove_item("SeaUrchin", 1)
					add_item("SeafoodFeast", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "SeafoodFeast", 1, "tea_clink")
					log_event("烹制出金光诱人的豪华海鲜拼盘！", false, true)
					return {"ok": true, "msg": "烹制出豪华海鲜拼盘！"}
				if count_item("SeaUrchin") >= 1 and count_item("Clam") >= 2:
					remove_item("SeaUrchin", 1)
					remove_item("Clam", 2)
					add_item("UniBowl", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "UniBowl", 1, "tea_clink")
					log_event("烹制出鲜甜丰润的海胆鲜贝盖饭！", false, true)
					return {"ok": true, "msg": "烹制出海胆鲜贝盖饭！"}
				if count_item("BlueCrab") >= 1 and count_item("RazorClam") >= 1:
					remove_item("BlueCrab", 1)
					remove_item("RazorClam", 1)
					add_item("GrilledCrab", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "GrilledCrab", 1, "roast")
					log_event("炭烤出香喷喷的花蟹！", false, true)
					return {"ok": true, "msg": "烹制出炭烤花蟹！"}
				if count_item("RawFish") >= 1:
					remove_item("RawFish", 1)
					add_item("CookedFish", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "CookedFish", 1, "roast")
					log_event("在料理台香煎了一条鲜鱼！", false, true)
					return {"ok": true, "msg": "香煎出烤鱼！"}
				if count_item("WildBerry") >= 2 and count_item("FreshWaterBottle") >= 1:
					remove_item("WildBerry", 2)
					remove_item("FreshWaterBottle", 1)
					add_item("BerryTea", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "BerryTea", 1, "tea_clink")
					log_event("在料理台煮出浆果花茶！", false, true)
					return {"ok": true, "msg": "熬煮出浆果花茶！"}
				vitals["san"] = clampf(float(vitals["san"]) + 8.0, 0.0, 100.0)
				emit_fx("heart", bx, bz, "海风灶火真香~", 1, "pickup")
				return {"ok": true, "msg": "闻着海风炉火放松一下，心情 +8"}
			if btype == "TeaStove":
				if count_item("WildBerry") >= 2 and count_item("FreshWaterBottle") >= 1:
					remove_item("WildBerry", 2)
					remove_item("FreshWaterBottle", 1)
					add_item("BerryTea", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "BerryTea", 1, "tea_clink")
					log_event("熬煮出一杯热气腾腾的浆果花茶！", false, true)
					return {"ok": true, "msg": "熬煮出浆果花茶！"}
				if count_item("Herb") >= 1 and count_item("Coconut") >= 1:
					remove_item("Herb", 1)
					remove_item("Coconut", 1)
					add_item("BerryTea", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "BerryTea", 1, "tea_clink")
					log_event("熬煮出一杯清香暖胃的草药椰茶！", false, true)
					return {"ok": true, "msg": "熬煮出草药椰茶！"}
				if count_item("Coconut") >= 1 and count_item("Clam") >= 2:
					remove_item("Coconut", 1)
					remove_item("Clam", 2)
					add_item("CoconutSoup", 1)
					stats["crafted"] = int(stats["crafted"]) + 1
					emit_fx("roast", bx, bz, "CoconutSoup", 1, "tea_clink")
					log_event("炖煮出一碗奶白喷香的椰香暖汤！", false, true)
					return {"ok": true, "msg": "炖煮出椰香暖汤！"}
				vitals["san"] = clampf(float(vitals["san"]) + 6.0, 0.0, 100.0)
				emit_fx("heart", bx, bz, "暖呼呼的茶灶", 1, "pickup")
				return {"ok": true, "msg": "烤暖手心，心情 +6（浆果×2+淡水 / 草药+椰子可煮茶）"}
			if btype == "SignalBeacon":
				if weather == "Typhoon":
					set_toast("强台风中无法点燃烽火！", true)
					return {"ok": false, "msg": "强台风肆虐中，无法点燃求救烽火！"}
				if not has_equip("FireDrill"):
					set_toast("需要「钻木取火器」！", true)
					return {"ok": false, "msg": "需要持有「钻木取火器」才能点燃火山烽火台！"}
				b["is_lit"] = true
				unlock_handbook("escape_beacon")
				end_state = "EscapedVictory"
				emit_fx("build", bx, bz, "FlarePart", 1, "victory")
				log_event("火山烽火直冲云霄——逃生成功！", false, true)
				return {"ok": true, "msg": "求救烽火已点燃，逃生成功！"}
			if float(b["dur"]) < float(b["max_dur"]):
				if remove_item("Plank", 1):
					b["dur"] = minf(float(b["max_dur"]), float(b["dur"]) + 90.0)
					emit_fx("build", bx, bz, "", 0, "build")
					log_event("木板加固完成！", false, true)
					return {"ok": true, "msg": "用沉船木板加固完成！"}
				if remove_item("Stick", 1) or remove_item("PalmFrond", 1):
					b["dur"] = minf(float(b["max_dur"]), float(b["dur"]) + 45.0)
					emit_fx("build", bx, bz, "", 0, "build")
					log_event("临时加固完成！", false, true)
					return {"ok": true, "msg": "临时加固完成！"}
				set_toast("缺少加固材料！", true)
				return {"ok": false, "msg": "缺少加固材料！"}
	return {"ok": false, "msg": ""}


func drink_water() -> Dictionary:
	var pick: String = "BerryTea" if count_item("BerryTea") > 0 else ("FreshWaterBottle" if count_item("FreshWaterBottle") > 0 else ("Coconut" if count_item("Coconut") > 0 else ""))
	if pick.is_empty():
		set_toast("没有淡水或椰子！", true)
		return {"ok": false, "msg": "没有淡水或椰子！"}
	remove_item(pick, 1)
	var d: Dictionary = ItemDatabase.get_item(pick)
	vitals["hyd"] = clampf(float(vitals["hyd"]) + float(d.get("hyd", 0.0)), 0.0, 100.0)
	vitals["hun"] = clampf(float(vitals["hun"]) + float(d.get("hun", 0.0)), 0.0, 100.0)
	vitals["nut"] = clampf(float(vitals["nut"]) + float(d.get("nut", 0.0)), 0.0, 100.0)
	vitals["san"] = clampf(float(vitals["san"]) + float(d.get("san", 0.0)), 0.0, 100.0)
	var msg: String = "饮用 %s（水分 +%d）" % [d["name"], int(d.get("hyd", 0))]
	log_event(msg, false, true)
	return {"ok": true, "msg": msg}


func eat_food() -> Dictionary:
	var order: Array = ["TunaSashimi", "PearlChowder", "SeafoodFeast", "UniBowl", "GrilledCrab", "CoconutSoup", "CannedFood", "CookedFish", "DriedFish", "WildBerry", "Coconut", "Clam", "RawFish"]
	var pick: String = ""
	for cid in order:
		if count_item(cid) > 0:
			pick = cid
			break
	if pick.is_empty():
		set_toast("没有可食用的食物！", true)
		return {"ok": false, "msg": "没有可食用的食物！"}
	remove_item(pick, 1)
	var d: Dictionary = ItemDatabase.get_item(pick)
	vitals["hyd"] = clampf(float(vitals["hyd"]) + float(d.get("hyd", 0.0)), 0.0, 100.0)
	vitals["hun"] = clampf(float(vitals["hun"]) + float(d.get("hun", 0.0)), 0.0, 100.0)
	vitals["nut"] = clampf(float(vitals["nut"]) + float(d.get("nut", 0.0)), 0.0, 100.0)
	vitals["san"] = clampf(float(vitals["san"]) + float(d.get("san", 0.0)), 0.0, 100.0)
	vitals["hp"] = clampf(float(vitals["hp"]) + float(d.get("hp", 0.0)), 0.0, 100.0)
	var bad: bool = float(d.get("hp", 0.0)) < 0.0
	var msg: String = "食用 %s（饱腹 +%d）" % [d["name"], int(d.get("hun", 0))]
	log_event(msg, bad, not bad)
	return {"ok": true, "msg": msg}


func heal_wound() -> Dictionary:
	var pick: String = "Bandage" if count_item("Bandage") > 0 else ("Herb" if count_item("Herb") > 0 else "")
	if pick.is_empty():
		set_toast("没有草药或绷带！", true)
		return {"ok": false, "msg": "没有草药或绷带！"}
	remove_item(pick, 1)
	var d: Dictionary = ItemDatabase.get_item(pick)
	vitals["wound"] = clampf(float(vitals["wound"]) - float(d.get("heal", 0.0)), 0.0, 100.0)
	vitals["hp"] = clampf(float(vitals["hp"]) + float(d.get("hp", 0.0)), 0.0, 100.0)
	var msg: String = "使用 %s 包扎（创伤 -%d）" % [d["name"], int(d.get("heal", 0))]
	log_event(msg, false, true)
	return {"ok": true, "msg": msg}


func drink_seawater() -> Dictionary:
	vitals["hyd"] = clampf(float(vitals["hyd"]) - 16.0, 0.0, 100.0)
	vitals["hp"] = clampf(float(vitals["hp"]) - 8.0, 0.0, 100.0)
	log_event("喝下海水后恶心脱水！（水分 -16，健康 -8）", true, false)
	return {"ok": true, "msg": "喝下海水后恶心脱水！"}


func sleep_hours(hours_req: float) -> Dictionary:
	if best_shelter_factor() < 0.5 and not near_lit_fire():
		set_toast("需要靠近庇护所或燃烧篝火才能安心睡觉！", true)
		return {"ok": false, "msg": "需要靠近庇护所或燃烧篝火才能安心睡觉！"}
	var steps: int = int(ceil(hours_req * 4.0))
	var step_h: float = hours_req / float(steps)
	var woke_early: bool = false
	for _i in range(steps):
		var before_w: String = weather
		total_hours += step_h
		day = int(floor(total_hours / 24.0)) + 1
		hour = fmod(total_hours, 24.0)
		recalc_env()
		_tick_vitals_and_buildings(step_h, step_h * (REAL_SECONDS_PER_DAY / 24.0))
		if before_w != "Typhoon" and weather == "Typhoon":
			woke_early = true
			log_event("强台风登陆将你惊醒！快检查庇护所耐久！", true, false)
			break
		if end_state != "Playing":
			break
	if not woke_early and end_state == "Playing":
		vitals["san"] = clampf(float(vitals["san"]) + 14.0, 0.0, 100.0)
		if cozy_mode:
			vitals["hyd"] = maxf(float(vitals["hyd"]), 90.0)
			vitals["hun"] = maxf(float(vitals["hun"]), 90.0)
			vitals["nut"] = maxf(float(vitals["nut"]), 86.0)
			vitals["hp"] = 100.0
		log_event("安稳休息了 %.0f 小时，精神饱满。" % hours_req, false, true)
	return {"ok": true, "woke_early": woke_early}


func sleep_rest() -> Dictionary:
	# 夜间睡觉自动睡到次日 06:00 清晨（避免醒在凌晨 02:37），白天小憩 4 小时
	if hour >= 19.0:
		return sleep_hours(maxf(4.0, 24.0 - hour + 6.0))
	if hour < 5.0:
		return sleep_hours(maxf(2.0, 6.0 - hour))
	return sleep_hours(4.0)


func tick(dt: float) -> void:
	if toast_timer > 0.0:
		toast_timer -= dt
		if toast_timer <= 0.0:
			toast_message = ""
	if biome_banner_timer > 0.0:
		biome_banner_timer = maxf(0.0, biome_banner_timer - dt)
	if memory_whisper_timer > 0.0:
		memory_whisper_timer = maxf(0.0, memory_whisper_timer - dt)
	if end_state != "Playing":
		return
	check_biome_discovery()
	var scaled_dt: float = dt * time_scale
	var game_hrs: float = (scaled_dt / REAL_SECONDS_PER_DAY) * 24.0
	total_hours += game_hrs
	day = int(floor(total_hours / 24.0)) + 1
	hour = fmod(total_hours, 24.0)
	recalc_env()
	_tick_vitals_and_buildings(game_hrs, scaled_dt)


func _tick_vitals_and_buildings(game_hrs: float, scaled_dt: float) -> void:
	var py: float = TerrainData.sample_height(player_pos.x, player_pos.y)
	var on_pier: bool = is_on_wooden_pier(player_pos)
	var in_water: bool = (not in_raft) and (not on_pier) and (py < tide_height - 0.08)
	var shelter: float = best_shelter_factor()
	var warmed: bool = near_lit_fire()
	vitals["in_water"] = in_water
	vitals["sheltered"] = shelter >= 0.5
	vitals["warmed"] = warmed

	# Gentle automatic rising-tide shore rescue so a player can never stay trapped in deep water or a submerged sandbar ridge
	if (not in_raft) and (not on_pier) and py < tide_height - 0.48:
		var rescue_grad: Vector2 = TerrainData.sample_height_grad(player_pos.x, player_pos.y)
		var push_dir: Vector2 = rescue_grad.normalized() if rescue_grad.length() > 0.005 else Vector2.ZERO
		if push_dir == Vector2.ZERO or TerrainData.sample_height(player_pos.x + push_dir.x * 3.5, player_pos.y + push_dir.y * 3.5) < tide_height - 0.25:
			var islands: Array = [
				[Vector2.ZERO, 38.0, "home_bay"],
				[TerrainData.REEF_CENTER, 13.0, "east_reef"],
				[TerrainData.NORTH_ISLAND, 14.0, "north_lighthouse"],
				[TerrainData.SOUTH_ISLAND, 14.0, "south_coral"],
				[TerrainData.WEST_ISLAND, 14.0, "west_mist"],
				[TerrainData.SPRING_ISLAND, 15.0, "spring_isle"],
			]
			var best_c: Vector2 = Vector2.ZERO
			var best_sd: float = 99999.0
			for isl in islands:
				if not is_sector_unlocked(String(isl[2])):
					continue
				var ctr: Vector2 = isl[0]
				var sd: float = maxf(0.0, player_pos.distance_to(ctr) - float(isl[1]))
				if sd < best_sd:
					best_sd = sd
					best_c = ctr
			push_dir = (best_c - player_pos).normalized() if player_pos.distance_to(best_c) > 0.1 else Vector2(-1.0, 0.0)
		var next_p: Vector2 = player_pos + push_dir * minf(0.8, maxf(0.08, 3.5 * scaled_dt))
		player_pos = Vector2(
			clampf(next_p.x, TerrainData.WORLD_MIN_X + 4.0, TerrainData.WORLD_MAX_X - 4.0),
			clampf(next_p.y, TerrainData.WORLD_MIN_Z + 4.0, TerrainData.WORLD_MAX_Z - 4.0)
		)
		py = TerrainData.sample_height(player_pos.x, player_pos.y)
		if toast_timer <= 0.0:
			set_toast("涨潮了，海浪将你温柔推回岸边", false)

	# Sync moored Raft building position while sailing
	if in_raft and raft_id >= 0:
		for b_r in buildings:
			if int(b_r["id"]) == raft_id:
				b_r["x"] = player_pos.x
				b_r["z"] = player_pos.y
				b_r["y"] = py
				break

	# Buildings tick
	var is_high_now: bool = tide_height >= 0.25
	for b in buildings:
		var btype: String = b["type"]
		if btype == "Campfire" and b["is_lit"]:
			if float(b["y"]) < tide_height + 0.10:
				b["is_lit"] = false
				b["fuel"] = 0.0
				log_event("涨潮海水淹没了低洼处的石环篝火，火堆熄灭了！", true, false)
			else:
				var burn_mult: float = 1.0 + rain_intensity * 1.4
				b["fuel"] = maxf(0.0, float(b["fuel"]) - scaled_dt * burn_mult)
				if float(b["fuel"]) <= 0.0:
					b["is_lit"] = false
		elif btype == "WaterStill":
			var rate: float = 0.65 if rain_intensity > 0.3 else 0.25
			b["water"] = minf(3.0, float(b["water"]) + rate * game_hrs)
		elif btype == "TideFishTrap":
			if _last_tide_was_high and not is_high_now and int(b["fish"]) < 3:
				b["fish"] = int(b["fish"]) + 1
				log_event("退潮了！潮汐鱼笼捕获了一条鲜鱼！", false, true)
		if weather == "Typhoon" and not cozy_mode:
			var wres: float = float(ItemDatabase.get_building(btype).get("wind_res", 0.5))
			b["dur"] = maxf(0.0, float(b["dur"]) - 14.5 * (1.0 - wres) * game_hrs)
	_last_tide_was_high = is_high_now

	# Vitals drain (v5.1: cozy_mode uses gentle 0.15x stamina drift; survival uses 1.0x)
	var cozy_drain: float = 0.15 if cozy_mode else 1.0
	var sprint_mult: float = 1.35 if is_sprinting else 1.0
	var hat_cool: float = 0.45 if has_equip("PalmHat") else 1.0
	var heat_hyd: float = (1.5 if weather == "Heatwave" else 1.0) * (0.72 if has_equip("PalmHat") else 1.0)
	var charm_hun: float = 0.80 if has_equip("SeaCharm") else 1.0
	vitals["hyd"] = clampf(float(vitals["hyd"]) - 3.3 * heat_hyd * sprint_mult * cozy_drain * game_hrs, 0.0, 100.0)
	vitals["hun"] = clampf(float(vitals["hun"]) - 2.5 * charm_hun * sprint_mult * cozy_drain * game_hrs, 0.0, 100.0)
	vitals["nut"] = clampf(float(vitals["nut"]) - 1.15 * cozy_drain * game_hrs, 0.0, 100.0)

	# Wetness
	var wet_delta: float = 0.0
	if in_water:
		wet_delta += 35.0
	if rain_intensity > 0.05:
		wet_delta += rain_intensity * 26.0 * (1.0 - shelter * 0.85) * (0.65 if has_equip("PalmHat") else 1.0)
	if warmed:
		wet_delta -= 28.0
	elif rain_intensity <= 0.05 and not in_water:
		wet_delta -= 12.0
	vitals["wet"] = clampf(float(vitals["wet"]) + wet_delta * game_hrs, 0.0, 100.0)

	# Body temperature
	var target_temp: float = 36.8
	if weather == "Heatwave" and shelter < 0.5:
		target_temp += 2.2 * hat_cool
	if float(vitals["wet"]) > 40.0 and not warmed:
		target_temp -= (float(vitals["wet"]) - 40.0) * 0.032
	if weather == "Typhoon" and shelter < 0.5 and not cozy_mode:
		target_temp -= 1.6
	if warmed:
		target_temp = maxf(target_temp, 36.8)
	vitals["temp"] = lerpf(float(vitals["temp"]), target_temp, clampf(game_hrs * 0.65, 0.0, 1.0))

	# Sanity / Mood
	var san_delta: float = 0.4 if cozy_mode else -0.6
	if is_night() and not warmed and not cozy_mode:
		san_delta -= 2.2
	if weather == "Typhoon" and not cozy_mode:
		san_delta -= 2.0 * (1.0 - shelter * 0.6)
	if has_equip("WilsonBall"):
		san_delta += 1.6
	if warmed:
		san_delta += 0.9
	if near_wind_chime():
		san_delta += 2.6
	if near_watch_tower():
		san_delta += 1.8
	san_delta += near_harbor_decor_bonus()
	vitals["san"] = clampf(float(vitals["san"]) + san_delta * game_hrs, 0.0, 100.0)

	# Health collapse checks (cozy_mode floors HP at 35.0 with zero death)
	var hp_delta: float = 0.0
	if cozy_mode:
		if float(vitals["hyd"]) > 30.0 and float(vitals["hun"]) > 30.0:
			hp_delta = 3.0
		elif float(vitals["hyd"]) <= 0.0 or float(vitals["hun"]) <= 0.0:
			hp_delta = -1.5
		vitals["hp"] = clampf(float(vitals["hp"]) + hp_delta * game_hrs, 35.0, 100.0)
	else:
		if float(vitals["hyd"]) <= 0.0:
			hp_delta -= 9.0
		if float(vitals["hun"]) <= 0.0:
			hp_delta -= 6.0
		if float(vitals["temp"]) <= 35.0 or float(vitals["temp"]) >= 39.2:
			hp_delta -= 7.5
		if float(vitals["wound"]) > 10.0:
			hp_delta -= float(vitals["wound"]) * 0.08
		if hp_delta == 0.0 and float(vitals["hyd"]) > 50.0 and float(vitals["hun"]) > 50.0:
			hp_delta = 2.0
		vitals["hp"] = clampf(float(vitals["hp"]) + hp_delta * game_hrs, 0.0, 100.0)

		if float(vitals["hp"]) <= 0.0:
			end_state = "Dead"
			if float(vitals["hyd"]) <= 0.0:
				death_reason = "严重脱水"
			elif float(vitals["hun"]) <= 0.0:
				death_reason = "饥饿力竭"
			elif float(vitals["temp"]) <= 35.0:
				death_reason = "严重失温"
			else:
				death_reason = "伤病衰竭"
			log_event("你在孤岛倒下了（%s）。" % death_reason, true, false)

	# M1: Tick gourmet buffs, offshore fishing spot respawns, and daily hot-sale market
	var expired_buffs: Array = []
	for bk in active_buffs.keys():
		var rem: float = float(active_buffs[bk]) - game_hrs
		if rem <= 0.0:
			expired_buffs.append(bk)
		else:
			active_buffs[bk] = rem
	for bk_e in expired_buffs:
		active_buffs.erase(bk_e)

	for fs in fishing_spots:
		if not bool(fs.get("alive", true)):
			var r_h: float = float(fs.get("respawn_h", 0.0)) - game_hrs
			if r_h <= 0.0:
				fs["alive"] = true
				fs["respawn_h"] = 0.0
			else:
				fs["respawn_h"] = r_h

	if day > merchant_last_day:
		refresh_daily_market()
		log_event("清晨商船更新了今日热销收购清单（×1.5）！", false, true)

	if day > last_tribute_day:
		generate_daily_tribute()
		RomanceFamilySystem.on_new_day_spouse_routine(self)
		_build_daily_summary()
		check_story_milestones()
	else:
		_story_check_accum += game_hrs
		if _story_check_accum >= 0.5:
			_story_check_accum = 0.0
			check_story_milestones()

	FloatingBaseSystem.tick_floating_buildings(self, game_hrs)
	FloatingBaseSystem.refresh_vortexes(self)

	# M3: Patrol sloop orbit & fleet expedition completion check
	patrol_angle = fmod(patrol_angle + scaled_dt * 0.14, TAU)
	if not active_expedition.is_empty() and not bool(active_expedition.get("ready", false)):
		if total_hours >= float(active_expedition.get("end_h", 999999.0)):
			active_expedition["ready"] = true
			var ename_r: String = String(active_expedition.get("name", "舰队远征"))
			log_event("舰队远征「%s」满载归来！按 [L] 或去酒馆/货栈领取战利品！" % ename_r, false, true)
			emit_fx("discover", player_pos.x, player_pos.y, "", 0, "chime")

	# Dynamic Maritime Event Director (spawns on Day 2+ when calm)
	if not active_event.is_empty():
		active_event["ttl_h"] = float(active_event.get("ttl_h", 12.0)) - game_hrs
		if float(active_event["ttl_h"]) <= 0.0:
			active_event = {}
			event_cooldown_h = 12.0
	elif day >= 2 and weather != "Typhoon":
		event_cooldown_h -= game_hrs
		if event_cooldown_h <= 0.0:
			MaritimeEvents.spawn_event(self)

	# Periodic ocean drift spawning (realistic 90s interval, capped at 6, strictly on beach shoreline)
	_drift_timer += scaled_dt
	if _drift_timer >= 90.0 and drift_items.size() < 6:
		_drift_timer = 0.0
		spawn_shore_drift()

	# Tick dynamic bubbling beach sand-spouts (cap 3, low tide only)
	for spi in range(sand_spouts.size() - 1, -1, -1):
		sand_spouts[spi]["ttl"] = float(sand_spouts[spi].get("ttl", 55.0)) - scaled_dt
		if float(sand_spouts[spi]["ttl"]) <= 0.0:
			sand_spouts.remove_at(spi)
	_spout_timer -= scaled_dt
	if _spout_timer <= 0.0:
		_spout_timer = _rng.randf_range(26.0, 42.0)
		if sand_spouts.size() < 3 and tide_height <= 0.35:
			spawn_sand_spout()

	var obs_no_cat: Array = get_solid_obstacles(false)

	# Tick scuttling beach crabs (active chase/flee behavior + golden crab sprint!)
	for c in crabs:
		if not bool(c["alive"]):
			c["respawn_h"] = maxf(0.0, float(c["respawn_h"]) - game_hrs)
			if float(c["respawn_h"]) <= 0.0:
				c["alive"] = true
				c["fleeing"] = false
				c["x"] = float(c["home_x"])
				c["z"] = float(c["home_z"])
			continue
		var cpos: Vector2 = Vector2(float(c["x"]), float(c["z"]))
		var c_dist_p: float = cpos.distance_to(player_pos)
		var is_gold_c: bool = bool(c.get("golden", false))
		var c_spd: float = 1.15
		if not in_raft and c_dist_p < 5.2 and c_dist_p > 0.01:
			c["fleeing"] = true
			c["dir"] = (cpos - player_pos).angle()
			c_spd = 2.35 if is_gold_c else 1.95
		else:
			c["fleeing"] = false
			c["move_t"] = float(c["move_t"]) - scaled_dt
			if float(c["move_t"]) <= 0.0:
				c["move_t"] = _rng.randf_range(1.2, 3.2)
				var to_home: Vector2 = Vector2(float(c["home_x"]) - cpos.x, float(c["home_z"]) - cpos.y)
				if to_home.length() > 4.5:
					c["dir"] = to_home.angle() + _rng.randf_range(-0.4, 0.4)
				else:
					c["dir"] = _rng.randf_range(0.0, TAU)
		var moved_c: bool = false
		for ang_off in [0.0, 0.7, -0.7, 1.4, -1.4]:
			var test_ang: float = float(c["dir"]) + float(ang_off)
			var nx: float = cpos.x + cos(test_ang) * c_spd * scaled_dt
			var nz: float = cpos.y + sin(test_ang) * c_spd * scaled_dt
			var nh: float = TerrainData.sample_height(nx, nz)
			if nh >= tide_height - 0.08 and nh <= 1.25 and _check_solid_blocked(cpos, Vector2(nx, nz), obs_no_cat).is_empty():
				c["x"] = nx
				c["z"] = nz
				c["dir"] = test_ang
				c["walk_dist"] = float(c.get("walk_dist", 0.0)) + cpos.distance_to(Vector2(nx, nz))
				moved_c = true
				break
		if not moved_c:
			c["dir"] = float(c["dir"]) + PI * 0.75

	# Tick shimmering lagoon fish schools
	for f in fish_schools:
		if not bool(f["alive"]):
			f["respawn_h"] = maxf(0.0, float(f["respawn_h"]) - game_hrs)
			if float(f["respawn_h"]) <= 0.0:
				f["alive"] = true
			continue
		f["ang"] = float(f["ang"]) + scaled_dt * 0.65
		f["x"] = float(f["cx"]) + cos(float(f["ang"])) * float(f["rad"])
		f["z"] = float(f["cz"]) + sin(float(f["ang"])) * float(f["rad"]) * 0.8

	# Realistic natural regrowth of chopped palms, bamboo, berries, herbs, boulders, and TideClamRock (high-tide wash)
	for n in nodes:
		if int(n["ch"]) <= 0:
			var rmax: float = float(n.get("regrow_max_h", 0.0))
			if float(n.get("regrow_h", 0.0)) > 0.0:
				n["regrow_h"] = maxf(0.0, float(n["regrow_h"]) - game_hrs)
			if rmax > 0.0 and float(n.get("regrow_h", 0.0)) <= 0.0:
				if String(n["kind"]) == "TideClamRock":
					if tide_height > 0.35:
						n["ch"] = int(n["max_ch"])
						n["regrow_max_h"] = 0.0
				else:
					n["ch"] = int(n["max_ch"])
					n["regrow_max_h"] = 0.0

	# Tick orange island cat「阿橘」state machine: separation -> treasure sniff -> follow -> camp leisure
	if not cat_state.is_empty():
		cat_state["pet_cd"] = maxf(0.0, float(cat_state.get("pet_cd", 0.0)) - scaled_dt)
		cat_state["sniff_cd"] = maxf(0.0, float(cat_state.get("sniff_cd", 28.0)) - scaled_dt)
		cat_state["move_t"] = float(cat_state.get("move_t", 2.0)) - scaled_dt
		var cur_c: Vector2 = Vector2(float(cat_state["x"]), float(cat_state["z"]))
		var dist_to_p: float = cur_c.distance_to(player_pos)
		var cat_moved: bool = false
		var min_cat_h: float = maxf(tide_height + 0.14, 0.22)

		# Helper lambda: attempt obstacle-safe step with fallback angle offsets
		var try_cat_step = func(base_ang: float, spd_c: float, max_h_c: float) -> bool:
			for a_off in [0.0, 0.6, -0.6, 1.2, -1.2, 1.8, -1.8]:
				var ang_t: float = base_ang + float(a_off)
				var cand_c: Vector2 = cur_c + Vector2(cos(ang_t), sin(ang_t)) * spd_c * scaled_dt
				var ch_t: float = TerrainData.sample_height(cand_c.x, cand_c.y)
				if ch_t >= min_cat_h and ch_t <= max_h_c and _check_solid_blocked(cur_c, cand_c, obs_no_cat).is_empty():
					var md_c: float = cand_c.distance_to(cur_c)
					cat_state["x"] = cand_c.x
					cat_state["z"] = cand_c.y
					cat_state["dir"] = ang_t
					cat_state["walk_dist"] = float(cat_state.get("walk_dist", 0.0)) + md_c
					if absf(cos(ang_t)) > 0.08:
						cat_state["facing_left"] = cos(ang_t) < 0.0
					return true
			return false

		# Priority 1: Personal space separation (never overlap player!)
		if not in_raft and dist_to_p < 1.45:
			cat_state["napping"] = false
			cat_state["state"] = "trot"
			cat_state["mood"] = "让开一下"
			var away_ang: float = (cur_c - player_pos).angle() if dist_to_p > 0.01 else float(cat_state.get("dir", 0.0)) + PI
			cat_moved = try_cat_step.call(away_ang, 2.5, 2.4)
			cat_state["is_moving"] = cat_moved
		# Priority 2: Treasure sniffing & guiding
		elif not in_raft and player_pos.length() < 37.5 and tide_height <= 0.35 and weather != "Typhoon" and (not buried_treasure.is_empty() or float(cat_state["sniff_cd"]) <= 0.0):
			if buried_treasure.is_empty():
				var spawned_bt: Vector2 = spawn_buried_treasure(player_pos)
				if spawned_bt == Vector2.INF:
					cat_state["sniff_cd"] = 20.0
			if not buried_treasure.is_empty():
				var bt_wait: Vector2 = Vector2(float(buried_treasure["x"]) + 1.25, float(buried_treasure["z"]) + 0.2)
				var to_bt: Vector2 = bt_wait - cur_c
				if to_bt.length() > 1.2:
					cat_state["napping"] = false
					cat_state["state"] = "trot"
					cat_state["mood"] = "闻到宝贝啦"
					cat_moved = try_cat_step.call(to_bt.angle(), 2.15, 2.4)
					cat_state["is_moving"] = cat_moved
				else:
					cat_state["napping"] = false
					cat_state["state"] = "point_treasure"
					cat_state["is_moving"] = false
					cat_state["mood"] = "这里有宝贝！"
					cat_state["facing_left"] = float(buried_treasure["x"]) < cur_c.x
					if not bool(buried_treasure.get("announced", false)):
						buried_treasure["announced"] = true
						emit_fx("heart", cur_c.x, cur_c.y, "喵！这边沙子下有宝贝！", 0, "chime")
		# Priority 3: Companion follow (affinity >= 3)
		elif int(cat_state.get("affinity", 1)) >= 3 and not in_raft and player_pos.length() < 37.5 and dist_to_p > 3.1:
			var follow_target: Vector2 = player_pos + Vector2(-1.9 if facing_left else 1.9, -0.7)
			var to_p: Vector2 = follow_target - cur_c
			cat_state["napping"] = false
			cat_state["state"] = "trot"
			cat_state["mood"] = "跟着你"
			cat_moved = try_cat_step.call(to_p.angle(), 2.05, 2.4)
			cat_state["is_moving"] = cat_moved
		# Priority 4: Camp leisure (sleep / sit / walk)
		else:
			if int(cat_state.get("affinity", 1)) >= 3 and not in_raft and dist_to_p <= 2.3 and String(cat_state.get("state", "sit")) == "trot":
				cat_state["state"] = "sit"
				cat_state["is_moving"] = false
				cat_state["mood"] = "陪着你"
				cat_state["move_t"] = _rng.randf_range(2.4, 4.4)
			if float(cat_state["move_t"]) <= 0.0:
				cat_state["move_t"] = _rng.randf_range(2.8, 5.8)
				var roll_c: float = _rng.randf()
				if is_night() or roll_c < 0.30:
					cat_state["state"] = "sleep"
					cat_state["mood"] = "打盹中"
				elif roll_c < 0.62:
					cat_state["state"] = "sit"
					cat_state["mood"] = "晒太阳" if weather == "Sunny" else "听海风"
				else:
					cat_state["state"] = "walk"
					cat_state["mood"] = "散步中"
					var anchor_x: float = float(cat_state.get("home_x", 16.5))
					var anchor_z: float = float(cat_state.get("home_z", -16.0))
					for b in buildings:
						if b["type"] in ["Hammock", "TeaStove", "Campfire"]:
							anchor_x = float(b["x"]) + 1.4
							anchor_z = float(b["z"]) - 0.8
							break
					var to_anchor: Vector2 = Vector2(anchor_x - cur_c.x, anchor_z - cur_c.y)
					cat_state["dir"] = (to_anchor.angle() + _rng.randf_range(-0.6, 0.6)) if to_anchor.length() > 3.8 else _rng.randf_range(0.0, TAU)
			var st_now: String = String(cat_state.get("state", "sit"))
			cat_state["napping"] = (st_now == "sleep")
			if st_now == "walk":
				cat_moved = try_cat_step.call(float(cat_state.get("dir", 0.0)), 0.95, 1.85)
				cat_state["is_moving"] = cat_moved
				if not cat_moved:
					cat_state["dir"] = float(cat_state.get("dir", 0.0)) + PI * 0.75
			else:
				cat_state["is_moving"] = false

	# Tick Stardew-style 8 villagers: gentle stroll with separation guard, pause/face player nearby, non-overlapping bubbles
	var any_bubble_active: bool = false
	for vs_chk in villagers.values():
		if float(vs_chk.get("bubble_timer", 0.0)) > 0.0:
			any_bubble_active = true
			break
	for vdef in VillagerDatabase.VILLAGERS:
		var vid_t: String = String(vdef["id"])
		if not is_sector_unlocked(String(vdef["sector"])):
			continue
		var vs: Dictionary = villagers.get(vid_t, {})
		if vs.is_empty():
			continue
		var vp: Vector2 = Vector2(float(vs["x"]), float(vs["z"]))
		var home_p: Vector2 = vdef["home_pos"]
		var d_p: float = vp.distance_to(player_pos)
		vs["bubble_cd"] = float(vs.get("bubble_cd", 20.0)) - scaled_dt
		if float(vs["bubble_cd"]) <= 0.0:
			if d_p < 11.0 and not in_raft and not any_bubble_active:
				var bubbles: Array = vdef.get("ambient_bubbles", [])
				if not bubbles.is_empty():
					var bidx: int = int(vs.get("bubble_idx", 0)) % bubbles.size()
					vs["bubble_text"] = String(bubbles[bidx])
					vs["bubble_timer"] = 4.2
					vs["bubble_idx"] = (bidx + 1) % bubbles.size()
					any_bubble_active = true
				vs["bubble_cd"] = _rng.randf_range(18.0, 28.0)
			else:
				vs["bubble_cd"] = 6.0
		if float(vs.get("bubble_timer", 0.0)) > 0.0:
			vs["bubble_timer"] = maxf(0.0, float(vs["bubble_timer"]) - scaled_dt)
		if d_p < 2.6 and not in_raft:
			vs["is_moving"] = false
			vs["facing_left"] = player_pos.x < vp.x
			continue
		vs["move_t"] = float(vs.get("move_t", 2.0)) - scaled_dt
		if float(vs["move_t"]) <= 0.0:
			vs["move_t"] = _rng.randf_range(2.2, 4.8)
			if _rng.randf() < 0.45:
				vs["is_moving"] = false
			else:
				var to_home: Vector2 = home_p - vp
				vs["dir"] = (to_home.angle() + _rng.randf_range(-0.5, 0.5)) if to_home.length() > 2.0 else _rng.randf_range(0.0, TAU)
				vs["is_moving"] = true
		if bool(vs.get("is_moving", false)):
			var ang_v: float = float(vs.get("dir", 0.0))
			var cand_v: Vector2 = vp + Vector2(cos(ang_v), sin(ang_v)) * 0.72 * scaled_dt
			var blocked_v: bool = cand_v.distance_to(home_p) > 2.4 or TerrainData.sample_height(cand_v.x, cand_v.y) < maxf(0.65, tide_height + 0.25) or cand_v.distance_to(player_pos) < 2.2
			if not blocked_v:
				for other_vid in villagers.keys():
					if String(other_vid) == vid_t:
						continue
					var ov: Dictionary = villagers[other_vid]
					if cand_v.distance_to(Vector2(float(ov["x"]), float(ov["z"]))) < 4.0:
						blocked_v = true
						break
			if not blocked_v:
				for nd in nodes:
					if int(nd["ch"]) > 0 and cand_v.distance_to(Vector2(float(nd["x"]), float(nd["z"]))) < 1.8:
						blocked_v = true
						break
			if not blocked_v:
				vs["x"] = cand_v.x
				vs["z"] = cand_v.y
				if absf(cos(ang_v)) > 0.08:
					vs["facing_left"] = cos(ang_v) < 0.0
			else:
				vs["is_moving"] = false
				vs["dir"] = ang_v + PI * 0.85


func use_item(item_id: String) -> Dictionary:
	if count_item(item_id) <= 0:
		return {"ok": false, "msg": ""}
	if item_id == "EchoConch":
		return use_echo_conch()
	if item_id in ["FreshWaterBottle", "Coconut", "BerryTea"]:
		remove_item(item_id, 1)
		var d: Dictionary = ItemDatabase.get_item(item_id)
		vitals["hyd"] = clampf(float(vitals["hyd"]) + float(d.get("hyd", 0.0)), 0.0, 100.0)
		vitals["hun"] = clampf(float(vitals["hun"]) + float(d.get("hun", 0.0)), 0.0, 100.0)
		vitals["nut"] = clampf(float(vitals["nut"]) + float(d.get("nut", 0.0)), 0.0, 100.0)
		vitals["san"] = clampf(float(vitals["san"]) + float(d.get("san", 0.0)), 0.0, 100.0)
		vitals["hp"] = clampf(float(vitals["hp"]) + float(d.get("hp", 0.0)), 0.0, 100.0)
		if item_id == "BerryTea":
			emit_fx("heart", player_pos.x, player_pos.y, "好喝又暖心~", 0, "tea_clink")
		else:
			emit_fx("heal", player_pos.x, player_pos.y, item_id, int(d.get("hyd", 0)), "pickup")
		return {"ok": true, "msg": "饮用 %s" % d.get("name", item_id)}
	if item_id in ["CannedFood", "CookedFish", "DriedFish", "WildBerry", "Clam", "RawFish", "CoconutSoup", "GrilledCrab", "UniBowl", "SeafoodFeast", "TunaSashimi", "PearlChowder", "RazorClam", "BlueCrab", "SeaBream", "SeaUrchin", "LuminousSquid", "PearlOyster", "GoldenTuna"]:
		remove_item(item_id, 1)
		var d2: Dictionary = ItemDatabase.get_item(item_id)
		vitals["hyd"] = clampf(float(vitals["hyd"]) + float(d2.get("hyd", 0.0)), 0.0, 100.0)
		vitals["hun"] = clampf(float(vitals["hun"]) + float(d2.get("hun", 0.0)), 0.0, 100.0)
		vitals["nut"] = clampf(float(vitals["nut"]) + float(d2.get("nut", 0.0)), 0.0, 100.0)
		vitals["san"] = clampf(float(vitals["san"]) + float(d2.get("san", 0.0)), 0.0, 100.0)
		vitals["hp"] = clampf(float(vitals["hp"]) + float(d2.get("hp", 0.0)), 0.0, 100.0)
		var buff_key: String = String(d2.get("buff", ""))
		var buff_msg: String = ""
		if not buff_key.is_empty():
			var bh: float = float(d2.get("buff_h", 6.0))
			active_buffs[buff_key] = maxf(float(active_buffs.get(buff_key, 0.0)), bh)
			var bname_c: String = "赶海幸运" if buff_key == "forage_luck" else "满帆丰收"
			buff_msg = " · 获得「%s」%dh" % [bname_c, int(bh)]
			emit_fx("heart", player_pos.x, player_pos.y, "%s %dh!" % [bname_c, int(bh)], 0, "tea_clink")
		elif item_id == "CoconutSoup":
			emit_fx("heart", player_pos.x, player_pos.y, "椰香四溢~", 0, "tea_clink")
		else:
			emit_fx("heal", player_pos.x, player_pos.y, item_id, int(d2.get("hun", 0)), "pickup")
		return {"ok": true, "msg": "食用 %s%s" % [d2.get("name", item_id), buff_msg]}
	if item_id in ["Bandage", "Herb"]:
		remove_item(item_id, 1)
		var d3: Dictionary = ItemDatabase.get_item(item_id)
		vitals["wound"] = clampf(float(vitals["wound"]) - float(d3.get("heal", 0.0)), 0.0, 100.0)
		vitals["hp"] = clampf(float(vitals["hp"]) + float(d3.get("hp", 0.0)), 0.0, 100.0)
		emit_fx("heal", player_pos.x, player_pos.y, item_id, int(d3.get("heal", 0)), "pickup")
		return {"ok": true, "msg": "使用 %s" % d3.get("name", item_id)}
	return {"ok": false, "msg": ""}


# ==============================================================================
# v3.0 Zero-Friction Boating, Fast Sail, Hot Spring & Stardew-Style Villagers
# ==============================================================================

func setup_cozy_harbor_starter() -> void:
	cozy_mode = true
	unlocked_sectors["east_reef"] = true
	var has_pier: bool = false
	var has_raft: bool = false
	for b in buildings:
		var bt: String = String(b["type"])
		if bt == "WoodenPier" and Vector2(float(b["x"]), float(b["z"])).distance_to(TerrainData.STARTER_PIER_POS) < 6.0:
			has_pier = true
		elif bt == "Raft":
			has_raft = true
	if not has_pier:
		var pd: Dictionary = ItemDatabase.get_building("WoodenPier")
		buildings.append({
			"id": _next_id,
			"type": "WoodenPier",
			"x": TerrainData.STARTER_PIER_POS.x,
			"z": TerrainData.STARTER_PIER_POS.y,
			"y": TerrainData.sample_height(TerrainData.STARTER_PIER_POS.x, TerrainData.STARTER_PIER_POS.y),
			"dur": float(pd.get("max_dur", 150.0)),
			"max_dur": float(pd.get("max_dur", 150.0)),
			"is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0, "cd_until": 0.0,
		})
		_next_id += 1
	if not has_raft:
		var rd: Dictionary = ItemDatabase.get_building("Raft")
		raft_id = _next_id
		buildings.append({
			"id": _next_id,
			"type": "Raft",
			"x": TerrainData.STARTER_RAFT_POS.x,
			"z": TerrainData.STARTER_RAFT_POS.y,
			"y": TerrainData.sample_height(TerrainData.STARTER_RAFT_POS.x, TerrainData.STARTER_RAFT_POS.y),
			"dur": float(rd.get("max_dur", 160.0)),
			"max_dur": float(rd.get("max_dur", 160.0)),
			"is_lit": false, "fuel": 0.0, "water": 0.0, "fish": 0, "cd_until": 0.0,
		})
		_next_id += 1
		unlock_handbook("build_raft")
	if villagers.has("villager_mu"):
		villagers["villager_mu"]["bubble_text"] = "强哥！南滩大坑退潮啦，先去盘坑，再按[V]出海~"
		villagers["villager_mu"]["bubble_timer"] = 8.5
		villagers["villager_mu"]["bubble_cd"] = 22.0
	_take_day_snapshot()


func _find_first_raft_id() -> int:
	for b in buildings:
		if String(b["type"]) == "Raft":
			return int(b["id"])
	return -1


func quick_board_or_dock() -> Dictionary:
	if in_raft:
		return board_or_disembark_raft(raft_id)
	var rid: int = _find_first_raft_id()
	if rid < 0:
		set_toast("还没有渔船！请先在建造菜单 [B] 打造远航木筏", true)
		return {"ok": false, "msg": "尚未拥有渔船"}
	return board_or_disembark_raft(rid)


func fast_sail_to_sector(sector_id: String) -> Dictionary:
	if not TerrainData.SEA_SECTORS.has(sector_id):
		return {"ok": false, "msg": "未知海域"}
	if not is_sector_unlocked(sector_id):
		var sname_l: String = String(TerrainData.SEA_SECTORS[sector_id]["name"])
		var msg_l: String = "请先开拓「%s」海域后再扬帆前往！" % sname_l
		set_toast(msg_l, true)
		return {"ok": false, "msg": msg_l}
	var rid: int = _find_first_raft_id()
	if rid < 0:
		set_toast("请先拥有渔船或切换悠闲渔港模式！", true)
		return {"ok": false, "msg": "尚未拥有渔船"}
	var sec: Dictionary = TerrainData.SEA_SECTORS[sector_id]
	var dest: Vector2 = sec.get("sail_pos", TerrainData.STARTER_RAFT_POS)
	in_raft = true
	raft_id = rid
	player_pos = dest
	for b in buildings:
		if int(b["id"]) == rid:
			b["x"] = dest.x
			b["z"] = dest.y
			b["y"] = TerrainData.sample_height(dest.x, dest.y)
			break
	if not TerrainData.is_sailable(player_pos.x, player_pos.y, tide_height):
		var g_d: Vector2 = TerrainData.sample_height_grad(player_pos.x, player_pos.y)
		if g_d.length() > 0.001:
			var sea_d: Vector2 = -g_d.normalized()
			for dist_n in [1.0, 2.0, 3.0, 4.0]:
				var np: Vector2 = player_pos + sea_d * float(dist_n)
				if TerrainData.is_sailable(np.x, np.y, tide_height):
					player_pos = np
					break
	total_hours += 0.35
	day = int(floor(total_hours / 24.0)) + 1
	hour = fmod(total_hours, 24.0)
	recalc_env()
	emit_fx("splash", player_pos.x, player_pos.y, "", 0, "oar")
	var msg: String = "扬帆抵达「%s」！按 [V] 或 [E] 即可靠岸登岛" % String(sec["name"])
	log_event(msg, false, true)
	return {"ok": true, "sector": sector_id, "pos": player_pos, "msg": msg}


func use_hot_spring() -> Dictionary:
	if not is_sector_unlocked("spring_isle"):
		return {"ok": false, "msg": "尚未开拓苍青温泉岛"}
	if total_hours < hot_spring_cd_until:
		var rem: float = maxf(0.1, hot_spring_cd_until - total_hours)
		var mw: String = "温泉蓄热中，约 %.1f 小时后可再次浸泡" % rem
		set_toast(mw, true)
		return {"ok": false, "msg": mw}
	hot_spring_cd_until = total_hours + 6.0
	vitals["hp"] = 100.0
	vitals["hyd"] = 100.0
	vitals["san"] = 100.0
	vitals["temp"] = 37.0
	vitals["wet"] = 0.0
	var dur_hs: float = 12.0 if CalendarFestivalSystem.get_season_id(day) == "Winter" else 8.0
	active_buffs["hot_spring"] = dur_hs
	emit_fx("heart", TerrainData.HOT_SPRING_POS.x, TerrainData.HOT_SPRING_POS.y, "温泉元气满满 %dh!" % int(dur_hs), 1, "chime")
	var msg: String = "浸泡海景温泉！状态全满，获「温泉元气」%dh（移速+20%% 赶海好运+18%%）" % int(dur_hs)
	log_event(msg, false, true)
	return {"ok": true, "msg": msg}


func _init_villagers() -> void:
	villagers.clear()
	for vdef in VillagerDatabase.VILLAGERS:
		var vid: String = String(vdef["id"])
		var hp: Vector2 = vdef["home_pos"]
		villagers[vid] = {
			"x": hp.x,
			"z": hp.y,
			"pts": 0,
			"last_talk_day": 0,
			"last_gift_day": 0,
			"quest_done": false,
			"event2_done": false,
			"event4_done": false,
			"discovered_loved": [],
			"dir": 0.0,
			"move_t": _rng.randf_range(1.5, 4.0),
			"is_moving": false,
			"facing_left": false,
			"bubble_text": "",
			"bubble_timer": 0.0,
			"bubble_cd": _rng.randf_range(4.0, 14.0),
			"bubble_idx": 0,
		}


func get_villager_heart_count(vid: String) -> int:
	if not villagers.has(vid):
		return 0
	return VillagerDatabase.get_hearts(int(villagers[vid].get("pts", 0)))


func can_deliver_villager_quest(vid: String) -> bool:
	var vdef: Dictionary = VillagerDatabase.get_villager(vid)
	if vdef.is_empty() or not villagers.has(vid):
		return false
	if bool(villagers[vid].get("quest_done", false)):
		return false
	var q: Dictionary = vdef.get("quest", {})
	if q.is_empty():
		return false
	return count_item(String(q["item"])) >= int(q["qty"])


func has_any_villager_quest_ready() -> bool:
	for vdef in VillagerDatabase.VILLAGERS:
		var vid: String = String(vdef["id"])
		if is_sector_unlocked(String(vdef["sector"])) and can_deliver_villager_quest(vid):
			return true
	return false


func interact_villager(vid: String) -> Dictionary:
	var vdef: Dictionary = VillagerDatabase.get_villager(vid)
	if vdef.is_empty() or not villagers.has(vid):
		return {"ok": false, "msg": "未找到该岛民"}
	active_villager_id = vid
	pending_ui_action = "open_villager"
	return {"ok": true, "ui": "open_villager", "villager_id": vid, "msg": "与 %s 对话" % String(vdef["name"])}


func _villager_heart_gain(base_pts: int) -> int:
	if HarborRestorationSystem.is_hall_complete(self, "village_teahouse"):
		return int(ceil(float(base_pts) * 1.30))
	return base_pts


func talk_villager(vid: String) -> Dictionary:
	var vdef: Dictionary = VillagerDatabase.get_villager(vid)
	if vdef.is_empty() or not villagers.has(vid):
		return {"ok": false, "msg": "未找到该岛民"}
	var vs: Dictionary = villagers[vid]
	var greets: Array = vdef.get("greetings", ["海风真舒服！"])
	var gline: String = String(greets[(day + int(vs.get("pts", 0))) % greets.size()])
	var bonus_pts: int = 0
	var already: bool = int(vs.get("last_talk_day", 0)) >= day
	var max_pts: int = VillagerDatabase.MAX_HEARTS * VillagerDatabase.HEART_PTS_PER_HEART
	if not already:
		vs["last_talk_day"] = day
		bonus_pts = _villager_heart_gain(2)
		vs["pts"] = mini(max_pts, int(vs.get("pts", 0)) + bonus_pts)
		vitals["san"] = clampf(float(vitals["san"]) + 5.0, 0.0, 100.0)
	var loved: Array = vdef.get("loved", [])
	var disc: Array = vs.get("discovered_loved", [])
	var clue: String = ""
	for li in loved:
		if not (li in disc):
			disc.append(li)
			vs["discovered_loved"] = disc
			clue = String(ItemDatabase.get_item(String(li)).get("name", li))
			break
	var ev_msgs: Array = _check_villager_heart_events(vid)
	emit_fx("heart", float(vs["x"]), float(vs["z"]), ("+%d♥" % bonus_pts) if bonus_pts > 0 else "♪", bonus_pts, "chime" if bonus_pts > 0 else "")
	var msg: String = gline
	if not clue.is_empty():
		msg += "\n（听说TA最喜欢「%s」！）" % clue
	return {
		"ok": true,
		"line": msg,
		"pts_added": bonus_pts,
		"already_talked": already,
		"hearts": get_villager_heart_count(vid),
		"clue": clue,
		"events": ev_msgs,
	}


func gift_villager(vid: String, item_id: String) -> Dictionary:
	var vdef: Dictionary = VillagerDatabase.get_villager(vid)
	if vdef.is_empty() or not villagers.has(vid):
		return {"ok": false, "msg": "未找到该岛民"}
	if item_id == "EchoConch":
		set_toast("回声海螺是珍贵剧情信物，不能赠送哦！", true)
		return {"ok": false, "msg": "回声海螺不能赠送"}
	var vs: Dictionary = villagers[vid]
	if int(vs.get("last_gift_day", 0)) >= day:
		set_toast("今天已经送过礼物给 %s 啦，明天再来吧！" % String(vdef["name"]), true)
		return {"ok": false, "msg": "今日已赠礼"}
	var week_idx: int = int(floor(float(maxi(1, day) - 1) / 7.0))
	if int(vs.get("gift_week", -1)) == week_idx and int(vs.get("gift_week_count", 0)) >= 2:
		set_toast("这周已经给 %s 送过两回礼啦，人情要细水长流，下周再说吧" % String(vdef["name"]), true)
		return {"ok": false, "msg": "本周已赠礼两次"}
	if count_item(item_id) <= 0:
		set_toast("背包里没有该物品！", true)
		return {"ok": false, "msg": "物品不足"}
	remove_item(item_id, 1)
	vs["last_gift_day"] = day
	if int(vs.get("gift_week", -1)) != week_idx:
		vs["gift_week"] = week_idx
		vs["gift_week_count"] = 0
	vs["gift_week_count"] = int(vs.get("gift_week_count", 0)) + 1
	var pts_add: int = 1
	var tier_s: String = "neutral"
	var reply: String = "谢谢你的心意，我很开心！"
	var iname: String = String(ItemDatabase.get_item(item_id).get("name", item_id))
	if item_id in vdef.get("loved", []):
		pts_add = 8
		tier_s = "loved"
		reply = "哇！「%s」正是我最喜欢的宝贝！太感谢你啦！" % iname
		var disc: Array = vs.get("discovered_loved", [])
		if not (item_id in disc):
			disc.append(item_id)
			vs["discovered_loved"] = disc
	elif item_id in vdef.get("liked", []):
		pts_add = 4
		tier_s = "liked"
		reply = "噢，是「%s」！我很喜欢，谢谢强哥！" % iname
	pts_add = _villager_heart_gain(pts_add)
	var max_pts: int = VillagerDatabase.MAX_HEARTS * VillagerDatabase.HEART_PTS_PER_HEART
	vs["pts"] = mini(max_pts, int(vs.get("pts", 0)) + pts_add)
	vitals["san"] = clampf(float(vitals["san"]) + (12.0 if tier_s == "loved" else 6.0), 0.0, 100.0)
	var ev_msgs: Array = _check_villager_heart_events(vid)
	emit_fx("heart", float(vs["x"]), float(vs["z"]), "+%d♥" % pts_add, pts_add, "victory" if tier_s == "loved" else "chime")
	log_event("赠礼给 %s（%s）：好感 +%d！" % [String(vdef["name"]), iname, pts_add], false, true)
	return {
		"ok": true,
		"tier": tier_s,
		"pts_added": pts_add,
		"hearts": get_villager_heart_count(vid),
		"reply": reply,
		"events": ev_msgs,
	}


func complete_villager_quest(vid: String) -> Dictionary:
	var vdef: Dictionary = VillagerDatabase.get_villager(vid)
	if vdef.is_empty() or not villagers.has(vid):
		return {"ok": false, "msg": "未找到该岛民"}
	var vs: Dictionary = villagers[vid]
	if bool(vs.get("quest_done", false)):
		return {"ok": false, "msg": "该心愿委托已完成"}
	var q: Dictionary = vdef.get("quest", {})
	var req_id: String = String(q.get("item", ""))
	var req_qty: int = int(q.get("qty", 1))
	if count_item(req_id) < req_qty:
		var rname: String = String(ItemDatabase.get_item(req_id).get("name", req_id))
		set_toast("还缺少 %s ×%d！" % [rname, req_qty], true)
		return {"ok": false, "msg": "缺少 %s ×%d" % [rname, req_qty]}
	remove_item(req_id, req_qty)
	vs["quest_done"] = true
	var pts_q: int = _villager_heart_gain(16)
	var max_pts: int = VillagerDatabase.MAX_HEARTS * VillagerDatabase.HEART_PTS_PER_HEART
	vs["pts"] = mini(max_pts, int(vs.get("pts", 0)) + pts_q)
	var rg: int = int(q.get("reward_gold", 50))
	gold += rg
	var ri: String = String(q.get("reward_item", ""))
	var rq: int = int(q.get("reward_qty", 0))
	if not ri.is_empty() and rq > 0:
		add_item(ri, rq)
	vitals["san"] = clampf(float(vitals["san"]) + 15.0, 0.0, 100.0)
	var ev_msgs: Array = _check_villager_heart_events(vid)
	emit_fx("discover", float(vs["x"]), float(vs["z"]), "", 0, "victory")
	var msg: String = "完成 %s 的心愿「%s」：+%d金，好感 +%d！" % [String(vdef["name"]), String(q["title"]), rg, pts_q]
	log_event(msg, false, true)
	return {"ok": true, "gold": rg, "pts_added": pts_q, "hearts": get_villager_heart_count(vid), "events": ev_msgs, "msg": msg}


func _check_villager_heart_events(vid: String) -> Array:
	var out: Array = []
	var vdef: Dictionary = VillagerDatabase.get_villager(vid)
	if vdef.is_empty() or not villagers.has(vid):
		return out
	var vs: Dictionary = villagers[vid]
	var hearts: int = get_villager_heart_count(vid)
	for tier_key in [["event2_done", "heart2_event", 2], ["event4_done", "heart4_event", 4]]:
		var flag_k: String = String(tier_key[0])
		var ev_k: String = String(tier_key[1])
		var need_h: int = int(tier_key[2])
		if hearts >= need_h and not bool(vs.get(flag_k, false)):
			var ev: Dictionary = vdef.get(ev_k, {})
			if ev.is_empty():
				continue
			vs[flag_k] = true
			var eg: int = int(ev.get("reward_gold", 0))
			if eg > 0:
				gold += eg
			var ei: String = String(ev.get("reward_item", ""))
			var eq: int = int(ev.get("reward_qty", 0))
			if not ei.is_empty() and eq > 0:
				add_item(ei, eq)
			var u_sec: String = String(ev.get("unlock_sector", ""))
			if not u_sec.is_empty() and not bool(unlocked_sectors.get(u_sec, false)):
				unlock_sector(u_sec, false)
			if bool(ev.get("unlock_star_tide", false)):
				star_tide_unlocked = true
			if bool(ev.get("barton_blessing", false)):
				barton_blessing = true
			var title_s: String = "%s · %d♥剧情「%s」" % [String(vdef["name"]), need_h, String(ev["title"])]
			story_log.push_front({"kind": "villager", "title": title_s, "text": String(ev["text"])})
			biome_banner_text = title_s
			biome_banner_sub = "好感羁绊达成 · 已发放特别奖励"
			biome_banner_timer = 5.0
			log_event(title_s, false, true)
			out.append({"hearts": need_h, "title": String(ev["title"]), "text": String(ev["text"]), "unlock_sector": u_sec})
	if hearts >= 6 and RomanceFamilySystem.is_romanceable(vid) and not is_chapter_unlocked(9) and active_story.is_empty():
		trigger_story_chapter(9)
	return out


# ==============================================================================
# v4.0 M1 《强哥的一生》Modular Delegators (Tidal Pits, Dock Auction, Festivals)
# ==============================================================================

func interact_tidal_pit(pit_id: int) -> Dictionary:
	var res: Dictionary = PitForageSystem.pump_or_clear_pit(self, pit_id)
	if bool(res.get("finished", false)):
		unlock_album_entry("first_pit_jackpot")
		if bool(res.get("first_pit", false)) and active_story.is_empty():
			if is_chapter_unlocked(1) and not is_chapter_unlocked(2):
				trigger_story_chapter(2)
			elif not is_chapter_unlocked(1):
				trigger_story_chapter(1)
	return res


func has_auctionable_treasure() -> bool:
	return not PitForageSystem.get_auctionable_items(self).is_empty()


func start_dock_auction(item_id: String = "") -> Dictionary:
	return PitForageSystem.start_auction(self, item_id)


func auction_tactic(move_id: String) -> Dictionary:
	return PitForageSystem.auction_tactic(self, move_id)


func accept_dock_auction() -> Dictionary:
	var res: Dictionary = PitForageSystem.accept_auction(self)
	if bool(res.get("ok", false)):
		unlock_album_entry("first_auction_win")
		if auctions_won == 1 and not is_chapter_unlocked(2):
			trigger_story_chapter(2)
	return res


func get_calendar_info() -> Dictionary:
	return {
		"year": CalendarFestivalSystem.get_year(day),
		"season_id": CalendarFestivalSystem.get_season_id(day),
		"season_short": CalendarFestivalSystem.get_season_short(day),
		"day_of_season": CalendarFestivalSystem.get_day_of_season(day),
		"compact": CalendarFestivalSystem.format_date_compact(day),
		"long": CalendarFestivalSystem.format_date_long(day),
		"festival_today": CalendarFestivalSystem.get_festival_for_day(day),
		"festival_upcoming": CalendarFestivalSystem.get_upcoming_festival(day, 2),
	}


func claim_today_festival() -> Dictionary:
	var fest: Dictionary = CalendarFestivalSystem.get_festival_for_day(day)
	if fest.is_empty():
		return {"ok": false, "msg": "今天不是海岛节庆日"}
	if last_festival_day >= day:
		return {"ok": false, "msg": "今日节庆活动已参与"}
	last_festival_day = day
	var rg: int = int(fest.get("reward_gold", 80))
	var hb: int = _villager_heart_gain(maxi(2, int(int(fest.get("heart_bonus", 6)) * 0.4)))
	var max_pts: int = VillagerDatabase.MAX_HEARTS * VillagerDatabase.HEART_PTS_PER_HEART
	gold += rg
	reputation += 10
	life_values["warmth"] = int(life_values.get("warmth", 0)) + 8
	for vid in villagers.keys():
		villagers[vid]["pts"] = mini(max_pts, int(villagers[vid].get("pts", 0)) + hb)
	vitals["san"] = 100.0
	emit_fx("discover", player_pos.x, player_pos.y, "", 0, "victory")
	var msg: String = "欢度「%s」！全村欢庆 +%d金、全岛民好感 +%d、声望 +10！" % [String(fest["name"]), rg, hb]
	log_event(msg, false, true)
	return {"ok": true, "festival": fest, "gold": rg, "heart_bonus": hb, "msg": msg}


# ==============================================================================
# v5.0 M2-M4 Modular Delegators (Romance, Harbor Restoration, Vortex, Dramas, Album, 5 Endings)
# ==============================================================================

func give_brooch(vid: String) -> Dictionary:
	return RomanceFamilySystem.give_pearl_brooch(self, vid)


func propose_villager(vid: String) -> Dictionary:
	return RomanceFamilySystem.propose_marriage(self, vid)


func hold_wedding(force_now: bool = false) -> Dictionary:
	var res: Dictionary = RomanceFamilySystem.hold_wedding(self, force_now)
	if bool(res.get("ok", false)) and not is_chapter_unlocked(10) and active_story.is_empty():
		trigger_story_chapter(10)
	return res


func contribute_hall_slot(hall_id: String, slot_idx: int) -> Dictionary:
	var res: Dictionary = HarborRestorationSystem.contribute_slot(self, hall_id, slot_idx)
	if bool(res.get("hall_completed", false)):
		var cnt: int = int(res.get("completed_count", 0))
		if cnt >= 6 and not is_chapter_unlocked(20) and active_story.is_empty():
			trigger_story_chapter(20)
		elif hall_id == "tide_sea_shrine" and not is_chapter_unlocked(14) and active_story.is_empty():
			trigger_story_chapter(14)
		elif hall_id == "village_teahouse" and not is_chapter_unlocked(16) and active_story.is_empty():
			trigger_story_chapter(16)
		elif cnt == 1 and not is_chapter_unlocked(11) and active_story.is_empty():
			trigger_story_chapter(11)
	return res


func set_shrine_prayer(mode: String) -> Dictionary:
	return HarborRestorationSystem.set_shrine_prayer(self, mode)


func dive_vortex(vortex_id: String) -> Dictionary:
	var res: Dictionary = FloatingBaseSystem.dive_vortex(self, vortex_id)
	if bool(res.get("ok", false)):
		unlock_album_entry("vortex_conqueror")
		if not is_chapter_unlocked(17) and active_story.is_empty():
			trigger_story_chapter(17)
	return res


func unlock_album_entry(entry_id: String) -> bool:
	if entry_id.is_empty() or entry_id in album_entries:
		return false
	album_entries.append(entry_id)
	return true


func trigger_drama_event(drama_id: String = "") -> Dictionary:
	# 指定 id：直接上演（测试/调试用）；空 id（相册「短剧剧场」）：只重温已看过的短剧，不再发奖励
	var ev: Dictionary = {}
	if not drama_id.is_empty():
		ev = StoryManager.get_drama_event(drama_id)
		if ev.is_empty():
			return {"ok": false, "msg": "未找到短剧事件"}
		active_drama = ev.duplicate(true)
	else:
		if drama_seen.is_empty():
			var msg_n: String = "短剧剧场还没开张——第一出戏会在某个清晨的码头自然上演"
			set_toast(msg_n, false)
			return {"ok": false, "msg": msg_n}
		var rid: String = String(drama_seen[_rng.randi() % drama_seen.size()])
		ev = StoryManager.get_drama_event(rid)
		if ev.is_empty():
			return {"ok": false, "msg": "未找到短剧事件"}
		active_drama = ev.duplicate(true)
		active_drama["is_replay"] = true
	pending_ui_action = "open_drama"
	emit_fx("page", player_pos.x, player_pos.y, "", 0, "page")
	return {"ok": true, "drama": active_drama}


func _maybe_start_natural_drama() -> bool:
	# 每 10~16 天一出，按 min_day 顺序在清晨自然上演，12 出戏铺满四年
	if day < next_drama_day or not active_drama.is_empty():
		return false
	for cand in StoryManager.DRAMA_EVENTS:
		if String(cand["id"]) in drama_seen:
			continue
		if day < int(cand.get("min_day", 1)):
			return false
		active_drama = cand.duplicate(true)
		next_drama_day = day + 10 + _rng.randi_range(0, 6)
		return true
	return false


func get_villager_short_name(vid: String) -> String:
	return String(VillagerDatabase.get_villager(vid).get("name", vid)).split(" ")[0]


func resolve_drama_choice(choice_idx: int = 0) -> Dictionary:
	if active_drama.is_empty():
		return {"ok": false, "msg": "当前无进行中的短剧事件"}
	var ev: Dictionary = active_drama
	var ev_id: String = String(ev.get("id", ""))
	var choices: Array = ev.get("choices", [])
	var picked: Dictionary = choices[clampi(choice_idx, 0, maxi(0, choices.size() - 1))] if not choices.is_empty() else {}
	var reply: String = String(picked.get("reply", "海风见证了强哥的这一幕。"))
	if bool(ev.get("is_replay", false)):
		active_drama = {}
		log_event("重温短剧「%s」" % String(ev.get("title", "")), false, true)
		return {"ok": true, "replay": true, "drama_id": ev_id, "gold": 0, "rep": 0, "reply": reply, "deltas": ""}
	var rg: int = int(picked.get("gold", 0))
	var rr: int = int(picked.get("rep", 0))
	var vkey: String = String(picked.get("value_key", ""))
	var vpts: int = int(picked.get("value_pts", 0))
	var gi: String = String(picked.get("gift_item", ""))
	var gq: int = int(picked.get("gift_amt", 0))
	if not (ev_id in drama_seen):
		drama_seen.append(ev_id)
	var parts: Array = []
	if rg != 0:
		var before_g: int = gold
		gold = maxi(0, gold + rg)
		var real_g: int = gold - before_g
		parts.append("金币 %s%d" % ["+" if real_g >= 0 else "", real_g])
	if rr != 0:
		reputation = maxi(0, reputation + rr)
		parts.append("声望 %s%d" % ["+" if rr > 0 else "", rr])
	if not vkey.is_empty() and vpts != 0:
		life_values[vkey] = int(life_values.get(vkey, 0)) + vpts
		var vname: String = {"righteous": "守义", "tycoon": "魄力", "warmth": "温情"}.get(vkey, vkey)
		parts.append("%s %s%d" % [vname, "+" if vpts > 0 else "", vpts])
	var max_pts: int = VillagerDatabase.MAX_HEARTS * VillagerDatabase.HEART_PTS_PER_HEART
	var vd: Dictionary = picked.get("villager_delta", {})
	for vk in vd.keys():
		var dv: int = int(vd[vk])
		if dv == 0:
			continue
		if String(vk) == "*":
			for vid_all in villagers.keys():
				villagers[vid_all]["pts"] = clampi(int(villagers[vid_all].get("pts", 0)) + dv, 0, max_pts)
			parts.append("全村好感%s" % ("↑" if dv > 0 else "↓"))
		elif villagers.has(String(vk)):
			villagers[String(vk)]["pts"] = clampi(int(villagers[String(vk)].get("pts", 0)) + dv, 0, max_pts)
			parts.append("%s好感%s" % [get_villager_short_name(String(vk)), "↑" if dv > 0 else "↓"])
	if not gi.is_empty() and gq > 0:
		add_item(gi, gq)
		parts.append("%s×%d" % [String(ItemDatabase.get_item(gi).get("name", gi)), gq])
	var pdays: int = int(picked.get("payout_days", 0))
	if pdays > 0:
		pending_payouts.append({
			"day": day + pdays,
			"gold": int(picked.get("payout_gold", 0)),
			"rep": int(picked.get("payout_rep", 0)),
			"text": String(picked.get("payout_text", "")),
		})
		parts.append("后续…")
	vitals["san"] = clampf(float(vitals["san"]) + 10.0, 0.0, 100.0)
	story_log.push_front({"kind": "drama", "title": String(ev.get("title", "")), "text": reply})
	emit_fx("discover", player_pos.x, player_pos.y, gi, gq, "chime")
	var delta_txt: String = " · ".join(parts)
	log_event("%s（%s）" % [String(ev.get("title", "")), delta_txt], false, true)
	if not delta_txt.is_empty():
		set_toast(delta_txt, rg < 0 or rr < 0)
	active_drama = {}
	return {"ok": true, "drama_id": ev_id, "gold": rg, "rep": rr, "reply": reply, "deltas": delta_txt}


# ==============================================================================
# v5.1 每日清晨小结 · 光阴流转（年龄、昨日收获、今日潮汐/天气/节庆、延迟回报）
# ==============================================================================
const AGING_LINES: Dictionary = {
	2: ["阿木大叔的鬓角又白了一圈，修船时开始戴老花镜了。", "小渔考上了县城中学，周末才回岛上。", "阿橘胖了一圈，跳上船舷要助跑两步。"],
	3: ["铃兰婆婆的腿脚慢了，去温泉亭要歇两回。", "铁柱当了爹，栈道边多了一只小木马。", "码头那棵老椰树又高了一截，影子能盖住半条船。"],
	4: ["老巴顿把舵交给了徒弟，每天坐在灯塔下看海。", "大金链把金链子换成了一串木佛珠，说话也软了。", "阿橘跳不上窗台了，更喜欢趴在你脚边晒太阳。"],
}


static func get_age_for_day(d: int) -> int:
	return 26 + int(floor(float(maxi(1, d) - 1) * 10.0 / 224.0))


func get_qiang_age() -> int:
	return get_age_for_day(day)


func _take_day_snapshot() -> void:
	var inv_counts: Dictionary = inventory.duplicate()
	var hearts: Dictionary = {}
	for vid in villagers.keys():
		hearts[vid] = int(villagers[vid].get("pts", 0))
	day_snapshot = {"day": day, "gold": gold, "rep": reputation, "inv": inv_counts, "hearts": hearts}


func _build_daily_summary() -> void:
	var payouts_txt: Array = []
	var still: Array = []
	for po in pending_payouts:
		if int(po.get("day", 0)) <= day:
			gold += int(po.get("gold", 0))
			reputation += int(po.get("rep", 0))
			payouts_txt.append(String(po.get("text", "")))
			log_event(String(po.get("text", "")), false, true)
		else:
			still.append(po)
	pending_payouts = still
	if day_snapshot.is_empty():
		_take_day_snapshot()
		return
	var prev_inv: Dictionary = day_snapshot.get("inv", {})
	var gained: Array = []
	var cur_inv: Dictionary = inventory
	for iid in cur_inv.keys():
		var dq: int = int(cur_inv[iid]) - int(prev_inv.get(iid, 0))
		if dq > 0:
			gained.append([String(iid), dq, int(ItemDatabase.get_item(String(iid)).get("price", 0))])
	gained.sort_custom(func(x, y): return int(x[2]) * int(x[1]) > int(y[2]) * int(y[1]))
	var gained_txt: Array = []
	for gi in gained.slice(0, 4):
		gained_txt.append("%s×%d" % [String(ItemDatabase.get_item(String(gi[0])).get("name", gi[0])), int(gi[1])])
	var heart_up: Array = []
	var heart_down: Array = []
	var prev_h: Dictionary = day_snapshot.get("hearts", {})
	for vid in villagers.keys():
		var dp: int = int(villagers[vid].get("pts", 0)) - int(prev_h.get(vid, 0))
		if dp > 0:
			heart_up.append(get_villager_short_name(String(vid)))
		elif dp < 0:
			heart_down.append(get_villager_short_name(String(vid)))
	var yr: int = CalendarFestivalSystem.get_year(day)
	var prev_yr: int = CalendarFestivalSystem.get_year(int(day_snapshot.get("day", day)))
	var next_low: float = get_next_low_tide_hours(total_hours)
	var fest_today: Dictionary = CalendarFestivalSystem.get_festival_for_day(day)
	var fest_up: Dictionary = CalendarFestivalSystem.get_upcoming_festival(day, 3)
	pending_daily_summary = {
		"day": day,
		"date": CalendarFestivalSystem.format_date_long(day),
		"age": get_qiang_age(),
		"gold_delta": gold - int(day_snapshot.get("gold", gold)),
		"rep_delta": reputation - int(day_snapshot.get("rep", reputation)),
		"gained": gained_txt,
		"heart_up": heart_up,
		"heart_down": heart_down,
		"payouts": payouts_txt,
		"low_tide": format_clock(next_low),
		"weather": weather_label(),
		"festival_today": String(fest_today.get("name", "")),
		"festival_up": String(fest_up.get("name", "")) if not fest_up.is_empty() and fest_today.is_empty() else "",
		"new_year": yr > prev_yr,
		"year": yr,
		"aging": AGING_LINES.get(yr, []) if yr > prev_yr else [],
		"has_drama": _maybe_start_natural_drama(),
	}
	_take_day_snapshot()


func evaluate_life_ending() -> String:
	return StoryManager.evaluate_life_ending(self)


func trigger_decade_ending(force_ending_id: String = "") -> Dictionary:
	var halls_done: int = HarborRestorationSystem.get_completed_count(self)
	if force_ending_id.is_empty() and halls_done < 6 and CalendarFestivalSystem.get_year(day) < 4:
		var msg_lk: String = "需先复兴全部 6 座老渔港殿堂（当前 %d/6）或推进至第 4 年，即可开启《十年灯火大典》终章！" % halls_done
		set_toast(msg_lk, true)
		return {"ok": false, "msg": msg_lk}
	var eid: String = force_ending_id if (not force_ending_id.is_empty() and StoryManager.LIFE_ENDINGS.has(force_ending_id)) else evaluate_life_ending()
	life_ending_id = eid
	end_state = eid
	unlock_album_entry("decade_gala_finale")
	var edef: Dictionary = StoryManager.get_ending_def(eid)
	biome_banner_text = String(edef.get("title", "终章 · 十年灯火总舵主"))
	biome_banner_sub = String(edef.get("subtitle", ""))
	biome_banner_timer = 6.0
	vitals["san"] = 100.0
	emit_fx("discover", player_pos.x, player_pos.y, "", 0, "victory")
	log_event("★ 达成人生终章「%s」！%s" % [String(edef["title"]), String(edef["quote"])], false, true)
	return {"ok": true, "ending": eid, "title": String(edef["title"]), "msg": String(edef["title"])}


func check_story_milestones() -> void:
	if not active_story.is_empty() or end_state != "Playing":
		return
	var yr: int = CalendarFestivalSystem.get_year(day)
	var fl_cnt: int = FloatingBaseSystem.count_floating_buildings(self)
	var halls: int = HarborRestorationSystem.get_completed_count(self)
	var any_six_hearts: bool = false
	for rvid in RomanceFamilySystem.ROMANCEABLE_IDS:
		if villagers.has(rvid) and get_villager_heart_count(String(rvid)) >= 6:
			any_six_hearts = true
			break
	var conds: Dictionary = {
		1: pits_cleared >= 1 or day >= 2,
		2: pits_cleared >= 1 or auctions_won >= 1,
		3: bool(cabin_rooms.get("captain", {}).get("searched", false)) or day >= 10,
		4: totem_activated or day >= 16,
		5: lighthouse_repaired or day >= 22,
		6: fl_cnt >= 1 or day >= 28,
		7: FloatingBaseSystem.has_livestream_booth(self) or day >= 34,
		8: boat_tier >= 3 or day >= 42,
		9: any_six_hearts,
		10: not String(romance_state.get("spouse_id", "")).is_empty(),
		11: halls >= 1,
		12: yr >= 2 or reputation >= 400,
		13: day >= 85,
		14: HarborRestorationSystem.is_hall_complete(self, "tide_sea_shrine") or day >= 102,
		15: boat_tier >= 5 or day >= 126,
		16: HarborRestorationSystem.is_hall_complete(self, "village_teahouse") or day >= 134,
		17: ("vortex_conqueror" in album_entries) or day >= 148,
		18: yr >= 3,
		19: yr >= 4,
		20: halls >= 6 or day >= 210,
	}
	for n in range(1, 21):
		if is_chapter_unlocked(n):
			continue
		if bool(conds.get(n, false)) and can_trigger_chapter(n):
			trigger_story_chapter(n)
			return

