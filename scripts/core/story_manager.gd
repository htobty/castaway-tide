class_name StoryManager
extends RefCounted

# ==============================================================================
# 《强哥的一生 · 潮起十年渔港梦》完整四幕 20 章剧本 + 12 短剧事件 + 5 大治愈结局 + 十年相册
# ==============================================================================

const LIFE_VALUE_LABELS: Dictionary = {
	"righteous": "守义初心",
	"tycoon": "商海魄力",
	"warmth": "烟火温情",
}

const ACT_TITLES: Dictionary = {
	1: "第一幕 · 破浪少年（Ch.1–5）",
	2: "第二幕 · 爆红与成家（Ch.6–10）",
	3: "第三幕 · 浮城浪峰（Ch.11–15）",
	4: "第四幕 · 潮汐归心（Ch.16–20）",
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

# 完整四幕 20 章主线剧情（每章融合赶海短剧爽感与温暖人生哲理）
const CHAPTERS: Array = [
	# ================= 第一幕：破浪少年（Ch.1–5） =================
	{
		"id": "ch1_awakening",
		"chapter_num": 1,
		"act": 1,
		"title": "第一章 · 破舢板与大金链",
		"speaker": "阿木大叔（老造船木匠）",
		"portrait": "portrait_npc_mu",
		"body": "二十六岁的强哥刚回到老渔村，势利表哥「大金链」就晃着金链子冷笑：『强子，守着一条漏水破舢板能发什么财？』\n阿木大叔却拍了拍你的肩膀，把修好的小渔舟系在木栈道边，又塞给你一枚祖传回声海螺：\n「别气馁！南滩退潮露出个【泥滩潮汐大坑】，快去亲手盘干它——小船虽破，肯弯腰出海就有风！」",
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
		"summary": "点亮北岛灯塔完成第一幕破浪逆袭，全村共庆启新程。",
		"choices": [
			{"label": "「来，大伙儿一起吃顿热乎杂鱼汤，明天继续出海！」", "reply": "满港欢笑声伴着海浪拍岸——真正的成功，是有家、有友、有海风。", "san_bonus": 30.0, "gift_item": "", "gift_amt": 0, "value_key": "warmth", "value_pts": 18},
			{"label": "「全村齐心，咱们把老渔港建成群岛第一海港！」", "reply": "灯塔金光映亮强哥坚定的眼神，第二幕黄金篇章正徐徐展开！", "san_bonus": 30.0, "gift_item": "", "gift_amt": 0, "value_key": "righteous", "value_pts": 18},
		],
	},
	# ================= 第二幕：爆红与成家（Ch.6–10） =================
	{
		"id": "ch6_floating_dream",
		"chapter_num": 6,
		"act": 2,
		"title": "第六章 · 铁柱归来与水上蓝图",
		"speaker": "铁柱（憨直发小 · 浮城工头）",
		"portrait": "portrait_npc_tiezhu",
		"body": "发小铁柱扛着一捆松木与浮桶大步走上北坡，黝黑的脸上满是笑意：\n「强哥！岸上地皮有限，可咱家门前这一整片浅海蓝湾宽着呢！按 [B] 切换到【水上浮城】页，先铺海上浮台，再架漂流网墙和深海网箱——咱们把日子直接盖在海面上！」\n「人啊，有时候换个角度看世界，原本挡路的海水，也能变成托起梦想的基石。」",
		"summary": "铁柱献策在浅海开拓水上浮城，开启自动化渔业基建之路。",
		"choices": [
			{"label": "「好主意！咱们先铺海上浮台和漂流网墙！」", "reply": "铁柱拍着胸脯送来一批沉船木板与草绳。商海魄力 +14！", "san_bonus": 22.0, "gift_item": "Plank", "gift_amt": 3, "value_key": "tycoon", "value_pts": 14},
			{"label": "「兄弟齐心，这片水上新家咱俩一块儿敲起来！」", "reply": "铁柱嘿嘿直笑，塞给你两卷结实草绳。守义初心 +14！", "san_bonus": 24.0, "gift_item": "Rope", "gift_amt": 3, "value_key": "righteous", "value_pts": 14},
		],
	},
	{
		"id": "ch7_viral_stream",
		"chapter_num": 7,
		"act": 2,
		"title": "第七章 · 百万围观的海景直播间",
		"speaker": "小渔（海洋博士主播）",
		"portrait": "portrait_npc_xiaoyu",
		"body": "海景直播亭刚亮起环形柔光灯，镜头里强哥一铲子盘出活蹦乱跳的巨蟹与鲍鱼，直播间在线人数瞬间飙破十万！\n海洋博士「小渔」推了推圆框眼镜，笑着举起相机：\n「强哥，大伙爱看你赶海，不只是为了看爆窝，更是羡慕你眼里没有焦虑、手里沾着海风的真实生活！不过流量越热，咱越得守住不抓幼苗的底线呀。」",
		"summary": "与小渔联手开启赶海直播爆红全网，流量之下坚守生态初心。",
		"choices": [
			{"label": "立下规矩：直播间只卖足斤成鱼，小苗一律放生大海", "reply": "弹幕满屏点赞「强哥格局大了」！守义初心 +16！", "san_bonus": 24.0, "gift_item": "SeafoodGiftBox", "gift_amt": 1, "value_key": "righteous", "value_pts": 16},
			{"label": "趁热度推出「强哥严选海味礼盒」，打响渔港招牌", "reply": "礼盒订单瞬间爆满，商船行情大涨！商海魄力 +16！", "san_bonus": 22.0, "gift_item": "SeafoodGiftBox", "gift_amt": 1, "value_key": "tycoon", "value_pts": 16},
		],
	},
	{
		"id": "ch8_diesel_roar",
		"chapter_num": 8,
		"act": 2,
		"title": "第八章 · 柴油机轰鸣破浪而出",
		"speaker": "老巴顿（退休老船长）",
		"portrait": "portrait_npc_barton",
		"body": "当强哥升级出「柴油渔船」与「远洋拖网船」，低沉有力的引擎声震醒了沉睡多年的海港。\n老巴顿扶着船舷望向海面旋转的幽蓝深渊涡流，目光炯炯：\n「小船长，涡流下面藏着蓝鳍金枪鱼与松叶蟹王，也藏着最凶的暗涌。记住——真正的好舵手不是从不害怕，而是心里装着岸上等他的人，所以更懂得何时进退。」",
		"summary": "渔船迈入柴油拖网时代，向三大深海涡流发起初次探险。",
		"choices": [
			{"label": "「谨记前辈教诲，安全满载才是真本事！」", "reply": "老巴顿赞许颔首，赠你一份远洋干粮。守义初心 +15！", "san_bonus": 24.0, "gift_item": "DriedFish", "gift_amt": 2, "value_key": "righteous", "value_pts": 15},
			{"label": "「开足马力，我要把三大涡流的海王全收进图鉴！」", "reply": "海风猎猎，船头劈开白浪！商海魄力 +15！", "san_bonus": 22.0, "gift_item": "FreshWaterBottle", "gift_amt": 2, "value_key": "tycoon", "value_pts": 15},
		],
	},
	{
		"id": "ch9_pearl_confession",
		"chapter_num": 9,
		"act": 2,
		"title": "第九章 · 夕阳潮畔的定情贝",
		"speaker": "小岚 / 汐月 / 小渔",
		"portrait": "portrait_npc_lan",
		"body": "不知从哪天起，强哥出海前总有人默默往行囊里塞热茶，归航时码头边总有一盏晃动的暖灯。\n阿木大叔眨眨眼打趣道：「傻小子，感情和潮汐一样，涨满 6♥ 就该递上【定情珍珠贝】，满 10♥ 盖好抗风木屋就该送上【潮汐誓约戒】啦！船再大，也总得有个叫『家』的泊位。」",
		"summary": "潮畔心动，懂得事业之外最珍贵的是有人共看日落与潮汐。",
		"choices": [
			{"label": "「是啊，愿得一人心，共守这片温柔海湾！」", "reply": "晚霞染红海面，一颗澄澈的定情珍珠仿佛已在心间发光。烟火温情 +20！", "san_bonus": 28.0, "gift_item": "BerryTea", "gift_amt": 2, "value_key": "warmth", "value_pts": 20},
			{"label": "「我要把水上浮城与木屋都修得漂漂亮亮，给TA最好的家！」", "reply": "有担当的男人最帅！烟火温情 +15，守义初心 +10！", "san_bonus": 26.0, "gift_item": "Plank", "gift_amt": 3, "value_key": "warmth", "value_pts": 15},
		],
	},
	{
		"id": "ch10_island_wedding",
		"chapter_num": 10,
		"act": 2,
		"title": "第十章 · 红绸十里的海岛喜宴",
		"speaker": "全村乡亲们",
		"portrait": "portrait_npc_xiaoyu",
		"body": "海风吹拂着满街扶桑花门，十位乡亲欢声笑语地围坐长桌：阿木大叔敲响礼锣，大金链豪气包了个大红包，阿橘脖子上系着小红花蹲在蛋糕旁打转！\n钟声悠扬，强哥牵起挚爱之手望向大海：\n「二十多岁时以为人生是单枪匹马闯天下；三十岁才懂，最踏实的幸福，是有人陪你把寻常柴米油盐过成诗。」",
		"summary": "在全村祝福中成家立业，完成第二幕《爆红与成家》的人生跃迁。",
		"choices": [
			{"label": "「敬海风，敬乡亲，更敬愿意陪我走过四季的你！」", "reply": "全场响起经久不息的掌声与海鸥鸣唱！烟火温情 +24！", "san_bonus": 35.0, "gift_item": "WeddingCake", "gift_amt": 1, "value_key": "warmth", "value_pts": 24},
			{"label": "「成家只是新起点，明天起咱们共同复兴整座老渔港！」", "reply": "乡亲们齐声叫好，老渔港的明天充满希望！守义初心 +22！", "san_bonus": 30.0, "gift_item": "SeafoodFeast", "gift_amt": 1, "value_key": "righteous", "value_pts": 22},
		],
	},
	# ================= 第三幕：浮城浪峰（Ch.11–15） =================
	{
		"id": "ch11_old_shrine_vow",
		"chapter_num": 11,
		"act": 3,
		"title": "第十一章 · 老渔港六大复兴殿堂",
		"speaker": "阿木大叔（老造船木匠）",
		"portrait": "portrait_npc_mu",
		"body": "主岛东湾坡地上，青瓦红灯的「老渔港海神祠」静静伫立，石碑上刻着老渔村最辉煌时的六座地标——石碑、集市、船坞、海神祠、茶楼、主灯塔。\n阿木大叔摩挲着斑驳石刻叹道：「强哥，按 [K] 就能查看六大复兴殿堂的收集清单。咱们若能把这六座殿堂一一重修起来，老渔港的魂就真正活过来啦！」",
		"summary": "立誓重修老渔港六大复兴殿堂，将个人财富化作全村百年的共同福祉。",
		"choices": [
			{"label": "「一根木、一颗贝，我带全村把六座殿堂全修回来！」", "reply": "海神祠石灯微微发亮，守义初心 +18！", "san_bonus": 25.0, "gift_item": "Rope", "gift_amt": 3, "value_key": "righteous", "value_pts": 18},
			{"label": "「修好集市与龙骨船坞，咱就能造深海母船赚大钱！」", "reply": "复兴与致富齐头并进！商海魄力 +18！", "san_bonus": 22.0, "gift_item": "ScrapMetal", "gift_amt": 2, "value_key": "tycoon", "value_pts": 18},
		],
	},
	{
		"id": "ch12_tycoon_buyout",
		"chapter_num": 12,
		"act": 3,
		"title": "第十二章 · 外海资本的收购暗潮",
		"speaker": "海味姐（豪爽拍卖商）",
		"portrait": "portrait_npc_haiwei",
		"body": "随着强哥的水上浮城名声大噪，外海财团派人开出天价支票，想买断整片潮汐滩涂改建成封闭私家俱乐部，还放言『渔民给点遣散费搬走就行』。\n大金链这回竟然第一个跳出来拍桌子骂走掮客！海味姐笑着望向强哥：\n「强哥，大笔热钱摆在眼前，你是守住乡亲世代赶海的根，还是跟资本谈条件借力打力？」",
		"summary": "拒绝外海资本吞并渔村滩涂，大金链彻底蜕变与全村同仇敌忾。",
		"choices": [
			{"label": "当场撕掉收购契约：「老渔港是乡亲们的根，多少钱都不卖！」", "reply": "全村欢呼雷动，大金链红着眼圈喊『强哥敞亮』！守义初心 +22！", "san_bonus": 28.0, "gift_item": "AncientCoinBox", "gift_amt": 1, "value_key": "righteous", "value_pts": 22},
			{"label": "拒绝买断但签下「强哥渔港海鲜独家供货协议」，反客为主！", "reply": "既保住渔村又拿下全海域最高溢价！商海魄力 +22！", "san_bonus": 26.0, "gift_item": "SeafoodGiftBox", "gift_amt": 2, "value_key": "tycoon", "value_pts": 22},
		],
	},
	{
		"id": "ch13_autumn_typhoon",
		"chapter_num": 13,
		"act": 3,
		"title": "第十三章 · 秋日超级台风大抢险",
		"speaker": "铁柱（浮城工头）",
		"portrait": "portrait_npc_tiezhu",
		"body": "那年秋天，十年一遇的超级台风夹着巨浪直扑海湾！浅海浮台的缆绳发出刺耳咯吱声，全村渔船危在旦夕。\n铁柱大喊：「强哥！我已把全村老小安顿进抗风木屋，但浮城网箱和渔船必须有人顶浪加固！」\n那一夜，十位乡亲披着雨衣手拉手在灯塔光柱下筑起人墙——风再狂，吹不散人心齐聚的光。",
		"summary": "直面十年一遇强台风危机，全村十人风雨同舟守护浮城与家园。",
		"choices": [
			{"label": "优先抢救乡亲们的渔船与木屋，浮城损了再重盖", "reply": "风暴过后全村无一人受伤，大家自发替你修好了浮台！守义初心 +24！", "san_bonus": 28.0, "gift_item": "Plank", "gift_amt": 5, "value_key": "righteous", "value_pts": 24},
			{"label": "启动柴油拖网船顶浪牵引护住整座水上浮城！", "reply": "奇迹般保住全部网箱与加工坊！商海魄力 +24！", "san_bonus": 26.0, "gift_item": "Tarp", "gift_amt": 2, "value_key": "tycoon", "value_pts": 24},
		],
	},
	{
		"id": "ch14_shrine_miracle",
		"chapter_num": 14,
		"act": 3,
		"title": "第十四章 · 海神祠亮灯与星潮回响",
		"speaker": "铃兰婆婆（温泉守岛人）",
		"portrait": "portrait_npc_linglan",
		"body": "台风退去后的第一个满月夜，「潮汐海神祠」青瓦上的铜铃无风自鸣，整片海湾如镜面般退开罕见大潮，漫天蓝色荧光从南礁一路铺到家门口。\n铃兰婆婆轻声道：「敬畏大海的人，大海也会温柔回报。现在你可以随时在海神祠祈愿【大退潮】或【星潮夜】了。」",
		"summary": "风暴之后见彩虹，海神祠重光，体悟人与大海和谐共生的哲理。",
		"choices": [
			{"label": "为全村祈愿年年风调雨顺、出海平安归来", "reply": "温柔海风拂过发梢，星光落满双肩。烟火温情 +20！", "san_bonus": 30.0, "gift_item": "PearlOyster", "gift_amt": 2, "value_key": "warmth", "value_pts": 20},
			{"label": "记下星潮规律，带领舰队远征北极深海龙涡！", "reply": "深海航道豁然开朗！商海魄力 +20！", "san_bonus": 26.0, "gift_item": "GiantAbalone", "gift_amt": 1, "value_key": "tycoon", "value_pts": 20},
		],
	},
	{
		"id": "ch15_mothership_launch",
		"chapter_num": 15,
		"act": 3,
		"title": "第十五章 · 龙骨船坞与深海母船下水",
		"speaker": "阿木大叔 & 老巴顿",
		"portrait": "portrait_npc_barton",
		"body": "龙骨大船坞的木屑飞舞了整整一个季节，当「深海母船」与传说级「十年灯塔旗舰」的龙骨稳稳滑入碧海，全岛爆发出震天欢呼！\n阿木大叔眼眶湿润：「强哥，我打了一辈子船，今天终于造出了能照亮整片群岛的大船！」\n从当年一条漏水破舢板，到今日浮城连片、巨舰扬帆——第三幕《浮城浪峰》，圆满落幕！",
		"summary": "龙骨船坞重兴，深海母船下水，完成从渔民到群岛船王的史诗蜕变。",
		"choices": [
			{"label": "「大叔，船头铭牌刻上咱全村十个人的名字！」", "reply": "这艘船承载着整座海岛的梦想！守义初心 +22！", "san_bonus": 30.0, "gift_item": "BluefinTuna", "gift_amt": 1, "value_key": "righteous", "value_pts": 22},
			{"label": "「扬帆深海龙涡，让二十四种海王齐聚图鉴！」", "reply": "深海母船鸣笛启航！商海魄力 +22！", "san_bonus": 28.0, "gift_item": "CoralTrout", "gift_amt": 1, "value_key": "tycoon", "value_pts": 22},
		],
	},
	# ================= 第四幕：潮汐归心（Ch.16–20） =================
	{
		"id": "ch16_village_teahouse",
		"chapter_num": 16,
		"act": 4,
		"title": "第十六章 · 茶楼一壶旧时光",
		"speaker": "小岚（海风小厨娘）",
		"portrait": "portrait_npc_lan",
		"body": "乡亲议事茶楼落成那晚，炉火暖融融地煮着海盐花茶。十位乡亲细数这几年的变迁：\n阿浪考出了大副执照，汐月的群岛画集火遍大陆，小渔的海洋保护站挂上了牌，大金链改行做了童叟无欺的诚信海产馆老板。\n小岚笑着替你添茶：「强哥，你看——当初那个被嘲笑的穷小子，如今成了所有人心里最靠得住的港湾。」",
		"summary": "议事茶楼落成，看见身边每个人都因你的善意与努力变得更好。",
		"choices": [
			{"label": "「不是我照亮大家，是大家一起把我从低谷托了起来。」", "reply": "满座温热笑声，杯中花茶香气四溢。烟火温情 +24！", "san_bonus": 32.0, "gift_item": "BerryTea", "gift_amt": 2, "value_key": "warmth", "value_pts": 24},
			{"label": "「再接再厉，咱们把最后一座主灯塔也点亮！」", "reply": "众人举杯相约十年大典！守义初心 +22！", "san_bonus": 28.0, "gift_item": "PearlChowder", "gift_amt": 1, "value_key": "righteous", "value_pts": 22},
		],
	},
	{
		"id": "ch17_abyss_king",
		"chapter_num": 17,
		"act": 4,
		"title": "第十七章 · 深海龙涡的终极海王",
		"speaker": "小渔（海洋博士主播）",
		"portrait": "portrait_npc_xiaoyu",
		"body": "北极深海龙涡翻涌着翡翠色暗流，强哥驾着旗舰亲手起网，阳光下银光万丈的「蓝鳍金枪鱼」与「七彩东星斑」跃出水面！\n小渔激动得连拍几十张照片，随即轻声感叹：\n「强哥，大海把最罕见的奇珍都藏在最深的风浪里——就像人生，走过最难的坑洼，才配得上最辽阔的晴空。」",
		"summary": "征服深海龙涡收获传说级海王，体悟历经风浪后的从容与辽阔。",
		"choices": [
			{"label": "留下一枚鱼鳞标本放进博物馆，余下设全村海王宴！", "reply": "渔港史上最豪气的全村海鲜宴开席啦！烟火温情 +20！", "san_bonus": 30.0, "gift_item": "TunaSashimi", "gift_amt": 1, "value_key": "warmth", "value_pts": 20},
			{"label": "拿去码头压轴竞价，创下老渔港百年最高成交纪录！", "reply": "商船与商队轰动群岛！商海魄力 +22！", "san_bonus": 28.0, "gift_item": "BluefinTuna", "gift_amt": 1, "value_key": "tycoon", "value_pts": 22},
		],
	},
	{
		"id": "ch18_passing_torch",
		"chapter_num": 18,
		"act": 4,
		"title": "第十八章 · 给年轻渔民的一把赶海耙",
		"speaker": "阿浪（年轻大副）",
		"portrait": "portrait_npc_lang",
		"body": "退潮的南滩上，几个刚回村创业的年轻人正对着泥洼大坑犯愁。强哥走过去，把自己用得发亮的第一把赶海铁耙递了过去，就像当年阿木大叔递给他小渔舟那样。\n阿浪笑着拍下这一幕：「强哥，你看——潮水退了又涨，渔村的故事就这样一代代传下去啦。」",
		"summary": "将第一把赶海耙传给新一代返乡青年，初心如潮代代相传。",
		"choices": [
			{"label": "手把手教他们看水泡、辨潮汐，倾囊相授不藏私", "reply": "年轻人深深鞠躬，守义初心 +24！", "san_bonus": 30.0, "gift_item": "GoldenDragonLobster", "gift_amt": 1, "value_key": "righteous", "value_pts": 24},
			{"label": "邀他们加入水上浮城合作社，共享渠道与码头", "reply": "渔港合作社越做越红火！商海魄力 +20，守义初心 +10！", "san_bonus": 28.0, "gift_item": "SeafoodGiftBox", "gift_amt": 1, "value_key": "tycoon", "value_pts": 20},
		],
	},
	{
		"id": "ch19_sunset_cat",
		"chapter_num": 19,
		"act": 4,
		"title": "第十九章 · 暮色港湾与老友阿橘",
		"speaker": "橘猫「阿橘」",
		"portrait": "cat_idle",
		"body": "十年光阴悄然流过，当年那个毛绒绒追螃蟹的小橘猫「阿橘」，如今成了整座渔港最受宠的荣誉港长，依旧每天准时趴在强哥脚边晒夕阳。\n海浪一遍遍轻拍木栈道，所有争执、失意、拼搏与狂欢，都在这一刻沉淀成无比清澈的宁静。\n你忽然懂得：所谓传奇人生，不过是把平凡的每一天，都活得热气腾腾、问心无愧。",
		"summary": "与相伴十年的阿橘共赏渔港日落，心境澄明，静候十年大典。",
		"choices": [
			{"label": "给阿橘剥一只鲜甜烤虾，静静听完这一整场潮声", "reply": "阿橘满足地呼噜起来，金色余晖洒满港湾。烟火温情 +26！", "san_bonus": 35.0, "gift_item": "CookedFish", "gift_amt": 2, "value_key": "warmth", "value_pts": 26},
			{"label": "站起身整理好船长披风，准备迎接明天的十年灯火大典！", "reply": "千帆列阵，整座老渔港都在等待强哥的荣耀时刻！", "san_bonus": 32.0, "gift_item": "PearlOyster", "gift_amt": 2, "value_key": "righteous", "value_pts": 24},
		],
	},
	{
		"id": "ch20_decade_gala",
		"chapter_num": 20,
		"act": 4,
		"title": "第二十章 · 潮起十年灯火大典",
		"speaker": "老渔港全体乡亲",
		"portrait": "portrait_npc_mu",
		"body": "十年主灯塔彻夜长明，整片群岛的渔船点亮灯笼连成星海！\n十位乡亲、挚爱伴侣与橘猫阿橘齐聚海神祠前，共同举杯致敬强哥走过的十年：\n从漏水破舢板、南滩第一口泥洼大坑，到水上浮城、深海龙涡、六座复兴殿堂……\n此刻，你的人生底色已然绘就——随时可在【老渔港复兴殿堂 [K]】开启你的专属《强哥十年人生终章》！（达成终章后仍可继续自由漫游海岛哦）",
		"summary": "二十章完整史诗圆满收官，开启五大治愈人生终章与永恒海岛漫游。",
		"choices": [
			{"label": "「敬这片养育我的蔚蓝大海——强哥的故事，永不散场！」", "reply": "礼花升空映亮整片群岛！已解锁《十年灯火大典》终章仪式！", "san_bonus": 40.0, "gift_item": "WeddingCake", "gift_amt": 1, "value_key": "warmth", "value_pts": 20},
			{"label": "「千帆归港，灯火长明——我随时准备见证我的人生答卷！」", "reply": "可在【复兴殿堂 [K]】或直接触发终章证书，记录十年辉煌！", "san_bonus": 40.0, "gift_item": "SeafoodFeast", "gift_amt": 1, "value_key": "righteous", "value_pts": 20},
		],
	},
]

# 12 个赶海短剧 / 人生百态抉择（v5.1：每个选择都有真实代价，回复不再报数字，增减以小字提示）
# 字段：gold/rep 可为负；villager_delta = {村民id: 好感点, "*": 全村}；payout_days/payout_gold/payout_rep/payout_text = 延迟回报
const DRAMA_EVENTS: Array = [
	{
		"id": "drama_01_fake_crab", "min_day": 4,
		"title": "短剧 · 码头绑绳秤风波",
		"speaker": "大金链 & 游客",
		"portrait": "portrait_npc_jin",
		"body": "外地游客质疑码头有黑心商贩拿粗湿草绳压秤卖蟹，人群议论纷纷！你正好提着刚盘出的肥青蟹路过，所有镜头都对准了强哥。",
		"choices": [
			{"label": "当场剪断自家草绳裸称，立牌『少一两赔十』", "reply": "草绳一剪，秤杆翘得老高。今天少挣了些，可围观的游客记住了你这张脸。大金链铁青着脸挤出了人群。", "gold": -30, "rep": 12, "value_key": "righteous", "value_pts": 10, "villager_delta": {"villager_jin": -6, "villager_haiwei": 8}},
			{"label": "不掺和，借着人气推销自家透明礼盒", "reply": "礼盒卖得飞快，钱袋子鼓了起来。只是海味姐看你的眼神里，多了点说不清的东西。", "gold": 60, "rep": -6, "value_key": "tycoon", "value_pts": 8, "villager_delta": {"villager_haiwei": -6}},
		],
	},
	{
		"id": "drama_02_grandma_oyster", "min_day": 12,
		"title": "短剧 · 泥坑底的百年老蚝",
		"speaker": "铃兰婆婆",
		"portrait": "portrait_npc_linglan",
		"body": "大退潮时你在礁石缝挖出一只罕见百年老蚝王，富商当场掏钱想买去做摆件。铃兰婆婆却拄着拐杖说，这是她老伴当年亲手放养在礁湾的纪念贝。",
		"choices": [
			{"label": "婉拒富商，把老蚝王轻轻放回礁湾", "reply": "老蚝沉回礁缝，吐出一串细泡。婆婆没说谢谢，只是那天晚上，把你的汤碗又添满了一次。", "gold": 0, "rep": 8, "value_key": "warmth", "value_pts": 12, "villager_delta": {"villager_linglan": 12}},
			{"label": "卖给富商，钱货两讫", "reply": "富商满意地把老蚝装进玻璃柜。铃兰婆婆在礁石上坐到了天黑。", "gold": 150, "rep": -8, "value_key": "tycoon", "value_pts": 10, "villager_delta": {"villager_linglan": -14}},
		],
	},
	{
		"id": "drama_03_baby_turtle", "min_day": 20,
		"title": "短剧 · 被渔网缠住的小海龟",
		"speaker": "小渔",
		"portrait": "portrait_npc_xiaoyu",
		"body": "退潮正旺，漂流网墙边一只小海龟被废弃尼龙绳缠住了鳍。可泥坑里那窝货眼看就要见底——潮水不等人。小渔举着镜头，紧张地看着你。",
		"choices": [
			{"label": "立刻停工，小心剪断缠绳、涂药放生", "reply": "小海龟回头看了你一眼，钻进浪里。等你回到泥坑，潮水已经漫过了坑沿。", "gold": -40, "rep": 10, "value_key": "righteous", "value_pts": 12, "villager_delta": {"villager_xiaoyu": 10}},
			{"label": "先把这窝货盘完，回头再来救", "reply": "一桶好货到手。等你跑回来，网里只剩一截被咬断的尼龙绳。小渔默默关掉了直播。", "gold": 50, "rep": -8, "value_key": "tycoon", "value_pts": 6, "villager_delta": {"villager_xiaoyu": -10}},
		],
	},
	{
		"id": "drama_04_city_chef", "min_day": 30,
		"title": "短剧 · 挑剔美食博主来踢馆",
		"speaker": "小岚",
		"portrait": "portrait_npc_lan",
		"body": "城里来的傲慢美食博主嗤笑小渔村只有土味大排档，挑衅说如果强哥和小岚能端出一道让他惊艳的海鲜，他就免费宣传三天。",
		"choices": [
			{"label": "用刚出水的海胆和青椰炖一碗暖汤", "reply": "博主喝完沉默了很久，最后只在视频里写了一句：这是海的味道。小岚在灶台后偷偷笑了。", "gold": -20, "rep": 14, "value_key": "warmth", "value_pts": 10, "villager_delta": {"villager_lan": 10}},
			{"label": "砸钱上现切金枪鱼拼盘，用顶级食材镇场", "reply": "满桌金光，镜头前很好看，博主连连点头。只是收拾盘子时，小岚一句话也没说。", "gold": -80, "rep": 22, "value_key": "tycoon", "value_pts": 10, "villager_delta": {"villager_lan": -4}},
		],
	},
	{
		"id": "drama_05_jin_bet", "min_day": 45,
		"title": "短剧 · 大金链的全村烤鱼赌约",
		"speaker": "大金链",
		"portrait": "portrait_npc_jin",
		"body": "大金链听说你盘深坑出了沉船青花瓷，死鸭子嘴硬说肯定是假的，还当众立下赌约：『要是海味姐验出真货，我当场请全村吃烤鱼！』结果——是真货。",
		"choices": [
			{"label": "笑眯眯亮出底款，请大金链兑现全村烤鱼宴", "reply": "全村吃得满嘴流油，孩子们追着你喊强哥。大金链掏钱时手都在抖，背地里骂了你三天。", "gold": 0, "rep": 10, "value_key": "warmth", "value_pts": 10, "villager_delta": {"*": 3, "villager_jin": -14}},
			{"label": "免了赌约，掏本金拉他入股做深海礼盒", "reply": "大金链愣了半天，第一次正儿八经喊了你一声强哥。他拍着胸脯说，三个月后连本带利还你——谁知道呢。", "gold": -100, "rep": 0, "value_key": "tycoon", "value_pts": 12, "villager_delta": {"villager_jin": 16}, "payout_days": 42, "payout_gold": 260, "payout_rep": 6, "payout_text": "大金链拎着一个鼓鼓的信封找上门：『表哥说话算话！』当初那笔入股，连本带利回来了。"},
		],
	},
	{
		"id": "drama_06_drift_bottle", "min_day": 60,
		"title": "短剧 · 十年前的许愿漂流瓶",
		"speaker": "汐月",
		"portrait": "portrait_npc_xiyue",
		"body": "汐月在东礁白沙滩捡到一只缠满贝壳的玻璃瓶，里面是十年前一个失意上班族写的纸条：『好想逃离格子间，去海边看一次完整的日出。』",
		"choices": [
			{"label": "认真回信装进新瓶，邀请有缘人来老渔港喝茶", "reply": "你把瓶子扔向退潮的海。汐月说，这大概是她见过最浪漫的一件傻事。", "gold": -30, "rep": 6, "value_key": "warmth", "value_pts": 12, "villager_delta": {"villager_xiyue": 10}, "payout_days": 30, "payout_gold": 0, "payout_rep": 14, "payout_text": "一个背着双肩包的年轻人出现在码头，手里攥着你写的那封信：『我来看日出了。』"},
			{"label": "把纸条印成海报，推出『海岛疗愈赶海游』", "reply": "游客来了一批又一批，民宿天天满房。汐月看着墙上那张海报，轻轻叹了口气。", "gold": 120, "rep": 0, "value_key": "tycoon", "value_pts": 10, "villager_delta": {"villager_xiyue": -8}},
		],
	},
	{
		"id": "drama_07_broken_pump", "min_day": 75,
		"title": "短剧 · 铁柱深夜修坏水泵",
		"speaker": "铁柱",
		"portrait": "portrait_npc_tiezhu",
		"body": "铁柱为了帮邻居老伯早点盘干鱼塘，借了你的抽水泵，累得手滑摔裂了外壳。他满头大汗蹲在栈道边，掏出皱巴巴的私房钱要赔你。",
		"choices": [
			{"label": "拍拍他肩膀：『机器坏了能修，帮乡亲的情分最金贵』", "reply": "你自己掏钱修好了泵。第二天一早，门口整整齐齐码着一摞他连夜刨好的木板。", "gold": -60, "rep": 6, "value_key": "righteous", "value_pts": 12, "villager_delta": {"villager_tiezhu": 14}, "gift_item": "Plank", "gift_amt": 4},
			{"label": "照价收下赔款：亲兄弟明算账", "reply": "铁柱把钱数了三遍才递过来。之后好几天，他远远看见你就绕路走。", "gold": 60, "rep": -6, "value_key": "tycoon", "value_pts": 6, "villager_delta": {"villager_tiezhu": -16}},
		],
	},
	{
		"id": "drama_08_cat_treasure", "min_day": 90,
		"title": "短剧 · 阿橘刨出古币小匣",
		"speaker": "橘猫「阿橘」",
		"portrait": "cat_idle",
		"body": "午后阿橘在椰林树根下疯狂刨沙，叼出一只沉甸甸的旧铜匣——里面是一把古币，还有半张老船长写给渔村小学的捐资清单。",
		"choices": [
			{"label": "按老船长遗愿，拿古币修缮渔村图书角", "reply": "孩子们的读书声从图书角飘出来。阿橘趴在窗台上晒太阳，尾巴一甩一甩。", "gold": -120, "rep": 14, "value_key": "righteous", "value_pts": 15, "villager_delta": {"*": 4}},
			{"label": "请海味姐鉴定古币，卖个好价钱", "reply": "古币换成了一沓厚厚的钞票。那半张捐资清单，被你夹进了抽屉最底层。", "gold": 180, "rep": -10, "value_key": "tycoon", "value_pts": 10, "villager_delta": {}},
		],
	},
	{
		"id": "drama_09_fog_rescue", "min_day": 110,
		"title": "短剧 · 迷雾海道紧急拖船",
		"speaker": "老巴顿",
		"portrait": "portrait_npc_barton",
		"body": "傍晚翡翠迷雾突降，一艘外地观光小艇引擎熄火，困在暗礁边发出求救信号。可今天是本季最好的一次大退潮，坑里的货不等人。",
		"choices": [
			{"label": "放弃盘坑，点亮船灯冲进迷雾把人拖回港", "reply": "你把人拖回港时浑身湿透，退潮早就过了。被救的人握着你的手说，他会记住这座小岛的名字。", "gold": 0, "rep": 16, "value_key": "righteous", "value_pts": 14, "villager_delta": {"villager_barton": 12}, "payout_days": 28, "payout_gold": 150, "payout_rep": 10, "payout_text": "一封盖着外地邮戳的信寄到了渔港，里面有一面锦旗，和一张被救游客全家的合影。"},
			{"label": "打电话叫海警，自己赶回去盘坑", "reply": "海警两小时后才到，好在人没事。一桶好货到手——只是那天老巴顿一句话也没跟你说。", "gold": 80, "rep": -4, "value_key": "tycoon", "value_pts": 6, "villager_delta": {"villager_barton": -10}},
		],
	},
	{
		"id": "drama_10_hot_spring_story", "min_day": 130,
		"title": "短剧 · 温泉雾气里的慢哲理",
		"speaker": "铃兰婆婆",
		"portrait": "portrait_npc_linglan",
		"body": "连轴转忙了一整季，铃兰婆婆硬是把强哥按在温泉亭边喝茶：『孩子，你看这海潮，从来不是一直往前冲的，退一退，才能蓄满下一次浪花。』",
		"choices": [
			{"label": "放下渔网和账本，陪婆婆和乡亲泡一天暖泉", "reply": "那天什么也没干。夜里你睡得出奇地沉，梦见了小时候的海。", "gold": -50, "rep": 4, "value_key": "warmth", "value_pts": 14, "villager_delta": {"villager_linglan": 10, "villager_mu": 6}},
			{"label": "灵机一动，在茶席上规划『温泉+赶海』旅游线", "reply": "婆婆叹了口气，给你续上一杯茶：『年轻人，海是追不完的。』", "gold": 100, "rep": 4, "value_key": "tycoon", "value_pts": 10, "villager_delta": {"villager_linglan": -6}},
		],
	},
	{
		"id": "drama_11_storm_net", "min_day": 150,
		"title": "短剧 · 暴雨前的漂流宝箱潮",
		"speaker": "阿浪",
		"portrait": "portrait_npc_lang",
		"body": "一阵急雨过后，海流卷来大批外海沉船漂流木箱！阿浪跑来报信：『强哥，趁雨停前快抢捞！』码头上几个今年没收成的老渔民也眼巴巴望着海面。",
		"choices": [
			{"label": "招呼没收成的渔民一起打捞，见者有份", "reply": "大伙儿你一箱我一箱，雨停时码头上全是笑声。分到你手里的不多，但够用。", "gold": 40, "rep": 10, "value_key": "righteous", "value_pts": 12, "villager_delta": {"*": 3}, "gift_item": "Plank", "gift_amt": 4},
			{"label": "指挥船队全速截获，打包转卖商船", "reply": "满满一船货。可回港时，那几个老渔民蹲在码头抽烟，谁也没抬头看你。", "gold": 200, "rep": -12, "value_key": "tycoon", "value_pts": 12, "villager_delta": {"*": -4}},
		],
	},
	{
		"id": "drama_12_decade_photo", "min_day": 190,
		"title": "短剧 · 渔港全景大合照",
		"speaker": "小渔 & 汐月",
		"portrait": "portrait_npc_xiaoyu",
		"body": "夕阳把整座水上浮城和老渔港镀上一层暖金色。小渔支起三脚架，汐月展开画布，乡亲们把强哥和阿橘推到最中间，喊着『三、二、一——』",
		"choices": [
			{"label": "咧嘴大笑比出大拇指：『祝老渔港岁岁平安！』", "reply": "快门落下的瞬间，有人在哭，有人在笑。这张照片后来挂在了茶楼最显眼的位置。", "gold": 0, "rep": 10, "value_key": "warmth", "value_pts": 16, "villager_delta": {"*": 5}, "gift_item": "SeafoodFeast", "gift_amt": 1},
			{"label": "举起回声海螺高呼：『下一个十年，继续向深海！』", "reply": "喊声惊起一群海鸥。你忽然意识到——自己已经不年轻了。", "gold": 0, "rep": 14, "value_key": "righteous", "value_pts": 10, "villager_delta": {"*": 2}},
		],
	},
]

# 5 大治愈人生终章（按玩家真实玩法路线与人生三维自动评定，皆圆满温暖）
const LIFE_ENDINGS: Dictionary = {
	"EndingHarborMaster": {
		"id": "EndingHarborMaster",
		"title": "终章 · 十年灯火总舵主",
		"subtitle": "六殿重兴 · 千帆归心 · 渔港传奇",
		"badge": "★ 圆满大团圆结局",
		"accent": Color(0.95, 0.78, 0.30),
		"body": "十年潮起潮落，六座古老殿堂在强哥手中悉数焕发光彩，十位乡亲各有所成，灯塔旗舰的金色光柱每夜照亮整片群岛。\n从那条人人嘲笑的漏水破舢板出发，你没有被风浪打垮，也没有被名利冲昏头脑——你把一座落寞小渔村，变成了整片大海最温暖、最富饶的灯火港湾。",
		"quote": "「潮水从不欺负肯弯腰的人；而守住灯火的人，终将成为整片海的归处。」",
	},
	"EndingFloatTycoon": {
		"id": "EndingFloatTycoon",
		"title": "终章 · 海上浮城王",
		"subtitle": "商海纵横 · 浮城连天 · 传奇船王",
		"badge": "◆ 商业传奇结局",
		"accent": Color(0.28, 0.72, 0.84),
		"body": "在强哥过人的魄力与远见下，浅海之上矗立起绵延数里的自动化水上浮城：漂流网墙日夜拦截珍宝，深海网箱游满金枪鱼与松叶蟹，直播间里万千食客排队抢购『强哥严选礼盒』。\n昔日嘲笑你的大金链如今成了你最忠实的金牌掌柜，商船汽笛响彻六岛航道——你用双手写就了渔港最热血的商业奇迹！",
		"quote": "「敢在别人望而却步的深海里造城，才能收获最波澜壮阔的丰年。」",
	},
	"EndingRighteousSoul": {
		"id": "EndingRighteousSoul",
		"title": "终章 · 守义渔村魂",
		"subtitle": "重情重义 · 绿水青山 · 乡亲脊梁",
		"badge": "✓ 守义初心结局",
		"accent": Color(0.36, 0.74, 0.52),
		"body": "十年风雨，强哥挡下外海资本吞并、顶住超级台风抢险、放生幼苗守护海龟，把每一份红利都实打实分给老渔港的乡亲们。\n老巴顿把战旗托付于你，阿木大叔逢人便夸你是全岛最厚道的后生。或许财富会被海风吹散，但刻在十位乡亲心坎里的情义，比礁石更长久。",
		"quote": "「一个人发财只是热闹，带着整座渔村挺直腰杆，才叫真正的根深叶茂。」",
	},
	"EndingWarmFamily": {
		"id": "EndingWarmFamily",
		"title": "终章 · 烟火海岛家",
		"subtitle": "挚爱相伴 · 三餐四季 · 岁岁安澜",
		"badge": "♥ 治愈烟火结局",
		"accent": Color(0.92, 0.52, 0.48),
		"body": "暮色降临，抗风木屋的暖黄灯光映在海面上。伴侣端出刚出锅的海鲜暖汤，阿橘打着呼噜蜷在廊下，远处荧光星潮正轻轻吻过白沙滩。\n强哥早就不必再向任何人证明什么了——有爱人并肩看日落，有好友围炉喝花茶，有听不厌的海浪与吃不腻的人间烟火，这便是最好的一生。",
		"quote": "「走遍六座海岛才明白，人生最珍贵的宝藏，就在亮着灯的那扇窗里。」",
	},
	"EndingTideLegend": {
		"id": "EndingTideLegend",
		"title": "终章 · 潮汐传奇渔王",
		"subtitle": "廿四海王 · 深渊龙涡 · 碧海神话",
		"badge": "★ 满图鉴渔王结局",
		"accent": Color(0.45, 0.62, 0.94),
		"body": "从南滩第一口爆出锦绣大青龙的泥洼大坑，到北极深海龙涡里跃出水面的蓝鳍金枪鱼与七彩东星斑——整整二十四种四季奇珍尽数收进强哥的航海图鉴！\n群岛之间流传着你的名字：只要退潮号角响起、旗舰灯柱亮起，大海总会向这位最懂潮汐的传奇渔王敞开它的宝库。",
		"quote": "「读懂潮起潮落的节拍，每一片海浪都在替你鼓掌。」",
	},
}

# 10 张《强哥十年人生相册》里程碑留影
const ALBUM_MILESTONES: Array = [
	{"id": "first_pit_jackpot", "title": "南滩第一口爆窝大坑", "caption": "锦绣大青龙破泥而出，强哥人生逆袭的第一声号角！", "icon": "item_golden_lobster"},
	{"id": "first_auction_win", "title": "码头竞价打脸大金链", "caption": "海味姐豪气抬价，大金链看着真货直挠头！", "icon": "portrait_npc_haiwei"},
	{"id": "floating_base_born", "title": "水上浮城第一块浮台", "caption": "在湛蓝浅海上亲手搭起梦想新天地。", "icon": "floating_deck"},
	{"id": "diesel_boat_launch", "title": "柴油拖网船破浪启航", "caption": "告别破舢板，向着深海涡流全速进发！", "icon": "boat_lv3_diesel"},
	{"id": "first_love", "title": "潮畔定情珍珠贝", "caption": "夕阳下的海风见证了最温柔的心动瞬间。", "icon": "item_pearl_brooch"},
	{"id": "island_wedding", "title": "全村见证的海岛婚礼", "caption": "红绸十里、海鸥齐鸣，从此有家有爱有归处。", "icon": "item_wedding_cake"},
	{"id": "first_hall_restored", "title": "首座复兴殿堂重光", "caption": "百年老渔港重新亮起第一盏复兴之灯。", "icon": "harbor_shrine"},
	{"id": "vortex_conqueror", "title": "深海涡流满载海王", "caption": "在幽蓝暗流中起网传说级深海巨物！", "icon": "deep_vortex"},
	{"id": "harbor_fully_restored", "title": "六大殿堂全面复兴", "caption": "老码头、集市、船坞、海神祠、茶楼、主灯塔尽复辉煌！", "icon": "boat_lv6_flagship"},
	{"id": "decade_gala_finale", "title": "潮起十年灯火大典", "caption": "千帆归港，十位乡亲与阿橘共庆强哥的传奇十年！", "icon": "item_bluefin_tuna"},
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


static func get_drama_event(drama_id: String) -> Dictionary:
	for ev in DRAMA_EVENTS:
		if String(ev["id"]) == drama_id:
			return ev
	return {}


static func get_echo_def(echo_id: String) -> Dictionary:
	for e in TIDE_ECHOES:
		if e["id"] == echo_id:
			return e
	return {}


static func get_ending_def(ending_id: String) -> Dictionary:
	return LIFE_ENDINGS.get(ending_id, LIFE_ENDINGS["EndingHarborMaster"])


static func evaluate_life_ending(sim: IslandSimulation) -> String:
	var halls: int = HarborRestorationSystem.get_completed_count(sim)
	var codex_cnt: int = sim.get_codex_count()
	var married: bool = not String(sim.romance_state.get("spouse_id", "")).is_empty()
	var floating_cnt: int = FloatingBaseSystem.count_floating_buildings(sim)
	var lv: Dictionary = sim.life_values
	var r_v: int = int(lv.get("righteous", 0))
	var t_v: int = int(lv.get("tycoon", 0))
	var w_v: int = int(lv.get("warmth", 0))

	# Full 24/24 codex fishing legend takes spotlight if codex complete & boat >= 5
	if codex_cnt >= ItemDatabase.SEAFOOD_CODEX_IDS.size() and sim.boat_tier >= 5:
		return "EndingTideLegend"
	# Grand Harbor Master when all 6 halls restored AND balanced high achievement
	if halls >= 6 and sim.boat_tier >= 5 and married and abs(r_v - t_v) <= 25 and abs(r_v - w_v) <= 25:
		return "EndingHarborMaster"
	# Axis-specific healing endings
	if t_v >= r_v and t_v >= w_v and floating_cnt >= 3:
		return "EndingFloatTycoon"
	if w_v >= r_v and w_v >= t_v and married:
		return "EndingWarmFamily"
	if r_v >= t_v and r_v >= w_v and halls >= 3:
		return "EndingRighteousSoul"
	if halls >= 6:
		return "EndingHarborMaster"
	if married:
		return "EndingWarmFamily"
	if floating_cnt >= 2:
		return "EndingFloatTycoon"
	return "EndingRighteousSoul"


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
		"dramas_seen": sim.drama_seen.size(),
		"total_dramas": DRAMA_EVENTS.size(),
		"album_count": sim.album_entries.size(),
		"total_album": ALBUM_MILESTONES.size(),
	}
