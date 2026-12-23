class_name StoryManager
extends RefCounted

# 6 处跨越二十年的「潮汐回声」海岸记忆坐标与诗意文案
const TIDE_ECHOES: Array = [
	{
		"id": "echo_beach",
		"title": "初遇海湾 · 铜铃微响",
		"island": "主岛南滩",
		"x": 23.5,
		"z": -15.5,
		"memory": "海浪退去时，你听见一声清脆的铜铃——二十年前海伯收养了这只爱晒太阳的橘猫，叫它「阿橘」。",
	},
	{
		"id": "echo_grove",
		"title": "椰林微风 · 留声初曲",
		"island": "主岛椰林",
		"x": 7.4,
		"z": -5.2,
		"memory": "椰叶沙沙作响，海螺里传来温厚的笑声：「潮来潮往，别急着赶路，先喝口热茶再看海。」",
	},
	{
		"id": "echo_shipwreck",
		"title": "白鸥号残影 · 未寄家书",
		"island": "东侧沉船礁",
		"x": 67.5,
		"z": 4.5,
		"memory": "旧邮船「白鸥号」曾每周靠岸。海伯留下的最后一封信收件人写着：孙女「小汐」。",
	},
	{
		"id": "echo_coral",
		"title": "南礁摇篮曲 · 荧光约定",
		"island": "南侧珊瑚环礁",
		"x": 26.5,
		"z": -66.5,
		"memory": "珊瑚环礁在星夜泛起蓝光。幼年的小汐曾把心愿吹进海螺：「等爷爷点亮灯塔，我一定乘船来找你。」",
	},
	{
		"id": "echo_highland",
		"title": "火山观星台 · 夜海守望",
		"island": "西北火山高地",
		"x": -14.5,
		"z": 16.5,
		"memory": "海伯常在高地记录每一季风向：「只要还有一个人记得这片海，孤岛就不会孤单。」",
	},
	{
		"id": "echo_lighthouse",
		"title": "北岛老灯塔 · 等候电波",
		"island": "北侧灯塔礁岛",
		"x": -25.5,
		"z": 72.5,
		"memory": "锈蚀的天线微颤，海风中响起熟悉的轻哼——隔着整片海，小汐一直在等待北岛灯塔重新亮起。",
	},
]

# 5 幕温情主线剧情《未寄出的海风信》
const CHAPTERS: Array = [
	{
		"id": "ch1_awakening",
		"chapter_num": 1,
		"title": "第一章 · 潮声初醒",
		"speaker": "阿橘（岛屿橘猫）",
		"portrait": "island_cat",
		"body": "「喵呜——」一只系着旧黄铜铃铛的橘猫蹭过你的裤脚，把一枚泛着珠光的螺旋海螺推到你手边。\n潮水轻轻舔舐沙滩，仿佛这片群岛早已等候你的到来。\n林屿，试着吹响【回声海螺 [F]】，听听海风留下的秘密吧。",
		"summary": "在初遇海湾遇见系着铜铃的橘猫「阿橘」，获赠「回声海螺」。",
		"choices": [
			{"label": "轻轻摸摸阿橘的头", "reply": "阿橘眯起眼睛发出咕噜咕噜的声音，亲密度提升了！", "san_bonus": 15.0, "gift_item": "WildBerry", "gift_amt": 2},
			{"label": "把海螺贴在耳边倾听", "reply": "悠远的海风和弦荡开，仿佛听见有人轻声说着「欢迎回来」。", "san_bonus": 18.0, "gift_item": "Coconut", "gift_amt": 1},
		],
	},
	{
		"id": "ch2_tea_hearth",
		"chapter_num": 2,
		"title": "第二章 · 篝火与第一杯热茶",
		"speaker": "海伯（旧留声记忆）",
		"portrait": "portrait_story_keeper",
		"body": "暖橘色火苗映亮了你的营地，回声海螺缓缓吐出一段温厚沙哑的嗓音：\n「陌生的小友，我是守塔人海伯。这片海有时急躁，可只要有吊床、风铃与一壶花茶，孤岛便成了家。」\n「若是得空，不妨等退潮沙洲浮现，去东边『白鸥号』旧邮船里替我取回那包未寄出的信。」",
		"summary": "安顿好温馨营地，在海螺中听见老守塔人海伯关于旧邮船的托付。",
		"choices": [
			{"label": "泡一杯浆果花茶敬这片海", "reply": "花茶的香气随海风飘远，整个人都放松了下来。", "san_bonus": 20.0, "gift_item": "BerryTea", "gift_amt": 1},
			{"label": "记下白鸥号的方位与托付", "reply": "你默默许下约定，一定会帮海伯把这封信送到。", "san_bonus": 16.0, "gift_item": "FreshWaterBottle", "gift_amt": 1},
		],
	},
	{
		"id": "ch3_mail_ship",
		"chapter_num": 3,
		"title": "第三章 · 沙洲彼岸的旧邮船",
		"speaker": "泛黄的航海邮包",
		"portrait": "item_compass",
		"body": "船长室的柚木抽屉里静静躺着一只防水油布信封，落款是二十年前的秋夜。\n『致小汐：爷爷的腿脚走不动远路啦，把灯塔的铜罗盘和电台钥匙留给下一个顺潮而来的人。若星潮再起，记得来北岛听我讲故事。』\n阿橘跳上甲板，抬头望向南边泛起淡青色微光的珊瑚环礁。",
		"summary": "在东侧沉船寻得海伯二十年前未能寄给孙女「小汐」的家书。",
		"choices": [
			{"label": "仔细收好这封海风家书", "reply": "油布信封贴在胸口格外温暖，旅途忽然有了清晰的方向。", "san_bonus": 22.0, "gift_item": "CannedFood", "gift_amt": 1},
			{"label": "对着海鸥轻念信里的句子", "reply": "海鸥盘旋鸣叫两声，仿佛替你把思念捎向了更远的海面。", "san_bonus": 24.0, "gift_item": "CoconutSoup", "gift_amt": 1},
		],
	},
	{
		"id": "ch4_coral_lullaby",
		"chapter_num": 4,
		"title": "第四章 · 珊瑚吟唱与海风之约",
		"speaker": "珊瑚海螺的回响",
		"portrait": "item_echo_conch",
		"body": "指尖触碰南岛珊瑚图腾的刹那，整片浅海如同被星屑唤醒，蓝宝石般的荧光波纹层层漾开。\n一段清澈的童谣在夜风里回荡——那是年幼的小汐在海边哼唱的摇篮曲。\n从此，群岛的每一个夜晚都将绽放温柔的【荧光星潮】。",
		"summary": "唤醒南侧珊瑚环礁的摇篮曲回声，永久点亮群岛「荧光星潮夜」。",
		"choices": [
			{"label": "赤脚踏入发光的浅浪", "reply": "微凉的荧光海水漫过脚踝，所有疲惫都在浪声里消散。", "san_bonus": 28.0, "gift_item": "BerryTea", "gift_amt": 1},
			{"label": "为阿橘戴上贝壳小祈福结", "reply": "阿橘开心得在白沙滩上转了两个圈，铜铃叮当作响。", "san_bonus": 25.0, "gift_item": "CoconutSoup", "gift_amt": 1},
		],
	},
	{
		"id": "ch5_reunion_wave",
		"chapter_num": 5,
		"title": "第五章 · 跨越海平线的回响",
		"speaker": "小汐（北岛灯塔电台）",
		"portrait": "item_radio_module",
		"body": "金色灯柱缓缓扫过宁静的夜海，无线电里先是一阵轻柔沙沙声，随后传来少女哽咽却欢快的声音：\n「……这里是远洋信使号！北岛灯塔真的重新亮起来了！我看见荧光星潮了！阿橘还在吗？」\n「林屿，谢谢你替爷爷守护这片海。我正顺风而来，很快就能见面啦！」",
		"summary": "修复北岛灯塔电台，联系上海伯的孙女「小汐」，达成治愈真结局。",
		"choices": [
			{"label": "「阿橘在呢，茶也为你煮好了。」", "reply": "电台那头传来破涕为笑的清脆回音——海风终于把这封信寄到了。", "san_bonus": 30.0, "gift_item": "", "gift_amt": 0},
			{"label": "把回声海螺贴近麦克风", "reply": "二十年的潮声穿过电波相连，这一刻，孤岛不再是孤岛。", "san_bonus": 30.0, "gift_item": "", "gift_amt": 0},
		],
	},
]


static func build_initial_echoes() -> Array:
	var out: Array = []
	for e in TIDE_ECHOES:
		out.append({
			"id": e["id"],
			"title": e["title"],
			"island": e["island"],
			"x": float(e["x"]),
			"z": float(e["z"]),
			"memory": e["memory"],
			"found": false,
		})
	return out


static func get_chapter(ch_num: int) -> Dictionary:
	for ch in CHAPTERS:
		if int(ch["chapter_num"]) == ch_num:
			return ch
	return {}


static func get_echo_def(echo_id: String) -> Dictionary:
	for e in TIDE_ECHOES:
		if e["id"] == echo_id:
			return e
	return {}


static func get_story_progress(sim: IslandSimulation) -> Dictionary:
	var found_cnt: int = 0
	for e in sim.tide_echoes:
		if bool(e.get("found", false)):
			found_cnt += 1
	var ch_cnt: int = sim.unlocked_chapters.size() if not sim.unlocked_chapters.is_empty() else sim.story_chapter
	return {
		"chapter": ch_cnt,
		"total_chapters": CHAPTERS.size(),
		"echoes_found": found_cnt,
		"total_echoes": TIDE_ECHOES.size(),
	}
