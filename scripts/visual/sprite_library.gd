class_name SpriteLibrary
extends RefCounted

static var _cache: Dictionary = {}

const ITEM_SPRITE_MAP: Dictionary = {
	"Stick": "item_stick",
	"Bamboo": "bamboo_cluster",
	"Plank": "drift_wood",
	"PalmFrond": "item_palm_frond",
	"Vine": "drift_vine",
	"Rope": "item_rope",
	"NylonRope": "item_rope",
	"Flint": "item_flint",
	"ScrapMetal": "drift_scrap",
	"StoneKnife": "item_flint",
	"StoneSpear": "item_iron_harpoon",
	"IronHarpoon": "item_iron_harpoon",
	"FireDrill": "item_fire_drill",
	"PalmHat": "item_palm_hat",
	"Coconut": "item_coconut",
	"FreshWaterBottle": "item_water_bottle",
	"PlasticBottle": "drift_bottle",
	"RawFish": "item_raw_fish",
	"CookedFish": "item_cooked_fish",
	"DriedFish": "drying_rack",
	"Clam": "tide_clam_rock",
	"WildBerry": "item_wild_berry",
	"Herb": "herb_tuft",
	"Bandage": "item_bandage",
	"Tarp": "lean_to_shelter",
	"WilsonBall": "wilson",
	"FlarePart": "item_flare_part",
	"BrassCompass": "item_compass",
	"RadioModule": "item_radio_module",
	"CannedFood": "item_canned_food",
	"SeaCharm": "coral_totem",
	"EchoConch": "item_echo_conch",
	"BerryTea": "item_berry_tea",
	"CoconutSoup": "item_coconut_soup",
	"RazorClam": "item_razor_clam",
	"SeaUrchin": "item_sea_urchin",
	"BlueCrab": "item_blue_crab",
	"SeaBream": "item_raw_fish",
	"GoldenTuna": "item_golden_tuna",
	"PearlOyster": "item_pearl_oyster",
	"LuminousSquid": "item_luminous_squid",
	"GrilledCrab": "item_blue_crab",
	"UniBowl": "item_uni_bowl",
	"SeafoodFeast": "item_seafood_feast",
	"TideRake": "item_iron_harpoon",
	"FishingNet": "tide_fish_trap",
	"TunaSashimi": "item_seafood_feast",
	"PearlChowder": "item_coconut_soup",
	# v4.0 M1 《强哥的一生》Seasonal Seafood Kings, Antiques & Pit Pumps
	"GoldenDragonLobster": "item_golden_lobster",
	"WildYellowCroaker": "item_yellow_croaker",
	"KingCrab": "item_king_crab",
	"GiantOyster": "item_giant_oyster",
	"RedGrouper": "item_red_grouper",
	"CatEyeSnail": "item_cat_eye_snail",
	"ReefOctopus": "item_octopus",
	"SunkenPorcelain": "item_sunken_porcelain",
	"AncientCoinBox": "item_ancient_coin_box",
	"WaterPumpLv1": "water_pump_lv1",
	"WaterPumpLv2": "water_pump_lv2",
	# v5.0 M2-M4 Deep Sea Seafood Kings, Romance & Floating Base Goods
	"BluefinTuna": "item_bluefin_tuna",
	"GiantAbalone": "item_abalone",
	"MantisShrimp": "item_mantis_shrimp",
	"SeaCucumber": "item_sea_cucumber",
	"SilverPomfret": "item_pomfret",
	"GiantGeoduck": "item_geoduck",
	"SnowCrab": "item_snow_crab",
	"CoralTrout": "item_coral_trout",
	"PearlBrooch": "item_pearl_brooch",
	"TideVowRing": "item_tide_vow_ring",
	"SeafoodGiftBox": "item_seafood_giftbox",
	"WeddingCake": "item_wedding_cake",
}

static var _soft_shadow_tex: ImageTexture = null
static var _radial_glow_tex: ImageTexture = null


static func get_soft_shadow_tex() -> Texture2D:
	if _soft_shadow_tex == null:
		var sz: int = 64
		var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		for y in range(sz):
			var dy: float = (float(y) - 31.5) / 31.0
			for x in range(sz):
				var dx: float = (float(x) - 31.5) / 31.0
				var r: float = sqrt(dx * dx + dy * dy)
				var a: float = pow(clampf(1.0 - r, 0.0, 1.0), 1.75)
				img.set_pixel(x, y, Color(0.06, 0.12, 0.14, a))
		_soft_shadow_tex = ImageTexture.create_from_image(img)
	return _soft_shadow_tex


static func get_radial_glow_tex() -> Texture2D:
	if _radial_glow_tex == null:
		var sz: int = 64
		var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		for y in range(sz):
			var dy: float = (float(y) - 31.5) / 31.0
			for x in range(sz):
				var dx: float = (float(x) - 31.5) / 31.0
				var r: float = sqrt(dx * dx + dy * dy)
				var a: float = pow(clampf(1.0 - r, 0.0, 1.0), 2.15)
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
		_radial_glow_tex = ImageTexture.create_from_image(img)
	return _radial_glow_tex


static func clear_caches() -> void:
	_cache.clear()
	_soft_shadow_tex = null
	_radial_glow_tex = null

const BUILDING_SPRITE_MAP: Dictionary = {
	"Campfire": "campfire",
	"LeanToShelter": "lean_to_shelter",
	"TimberHut": "timber_hut",
	"WaterStill": "water_still",
	"TideFishTrap": "tide_fish_trap",
	"DryingRack": "drying_rack",
	"SignalBeacon": "signal_beacon",
	"Raft": "raft_sailing",
	"Hammock": "cozy_hammock",
	"WindChime": "cozy_wind_chime",
	"TeaStove": "cozy_tea_stove",
	"SeafoodKitchen": "seafood_kitchen",
	"WoodenPier": "wooden_pier",
	"FishMarketStall": "fish_market_stall",
	"WatchTower": "watch_tower",
	"CrewBarracks": "crew_barracks",
	"HarborLantern": "harbor_lantern_post",
	"FlowerArch": "flower_arch",
	"ShellFountain": "shell_fountain",
	"CargoWarehouse": "cargo_warehouse",
	"ArchipelagoMonument": "archipelago_monument",
	"FloatingDeck": "floating_deck",
	"DriftNetWall": "drift_net_wall",
	"AquacultureCage": "aquaculture_cage",
	"SeafoodFactory": "seafood_factory",
	"DesalinationTower": "desalination_tower",
	"LivestreamBooth": "livestream_booth",
}


static func get_tex(sprite_name: String) -> Texture2D:
	if sprite_name.is_empty():
		return null
	if _cache.has(sprite_name):
		return _cache[sprite_name]
	var res_path: String = "res://assets/sprites/%s.png" % sprite_name
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		tex = load(res_path) as Texture2D
	if tex == null:
		var abs_path: String = ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_path):
			var img: Image = Image.new()
			if img.load(abs_path) == OK:
				tex = ImageTexture.create_from_image(img)
	_cache[sprite_name] = tex
	return tex


static func get_item_tex(item_id: String) -> Texture2D:
	var key: String = ITEM_SPRITE_MAP.get(item_id, "drift_wood")
	return get_tex(key)


static func get_building_tex(btype: String) -> Texture2D:
	var key: String = BUILDING_SPRITE_MAP.get(btype, "campfire")
	return get_tex(key)
