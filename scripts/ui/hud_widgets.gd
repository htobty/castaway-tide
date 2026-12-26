class_name HudWidgets
extends RefCounted


static func _draw_pill(canvas: CanvasItem, rect: Rect2, radius: float, fill: Color, border: Color, bw: float = 1.0) -> void:
	var r: float = maxf(0.0, minf(radius, minf(rect.size.x, rect.size.y) * 0.5 - 0.5))
	var pts: PackedVector2Array = PackedVector2Array()
	var corners: Array = [
		[Vector2(rect.position.x + r, rect.position.y + r), PI, PI * 1.5],
		[Vector2(rect.end.x - r, rect.position.y + r), PI * 1.5, TAU],
		[Vector2(rect.end.x - r, rect.end.y - r), 0.0, PI * 0.5],
		[Vector2(rect.position.x + r, rect.end.y - r), PI * 0.5, PI],
	]
	for cn in corners:
		var c: Vector2 = cn[0]
		var a0: float = float(cn[1])
		var a1: float = float(cn[2])
		for s in range(6):
			var a: float = lerpf(a0, a1, float(s) / 5.0)
			var pt: Vector2 = c + Vector2(cos(a) * r, sin(a) * r)
			if pts.is_empty() or pts[pts.size() - 1].distance_squared_to(pt) > 0.04:
				pts.append(pt)
	if pts.size() >= 3 and pts[pts.size() - 1].distance_squared_to(pts[0]) <= 0.04:
		pts.remove_at(pts.size() - 1)
	if pts.size() >= 3:
		canvas.draw_colored_polygon(pts, fill)
		if bw > 0.0 and border.a > 0.0:
			pts.append(pts[0])
			canvas.draw_polyline(pts, border, bw, true)


static func _draw_soft_pill_shadow(canvas: CanvasItem, rect: Rect2, radius: float, off_y: float = 4.0, alpha: float = 0.14) -> void:
	_draw_pill(canvas, Rect2(rect.position + Vector2(0.0, off_y + 2.0), rect.size + Vector2(2.0, 2.0)).grow(1.0), radius + 2.0, Color(0.12, 0.10, 0.07, alpha * 0.45), Color(0, 0, 0, 0), 0.0)
	_draw_pill(canvas, Rect2(rect.position + Vector2(0.0, off_y), rect.size), radius, Color(0.12, 0.10, 0.07, alpha), Color(0, 0, 0, 0), 0.0)


class VitalsBadgesWidget:
	extends Control

	var sim: IslandSimulation
	var font: Font
	var serif_font: Font
	var num_font: Font
	var anim_time: float = 0.0
	var _tag_style: StyleBoxFlat
	var _draw_accum: float = -1.0

	func _init() -> void:
		custom_minimum_size = Vector2(390, 168)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tag_style = UITheme.tag_panel(11.0, 14.0, 5.0)

	func _process(delta: float) -> void:
		anim_time += delta
		if _draw_accum < 0.0:
			_draw_accum = 0.0
			queue_redraw()
			return
		_draw_accum += delta
		if _draw_accum >= 0.05:
			_draw_accum = 0.0
			queue_redraw()

	func _get_serif() -> Font:
		return serif_font if serif_font != null else (font if font != null else UITheme.get_serif_bold())

	func _get_num() -> Font:
		return num_font if num_font != null else (font if font != null else UITheme.get_num_bold())

	func _draw() -> void:
		if sim == null:
			return
		var f_serif: Font = _get_serif()
		var f_num: Font = _get_num()
		var v: Dictionary = sim.vitals

		# Row 1: v5.1 Cozy mode simplifies harsh 5-stat survival bar into clean Stamina + Mood + Age;
		# Survival challenge mode retains all 5 survival ring gauges.
		var cy: float = 24.0
		var r_gauge: float = 13.5
		if sim.cozy_mode:
			var age_txt: String = "强哥 %d岁" % sim.get_qiang_age()
			var age_w: float = f_serif.get_string_size(age_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			var cap_w: float = 178.0 + age_w + 20.0
			var cap_r: Rect2 = Rect2(Vector2(0.0, 0.0), Vector2(cap_w, 48.0))
			HudWidgets._draw_soft_pill_shadow(self, cap_r, 24.0, 3.0, 0.14)
			HudWidgets._draw_pill(self, cap_r, 24.0, Color(0.980, 0.960, 0.920, 0.93), Color("#D4C5AA"), 1.1)
			var cozy_specs: Array = [
				[sim.get_cozy_stamina(), Color("#4F9366"), "leaf", "体"],
				[float(v.get("san", 100.0)), Color("#8B7BB8"), "moon", "心"],
			]
			for i in range(cozy_specs.size()):
				var sp: Array = cozy_specs[i]
				var cx: float = 24.0 + float(i) * 82.0
				var center: Vector2 = Vector2(cx, cy)
				var val: float = clampf(float(sp[0]), 0.0, 100.0)
				var pct: float = val / 100.0
				var arc_col: Color = sp[1]
				draw_arc(center, r_gauge, 0.0, TAU, 28, Color("#E4DAC6"), 3.0, true)
				if pct > 0.01:
					draw_arc(center, r_gauge, -PI * 0.5, -PI * 0.5 + TAU * pct, maxi(6, int(ceil(pct * 28.0))), arc_col, 3.0, true)
				_draw_vital_icon(sp[2], center, arc_col, 0.66)
				draw_string(f_num, Vector2(cx + 18.0, cy + 4.5), str(int(round(val))), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#3A3026"))
			draw_line(Vector2(174.0, 12.0), Vector2(174.0, 36.0), Color(0.76, 0.69, 0.58, 0.55), 1.0, true)
			draw_string(f_serif, Vector2(184.0, cy + 5.0), age_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#4A3F34"))
		else:
			var cap_r: Rect2 = Rect2(Vector2(0.0, 0.0), Vector2(336.0, 48.0))
			HudWidgets._draw_soft_pill_shadow(self, cap_r, 24.0, 3.0, 0.14)
			HudWidgets._draw_pill(self, cap_r, 24.0, Color(0.980, 0.960, 0.920, 0.93), Color("#D4C5AA"), 1.1)
			var specs: Array = [
				[float(v.get("hp", 100.0)), Color("#CF6D5A"), "heart"],
				[float(v.get("hyd", 100.0)), Color("#5A9EC2"), "drop"],
				[float(v.get("hun", 100.0)), Color("#D99346"), "meat"],
				[float(v.get("nut", 100.0)), Color("#639A6C"), "leaf"],
				[float(v.get("san", 100.0)), Color("#8B7BB8"), "moon"],
			]
			var spacing: float = 64.0
			for i in range(specs.size()):
				var sp: Array = specs[i]
				var cx: float = 24.0 + float(i) * spacing
				var center: Vector2 = Vector2(cx, cy)
				var val: float = clampf(float(sp[0]), 0.0, 100.0)
				var pct: float = val / 100.0
				var fill_col: Color = sp[1]
				var low: bool = val < 28.0
				var pulse: float = (0.5 + 0.5 * sin(anim_time * 7.0)) if low else 0.0
				var arc_col: Color = fill_col.lerp(Color("#D44B3E"), pulse * 0.6)
				draw_arc(center, r_gauge, 0.0, TAU, 28, Color("#E4DAC6"), 3.0, true)
				if pct > 0.01:
					draw_arc(center, r_gauge, -PI * 0.5, -PI * 0.5 + TAU * pct, maxi(6, int(ceil(pct * 28.0))), arc_col, 3.0, true)
				_draw_vital_icon(sp[2], center, arc_col, 0.66)
				draw_string(f_num, Vector2(cx + 18.0, cy + 4.5), str(int(round(val))), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#3A3026"))

		# Row 2: Gold + Rep + Compact status chips (hide survival temp/wet clutter in cozy mode)
		var bx: float = 2.0
		var by: float = 56.0
		if not sim.cozy_mode:
			var temp_v: float = float(v.get("temp", 36.8))
			var wet_v: float = float(v.get("wet", 0.0))
			var wound_v: float = float(v.get("wound", 0.0))
			var cond_parts: Array = ["%.1f°" % temp_v]
			if wet_v > 5.0:
				cond_parts.append("潮 %d%%" % int(round(wet_v)))
			if wound_v > 1.0:
				cond_parts.append("伤 %d" % int(round(wound_v)))
			var cond_txt: String = "  ·  ".join(cond_parts)
			var c_font: Font = f_serif if (wet_v > 5.0 or wound_v > 1.0) else f_num
			var tw_c: float = c_font.get_string_size(cond_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var cw: float = tw_c + 20.0
			var cr: Rect2 = Rect2(Vector2(bx, by), Vector2(cw, 25.0))
			HudWidgets._draw_soft_pill_shadow(self, cr, 12.0, 2.0, 0.11)
			var c_bg: Color = Color(0.99, 0.92, 0.90, 0.94) if wound_v > 1.0 else Color(0.980, 0.960, 0.920, 0.92)
			var c_rim: Color = Color("#D59A8E") if wound_v > 1.0 else Color("#D4C5AA")
			var c_ink: Color = Color("#A33A29") if wound_v > 1.0 else Color("#4A3F34")
			HudWidgets._draw_pill(self, cr, 12.0, c_bg, c_rim, 1.0)
			draw_string(c_font, Vector2(bx + 10.0, by + 17.0), cond_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, c_ink)
			bx += cw + 8.0

		# Compact frosted-ivory Gold Coin pill
		var g_txt: String = "%d 金" % sim.gold
		var gw_t: float = f_num.get_string_size(g_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var gr: Rect2 = Rect2(Vector2(bx, by), Vector2(gw_t + 30.0, 24.0))
		HudWidgets._draw_soft_pill_shadow(self, gr, 12.0, 2.0, 0.11)
		HudWidgets._draw_pill(self, gr, 12.0, Color(0.992, 0.968, 0.900, 0.95), Color("#D8B464"), 1.1)
		draw_circle(Vector2(bx + 12.0, by + 12.0), 5.6, Color("#E3A838"))
		draw_arc(Vector2(bx + 12.0, by + 12.0), 5.6, 0.0, TAU, 16, Color("#A8731A"), 1.1, true)
		draw_circle(Vector2(bx + 10.5, by + 10.5), 1.6, Color("#FFF3BD"))
		draw_string(f_num, Vector2(bx + 21.0, by + 16.0), g_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#7A5314"))
		bx += gr.size.x + 7.0

		if sim.forage_streak >= 2:
			var st_txt: String = "连击 ×%d" % sim.forage_streak
			var stw: float = f_serif.get_string_size(st_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var str_r: Rect2 = Rect2(Vector2(bx, by), Vector2(stw + 16.0, 24.0))
			HudWidgets._draw_soft_pill_shadow(self, str_r, 12.0, 2.0, 0.11)
			HudWidgets._draw_pill(self, str_r, 12.0, Color("#F9E7B6"), Color("#D6994B"), 1.1)
			draw_string(f_serif, Vector2(bx + 8.0, by + 16.0), st_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#7A5314"))
			bx += str_r.size.x + 6.0

		if sim.harbor_tribute_gold > 0:
			var t_txt: String = "+%d待领" % sim.harbor_tribute_gold
			var tw_t: float = f_serif.get_string_size(t_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var tr_r: Rect2 = Rect2(Vector2(bx, by), Vector2(tw_t + 16.0, 24.0))
			HudWidgets._draw_soft_pill_shadow(self, tr_r, 12.0, 2.0, 0.11)
			HudWidgets._draw_pill(self, tr_r, 12.0, Color(0.985, 0.925, 0.780, 0.96), Color("#D4953E"), 1.1)
			draw_string(f_serif, Vector2(bx + 8.0, by + 16.0), t_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#7A4910"))
			bx += tr_r.size.x + 6.0

		if sim.crew_members.size() > 0 or sim.outposts.size() > 0:
			var p_txt: String = "战力 %d" % sim.get_fleet_power()
			var pw_t: float = f_serif.get_string_size(p_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var pr_r: Rect2 = Rect2(Vector2(bx, by), Vector2(pw_t + 16.0, 24.0))
			HudWidgets._draw_soft_pill_shadow(self, pr_r, 12.0, 2.0, 0.11)
			HudWidgets._draw_pill(self, pr_r, 12.0, Color(0.900, 0.955, 0.948, 0.95), Color("#6EA5A4"), 1.1)
			draw_string(f_serif, Vector2(bx + 8.0, by + 16.0), p_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#245E61"))
			bx += pr_r.size.x + 6.0

		if sim.reputation > 0:
			var r_txt: String = "声望 %d" % sim.reputation
			var rw_t: float = f_serif.get_string_size(r_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var rr_r: Rect2 = Rect2(Vector2(bx, by), Vector2(rw_t + 16.0, 24.0))
			HudWidgets._draw_soft_pill_shadow(self, rr_r, 12.0, 2.0, 0.11)
			HudWidgets._draw_pill(self, rr_r, 12.0, Color(0.96, 0.92, 0.84, 0.95), Color("#C28A42"), 1.1)
			draw_string(f_serif, Vector2(bx + 8.0, by + 16.0), r_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#7A4C18"))
			bx += rr_r.size.x + 6.0

		var spouse_id_v: String = String(sim.romance_state.get("spouse_id", ""))
		if not spouse_id_v.is_empty():
			var sp_name: String = String(VillagerDatabase.get_villager(spouse_id_v).get("name", "伴侣"))
			var sp_txt: String = "♥ %s" % sp_name
			var spw: float = f_serif.get_string_size(sp_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var spr_r: Rect2 = Rect2(Vector2(bx, by), Vector2(spw + 16.0, 24.0))
			HudWidgets._draw_soft_pill_shadow(self, spr_r, 12.0, 2.0, 0.11)
			HudWidgets._draw_pill(self, spr_r, 12.0, Color("#FDECEF"), Color("#DC7E88"), 1.1)
			draw_string(f_serif, Vector2(bx + 8.0, by + 16.0), sp_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#A33848"))
			bx += spr_r.size.x + 6.0

		var iy: float = by
		if sim.boat_tier >= 2:
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex(FloatingBaseSystem.get_boat_sprite(sim.boat_tier)), Color("#D6994B") if sim.boat_tier >= 3 else Color("#3E8285"))
		if sim.has_equip("WaterPumpLv2"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("water_pump_lv2"), Color("#C97A32"))
		elif sim.has_equip("WaterPumpLv1"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("water_pump_lv1"), Color("#3E8285"))
		if sim.has_buff("forage_luck"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("item_uni_bowl"), Color("#D6994B"))
		if sim.has_buff("sail_bounty"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("item_seafood_feast"), Color("#3E8285"))
		if sim.has_buff("hot_spring"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("hot_spring_pool"), Color("#36B8B0"))
		if bool(v.get("sheltered", false)):
			bx = _draw_buff_chip(bx, iy, "shelter", null, Color("#4F8E65"))
		if bool(v.get("warmed", false)):
			bx = _draw_buff_chip(bx, iy, "fire", null, Color("#D68438"))
		if sim.has_equip("EchoConch"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("item_echo_conch"), Color("#3E8285"))
		if sim.has_equip("PalmHat"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("item_palm_hat"), Color("#A68338"))
		if sim.has_equip("WilsonBall"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("wilson"), Color("#8B7BB8"))
		if sim.has_equip("TideRake"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("item_iron_harpoon"), Color("#D6994B"))
		if sim.has_equip("FishingNet"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("tide_fish_trap"), Color("#3E8285"))
		if sim.spear_tier() > 0:
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("item_iron_harpoon"), Color("#5A9EC2"))
		if sim.has_equip("SeaCharm"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("coral_totem"), Color("#3E8285"))
		if sim.has_equip("BrassCompass"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("item_compass"), Color("#C4943A"))
		if sim.has_equip("RadioModule"):
			bx = _draw_buff_chip(bx, iy, "", SpriteLibrary.get_tex("item_radio_module"), Color("#C25B4E"))

		# Row 3: Minimalist botanical quest + active Harbor Order card
		var ms: Dictionary = sim.get_next_milestone()
		var ord: Dictionary = sim.get_best_active_order()
		var my: float = 89.0
		if not ms.is_empty():
			var mtxt: String = ms.get("text", "")
			var tw_m: float = f_serif.get_string_size(mtxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var mw: float = 34.0 + tw_m + 18.0
			var mr: Rect2 = Rect2(Vector2(2.0, my), Vector2(mw, 28.0))
			if _tag_style != null:
				draw_style_box(_tag_style, mr)
			else:
				HudWidgets._draw_pill(self, mr, 10.0, Color(0.98, 0.96, 0.92, 0.92), Color("#3E8285"), 1.2)
			var mtex: Texture2D = SpriteLibrary.get_tex(ms.get("icon", "campfire"))
			if mtex != null:
				draw_texture_rect(mtex, Rect2(mr.position + Vector2(10, 5), Vector2(18, 18)), false)
			draw_string(f_serif, mr.position + Vector2(33, 19), mtxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UITheme.INK_DARK)
			my += 33.0
		if not ord.is_empty():
			var ready: bool = sim.can_deliver_order(ord)
			var prog: int = mini(sim.get_order_progress(ord), int(ord.get("qty", 1)))
			var need: int = int(ord.get("qty", 1))
			var bname_s: String = String(ItemDatabase.get_item(String(ord.get("bonus_item", ""))).get("name", ""))
			var btxt: String = ("+%s×%d" % [bname_s.left(2), int(ord.get("bonus_qty", 0))]) if not bname_s.is_empty() else ""
			var otxt: String = ("✓ 悬赏可交付！东南商船领 %d金" % int(ord.get("reward_gold", 0))) if ready else ("悬赏 · %s (%d/%d) · 赏%d金%s" % [String(ord.get("title", "")), prog, need, int(ord.get("reward_gold", 0)), btxt])
			var ow: float = f_serif.get_string_size(otxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 22.0
			var orect: Rect2 = Rect2(Vector2(2.0, my), Vector2(ow, 24.0))
			HudWidgets._draw_soft_pill_shadow(self, orect, 11.0, 2.0, 0.12)
			var obg: Color = Color(0.880, 0.960, 0.918, 0.96) if ready else Color(0.985, 0.965, 0.922, 0.92)
			var orim: Color = Color("#3D966F") if ready else Color("#D4C09B")
			var oink: Color = Color("#1F6246") if ready else Color("#5A462B")
			HudWidgets._draw_pill(self, orect, 11.0, obg, orim, 1.2 if ready else 1.0)
			draw_string(f_serif, orect.position + Vector2(11, 16), otxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, oink)

	func _draw_buff_chip(x: float, y: float, vec_kind: String, tex: Texture2D, accent: Color) -> float:
		var sz: float = 24.0
		var c: Vector2 = Vector2(x + sz * 0.5, y + sz * 0.5)
		draw_circle(c + Vector2(0, 1.8), sz * 0.5, Color(0.12, 0.10, 0.07, 0.11))
		draw_circle(c, sz * 0.5, Color(0.980, 0.960, 0.920, 0.93))
		draw_arc(c, sz * 0.5, 0.0, TAU, 20, accent.lerp(Color("#D4C5AA"), 0.45), 1.1, true)
		if tex != null:
			draw_texture_rect(tex, Rect2(c - Vector2(8.0, 8.0), Vector2(16, 16)), false)
		else:
			_draw_vital_icon(vec_kind, c, accent, 0.62)
		return x + sz + 5.0

	func _draw_vital_icon(kind: String, c: Vector2, col: Color, sc: float = 1.0) -> void:
		match kind:
			"heart":
				draw_circle(c + Vector2(-3.3, -2.2) * sc, 4.0 * sc, col)
				draw_circle(c + Vector2(3.3, -2.2) * sc, 4.0 * sc, col)
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-7.2, -0.8) * sc, c + Vector2(7.2, -0.8) * sc, c + Vector2(0.0, 7.2) * sc
				]), col)
			"drop":
				draw_circle(c + Vector2(0.0, 2.3) * sc, 4.9 * sc, col)
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-4.5, 1.0) * sc, c + Vector2(4.5, 1.0) * sc, c + Vector2(0.0, -7.4) * sc
				]), col)
			"meat":
				draw_circle(c + Vector2(-1.5, -1.0) * sc, 5.1 * sc, col)
				draw_line(c + Vector2(1.8, 1.8) * sc, c + Vector2(6.5, 6.0) * sc, col, 2.4 * sc, true)
				draw_circle(c + Vector2(7.1, 5.1) * sc, 1.7 * sc, col)
				draw_circle(c + Vector2(5.2, 7.0) * sc, 1.7 * sc, col)
			"leaf":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-6.2, 4.8) * sc, c + Vector2(-2.0, -6.2) * sc,
					c + Vector2(6.8, -5.2) * sc, c + Vector2(2.8, 5.2) * sc
				]), col)
				draw_line(c + Vector2(-5.5, 4.5) * sc, c + Vector2(4.5, -3.5) * sc, Color(0.98, 0.96, 0.92, 0.72), 1.3 * sc, true)
			"moon":
				# Analytically computed simple crescent (zero self-intersection, crisp tips)
				var pts: PackedVector2Array = PackedVector2Array()
				var outer_r: float = 6.2 * sc
				var inner_r: float = 4.9 * sc
				var oc: Vector2 = Vector2(2.9, -0.5) * sc
				var d_cc: float = oc.length()
				var base_ang: float = atan2(oc.y, oc.x)
				var cos_o: float = clampf((outer_r * outer_r + d_cc * d_cc - inner_r * inner_r) / (2.0 * outer_r * d_cc), -1.0, 1.0)
				var half_o: float = acos(cos_o)
				for k in range(15):
					var a: float = lerpf(base_ang + half_o, base_ang + TAU - half_o, float(k) / 14.0)
					pts.append(c + Vector2(cos(a), sin(a)) * outer_r)
				var p_start: Vector2 = pts[pts.size() - 1] - (c + oc)
				var p_end: Vector2 = pts[0] - (c + oc)
				var ang_s: float = atan2(p_start.y, p_start.x)
				var ang_e: float = atan2(p_end.y, p_end.x)
				if ang_e > ang_s:
					ang_e -= TAU
				for k in range(1, 12):
					var ai: float = lerpf(ang_s, ang_e, float(k) / 12.0)
					pts.append(c + oc + Vector2(cos(ai), sin(ai)) * inner_r)
				draw_colored_polygon(pts, col)
			"shelter":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-7.0, 1.0) * sc, c + Vector2(0.0, -6.2) * sc, c + Vector2(7.0, 1.0) * sc
				]), col)
				draw_rect(Rect2(c + Vector2(-4.6, 1.0) * sc, Vector2(9.2, 5.6) * sc), col, true)
			"fire":
				draw_circle(c + Vector2(0.0, 2.0) * sc, 4.6 * sc, col)
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-4.2, 2.0) * sc, c + Vector2(0.0, -7.0) * sc, c + Vector2(4.2, 2.0) * sc
				]), col)


class ClockTideMinimapWidget:
	extends Control

	signal chart_clicked

	var sim: IslandSimulation
	var font: Font
	var serif_font: Font
	var num_font: Font
	var anim_time: float = 0.0
	var _map_tex: ImageTexture
	var _dial_style: StyleBoxFlat

	const COMPASS_CENTER: Vector2 = Vector2(208.0, 60.0)
	const CHART_RADIUS: float = 52.0

	func _init() -> void:
		custom_minimum_size = Vector2(268, 146)
		mouse_filter = Control.MOUSE_FILTER_PASS
		_dial_style = UITheme.dial_frame()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if event.position.distance_to(COMPASS_CENTER) <= CHART_RADIUS + 6.0:
				chart_clicked.emit()
				accept_event()

	func _get_serif() -> Font:
		return serif_font if serif_font != null else (font if font != null else UITheme.get_serif_bold())

	func _get_num() -> Font:
		return num_font if num_font != null else (font if font != null else UITheme.get_num_bold())

	func bake_minimap() -> void:
		var sz: int = 160
		var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		var c: float = (sz - 1) * 0.5
		var max_r: float = sz * 0.5 - 2.0
		for py in range(sz):
			var wz: float = lerpf(TerrainData.WORLD_MAX_Z + 8.0, TerrainData.WORLD_MIN_Z - 8.0, float(py) / float(sz - 1))
			for px in range(sz):
				var dx: float = float(px) - c
				var dy: float = float(py) - c
				var dist: float = sqrt(dx * dx + dy * dy)
				if dist > max_r + 1.0:
					img.set_pixel(px, py, Color(0, 0, 0, 0))
					continue
				var wx: float = lerpf(TerrainData.WORLD_MIN_X - 8.0, TerrainData.WORLD_MAX_X + 8.0, float(px) / float(sz - 1))
				var h: float = TerrainData.sample_height(wx, wz)
				var col: Color
				if h < -0.58:
					col = Color("#5D96A8") # Airy watercolor coastal sea
				elif h < -0.18:
					col = Color("#89C1BC") # Translucent lagoon aqua
				elif h < -0.02:
					col = Color("#7F6C56") # Soft sepia shoreline edge
				elif h < 0.78:
					col = Color("#EEDBB3") # Sunlit cream sand
				elif h < 2.2:
					col = Color("#8AB478") # Pastel sage meadow
				else:
					col = Color("#8B8278") # Soft basalt stone
				var grain: float = fmod(sin(float(px) * 12.9898 + float(py) * 78.233) * 43758.5453, 1.0)
				col = col.lightened((grain - 0.5) * 0.045)
				if h < -0.18:
					var on_axis: bool = absf(dx) < 0.75 or absf(dy) < 0.75 or absf(absf(dx) - absf(dy)) < 0.8
					if on_axis:
						col = col.lerp(Color("#EEF7F6"), 0.22)
				var edge_t: float = clampf((dist - (max_r - 12.0)) / 12.0, 0.0, 1.0)
				col = col.darkened(edge_t * 0.14)
				col.a = clampf((max_r + 1.0 - dist) * 0.9, 0.0, 1.0)
				img.set_pixel(px, py, col)
		_map_tex = ImageTexture.create_from_image(img)

	func _world_to_mini(wx: float, wz: float) -> Vector2:
		var u: float = (wx - (TerrainData.WORLD_MIN_X - 8.0)) / ((TerrainData.WORLD_MAX_X + 8.0) - (TerrainData.WORLD_MIN_X - 8.0))
		var v: float = ((TerrainData.WORLD_MAX_Z + 8.0) - wz) / ((TerrainData.WORLD_MAX_Z + 8.0) - (TerrainData.WORLD_MIN_Z - 8.0))
		var rel: Vector2 = (Vector2(u, v) - Vector2(0.5, 0.5)) * (CHART_RADIUS * 2.0)
		var max_pin: float = CHART_RADIUS - 8.0
		if rel.length() > max_pin:
			rel = rel.normalized() * max_pin
		return COMPASS_CENTER + rel

	var _draw_accum: float = -1.0

	func _process(delta: float) -> void:
		anim_time += delta
		if _draw_accum < 0.0:
			_draw_accum = 0.0
			queue_redraw()
			return
		_draw_accum += delta
		if _draw_accum >= 0.05:
			_draw_accum = 0.0
			queue_redraw()

	func _draw() -> void:
		if sim == null:
			return
		var f_serif: Font = _get_serif()
		var f_num: Font = _get_num()

		# Left Card: Airy Frosted-Ivory Season Calendar & Tide Sparkline Card
		var dial_r: Rect2 = Rect2(Vector2(0.0, 4.0), Vector2(144.0, 112.0))
		if _dial_style != null:
			draw_style_box(_dial_style, dial_r)
		else:
			HudWidgets._draw_pill(self, dial_r, 16.0, Color(0.98, 0.96, 0.92, 0.92), Color("#D4C5AA"), 1.0)

		_draw_weather_glyph(Vector2(18.0, 23.0))
		var cal_vis: Dictionary = CalendarFestivalSystem.get_season_visual(sim.day)
		var season_badge: Color = cal_vis.get("badge", Color("#4F9366"))
		var date_s: String = "%d年·%s%d日" % [CalendarFestivalSystem.get_year(sim.day), CalendarFestivalSystem.get_season_short(sim.day), CalendarFestivalSystem.get_day_of_season(sim.day)]
		draw_string(f_serif, Vector2(30.0, 27.5), date_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, season_badge.darkened(0.22))
		var c_txt: String = sim.clock_str()
		var cw: float = f_num.get_string_size(c_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_string(f_num, Vector2(134.0 - cw, 27.5), c_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#75685A"))

		draw_line(Vector2(10.0, 39.0), Vector2(134.0, 39.0), Color(0.76, 0.69, 0.58, 0.45), 1.0, true)

		var wave_col: Color = Color("#28646B") if sim.is_sandbar_exposed() else (Color("#B5533E") if sim.tide_phase == "HighTide" else Color("#3E8285"))
		var arrow_s: String = "↑" if sim.tide_phase in ["Rising", "HighTide"] else "↓"
		draw_string(f_num, Vector2(10.0, 56.0), "%s %+.1fm" % [arrow_s, sim.tide_height], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, wave_col)

		var tag_s: String = "沙洲" if sim.is_sandbar_exposed() else ("高潮" if sim.tide_phase == "HighTide" else "潮汐")
		var tw_s: float = f_serif.get_string_size(tag_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var pill_r: Rect2 = Rect2(Vector2(134.0 - (tw_s + 12.0), 44.0), Vector2(tw_s + 12.0, 16.0))
		var p_fill: Color = Color(0.24, 0.51, 0.52, 0.14) if not (sim.tide_phase == "HighTide") else Color(0.71, 0.33, 0.24, 0.14)
		HudWidgets._draw_pill(self, pill_r, 8.0, p_fill, Color(0, 0, 0, 0), 0.0)
		draw_string(f_serif, pill_r.position + Vector2(6.0, 12.0), tag_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, wave_col)

		# Minimalist seafoam-mist tide sparkline
		var wave_r: Rect2 = Rect2(Vector2(10.0, 66.0), Vector2(124.0, 38.0))
		HudWidgets._draw_pill(self, wave_r, 10.0, Color(0.24, 0.51, 0.52, 0.08), Color(0.24, 0.51, 0.52, 0.16), 1.0)
		var sandbar_y: float = wave_r.position.y + wave_r.size.y * 0.68
		for sx in range(0, int(wave_r.size.x) - 14, 9):
			draw_line(
				Vector2(wave_r.position.x + 8 + sx, sandbar_y),
				Vector2(wave_r.position.x + 12 + sx, sandbar_y),
				Color("#D4A857"), 1.0
			)
		var phase_now: float = IslandSimulation.get_tide_phase_at(sim.total_hours)
		var wpts: PackedVector2Array = PackedVector2Array()
		var fill_pts: PackedVector2Array = PackedVector2Array()
		fill_pts.append(Vector2(wave_r.position.x + 6.0, wave_r.end.y - 4.0))
		for k in range(25):
			var u: float = float(k) / 24.0
			var ph: float = phase_now + (u - 0.5) * TAU
			var wy_norm: float = clampf(0.5 - cos(ph) * 0.30, 0.20, 0.80)
			var pt: Vector2 = Vector2(wave_r.position.x + 6.0 + u * (wave_r.size.x - 12.0), wave_r.position.y + wy_norm * wave_r.size.y)
			wpts.append(pt)
			fill_pts.append(pt)
		fill_pts.append(Vector2(wave_r.end.x - 6.0, wave_r.end.y - 4.0))
		draw_colored_polygon(fill_pts, Color(wave_col.r, wave_col.g, wave_col.b, 0.18))
		draw_polyline(wpts, wave_col, 2.0, true)

		var cur_wy: float = wave_r.position.y + clampf(0.5 - (sim.tide_height / 0.85) * 0.30, 0.20, 0.80) * wave_r.size.y
		var dot_p: Vector2 = Vector2(wave_r.position.x + wave_r.size.x * 0.5, cur_wy)
		draw_circle(dot_p, 5.2, Color(wave_col.r, wave_col.g, wave_col.b, 0.22))
		draw_circle(dot_p, 3.2, Color("#FAF6EC"))
		draw_arc(dot_p, 3.2, 0.0, TAU, 16, wave_col, 1.5, true)

		# Upcoming or Today Festival Micro-Ribbon below calendar card
		var up_fest: Dictionary = CalendarFestivalSystem.get_upcoming_festival(sim.day, 2)
		if not up_fest.is_empty():
			var d_u: int = int(up_fest.get("days_until", 0))
			var f_txt: String = ("★ 今日:%s" % String(up_fest["name"])) if d_u == 0 else ("★ %d日后:%s" % [d_u, String(up_fest["name"])])
			var ftw: float = f_serif.get_string_size(f_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var fr_r: Rect2 = Rect2(Vector2(0.0, 120.0), Vector2(maxf(144.0, ftw + 16.0), 21.0))
			HudWidgets._draw_soft_pill_shadow(self, fr_r, 10.0, 2.0, 0.10)
			var f_bg: Color = Color("#FBF0CF") if d_u == 0 else Color(0.985, 0.968, 0.925, 0.92)
			var f_rim: Color = Color("#D4953E") if d_u == 0 else season_badge
			HudWidgets._draw_pill(self, fr_r, 10.0, f_bg, f_rim, 1.1)
			draw_string(f_serif, fr_r.position + Vector2(8.0, 14.5), f_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#7A4910") if d_u == 0 else UITheme.INK_DARK)

		# Right: Bright Watercolor Circular Sea-Chart under matte ivory double-hairline bezel
		draw_circle(COMPASS_CENTER + Vector2(0.0, 4.0), CHART_RADIUS + 4.5, Color(0.12, 0.10, 0.07, 0.16))
		if _map_tex != null:
			draw_texture_rect(
				_map_tex,
				Rect2(COMPASS_CENTER - Vector2(CHART_RADIUS, CHART_RADIUS), Vector2(CHART_RADIUS * 2.0, CHART_RADIUS * 2.0)),
				false
			)
		else:
			draw_circle(COMPASS_CENTER, CHART_RADIUS, Color("#5D96A8"))

		if sim.is_sandbar_exposed():
			var s_l: Vector2 = _world_to_mini(32.0, 0.0)
			var s_r: Vector2 = _world_to_mini(60.0, 0.0)
			var pulse_s: float = 0.72 + 0.28 * sin(anim_time * 4.5)
			draw_line(s_l, s_r, Color(0.96, 0.84, 0.48, pulse_s), 3.6, true)

		var peak_p: Vector2 = _world_to_mini(TerrainData.HIGHLAND_PEAK.x, TerrainData.HIGHLAND_PEAK.y)
		draw_colored_polygon(PackedVector2Array([peak_p + Vector2(0, -4.0), peak_p + Vector2(3.6, 2.5), peak_p + Vector2(-3.6, 2.5)]), Color("#E08448"))

		var wreck_p: Vector2 = _world_to_mini(73.0, -3.0)
		draw_colored_polygon(PackedVector2Array([wreck_p + Vector2(0, -3.5), wreck_p + Vector2(3.5, 0), wreck_p + Vector2(0, 3.5), wreck_p + Vector2(-3.5, 0)]), Color("#F5D878"))

		var lh_p: Vector2 = _world_to_mini(TerrainData.LIGHTHOUSE_POS.x, TerrainData.LIGHTHOUSE_POS.y)
		if sim.lighthouse_repaired:
			draw_circle(lh_p, 5.5 + sin(anim_time * 4.0) * 1.0, Color(1.0, 0.92, 0.55, 0.42))
		draw_circle(lh_p, 3.0, Color("#C85245"))
		draw_circle(lh_p, 1.3, Color("#FAF6EC"))

		var tm_p: Vector2 = _world_to_mini(TerrainData.TOTEM_POS.x, TerrainData.TOTEM_POS.y)
		draw_arc(tm_p, 3.2, 0.0, TAU, 16, Color("#4ACFC0") if not sim.totem_activated else Color("#90ADA9"), 1.5, true)

		# Merchant Ship amber harbor pin
		var merch_p: Vector2 = _world_to_mini(TerrainData.MERCHANT_POS.x, TerrainData.MERCHANT_POS.y)
		draw_circle(merch_p, 4.2 + sin(anim_time * 3.2) * 0.6, Color(0.98, 0.82, 0.36, 0.42))
		draw_colored_polygon(PackedVector2Array([merch_p + Vector2(0, -3.5), merch_p + Vector2(3.5, 2.5), merch_p + Vector2(-3.5, 2.5)]), Color("#E8A438"))

		# Exposed Tidal Pits (pulsing turquoise-gold rings on sea-chart!)
		for pit in sim.tidal_pits:
			if PitForageSystem.is_pit_exposed(pit, sim):
				var pit_p: Vector2 = _world_to_mini(float(pit["x"]), float(pit["z"]))
				var pp_r: float = 2.6 + sin(anim_time * 4.2 + float(pit["id"])) * 0.6
				draw_arc(pit_p, pp_r, 0.0, TAU, 14, Color("#FFD85A"), 1.3, true)
				draw_circle(pit_p, 1.3, Color("#3CE8DC"))

		# Exposed intertidal foraging flecks (warm gold) & live offshore fishing grounds (aqua/gold)
		for fs in sim.forage_spots:
			if sim.is_forage_spot_exposed(fs):
				var fsp: Vector2 = _world_to_mini(float(fs["x"]), float(fs["z"]))
				draw_circle(fsp, 1.8, Color("#FFE080"))
		for fg in sim.fishing_spots:
			if bool(fg.get("alive", true)) and sim.is_sector_unlocked(String(fg.get("sector", "home_bay"))):
				var fgp: Vector2 = _world_to_mini(float(fg["x"]), float(fg["z"]))
				draw_circle(fgp, 2.2 if int(fg["tier"]) >= 3 else 1.7, Color("#F6CE58") if int(fg["tier"]) >= 3 else Color("#6CECE0"))

		# M2 Outpost flag markers (teal-gold diamond if conquered, coral-red pennant if wild)
		for op in ItemDatabase.OUTPOSTS:
			if not sim.is_sector_unlocked(String(op["sector"])):
				continue
			var opp: Vector2 = _world_to_mini(float(op["x"]), float(op["z"]))
			if bool(sim.outposts.get(String(op["id"]), false)):
				var dpts: PackedVector2Array = PackedVector2Array([
					opp + Vector2(0, -3.8), opp + Vector2(3.4, 0),
					opp + Vector2(0, 3.8), opp + Vector2(-3.4, 0),
				])
				draw_colored_polygon(dpts, Color("#4ACFC0"))
				draw_polyline(PackedVector2Array([dpts[0], dpts[1], dpts[2], dpts[3], dpts[0]]), Color("#F5D878"), 1.0, true)
			else:
				draw_circle(opp, 3.6 + sin(anim_time * 3.8) * 0.5, Color(0.85, 0.33, 0.27, 0.32))
				draw_colored_polygon(PackedVector2Array([
					opp + Vector2(-1.2, -3.8), opp + Vector2(3.8, -1.6), opp + Vector2(-1.2, 0.8),
				]), Color("#D85346"))
				draw_line(opp + Vector2(-1.2, -3.8), opp + Vector2(-1.2, 3.5), Color("#FAF6EC"), 1.2, true)

		# Mist fog veils over locked outer sea sectors (all 5 outer islands)
		for sid in TerrainData.SEA_SECTOR_ORDER:
			if String(sid) == "home_bay" or sim.is_sector_unlocked(String(sid)):
				continue
			var sec: Dictionary = TerrainData.SEA_SECTORS[sid]
			var scp: Vector2 = _world_to_mini(sec["center"].x, sec["center"].y)
			draw_circle(scp, 16.5, Color(0.92, 0.94, 0.92, 0.66))
			draw_arc(scp, 16.5, 0.0, TAU, 20, Color(0.68, 0.72, 0.68, 0.75), 1.0, true)
			draw_circle(scp, 2.2, Color("#6D7470"))

		# Azure hot spring dot on 6th island when unlocked
		if sim.is_sector_unlocked("spring_isle"):
			var hsp: Vector2 = _world_to_mini(TerrainData.HOT_SPRING_POS.x, TerrainData.HOT_SPRING_POS.y)
			draw_circle(hsp, 4.0 + sin(anim_time * 3.4) * 0.6, Color(0.36, 0.92, 0.90, 0.52))
			draw_circle(hsp, 2.1, Color("#EBFBF9"))

		# Living villager dots on unlocked islands (warm coral)
		for vdef in VillagerDatabase.VILLAGERS:
			var vsec: String = String(vdef["sector"])
			if not sim.is_sector_unlocked(vsec):
				continue
			var vid_m: String = String(vdef["id"])
			var vst: Dictionary = sim.villagers.get(vid_m, {})
			if not vst.is_empty():
				var vp_m: Vector2 = _world_to_mini(float(vst["x"]), float(vst["z"]))
				draw_circle(vp_m, 2.2, Color("#E06B58"))
				draw_circle(vp_m, 1.0, Color("#FFF7E8"))

		# Moored player boat marker so players always see where their boat is parked
		if not sim.in_raft:
			for bm in sim.buildings:
				if bm["type"] == "Raft":
					var rmp: Vector2 = _world_to_mini(float(bm["x"]), float(bm["z"]))
					draw_circle(rmp, 3.8 + sin(anim_time * 4.5) * 0.7, Color(1.0, 0.92, 0.55, 0.48))
					draw_colored_polygon(PackedVector2Array([
						rmp + Vector2(0, -3.5), rmp + Vector2(3.2, 2.4), rmp + Vector2(-3.2, 2.4)
					]), Color("#FAF6EC"))
					draw_polyline(PackedVector2Array([
						rmp + Vector2(0, -3.5), rmp + Vector2(3.2, 2.4), rmp + Vector2(-3.2, 2.4), rmp + Vector2(0, -3.5)
					]), Color("#2D6B70"), 1.0, true)
					break

		if not sim.buried_treasure.is_empty():
			var btp: Vector2 = _world_to_mini(float(sim.buried_treasure["x"]), float(sim.buried_treasure["z"]))
			var bpulse: float = 4.2 + sin(anim_time * 5.2) * 1.4
			draw_circle(btp, bpulse + 2.2, Color(1.0, 0.86, 0.30, 0.38))
			draw_colored_polygon(PackedVector2Array([
				btp + Vector2(0, -4.6), btp + Vector2(4.2, 0),
				btp + Vector2(0, 4.6), btp + Vector2(-4.2, 0),
			]), Color("#FFD44D"))
			draw_circle(btp, 1.4, Color("#FFFBF0"))

		if not sim.active_event.is_empty():
			var ev_p: Vector2 = _world_to_mini(float(sim.active_event["x"]), float(sim.active_event["z"]))
			var er: float = 3.8 + fmod(anim_time * 4.0, 4.0)
			draw_arc(ev_p, er, 0.0, TAU, 16, Color(0.95, 0.80, 0.36, 1.0 - (er - 3.8) / 4.0), 1.5, true)
			draw_circle(ev_p, 2.3, Color("#F5D06A"))

		for e in sim.tide_echoes:
			if bool(e.get("found", false)):
				continue
			var ep: Vector2 = _world_to_mini(float(e["x"]), float(e["z"]))
			var pulse_e: float = 0.70 + 0.30 * sin(anim_time * 4.0 + float(e["x"]) * 0.2)
			draw_circle(ep, 4.2 * pulse_e, Color(0.92, 0.98, 0.96, 0.45))
			var spts: PackedVector2Array = PackedVector2Array()
			for k in range(8):
				var rr: float = 3.5 if (k % 2 == 0) else 1.4
				var aa: float = -PI * 0.5 + float(k) * (TAU / 8.0)
				spts.append(ep + Vector2(cos(aa) * rr, sin(aa) * rr))
			draw_colored_polygon(spts, Color("#FAF6EC").lerp(Color("#6CE3D8"), 0.40))

		# Harbor Sea Shrine (6 Restoration Halls) emerald-gold marker
		var sh_p: Vector2 = _world_to_mini(HarborRestorationSystem.HARBOR_SHRINE_POS.x, HarborRestorationSystem.HARBOR_SHRINE_POS.y)
		var sh_done: int = HarborRestorationSystem.get_completed_count(sim)
		draw_circle(sh_p, 4.0 + sin(anim_time * 3.0) * 0.6, Color(0.24, 0.76, 0.66, 0.45))
		draw_colored_polygon(PackedVector2Array([sh_p + Vector2(0, -3.6), sh_p + Vector2(3.4, 0), sh_p + Vector2(0, 3.6), sh_p + Vector2(-3.4, 0)]), Color("#F2CB57") if sh_done >= 6 else Color("#34A898"))

		# 3 Deep Sea Vortexes (aqua-indigo swirling pins)
		for vx in sim.vortex_spots:
			var vxp: Vector2 = _world_to_mini(float(vx["x"]), float(vx["z"]))
			var vr_p: float = 3.2 + sin(anim_time * 4.5 + float(vx["x"])) * 0.8
			var vx_col: Color = Color("#45E4F0") if bool(vx.get("ready", true)) else Color("#7E9AA8")
			draw_arc(vxp, vr_p, 0.0, TAU, 16, vx_col, 1.4, true)
			draw_circle(vxp, 1.4, Color("#1D5C78"))

		for b in sim.buildings:
			var bp: Vector2 = _world_to_mini(float(b["x"]), float(b["z"]))
			if b["type"] == "Campfire":
				draw_circle(bp, 2.1, Color("#E58A3E") if bool(b["is_lit"]) else Color("#8C8275"))
			elif b["type"] == "SignalBeacon":
				draw_circle(bp, 3.0, Color("#F2CB57"))
			elif b["type"] == "Raft":
				draw_colored_polygon(PackedVector2Array([bp + Vector2(0, -3.0), bp + Vector2(3.0, 2.0), bp + Vector2(-3.0, 2.0)]), Color("#FAF0D2"))
			elif FloatingBaseSystem.is_floating_building(String(b["type"])):
				draw_rect(Rect2(bp - Vector2(1.8, 1.8), Vector2(3.6, 3.6)), Color("#4CE0E8"), true)
			elif b["type"] in ["Hammock", "WindChime", "TeaStove"]:
				draw_circle(bp, 2.1, Color("#F0B17A"))
			else:
				draw_rect(Rect2(bp - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), Color("#EFE2B8"), true)

		if not sim.cat_state.is_empty():
			var cp: Vector2 = _world_to_mini(float(sim.cat_state.get("x", 16.5)), float(sim.cat_state.get("z", -16.0)))
			draw_circle(cp, 2.8, Color("#FAF6EC"))
			draw_circle(cp, 2.0, Color("#E89242"))

		var pp: Vector2 = _world_to_mini(sim.player_pos.x, sim.player_pos.y)
		draw_circle(pp, 4.4 + sin(anim_time * 4.5) * 0.8, Color(0.98, 0.96, 0.92, 0.44))
		draw_circle(pp, 3.0, Color("#2D261F"))
		draw_circle(pp, 2.0, Color("#FAF6EC"))

		# Matte Ivory Double-Hairline Circular Compass Bezel (no chunky rope!)
		draw_arc(COMPASS_CENTER, CHART_RADIUS + 2.5, 0.0, TAU, 56, Color("#FAF6EC"), 5.0, true)
		draw_arc(COMPASS_CENTER, CHART_RADIUS + 5.0, 0.0, TAU, 56, Color("#C9BBA2"), 1.2, true)
		draw_arc(COMPASS_CENTER, CHART_RADIUS - 0.3, 0.0, TAU, 56, Color("#D4B46A"), 1.0, true)

		var n_w: float = f_serif.get_string_size("N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_string(f_serif, COMPASS_CENTER + Vector2(-n_w * 0.5, -39.5) + Vector2(0.0, 0.8), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.18, 0.15, 0.12, 0.45))
		draw_string(f_serif, COMPASS_CENTER + Vector2(-n_w * 0.5, -40.0), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#FAF6EC"))

	func _draw_weather_glyph(c: Vector2) -> void:
		if sim.is_night():
			draw_circle(c, 5.2, Color("#8B7BB8"))
			draw_circle(c + Vector2(2.4, -1.3), 4.2, Color(0.980, 0.960, 0.920, 0.96))
			return
		match sim.weather:
			"Typhoon":
				draw_arc(c, 5.6, 0.0, TAU * 0.75, 12, Color("#C25B4E"), 1.8, true)
				draw_arc(c, 2.9, PI, TAU * 1.4, 10, Color("#D6994B"), 1.4, true)
			"Rain", "StormWarning":
				draw_circle(c + Vector2(-2.2, -1.0), 3.6, Color("#9BB9C4"))
				draw_circle(c + Vector2(2.0, -0.6), 3.0, Color("#9BB9C4"))
				draw_line(c + Vector2(-2.0, 3.6), c + Vector2(-2.8, 6.2), Color("#5A9EC2"), 1.3)
				draw_line(c + Vector2(2.0, 3.6), c + Vector2(1.2, 6.2), Color("#5A9EC2"), 1.3)
			"Heatwave":
				draw_circle(c, 4.4, Color("#D97A42"))
				for i in range(6):
					var a: float = float(i) * (TAU / 6.0)
					draw_line(c + Vector2(cos(a), sin(a)) * 6.0, c + Vector2(cos(a), sin(a)) * 8.0, Color("#E5A355"), 1.2)
			_:
				draw_circle(c, 4.2, Color("#E0A84B"))
				for i in range(8):
					var a: float = float(i) * (TAU / 8.0)
					draw_line(c + Vector2(cos(a), sin(a)) * 6.0, c + Vector2(cos(a), sin(a)) * 7.6, Color("#E5BA68"), 1.1)
