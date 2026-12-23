class_name UITheme
extends RefCounted

# Coastal Watercolor & Editorial Paper Palette
const PAPER_IVORY: Color = Color("#FAF6EC")
const PAPER_CREAM: Color = Color("#F2EBD9")
const ACCENT_TEAL: Color = Color("#3E8285")
const ACCENT_TEAL_LIGHT: Color = Color("#E3F1EF")
const ACCENT_AMBER: Color = Color("#D6994B")
const HAIRLINE: Color = Color(0.76, 0.69, 0.58, 0.68)

const INK_DARK: Color = Color("#2D261F")
const INK_BODY: Color = Color("#574C40")
const INK_MUTED: Color = Color("#8D8070")
const INK_GOOD: Color = Color("#2F6E49")
const INK_WARN: Color = Color("#B04A38")
const INK_GOLD: Color = Color("#9A6B26")
const INK_SEA: Color = Color("#28646B")

const LIGHT_TEXT: Color = Color("#FAF6EC")
const LIGHT_GOLD: Color = Color("#F4DDA3")
const LIGHT_SHADOW: Color = Color(0.10, 0.08, 0.06, 0.28)

static var _tex_cache: Dictionary = {}
static var _serif_display: Font
static var _serif_bold: Font
static var _serif_reg: Font
static var _num_bold: Font


static func clear_caches() -> void:
	_tex_cache.clear()
	_serif_display = null
	_serif_bold = null
	_serif_reg = null
	_num_bold = null


static func _load_bundled_font(res_path: String, fallback_names: PackedStringArray, weight: int) -> Font:
	if ResourceLoader.exists(res_path):
		var f: Font = load(res_path) as Font
		if f != null:
			return f
	var sf: SystemFont = SystemFont.new()
	sf.font_names = fallback_names
	sf.font_weight = weight
	return sf


static func get_serif_display() -> Font:
	if _serif_display == null:
		_serif_display = _load_bundled_font(
			"res://assets/fonts/NotoSerifCJKsc-Bold-Subset.otf",
			PackedStringArray(["Noto Serif CJK SC", "Source Han Serif SC", "Songti SC", "Serif"]),
			500
		)
	return _serif_display


static func get_serif_bold() -> Font:
	if _serif_bold == null:
		_serif_bold = _load_bundled_font(
			"res://assets/fonts/NotoSerifCJKsc-Bold-Subset.otf",
			PackedStringArray(["Noto Serif CJK SC", "Source Han Serif SC", "Songti SC", "Serif"]),
			600
		)
	return _serif_bold


static func get_serif_reg() -> Font:
	if _serif_reg == null:
		_serif_reg = _load_bundled_font(
			"res://assets/fonts/NotoSerifCJKsc-Regular-Subset.otf",
			PackedStringArray(["Noto Serif CJK SC", "Source Han Serif SC", "Songti SC", "Serif"]),
			400
		)
	return _serif_reg


static func get_num_bold() -> Font:
	if _num_bold == null:
		_num_bold = _load_bundled_font(
			"res://assets/fonts/NotoSansCJKsc-Bold-Subset.otf",
			PackedStringArray(["Noto Sans CJK SC", "PingFang SC", "Sans-Serif"]),
			600
		)
	return _num_bold


static func get_ui_tex(tex_name: String) -> Texture2D:
	if tex_name.is_empty():
		return null
	if _tex_cache.has(tex_name):
		return _tex_cache[tex_name]
	var res_path: String = "res://assets/ui/%s.png" % tex_name
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		tex = load(res_path) as Texture2D
	if tex == null:
		var abs_path: String = ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_path):
			var img: Image = Image.new()
			if img.load(abs_path) == OK:
				tex = ImageTexture.create_from_image(img)
	_tex_cache[tex_name] = tex
	return tex


static func make_flat(
	bg: Color,
	border: Color,
	bw: int = 1,
	radius: int = 14,
	pl: float = 12.0,
	pr: float = 12.0,
	pt: float = 8.0,
	pb: float = 8.0,
	shadow_sz: int = 0,
	shadow_off_y: float = 4.0,
	shadow_alpha: float = 0.16,
	left_accent_w: int = 0
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = left_accent_w if left_accent_w > 0 else bw
	sb.border_width_right = bw
	sb.border_width_top = bw
	sb.border_width_bottom = bw
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.corner_detail = 12
	sb.anti_aliasing = true
	sb.anti_aliasing_size = 1.0
	sb.content_margin_left = pl
	sb.content_margin_right = pr
	sb.content_margin_top = pt
	sb.content_margin_bottom = pb
	if shadow_sz > 0:
		sb.shadow_color = Color(0.12, 0.10, 0.07, shadow_alpha)
		sb.shadow_size = shadow_sz
		sb.shadow_offset = Vector2(0.0, shadow_off_y)
	return sb


static func make_9slice(
	tex_name: String,
	ml: float, mr: float, mt: float, mb: float,
	pl: float = -1.0, pr: float = -1.0, pt: float = -1.0, pb: float = -1.0,
	mod: Color = Color.WHITE
) -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = get_ui_tex(tex_name)
	sb.texture_margin_left = ml
	sb.texture_margin_right = mr
	sb.texture_margin_top = mt
	sb.texture_margin_bottom = mb
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.modulate_color = mod
	sb.content_margin_left = ml if pl < 0.0 else pl
	sb.content_margin_right = mr if pr < 0.0 else pr
	sb.content_margin_top = mt if pt < 0.0 else pt
	sb.content_margin_bottom = mb if pb < 0.0 else pb
	return sb


static func journal_panel(pl: float = 34.0, pr: float = 34.0, pt: float = 26.0, pb: float = 26.0) -> StyleBoxFlat:
	return make_flat(Color(0.980, 0.965, 0.925, 0.98), Color("#D7C9B2"), 1, 20, pl, pr, pt, pb, 26, 10.0, 0.22)


static func story_card_panel() -> StyleBoxFlat:
	return make_flat(Color(0.980, 0.965, 0.925, 0.96), Color("#D4C6AE"), 1, 22, 28.0, 28.0, 22.0, 22.0, 24, 8.0, 0.20)


static func postcard_panel() -> StyleBoxFlat:
	return make_flat(Color(0.980, 0.965, 0.925, 0.98), Color("#D8C9AE"), 2, 18, 36.0, 36.0, 28.0, 28.0, 28, 12.0, 0.26)


static func _card_colors(kind: String) -> Dictionary:
	match kind:
		"ready":
			return {"bg": Color("#ECF5EE"), "border": Color("#9CC4A6"), "accent": Color("#4F8E65"), "left_w": 4}
		"gold":
			return {"bg": Color("#FBF2DF"), "border": Color("#DEC189"), "accent": Color("#D1953E"), "left_w": 4}
		"locked":
			return {"bg": Color("#EFEAE0"), "border": Color("#DED6C6"), "accent": Color("#BDB3A2"), "left_w": 4}
		"teal":
			return {"bg": Color("#E6F3F2"), "border": Color("#9AC6C4"), "accent": Color("#3E8285"), "left_w": 4}
		_:
			return {"bg": Color("#F5EFE1"), "border": Color("#DDD1BC"), "accent": Color("#DDD1BC"), "left_w": 1}


static func parchment_card(kind: String = "normal", px: float = 14.0, py: float = 10.0) -> StyleBoxFlat:
	var c: Dictionary = _card_colors(kind)
	var sb: StyleBoxFlat = make_flat(c["bg"], c["border"], 1, 12, px, px, py, py)
	if int(c["left_w"]) > 1:
		var accent: Color = c["accent"]
		var comp: StyleBoxFlat = make_flat(c["bg"], accent, 1, 12, px, px, py, py, 0, 0.0, 0.0, int(c["left_w"]))
		comp.border_color = c["border"]
		# Godot StyleBoxFlat uses a single border_color; draw clean crisp accent tint!
		comp.border_color = accent.lerp(c["border"], 0.22)
		return comp
	return sb


static func parchment_slot(pad: float = 5.0) -> StyleBoxFlat:
	return make_flat(Color("#EFE7D6"), Color("#D8CBB3"), 1, 10, pad, pad, pad, pad)


static func hotbar_dock() -> StyleBoxFlat:
	return make_flat(Color(0.980, 0.960, 0.920, 0.93), Color("#D7C9B2"), 1, 20, 14.0, 14.0, 8.0, 8.0, 18, 6.0, 0.18)


static func dial_frame() -> StyleBoxFlat:
	return make_flat(Color(0.980, 0.960, 0.920, 0.92), Color("#D4C5AA"), 1, 16, 10.0, 10.0, 10.0, 10.0, 14, 4.0, 0.16)


static func wood_slot(hover: bool = false) -> StyleBoxFlat:
	if hover:
		return make_flat(Color(0.24, 0.51, 0.52, 0.14), Color("#4E9294"), 1, 12, 0.0, 0.0, 0.0, 0.0)
	return make_flat(Color(0.75, 0.68, 0.56, 0.22), Color(0.76, 0.69, 0.57, 0.32), 1, 12, 0.0, 0.0, 0.0, 0.0)


static func action_slot(hover: bool = false, accent_teal: bool = false) -> StyleBoxFlat:
	if accent_teal:
		var bg_t: Color = Color("#D5EBE9") if hover else Color("#E3F2F0")
		return make_flat(bg_t, Color("#7CB6B4"), 1, 12, 0.0, 0.0, 0.0, 0.0)
	var bg_l: Color = Color("#EBE1CC") if hover else Color("#F3EBDA")
	return make_flat(bg_l, Color("#D5C7AE"), 1, 12, 0.0, 0.0, 0.0, 0.0)


static func portrait_frame() -> StyleBoxFlat:
	return make_flat(Color("#EEF4F2"), Color("#C9BC9F"), 2, 66, 6.0, 6.0, 6.0, 6.0, 10, 3.0, 0.12)


static func ribbon_panel(mod: Color = Color.WHITE, px: float = 22.0, py: float = 7.0) -> StyleBoxFlat:
	if mod.r > 0.80 and mod.g < 0.40:
		return make_flat(Color(0.72, 0.29, 0.23, 0.94), Color(0.84, 0.48, 0.40, 0.85), 1, 18, px, px, py, py, 12, 4.0, 0.18)
	return make_flat(Color(0.980, 0.960, 0.920, 0.93), Color("#D4C5AA"), 1, 18, px, px, py, py, 12, 4.0, 0.15)


static func tag_panel(pl: float = 12.0, pr: float = 14.0, py: float = 5.0) -> StyleBoxFlat:
	return make_flat(Color(0.980, 0.960, 0.920, 0.92), Color("#3E8285"), 1, 10, pl, pr, py, py, 10, 3.0, 0.14, 4)


static func segmented_track() -> StyleBoxFlat:
	return make_flat(Color(0.925, 0.890, 0.815, 0.94), Color("#D4C5AA"), 1, 18, 4.0, 4.0, 4.0, 4.0)


static func style_button(btn: Button, variant: String = "wood", font_sz: int = 14, px: float = 18.0, py: float = 7.0) -> void:
	btn.add_theme_font_override("font", get_serif_bold())
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_constant_override("shadow_offset_x", 0)
	btn.add_theme_constant_override("shadow_offset_y", 1)

	match variant:
		"teal":
			btn.add_theme_color_override("font_color", LIGHT_TEXT)
			btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
			btn.add_theme_color_override("font_pressed_color", Color("#E4F2F1"))
			btn.add_theme_color_override("font_shadow_color", Color(0.10, 0.24, 0.25, 0.24))
			btn.add_theme_stylebox_override("normal", make_flat(Color("#3E8285"), Color(0, 0, 0, 0), 0, 12, px, px, py, py, 6, 2.0, 0.14))
			btn.add_theme_stylebox_override("hover", make_flat(Color("#4B9396"), Color(0, 0, 0, 0), 0, 12, px, px, py, py, 8, 3.0, 0.18))
			btn.add_theme_stylebox_override("pressed", make_flat(Color("#326D70"), Color(0, 0, 0, 0), 0, 12, px, px, py + 1.0, maxf(2.0, py - 1.0)))
		"crimson":
			btn.add_theme_color_override("font_color", LIGHT_TEXT)
			btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
			btn.add_theme_color_override("font_pressed_color", Color("#F5DDD8"))
			btn.add_theme_color_override("font_shadow_color", Color(0.28, 0.08, 0.06, 0.24))
			btn.add_theme_stylebox_override("normal", make_flat(Color("#C25B4E"), Color(0, 0, 0, 0), 0, 12, px, px, py, py, 6, 2.0, 0.14))
			btn.add_theme_stylebox_override("hover", make_flat(Color("#D16A5D"), Color(0, 0, 0, 0), 0, 12, px, px, py, py, 8, 3.0, 0.18))
			btn.add_theme_stylebox_override("pressed", make_flat(Color("#A94B3F"), Color(0, 0, 0, 0), 0, 12, px, px, py + 1.0, maxf(2.0, py - 1.0)))
		"amber":
			btn.add_theme_color_override("font_color", Color("#593812"))
			btn.add_theme_color_override("font_hover_color", Color("#3D2509"))
			btn.add_theme_color_override("font_pressed_color", Color("#593812"))
			btn.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
			btn.add_theme_stylebox_override("normal", make_flat(Color("#F7E9CF"), Color("#D6A55C"), 1, 12, px, px, py, py))
			btn.add_theme_stylebox_override("hover", make_flat(Color("#FCF2DF"), Color("#C99240"), 1, 12, px, px, py, py))
			btn.add_theme_stylebox_override("pressed", make_flat(Color("#EDD8B3"), Color("#C99240"), 1, 12, px, px, py + 1.0, maxf(2.0, py - 1.0)))
		"pill":
			btn.add_theme_color_override("font_color", INK_DARK)
			btn.add_theme_color_override("font_hover_color", INK_SEA)
			btn.add_theme_color_override("font_pressed_color", INK_DARK)
			btn.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
			btn.add_theme_stylebox_override("normal", make_flat(Color(0.980, 0.960, 0.920, 0.92), Color("#D2C3A8"), 1, 14, px, px, py, py, 8, 2.0, 0.12))
			btn.add_theme_stylebox_override("hover", make_flat(Color(1.0, 0.992, 0.972, 0.98), Color("#5B9A9B"), 1, 14, px, px, py, py, 8, 2.0, 0.14))
			btn.add_theme_stylebox_override("pressed", make_flat(Color("#ECE3D0"), Color("#5B9A9B"), 1, 14, px, px, py + 1.0, maxf(2.0, py - 1.0)))
		"choice_teal":
			btn.add_theme_color_override("font_color", INK_DARK)
			btn.add_theme_color_override("font_hover_color", Color("#1C4D50"))
			btn.add_theme_color_override("font_pressed_color", INK_DARK)
			btn.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
			btn.add_theme_stylebox_override("normal", make_flat(Color("#FAF6EC"), Color("#3E8285"), 1, 12, px, px, py, py, 4, 2.0, 0.08, 4))
			btn.add_theme_stylebox_override("hover", make_flat(Color("#E9F4F3"), Color("#2E6D70"), 1, 12, px, px, py, py, 6, 2.0, 0.12, 4))
			btn.add_theme_stylebox_override("pressed", make_flat(Color("#DCECEB"), Color("#2E6D70"), 1, 12, px, px, py + 1.0, maxf(2.0, py - 1.0), 0, 0.0, 0.0, 4))
		"choice_amber":
			btn.add_theme_color_override("font_color", INK_DARK)
			btn.add_theme_color_override("font_hover_color", Color("#6B4212"))
			btn.add_theme_color_override("font_pressed_color", INK_DARK)
			btn.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
			btn.add_theme_stylebox_override("normal", make_flat(Color("#FAF6EC"), Color("#D6994B"), 1, 12, px, px, py, py, 4, 2.0, 0.08, 4))
			btn.add_theme_stylebox_override("hover", make_flat(Color("#FBF1DF"), Color("#B97E30"), 1, 12, px, px, py, py, 6, 2.0, 0.12, 4))
			btn.add_theme_stylebox_override("pressed", make_flat(Color("#F2E1C4"), Color("#B97E30"), 1, 12, px, px, py + 1.0, maxf(2.0, py - 1.0), 0, 0.0, 0.0, 4))
		"ghost":
			btn.add_theme_color_override("font_color", Color("#6E6050"))
			btn.add_theme_color_override("font_hover_color", INK_DARK)
			btn.add_theme_color_override("font_pressed_color", INK_DARK)
			btn.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
			btn.add_theme_stylebox_override("normal", make_flat(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 14, px, px, py, py))
			btn.add_theme_stylebox_override("hover", make_flat(Color(1.0, 1.0, 1.0, 0.35), Color(0, 0, 0, 0), 0, 14, px, px, py, py))
			btn.add_theme_stylebox_override("pressed", make_flat(Color(1.0, 1.0, 1.0, 0.55), Color(0, 0, 0, 0), 0, 14, px, px, py, py))
		_: # "wood" / "linen"
			btn.add_theme_color_override("font_color", INK_DARK)
			btn.add_theme_color_override("font_hover_color", INK_SEA)
			btn.add_theme_color_override("font_pressed_color", INK_DARK)
			btn.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
			btn.add_theme_stylebox_override("normal", make_flat(Color(0.980, 0.960, 0.920, 0.96), Color("#CEBFA4"), 1, 12, px, px, py, py, 4, 1.5, 0.08))
			btn.add_theme_stylebox_override("hover", make_flat(Color(1.0, 0.996, 0.984, 1.0), Color("#5B9A9B"), 1, 12, px, px, py, py, 6, 2.0, 0.12))
			btn.add_theme_stylebox_override("pressed", make_flat(Color("#ECE3D0"), Color("#5B9A9B"), 1, 12, px, px, py + 1.0, maxf(2.0, py - 1.0)))


static func make_wax_close_button(cb: Callable) -> Button:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(32, 32)
	btn.text = "×"
	btn.add_theme_font_override("font", get_num_bold())
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color("#6E5E4E"))
	btn.add_theme_color_override("font_hover_color", Color("#A84436"))
	btn.add_theme_color_override("font_pressed_color", Color("#8A3226"))
	btn.add_theme_stylebox_override("normal", make_flat(Color("#F2EAD9"), Color("#D4C5AA"), 1, 16, 0.0, 0.0, 0.0, 0.0))
	btn.add_theme_stylebox_override("hover", make_flat(Color("#EEDCD4"), Color("#D0A59B"), 1, 16, 0.0, 0.0, 0.0, 0.0))
	btn.add_theme_stylebox_override("pressed", make_flat(Color("#E5CBC2"), Color("#BE8B80"), 1, 16, 0.0, 0.0, 1.0, 0.0))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(cb)
	return btn


class OrnamentalDivider:
	extends Control

	var line_color: Color = Color(0.66, 0.58, 0.48, 0.38)
	var accent_color: Color = Color("#4E8F91")

	func _init() -> void:
		custom_minimum_size = Vector2(0, 12)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var cy: float = size.y * 0.5
		var cx: float = size.x * 0.5
		var gap: float = 11.0
		if cx - gap > 6.0:
			draw_line(Vector2(0.0, cy), Vector2(cx - gap, cy), line_color, 1.0, true)
			draw_line(Vector2(cx + gap, cy), Vector2(size.x, cy), line_color, 1.0, true)
		var d: float = 3.5
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx, cy - d), Vector2(cx + d, cy), Vector2(cx, cy + d), Vector2(cx - d, cy)
		]), accent_color)


static func make_ornamental_divider(line_col: Color = Color(0.66, 0.58, 0.48, 0.38), accent_col: Color = Color("#4E8F91")) -> Control:
	var div: OrnamentalDivider = OrnamentalDivider.new()
	div.line_color = line_col
	div.accent_color = accent_col
	return div


class PostmarkStamp:
	extends Control

	var ink_color: Color = Color("#4A8588")

	func _init() -> void:
		custom_minimum_size = Vector2(82, 82)
		size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var f_serif: Font = UITheme.get_serif_bold()
		var f_num: Font = UITheme.get_num_bold()
		var c_soft: Color = Color(ink_color.r, ink_color.g, ink_color.b, 0.72)
		var c_faint: Color = Color(ink_color.r, ink_color.g, ink_color.b, 0.42)

		# Subtle circular coastal postmark double rim
		draw_arc(c, 36.0, 0.0, TAU, 48, c_soft, 1.5, true)
		for i in range(28):
			var a0: float = float(i) * (TAU / 28.0)
			draw_arc(c, 30.5, a0, a0 + 0.13, 4, c_faint, 1.1, true)
		draw_arc(c, 22.0, 0.0, TAU, 36, c_faint, 1.0, true)

		# Gentle postal wavy cancellation strokes on right edge
		for row in range(3):
			var wy: float = c.y - 6.0 + float(row) * 6.0
			var pts: PackedVector2Array = PackedVector2Array()
			for s in range(10):
				var t: float = float(s) / 9.0
				pts.append(Vector2(c.x + 26.0 + t * 24.0, wy + sin(t * TAU * 1.5) * 1.6))
			draw_polyline(pts, Color(ink_color.r, ink_color.g, ink_color.b, 0.34), 1.0, true)

		# Center 4-point compass star + delicate wave
		var spts: PackedVector2Array = PackedVector2Array()
		for k in range(8):
			var rr: float = 8.5 if (k % 2 == 0) else 3.0
			var aa: float = -PI * 0.5 + float(k) * (TAU / 8.0)
			spts.append(c + Vector2(cos(aa) * rr, sin(aa) * rr - 3.5))
		draw_colored_polygon(spts, Color(ink_color.r, ink_color.g, ink_color.b, 0.78))

		var wave: PackedVector2Array = PackedVector2Array()
		for w in range(11):
			var wt: float = float(w) / 10.0
			wave.append(Vector2(c.x - 11.0 + wt * 22.0, c.y + 9.0 + sin(wt * TAU) * 1.8))
		draw_polyline(wave, c_soft, 1.3, true)

		# Tiny top/bottom stamp labels
		var top_s: String = "潮汐群岛"
		var tw_t: float = f_serif.get_string_size(top_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		draw_string(f_serif, c + Vector2(-tw_t * 0.5, -16.0), top_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, c_soft)
		var bot_s: String = "AIRMAIL"
		var tw_b: float = f_num.get_string_size(bot_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x
		draw_string(f_num, c + Vector2(-tw_b * 0.5, 22.0), bot_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, c_soft)
