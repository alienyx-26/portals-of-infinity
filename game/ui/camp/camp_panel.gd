## Painel de uma construção da Vigília: nível, o que faz, o que o próximo nível dá, custo
## (tem / precisa) e o botão Construir. Também mostra os diários (Scriptorium).
class_name CampPanel
extends PanelContainer

signal built(building_id: String, level: int)
signal closed

const MAT_KEYS: Dictionary = {
	"scrap": "RES_SCRAP", "alloy": "RES_ALLOY", "biosample": "RES_BIOSAMPLE",
	"relic_fragment": "RES_RELIC_FRAGMENT", "crystal": "NEXUS_CRYSTALS",
}

var _def: CampBuildingDef
var _title: Label
var _level: Label
var _desc: Label
var _body: RichTextLabel
var _build: Button


func _ready() -> void:
	theme = AlienyxTheme.get_theme()
	custom_minimum_size = Vector2(560, 0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	_title = Label.new()
	_title.add_theme_font_override("font", AlienyxTheme.title_font(700))
	_title.add_theme_font_size_override("font_size", 30)
	box.add_child(_title)
	_level = Label.new()
	_level.add_theme_color_override("font_color", AlienyxTheme.OLD_GOLD)
	box.add_child(_level)
	_desc = Label.new()
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.custom_minimum_size = Vector2(520, 0)
	_desc.add_theme_color_override("font_color", AlienyxTheme.TEXT_DIM)
	_desc.add_theme_font_size_override("font_size", 19)
	box.add_child(_desc)
	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.fit_content = true
	_body.custom_minimum_size = Vector2(520, 0)
	_body.add_theme_font_size_override("normal_font_size", 20)
	_body.add_theme_font_size_override("bold_font_size", 20)
	box.add_child(_body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	_build = Button.new()
	_build.custom_minimum_size = Vector2(260, 52)
	_build.pressed.connect(_on_build)
	row.add_child(_build)
	var close := Button.new()
	close.text = tr("CAMP_CLOSE")
	close.custom_minimum_size = Vector2(160, 52)
	close.pressed.connect(func() -> void:
		visible = false
		closed.emit())
	row.add_child(close)
	visible = false


func open_building(def: CampBuildingDef) -> void:
	_def = def
	_build.visible = true
	refresh()
	visible = true


func refresh() -> void:
	if _def == null:
		return
	var state: CampState = GameState.camp
	var wallet: Wallet = GameState.wallet
	var lvl: int = state.level_of(_def.full_id())
	_title.text = tr(_def.name_key)
	_level.text = tr("CAMP_LEVEL") % [lvl, _def.max_level()]
	_desc.text = tr(_def.desc_key)
	var t: PackedStringArray = PackedStringArray()
	if lvl > 0:
		t.append("[color=#%s]%s[/color] %s" % [AlienyxTheme.TEXT_DIM.to_html(false), tr("CAMP_NOW"), tr("%s_L%d" % [_def.name_key, lvl])])
	if CampService.is_maxed(_def, state):
		t.append("")
		t.append("[b]%s[/b]" % tr("CAMP_MAXED"))
		_build.disabled = true
		_build.text = tr("CAMP_MAXED_BUTTON")
	else:
		var next: Dictionary = _def.next_level_data(lvl)
		t.append("[b]%s[/b] %s" % [tr("CAMP_NEXT"), tr(str(next.effect_key))])
		t.append("")
		t.append(tr("CAMP_COST"))
		for k: String in (next.cost as Dictionary).keys():
			var need: int = int(next.cost[k])
			var have: int = CampService.owned(wallet, k)
			var col: Color = AlienyxTheme.ANCIENT_LIGHT if have >= need else Color("#D9967A")
			t.append("  [color=#%s]%s  %d / %d[/color]" % [col.to_html(false), tr(MAT_KEYS[k]), have, need])
		var unmet: Dictionary = CampService.unmet_requirements(_def, state)
		for req: String in unmet.keys():
			var rd: CampBuildingDef = ContentRegistry.get_def(req) as CampBuildingDef
			t.append("  [color=#D9967A]%s[/color]" % (tr("CAMP_REQUIRES") % [tr(rd.name_key) if rd else req, int(unmet[req])]))
		var ok: bool = CampService.can_build(_def, state, wallet)
		_build.disabled = not ok
		_build.text = tr("CAMP_BUILD") if lvl == 0 else tr("CAMP_UPGRADE")
	_body.text = "\n".join(t)


func _on_build() -> void:
	var r: Dictionary = CampService.build(_def, GameState.camp, GameState.wallet)
	if r.get("ok", false):
		SaveService.save_campaign(SaveService.AUTOSAVE_SLOT)
		built.emit(_def.full_id(), int(r.level))
	refresh()


## Mostra os diários encontrados. Sem o Scriptorium, as páginas estão danificadas demais para ler.
func open_diaries() -> void:
	_def = null
	_build.visible = false
	_title.text = tr("CAMP_DIARIES")
	_level.text = tr("CAMP_DIARIES_COUNT") % [GameState.camp.diaries_found.size(), 3]
	var t: PackedStringArray = PackedStringArray()
	if GameState.camp.diaries_found.is_empty():
		_desc.text = tr("CAMP_DIARIES_NONE")
	elif not CampService.can_read_diaries(GameState.camp):
		_desc.text = tr("CAMP_DIARIES_LOCKED")
	else:
		_desc.text = tr("CAMP_DIARIES_INTRO")
		for k: String in GameState.camp.diaries_found:
			t.append("[b]%s[/b]" % tr(k + "_TITLE"))
			t.append("[i]%s[/i]" % tr(k))
			t.append("")
	_body.text = "\n".join(t)
	visible = true
