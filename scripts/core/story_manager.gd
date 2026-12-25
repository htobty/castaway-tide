class_name StoryManager
extends RefCounted

# ==============================================================================
# 《强哥的一生 · 潮起十年渔港梦》叙事与人生哲理数据库（M1 第一幕：破浪少年）
# 保留 6 处海岸潮汐记忆坐标 + 5 章第一幕完整剧本（每项抉择累积三维人生底色）
# ==============================================================================

const LIFE_VALUE_LABELS: Dictionary = {
	"righteous": "守义初心",
	"tycoon": "商海魄力",
	"warmth": "烟火温情",
}

# 6 处海岸「潮汐记忆」坐标与人生感悟文案
const TIDE_ECHOES: Array = [
	{
		"id": "echo_beach",
		"title": "老渔湾 · 阿橘的铜铃",
		"island": "主岛南滩",
		"x": 21.8,
		"z": -14.2,
		"memory": "退潮的沙滩传来清脆铜铃——强哥落魄回村那年，只有橘猫「阿橘」第一个跑来蹭他的裤脚。",
	},
	{
		"id": "echo_grove",
		"title": "椰林灶台 · 第一碗热汤",
		"island": "主岛椰林",
		"x": 4.2,
		"z": -5.8,
		"memory": "椰叶沙沙作响，阿木大叔笑着说：「强子，别听大金链瞎咧咧，潮水从不欺负肯弯腰的人。」",
	},
	{
		"id": "echo_shipwreck",
		"title": "白鸥号残影 · 老船长手记",
		"island": "东侧沉船礁",
		"x": 67.5,
		"z": 4.5,
		"memory": "搁浅的旧邮船「白鸥号」舱里留着一句话：『小船虽破，只要肯出海，海平线永远比昨天更宽。』",
	},
	{
		"id": "echo_coral",
		"title": "南礁荧光 · 慢下来的勇气",
		"island": "南侧珊瑚环礁",
		"x": 26.5,
		"z": -66.5,
		"memory": "星夜下珊瑚泛起蓝光。强哥忽然明白：赚再多金子，也比不上抬头看一眼会发光的海。",
	},
	{
		"id": "echo_highland",
		"title": "火山观星台 · 十年之约",
		"island": "西北火山高地",
		"x": -14.5,
		"z": 16.5,
		"memory": "站在高处俯瞰整片渔港，海风拂面：「一个人发财只是热闹，带着全村富起来，才叫根深叶茂。」",
	},
	{
		"id": "echo_lighthouse",
		"title": "北岛老灯塔 · 归航灯火",
		"island": "北侧灯塔礁岛",
		"x": -25.5,
		"z": 72.5,
		"memory": "老灯塔重新点亮的一刻，整片海的渔船同时鸣笛——无论走多远，总有一盏灯等你回家喝热汤。",
	},
]

# 第一幕《破浪少年》（Ch.1 ~ Ch.5）—— 融入赶海盘坑打脸短剧与轻治愈人生哲理
const CHAPTERS: Array = [
	{
		"id": "ch1_awakening",
		"chapter_num": 1,
		"act": 1,
		"title": "第一章 · 破舢板与大金链",
		"speaker": "阿木大叔（老造船木匠）",
		"portrait": "portrait_npc_mu",
		"body": "二十二岁的强哥刚回到老渔村，势利表哥「大金链」就晃着金链子冷笑：『强子，守着一条漏水破舢板能发什么财？』\n阿木大叔却拍了拍你的肩膀，把修好的小渔舟系在木栈道边，又塞给你一枚祖传回声海螺：\n「别气馁！南滩退潮露出个【泥滩潮汐大坑】，快去亲手盘干它——小船虽破，肯弯腰出海就有风！」",
		"summary": "回乡起点遭大金链嘲讽，得阿木大叔赠船鼓励，迈出盘坑赶海第一步。",
		"choices": [
			{"label": "「大叔放心，我凭双手堂堂正正干出名堂！」", "reply": "阿木大叔朗声大笑，递上两根备用木料。守义初心提升了！", "san_bonus": 15.0, "gift_item": "Plank", "gift_amt": 2, "value_key": "righteous", "value_pts": 10},
			{"label": "「等着瞧，今年我就让大金链高攀不起！」", "reply": "骨子里的闯劲燃起来了！商海魄力提升了！", "san_bonus": 15.0, "gift_item": "Coconut", "gift_amt": 1, "value_key": "tycoon", "value_pts": 10},
			{"label": "先摸摸蹭过来的阿橘，喝口椰水不慌不忙", "reply": "阿橘呼噜呼噜贴着你的鞋面，心一下子安定了下来。烟火温情提升了！", "san_bonus": 20.0, "gift_item": "WildBerry", "gift_amt": 2, "value_key": "warmth", "value_pts": 10},
		],
	},
	{
		"id": "ch2_tea_hearth",
		"chapter_num": 2,
		"act": 1,
		"title": "第二章 · 第一口大坑爆出锦绣龙",
		"speaker": "海味姐（豪爽拍卖商）",
		"portrait": "portrait_npc_haiwei",
		"body": "南滩泥坑终于见底，竟爆出一只金绿流光的传说级「锦绣大青龙」！\n大金链眼珠子都快瞪出来了，还嘴硬压价，却被豪爽的「海味姐」当场揭穿并一路高价抬拍！\n海味姐笑着递来一杯热茶：「强哥，潮水从不欺负肯下苦功夫的人。赚到第一桶金后，别忘了给乡亲置办灶台、也去商船买台【电动抽水泵】盘更大的深坑！」",
		"summary": "首口大坑爆出锦绣大青龙，码头竞价打脸大金链，赢得渔港第一份口碑。",
		"choices": [
			{"label": "把赚来的利润先请乡亲喝茶、修缮码头", "reply": "全村人都夸强哥厚道！守义初心 +12，心情大涨！", "san_bonus": 22.0, "gift_item": "BerryTea", "gift_amt": 1, "value_key": "righteous", "value_pts": 12},
			{"label": "留足本钱冲电动抽水泵与双帆船，把生意做大", "reply": "海味姐竖起大拇指：『有格局！』商海魄力 +12！", "san_bonus": 18.0, "gift_item": "FreshWaterBottle", "gift_amt": 2, "value_key": "tycoon", "value_pts": 12},
		],
	},
	{
		"id": "ch3_mail_ship",
		"chapter_num": 3,
		"act": 1,
		"title": "第三章 · 东礁沉船与旧海图",
		"speaker": "汐月（航海绘师）",
		"portrait": "portrait_npc_xiyue",
		"body": "按 [V] 乘渔舟驶抵东侧沉船沙洲，你在搁浅的「白鸥号」船长室里翻出泛黄海图与古董盲盒线索。\n岸边写生的航海绘师「汐月」合上画夹笑道：\n「强哥，大伙都说你盘坑打脸大金链那幕特别解气！可比起输赢，我觉得你眼里有光——把每段风浪收进舱里，以后回头看都是风景。」",
		"summary": "乘船抵达东礁结识汐月，探秘白鸥号沉船，拓宽整片群岛航路。",
		"choices": [
			{"label": "「以后我带你画遍全部六座岛的潮起潮落！」", "reply": "汐月眼角弯成月牙，画纸上多了强哥的小渔舟。烟火温情 +14！", "san_bonus": 24.0, "gift_item": "CoconutSoup", "gift_amt": 1, "value_key": "warmth", "value_pts": 14},
			{"label": "「记好航线，我要把外海礁坑的珍品全打通！」", "reply": "沉船日志标出了数处深水暗坑坐标！商海魄力 +14！", "san_bonus": 20.0, "gift_item": "CannedFood", "gift_amt": 1, "value_key": "tycoon", "value_pts": 14},
		],
	},
	{
		"id": "ch4_coral_lullaby",
		"chapter_num": 4,
		"act": 1,
		"title": "第四章 · 星潮之夜的慢时光",
		"speaker": "铃兰婆婆（温泉守岛人）",
		"portrait": "portrait_npc_linglan",
		"body": "南珊瑚环礁的夜海泛起漫天蓝宝石荧光，像把银河铺进了浅浪里。\n铃兰婆婆轻抿一口海盐花茶，温和地看着奔波了一天的强哥：\n「孩子，年轻人想翻身、想争一口气都是好事。可记住婆婆一句话——赚再多金子，也别忙到忘了泡一池热泉、陪身边人看一次星潮。」",
		"summary": "点亮荧光星潮夜，在忙碌致富的路上学会慢下来享受烟火与陪伴。",
		"choices": [
			{"label": "赤脚踩进荧光浪花，给阿橘系上贝壳平安结", "reply": "海风温柔得像首摇篮曲，所有疲惫随潮退去。烟火温情 +16！", "san_bonus": 28.0, "gift_item": "BerryTea", "gift_amt": 1, "value_key": "warmth", "value_pts": 16},
			{"label": "向婆婆承诺：一定会把整座渔村守成大家的避风港", "reply": "婆婆欣慰点头，赠你一碗暖胃椰香汤。守义初心 +16！", "san_bonus": 26.0, "gift_item": "CoconutSoup", "gift_amt": 1, "value_key": "righteous", "value_pts": 16},
		],
	},
	{
		"id": "ch5_reunion_wave",
		"chapter_num": 5,
		"act": 1,
		"title": "第五章 · 归航灯火与更远的海",
		"speaker": "渔港乡亲们",
		"portrait": "portrait_npc_lan",
		"body": "北岛老灯塔重新扫出温暖金光，电台里传来全海域渔船此起彼伏的鸣笛欢呼！\n主岛码头灯火通明：小岚端来刚起锅的海鲜大餐，阿木大叔擦亮了造船刨，连嘴硬的大金链都红着脸竖起了大拇指：\n「强哥，从一条破舢板到名震群岛，这只是你精彩人生的第一幕！接下来——水上浮城、四季大典与更广阔的深海，正等着咱们呢！」",
		"summary": "点亮北岛灯塔完成《强哥的一生》第一幕逆袭答卷，全村共庆启新程。",
		"choices": [
			{"label": "「来，大伙儿一起吃顿热乎杂鱼汤，明天继续出海！」", "reply": "满港欢笑声伴着海浪拍岸——真正的成功，是有家、有友、有海风。", "san_bonus": 30.0, "gift_item": "", "gift_amt": 0, "value_key": "warmth", "value_pts": 20},
			{"label": "「全村齐心，咱们把老渔港建成群岛第一海港！」", "reply": "灯塔金光映亮强哥坚定的眼神，新的黄金篇章正徐徐展开！", "san_bonus": 30.0, "gift_item": "", "gift_amt": 0, "value_key": "righteous", "value_pts": 20},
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
