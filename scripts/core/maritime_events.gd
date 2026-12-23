class_name MaritimeEvents
extends RefCounted

const EVENT_POOL: Array = ["lifeboat", "supply_buoy", "message_bottle", "cargo_wave", "dolphin_pod"]


static func spawn_event(sim: IslandSimulation, force_kind: String = "") -> Dictionary:
	var has_raft: bool = false
	for b in sim.buildings:
		if String(b.get("type", "")) == "Raft":
			has_raft = true
			break

	var kind: String = force_kind
	if kind.is_empty():
		var pool: Array = EVENT_POOL.duplicate() if has_raft else ["lifeboat", "supply_buoy", "message_bottle", "cargo_wave"]
		if has_raft and (sim.outposts.size() >= 1 or sim.boat_tier >= 2):
			pool.append("raider_skiff")
			pool.append("sunken_bell")
		var idx: int = sim._rng.randi() % pool.size()
		kind = pool[idx]

	var ev: Dictionary = {}
	match kind:
		"raider_skiff":
			var pos_r: Vector2 = _pick_coastal_spot(sim, [[39.0, -20.0], [45.0, 12.0], [16.0, -42.0], [-42.0, -16.0]])
			ev = {
				"id": sim._next_id,
				"kind": "raider_skiff",
				"title": "红蟹海盗袭扰",
				"desc": "一艘挂着红蟹旗的顽皮海盗小艇溜进渔港外海，企图截胡渔船的鲜货！",
				"sprite": "pirate_raider_buoy",
				"x": pos_r.x,
				"z": pos_r.y,
				"ttl_h": 18.0,
				"choices": [
					{"label": "舰队出击驱离", "hint": "需战力≥45 · 大捷 +95金 · 金枪鱼×1 · 心情+15"},
					{"label": "以鲜货智取和谈", "hint": "零风险 · +25金 · 肥青蟹×2 · 心情+8"},
				],
			}
			sim._next_id += 1
		"sunken_bell":
			var pos_b: Vector2 = _pick_coastal_spot(sim, [[43.0, -14.0], [-14.0, 44.0], [28.0, -45.0], [46.0, 18.0]])
			ev = {
				"id": sim._next_id,
				"kind": "sunken_bell",
				"title": "深海古钟现世",
				"desc": "大退潮冲出了一座长满珊瑚的青铜潜水古钟，旁边的木箱闪着珍珠微光。",
				"sprite": "sunken_treasure_bell",
				"x": pos_b.x,
				"z": pos_b.y,
				"ttl_h": 18.0,
				"choices": [
					{"label": "起吊珍珠宝箱", "hint": "丰厚 · +70金 · 珍珠生蚝×2 · 废金属×2"},
					{"label": "拆解古铜建材", "hint": "扩建 · +55金 · 沉船木板×3 · 废金属×3"},
				],
			}
			sim._next_id += 1
		"lifeboat":
			var lb_spots: Array = [[36.0, -18.0], [-40.0, -14.0], [18.0, -40.0], [42.0, 22.0]] if has_raft else [[26.5, -20.5], [29.0, 12.5], [-26.0, -21.0], [18.0, 27.5]]
			var pos: Vector2 = _pick_coastal_spot(sim, lb_spots)
			ev = {
				"id": sim._next_id,
				"kind": "lifeboat",
				"title": "无人救生艇",
				"desc": "一艘褪色的橙白救生艇随浪拍岸，篷布下似乎压着封死的暗舱。",
				"sprite": "lifeboat_event",
				"x": pos.x,
				"z": pos.y,
				"ttl_h": 18.0,
				"choices": [
					{"label": "拆解艇身", "hint": "稳妥 · 木板×3 帆布×1 金属×1"},
					{"label": "撬开暗舱", "hint": "丰厚 · 罐头×2 绷带×1（徒手易伤）"},
				],
			}
			sim._next_id += 1
		"supply_buoy":
			var sb_spots: Array = [[42.0, -16.0], [-10.0, 44.0], [26.0, -46.0], [44.0, 14.0]] if has_raft else [[30.5, -14.0], [-28.5, 16.0], [12.0, -31.0], [30.5, 9.5]]
			var pos2: Vector2 = _pick_coastal_spot(sim, sb_spots)
			ev = {
				"id": sim._next_id,
				"kind": "supply_buoy",
				"title": "空投补给箱",
				"desc": "漂浮在浅海的远洋浮标挂着一只防水补给箱。",
				"sprite": "shipwreck_crate",
				"x": pos2.x,
				"z": pos2.y,
				"ttl_h": 18.0,
				"choices": [
					{"label": "打捞补给", "hint": "罐头×1 淡水×2 绷带×1"},
					{"label": "拆取帆布金属", "hint": "帆布×1 废金属×2"},
				],
			}
			sim._next_id += 1
		"message_bottle":
			var pos3: Vector2 = _pick_coastal_spot(sim, [[24.5, -21.0], [28.0, 11.0], [-28.0, -18.0], [16.0, 26.0]])
			ev = {
				"id": sim._next_id,
				"kind": "message_bottle",
				"title": "密信漂流瓶",
				"desc": "软木塞封紧的旧瓶里卷着一张标注外岛补给点的航海手记。",
				"sprite": "drift_bottle",
				"x": pos3.x,
				"z": pos3.y,
				"ttl_h": 20.0,
				"choices": [
					{"label": "研读航海日志", "hint": "塑料瓶×1 · 理智+12 · 发现外岛宝箱"},
				],
			}
			sim._next_id += 1
		"dolphin_pod":
			var pos4: Vector2 = _pick_coastal_spot(sim, [[40.0, -12.0], [44.0, 10.0], [14.0, -44.0], [-14.0, 46.0]])
			ev = {
				"id": sim._next_id,
				"kind": "dolphin_pod",
				"title": "海豚群护航",
				"desc": "几只海豚在碧蓝海面翻跃嬉戏，将银色礁鱼赶向浅滩。",
				"sprite": "item_raw_fish",
				"x": pos4.x,
				"z": pos4.y,
				"ttl_h": 16.0,
				"choices": [
					{"label": "伴游捕鱼", "hint": "理智+25 · 生鱼×2"},
				],
			}
			sim._next_id += 1
		_:
			# cargo_wave: immediate shoreline treasure surge!
			var drops: Array = [
				["Driftwood", "Plank", 2],
				["PlasticBottle", "PlasticBottle", 2],
				["ScrapCrate", "ScrapMetal", 1],
				["VineBundle", "Vine", 3],
			]
			for i in range(drops.size()):
				var ang: float = (float(i) / float(drops.size())) * TAU + sim._rng.randf_range(-0.3, 0.3)
				var dx: float = cos(ang) * 33.5
				var dz: float = sin(ang) * 33.5
				var d: Array = drops[i]
				sim._add_drift(d[0], d[1], int(d[2]), dx, dz, true, sim._rng.randf_range(0.0, 6.28))
			sim.event_cooldown_h = 18.0
			sim.log_event("货轮漂流潮！大批物资冲上主岛海岸！", false, true)
			sim.emit_fx("splash", sim.player_pos.x, sim.player_pos.y, "Plank", 2, "pickup")
			return {"ok": true, "kind": "cargo_wave", "immediate": true}

	sim.active_event = ev
	sim.event_cooldown_h = 20.0
	sim.log_event("海域事件：%s" % ev["title"], false, true)
	sim.emit_fx("splash", float(ev["x"]), float(ev["z"]), "", 0, "pickup")
	return {"ok": true, "kind": kind, "event": ev}


static func resolve_event(sim: IslandSimulation, choice_idx: int = 0) -> Dictionary:
	if sim.active_event.is_empty():
		return {"ok": false, "msg": "当前无活动事件"}
	var ev: Dictionary = sim.active_event
	var kind: String = ev.get("kind", "")
	var ex: float = float(ev.get("x", sim.player_pos.x))
	var ez: float = float(ev.get("z", sim.player_pos.y))
	var msg: String = ""
	var warn: bool = false

	match kind:
		"raider_skiff":
			if choice_idx == 0:
				if sim.get_fleet_power() < 45:
					var msg_low: String = "舰队战力不足 45（当前 %d），可选择智取和谈或先壮大舰队！" % sim.get_fleet_power()
					sim.set_toast(msg_low, true)
					return {"ok": false, "kind": kind, "msg": msg_low, "warn": true}
				sim.gold += 95
				sim.add_item("GoldenTuna", 1)
				sim._record_seafood("GoldenTuna", 1)
				sim.vitals["san"] = clampf(float(sim.vitals["san"]) + 15.0, 0.0, 100.0)
				sim.emit_fx("discover", ex, ez, "GoldenTuna", 1, "victory")
				msg = "舰队护港大捷！驱离红蟹海盗，缴获 95 金与深海金枪鱼×1！"
			else:
				sim.gold += 25
				sim.add_item("BlueCrab", 2)
				sim._record_seafood("BlueCrab", 2)
				sim.vitals["san"] = clampf(float(sim.vitals["san"]) + 8.0, 0.0, 100.0)
				sim.emit_fx("loot", ex, ez, "BlueCrab", 2, "coin")
				msg = "巧妙和谈化解袭扰：+25 金、肥青蟹×2、心情 +8！"
		"sunken_bell":
			if choice_idx == 0:
				sim.gold += 70
				sim.add_item("PearlOyster", 2)
				sim._record_seafood("PearlOyster", 2)
				sim.add_item("ScrapMetal", 2)
				sim.emit_fx("discover", ex, ez, "PearlOyster", 2, "victory")
				msg = "起吊深海珍珠宝箱：+70 金、珍珠生蚝×2、废金属×2！"
			else:
				sim.gold += 55
				sim.add_item("Plank", 3)
				sim.add_item("ScrapMetal", 3)
				sim.emit_fx("build", ex, ez, "Plank", 3, "coin")
				msg = "拆解青铜古钟建材：+55 金、沉船木板×3、废金属×3！"
		"lifeboat":
			if choice_idx == 1:
				sim.add_item("CannedFood", 2)
				sim.add_item("Bandage", 1)
				sim.add_item("ScrapMetal", 2)
				var armed: bool = sim.has_equip("StoneKnife") or sim.spear_tier() > 0 or sim.cozy_mode
				if not armed:
					sim.vitals["wound"] = clampf(float(sim.vitals["wound"]) + 12.0, 0.0, 100.0)
					warn = true
					sim.emit_fx("hurt", ex, ez, "CannedFood", 2, "hurt")
					msg = "撬开暗舱获得罐头×2（被锈铁划伤）"
				else:
					sim.emit_fx("build", ex, ez, "CannedFood", 2, "pickup")
					msg = "打开暗舱：收获罐头×2、绷带×1、废金属×2"
			else:
				sim.add_item("Plank", 3)
				sim.add_item("Tarp", 1)
				sim.add_item("ScrapMetal", 1)
				sim.emit_fx("chop", ex, ez, "Tarp", 1, "build")
				msg = "拆解救生艇：木板×3、帆布×1、废金属×1"
		"supply_buoy":
			if choice_idx == 1:
				sim.add_item("Tarp", 1)
				sim.add_item("ScrapMetal", 2)
				sim.emit_fx("build", ex, ez, "Tarp", 1, "build")
				msg = "拆取补给箱：帆布×1、废金属×2"
			else:
				sim.add_item("CannedFood", 1)
				sim.add_item("FreshWaterBottle", 2)
				sim.add_item("Bandage", 1)
				sim.emit_fx("loot", ex, ez, "CannedFood", 1, "pickup")
				msg = "打捞补给：罐头×1、淡水×2、绷带×1"
		"message_bottle":
			sim.add_item("PlasticBottle", 1)
			sim.vitals["san"] = clampf(float(sim.vitals["san"]) + 12.0, 0.0, 100.0)
			# Spawn bonus ShipwreckCrate on South Coral Atoll or East Reef
			var target: Vector2 = TerrainData.SOUTH_ISLAND + Vector2(3.5, -2.5) if (sim._rng.randi() % 2 == 0) else TerrainData.REEF_CENTER + Vector2(-4.0, 4.0)
			sim._add_nodes("ShipwreckCrate", [[target.x, target.y]], 2)
			sim.emit_fx("heal", ex, ez, "PlasticBottle", 1, "victory")
			msg = "研读密信：理智+12，外岛浮现新宝箱！"
		"dolphin_pod":
			sim.vitals["san"] = clampf(float(sim.vitals["san"]) + 25.0, 0.0, 100.0)
			sim.add_item("RawFish", 2)
			sim.emit_fx("splash", ex, ez, "RawFish", 2, "pickup")
			msg = "海豚伴游：理智+25，收获生鱼×2！"
		_:
			msg = "已处理事件"

	sim.active_event = {}
	sim.events_completed += 1
	sim.log_event(msg, warn, not warn)
	return {"ok": true, "kind": kind, "msg": msg, "warn": warn}


static func _pick_coastal_spot(sim: IslandSimulation, candidates: Array) -> Vector2:
	var c: Array = candidates[sim._rng.randi() % candidates.size()]
	return Vector2(float(c[0]), float(c[1]))
