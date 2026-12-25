class_name CalendarFestivalSystem
extends RefCounted

# ==============================================================================
# 《强哥的一生 · 潮起十年渔港梦》四季年历与八大海岛节庆系统
# 1年 = 4季 × 14天 = 56天；完整四幕主线跨越 4年（224天，演绎十年逆袭历程）
# ==============================================================================

const DAYS_PER_SEASON: int = 14
const SEASONS_PER_YEAR: int = 4
const DAYS_PER_YEAR: int = DAYS_PER_SEASON * SEASONS_PER_YEAR # 56

const SEASONS: Array = ["Spring", "Summer", "Autumn", "Winter"]
const SEASON_SHORT: Dictionary = {
	"Spring": "春",
	"Summer": "夏",
	"Autumn": "秋",
	"Winter": "冬",
}
const SEASON_FULL: Dictionary = {
	"Spring": "春季 · 开海新潮",
	"Summer": "夏季 · 荧光大汛",
	"Autumn": "秋季 · 金风肥蟹",
	"Winter": "冬季 · 暖泉海王",
}
const SEASON_BONUS_DESC: Dictionary = {
	"Spring": "竹蛏与猫眼海螺丰收 +25% · 绿植生长加速",
	"Summer": "锦绣大青龙与荧光星潮高发 · 盘坑爆窝率提升",
	"Autumn": "开海肥蟹季！青蟹/帝王蟹/野生大黄鱼售价 +20%",
	"Winter": "温泉元气延至 12h · 百年老蚝王/红斑星斑/金枪鱼高发",
}

const SEASON_VISUALS: Dictionary = {
	"Spring": {"tint": Color(1.01, 1.04, 0.98), "sat": 1.04, "badge": Color("#4F9366")},
	"Summer": {"tint": Color(1.03, 1.02, 0.97), "sat": 1.08, "badge": Color("#2E8696")},
	"Autumn": {"tint": Color(1.08, 0.97, 0.88), "sat": 1.06, "badge": Color("#C97A32")},
	"Winter": {"tint": Color(0.94, 0.99, 1.06), "sat": 0.94, "badge": Color("#5B88B4")},
}

# 8 大海岛四季节庆（每季第 6 日与第 13 日）
const FESTIVALS: Array = [
	{
		"id": "spring_opening",
		"season": "Spring",
		"day_of_season": 6,
		"name": "开海祈福节",
		"icon": "raft_sailing",
		"desc": "全村渔船挂起红绸迎新潮！放生祈愿可得全岛乡亲好感与满帆祝福。",
		"reward_gold": 80,
		"heart_bonus": 6,
	},
	{
		"id": "spring_pit_contest",
		"season": "Spring",
		"day_of_season": 13,
		"name": "盘坑盲盒大赛",
		"icon": "tidal_pit_drained",
		"desc": "全岛滩涂大退潮！和大金链比拼盘大坑爆窝手艺，赢取渔村金铲奖赏。",
		"reward_gold": 120,
		"heart_bonus": 8,
	},
	{
		"id": "summer_star_fireworks",
		"season": "Summer",
		"day_of_season": 6,
		"name": "星潮烟花夜",
		"icon": "item_echo_conch",
		"desc": "仲夏荧光星潮点亮海湾，和心仪乡亲漫步白沙滩共赏海上烟火。",
		"reward_gold": 90,
		"heart_bonus": 10,
	},
	{
		"id": "summer_bbq_king",
		"season": "Summer",
		"day_of_season": 13,
		"name": "海滩烧烤厨王赛",
		"icon": "seafood_kitchen",
		"desc": "小岚与海味姐联合评味，端出强哥的拿手海鲜大餐征服全港味蕾！",
		"reward_gold": 140,
		"heart_bonus": 8,
	},
	{
		"id": "autumn_crab_harvest",
		"season": "Autumn",
		"day_of_season": 6,
		"name": "秋风肥蟹丰收节",
		"icon": "item_king_crab",
		"desc": "金秋膏满蟹肥，渔港收购商云集，肥青蟹与帝王蟹拍出全年最高价。",
		"reward_gold": 150,
		"heart_bonus": 8,
	},
	{
		"id": "autumn_regatta",
		"season": "Autumn",
		"day_of_season": 13,
		"name": "群岛乘风赛舟会",
		"icon": "fishing_sloop",
		"desc": "驾驶强哥不断进化的渔船绕礁竞速，赢取全海域船长荣誉徽记。",
		"reward_gold": 180,
		"heart_bonus": 10,
	},
	{
		"id": "winter_hot_spring_tea",
		"season": "Winter",
		"day_of_season": 6,
		"name": "温泉煮茶围炉夜",
		"icon": "hot_spring_pool",
		"desc": "冬日微寒，铃兰婆婆邀全岛在苍青温泉岛围炉煮茶，细数今年得与失。",
		"reward_gold": 120,
		"heart_bonus": 12,
	},
	{
		"id": "winter_lantern_gala",
		"season": "Winter",
		"day_of_season": 13,
		"name": "跨年灯火大典",
		"icon": "harbor_lantern",
		"desc": "渔港千灯齐明，全村齐聚老码头迎新年，见证强哥这一年的成长足迹。",
		"reward_gold": 220,
		"heart_bonus": 12,
	},
]


static func get_year(total_day: int) -> int:
	return maxi(1, int(floor(float(maxi(1, total_day) - 1) / float(DAYS_PER_YEAR))) + 1)


static func get_season_index(total_day: int) -> int:
	return (int(floor(float(maxi(1, total_day) - 1) / float(DAYS_PER_SEASON)))) % SEASONS_PER_YEAR


static func get_season_id(total_day: int) -> String:
	return String(SEASONS[get_season_index(total_day)])


static func get_day_of_season(total_day: int) -> int:
	return ((maxi(1, total_day) - 1) % DAYS_PER_SEASON) + 1


static func get_season_short(total_day: int) -> String:
	return String(SEASON_SHORT.get(get_season_id(total_day), "春"))


static func format_date_compact(total_day: int) -> String:
	return "第%d年 · %s%d日" % [get_year(total_day), get_season_short(total_day), get_day_of_season(total_day)]


static func format_date_long(total_day: int) -> String:
	var sid: String = get_season_id(total_day)
	return "第 %d 年 · %s 第 %d 日" % [get_year(total_day), String(SEASON_FULL.get(sid, "春季")), get_day_of_season(total_day)]


static func get_season_visual(total_day: int) -> Dictionary:
	return SEASON_VISUALS.get(get_season_id(total_day), SEASON_VISUALS["Spring"])


static func get_season_price_mult(item_id: String, total_day: int) -> float:
	var sid: String = get_season_id(total_day)
	if sid == "Autumn" and item_id in ["BlueCrab", "KingCrab", "WildYellowCroaker", "GiantAbalone", "BluefinTuna"]:
		return 1.20
	if sid == "Winter" and item_id in ["GiantOyster", "RedGrouper", "GoldenTuna", "SnowCrab", "SeaCucumber"]:
		return 1.15
	if sid == "Summer" and item_id in ["GoldenDragonLobster", "LuminousSquid", "CoralTrout", "GiantGeoduck"]:
		return 1.15
	if sid == "Spring" and item_id in ["CatEyeSnail", "MantisShrimp", "SilverPomfret"]:
		return 1.15
	return 1.0


static func get_festival_for_day(total_day: int) -> Dictionary:
	var sid: String = get_season_id(total_day)
	var dos: int = get_day_of_season(total_day)
	for f in FESTIVALS:
		if String(f["season"]) == sid and int(f["day_of_season"]) == dos:
			return f
	return {}


static func get_upcoming_festival(total_day: int, horizon_days: int = 2) -> Dictionary:
	for offset in range(0, horizon_days + 1):
		var f: Dictionary = get_festival_for_day(total_day + offset)
		if not f.is_empty():
			var out: Dictionary = f.duplicate(true)
			out["days_until"] = offset
			return out
	return {}
