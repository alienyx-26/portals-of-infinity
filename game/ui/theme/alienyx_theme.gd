## Tema visual oficial (docs/13-identidade-visual.md): paleta, fontes e estilos de botão/painel.
## Aplicado na janela raiz pelo Settings, então vale para todas as telas.
class_name AlienyxTheme
extends RefCounted

# Paleta oficial
const OBSIDIAN := Color("#11131D")
const DEEP_COSMOS := Color("#282B50")
const MYSTIC_VIOLET := Color("#7863C8")
const ANCIENT_LIGHT := Color("#A7C9E8")
const OLD_GOLD := Color("#B89B63")
# Derivadas (N5 do doc 13): tons para estados e níveis, sempre a partir da paleta
const PANEL := Color("#191C2E")          # entre Obsidian e Deep Cosmos
const TEXT_DIM := Color("#8D9BB8")       # texto secundário (contraste 6,4:1 sobre Obsidian)
const VIOLET_LIGHT := Color("#9C8AE6")   # violeta legível para títulos médios
const GOLD_LIGHT := Color("#E2C27F")     # lendário / destaque máximo

const FONT_TEXT := "res://assets/fonts/Inter-Variable.ttf"
const FONT_TITLE := "res://assets/fonts/Orbitron-Variable.ttf"

static var _theme: Theme
static var _fonts: Dictionary = {}


## Fonte de texto (Inter) no peso pedido, com fallback automático para idiomas sem glifo.
static func text_font(weight: int = 450) -> Font:
	return _variation(FONT_TEXT, weight)


## Fonte de título (Orbitron). Usar só em textos curtos de idiomas latinos (N3 do doc 13).
static func title_font(weight: int = 700) -> Font:
	var f: FontVariation = _variation(FONT_TITLE, weight)
	return f


static func _variation(path: String, weight: int) -> FontVariation:
	var key: String = "%s@%d" % [path, weight]
	if _fonts.has(key):
		return _fonts[key]
	var fv := FontVariation.new()
	var base: FontFile = load(path)
	fv.base_font = base
	fv.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
	if path == FONT_TITLE:
		# Orbitron não cobre todos os idiomas: o que faltar cai para Inter.
		fv.fallbacks = [_variation(FONT_TEXT, weight)]
	_fonts[key] = fv
	return fv


static func get_theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = text_font(450)
	t.default_font_size = 22

	t.set_color("font_color", "Label", ANCIENT_LIGHT)

	for type: String in ["Button", "OptionButton"]:
		t.set_stylebox("normal", type, _box(PANEL, Color(MYSTIC_VIOLET, 0.55)))
		t.set_stylebox("hover", type, _box(DEEP_COSMOS, VIOLET_LIGHT))
		t.set_stylebox("pressed", type, _box(DEEP_COSMOS, OLD_GOLD, 2))
		t.set_stylebox("hover_pressed", type, _box(DEEP_COSMOS, GOLD_LIGHT, 2))
		t.set_stylebox("disabled", type, _box(Color(PANEL, 0.6), Color(DEEP_COSMOS, 0.9)))
		t.set_stylebox("focus", type, _box(Color(0, 0, 0, 0), Color(ANCIENT_LIGHT, 0.6), 2))
		t.set_color("font_color", type, ANCIENT_LIGHT)
		t.set_color("font_hover_color", type, Color.WHITE)
		t.set_color("font_pressed_color", type, GOLD_LIGHT)
		t.set_color("font_hover_pressed_color", type, GOLD_LIGHT)
		t.set_color("font_focus_color", type, ANCIENT_LIGHT)
		t.set_color("font_disabled_color", type, Color(TEXT_DIM, 0.6))
		t.set_font("font", type, text_font(600))

	t.set_stylebox("panel", "PanelContainer", _box(PANEL, Color(MYSTIC_VIOLET, 0.6), 2, 12, 28))
	t.set_stylebox("panel", "PopupMenu", _box(PANEL, Color(MYSTIC_VIOLET, 0.6)))
	t.set_color("font_color", "PopupMenu", ANCIENT_LIGHT)
	t.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	t.set_color("default_color", "RichTextLabel", ANCIENT_LIGHT)
	t.set_font("bold_font", "RichTextLabel", text_font(700))
	t.set_font("italics_font", "RichTextLabel", text_font(400))
	t.set_color("separator_color", "HSeparator", DEEP_COSMOS)
	_theme = t
	return t


static func _box(bg: Color, border: Color, border_w: int = 1, radius: int = 8, pad: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad + 6
	s.content_margin_right = pad + 6
	s.content_margin_top = pad * 0.6
	s.content_margin_bottom = pad * 0.6
	s.anti_aliasing = true
	return s


## Cor de cada nível do NEXUS. O nível também aparece escrito, então a cor nunca é a única pista.
static func tier_color(tier: int) -> Color:
	match tier:
		0: return TEXT_DIM
		1: return ANCIENT_LIGHT
		2: return VIOLET_LIGHT
		3: return GOLD_LIGHT
	return TEXT_DIM
