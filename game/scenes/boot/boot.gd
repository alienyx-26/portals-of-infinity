## Tela inicial provisória (Fase 1): título, idioma, qualidade, teste de portal e de save.
## Será substituída pelo menu principal de verdade numa fase posterior.
extends Control

const PORTAL_TEST_SCENE: String = "res://game/scenes/dev/portal_test.tscn"
const EXPEDITION_SCENE: String = "res://game/scenes/dev/expedition_test.tscn"
const NEXUS_SCENE: String = "res://game/scenes/nexus/nexus_screen.tscn"
## Arte-chave com o logotipo. PLACEHOLDER até a licença ser confirmada (assets/PROVENANCE.md).
const KEY_ART: String = "res://assets/ui/key_art/alienyx_key_art_v1.jpg"

var _title: Label
var _title_tagline: Label
var _subtitle: Label
var _status: Label
var _info: Label
var _btn_nexus: Button
var _btn_expedition: Button
var _btn_portal: Button
var _btn_save: Button
var _btn_quit: Button
var _lang_label: Label
var _lang_option: OptionButton
var _quality_label: Label
var _quality_option: OptionButton


func _ready() -> void:
	_build()
	_refresh_texts()
	EventBus.locale_changed.connect(func(_l: String) -> void: _refresh_texts())
	EventBus.quality_changed.connect(func(_q: String) -> void: _refresh_info())
	EventBus.save_completed.connect(func(slot: int) -> void: _status.text = tr("SAVE_OK") % slot)
	EventBus.save_failed.connect(func(_slot: int, reason: String) -> void: _status.text = tr("SAVE_FAILED") % reason)


func _process(_delta: float) -> void:
	_refresh_info()


func _build() -> void:
	theme = AlienyxTheme.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = AlienyxTheme.OBSIDIAN
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var outer := VBoxContainer.new()
	outer.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("separation", 8)
	add_child(outer)

	# Arte-chave no topo (o logotipo já traz o título). Sem a arte, usa o título em texto.
	var has_art: bool = ResourceLoader.exists(KEY_ART)
	if has_art:
		var art := TextureRect.new()
		art.texture = load(KEY_ART)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.size_flags_vertical = Control.SIZE_EXPAND_FILL
		art.size_flags_stretch_ratio = 1.6
		outer.add_child(art)

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size = Vector2(760, 0)
	center.add_child(box)

	# Título em estilo de logotipo: "ALIENYX" grande, "BEYOND THE GATE" menor abaixo.
	_title = _label(box, 72, HORIZONTAL_ALIGNMENT_CENTER)
	_title_tagline = _label(box, 26, HORIZONTAL_ALIGNMENT_CENTER)
	_title_tagline.add_theme_color_override("font_color", AlienyxTheme.OLD_GOLD)
	_title_tagline.add_theme_font_override("font", AlienyxTheme.title_font(500))
	_title.add_theme_font_override("font", AlienyxTheme.title_font(900))
	_subtitle = _label(box, 20, HORIZONTAL_ALIGNMENT_CENTER)
	_subtitle.add_theme_color_override("font_color", AlienyxTheme.TEXT_DIM)
	_title.visible = not has_art
	_title_tagline.visible = not has_art
	box.add_child(HSeparator.new())

	var lang_row := HBoxContainer.new()
	box.add_child(lang_row)
	_lang_label = _label(lang_row, 20)
	_lang_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lang_option = OptionButton.new()
	for loc: String in Settings.SUPPORTED_LOCALES:
		_lang_option.add_item(str(Settings.LOCALE_NATIVE_NAMES.get(loc, loc)))
		_lang_option.set_item_metadata(_lang_option.item_count - 1, loc)
	_lang_option.item_selected.connect(func(i: int) -> void:
		Settings.apply_locale(str(_lang_option.get_item_metadata(i)))
		Settings.save())
	lang_row.add_child(_lang_option)

	var q_row := HBoxContainer.new()
	box.add_child(q_row)
	_quality_label = _label(q_row, 20)
	_quality_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quality_option = OptionButton.new()
	for qid: String in Settings.profile_ids():
		_quality_option.add_item(qid)
		_quality_option.set_item_metadata(_quality_option.item_count - 1, qid)
	_quality_option.item_selected.connect(func(i: int) -> void:
		Settings.apply_quality(str(_quality_option.get_item_metadata(i))))
	q_row.add_child(_quality_option)

	_btn_nexus = _button(box, func() -> void:
		GameState.return_scene = ""
		SceneRouter.change_to(NEXUS_SCENE))
	_btn_expedition = _button(box, func() -> void: SceneRouter.change_to(EXPEDITION_SCENE))
	_btn_portal = _button(box, func() -> void: SceneRouter.change_to(PORTAL_TEST_SCENE))
	_btn_save = _button(box, _on_test_save)
	_btn_quit = _button(box, func() -> void: get_tree().quit())

	_status = _label(box, 18, HORIZONTAL_ALIGNMENT_CENTER)
	_info = _label(box, 16, HORIZONTAL_ALIGNMENT_CENTER)
	_info.add_theme_color_override("font_color", AlienyxTheme.TEXT_DIM)


func _refresh_texts() -> void:
	var full_title: String = tr("GAME_TITLE")
	var parts: PackedStringArray = full_title.split(":", true, 1)
	_title.text = parts[0].strip_edges()
	_title_tagline.text = parts[1].strip_edges() if parts.size() > 1 else ""
	if _title.visible:
		_title_tagline.visible = parts.size() > 1
	_subtitle.text = tr("GAME_SUBTITLE")
	_lang_label.text = tr("MENU_LANGUAGE")
	_quality_label.text = tr("MENU_QUALITY")
	_btn_nexus.text = tr("MENU_NEXUS")
	_btn_expedition.text = tr("MENU_TEST_EXPEDITION")
	_btn_portal.text = tr("MENU_TEST_PORTAL")
	_btn_save.text = tr("MENU_TEST_SAVE")
	_btn_quit.text = tr("MENU_QUIT")
	for i: int in _lang_option.item_count:
		if str(_lang_option.get_item_metadata(i)) == Settings.locale:
			_lang_option.select(i)
	for i: int in _quality_option.item_count:
		var qid: String = str(_quality_option.get_item_metadata(i))
		var p: QualityProfile = Settings.profiles.get(qid)
		_quality_option.set_item_text(i, tr(p.name_key) if p != null else qid)
		if qid == Settings.quality_id:
			_quality_option.select(i)
	_refresh_info()


func _refresh_info() -> void:
	var line: String = "%s: %s | %d FPS | v%s" % [
		tr("INFO_RENDERER"), QualityProfile.current_rendering_method(),
		Engine.get_frames_per_second(), SaveService.GAME_VERSION]
	if Settings.restart_required:
		line += "\n" + tr("INFO_RESTART_REQUIRED") % Settings.current_profile().renderer
	_info.text = line


func _on_test_save() -> void:
	GameState.campaign.set_flag("base:dev_save_test", true)
	SaveService.save_campaign(SaveService.AUTOSAVE_SLOT)


func _label(parent: Control, size: int, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


func _button(parent: Control, on_pressed: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 48)
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(on_pressed)
	parent.add_child(b)
	return b
