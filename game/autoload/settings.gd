## Configurações do jogador: idioma e qualidade gráfica (áudio e controles entram depois).
## Salvas em user://settings.cfg (ConfigFile nativo). Ver docs/06 e docs/10.
extends Node

const SETTINGS_PATH: String = "user://settings.cfg"
const QUALITY_DIR: String = "res://game/config/quality"
const SUPPORTED_LOCALES: PackedStringArray = ["pt_BR", "en"]
## Nome de cada idioma escrito no próprio idioma (padrão de jogos multilíngues).
const LOCALE_NATIVE_NAMES: Dictionary = {"pt_BR": "Português (Brasil)", "en": "English"}
const DEFAULT_QUALITY: String = "medium"

var locale: String = ""
var quality_id: String = DEFAULT_QUALITY
var profiles: Dictionary = {}  # id -> QualityProfile
var restart_required: bool = false


func _ready() -> void:
	get_tree().root.theme = AlienyxTheme.get_theme()
	InputActions.ensure()
	get_tree().root.size_changed.connect(_apply_3d_scale)
	_load_profiles()
	_load()
	apply_locale(locale)
	apply_quality(quality_id, false)


func current_profile() -> QualityProfile:
	return profiles.get(quality_id, profiles.get(DEFAULT_QUALITY, null))


func profile_ids() -> PackedStringArray:
	var order: PackedStringArray = ["low", "medium", "high", "ultra"]
	var out: PackedStringArray = PackedStringArray()
	for id: String in order:
		if profiles.has(id):
			out.append(id)
	return out


func apply_locale(new_locale: String) -> void:
	if new_locale == "" or not SUPPORTED_LOCALES.has(new_locale):
		new_locale = _detect_locale()
	locale = new_locale
	TranslationServer.set_locale(locale)
	EventBus.locale_changed.emit(locale)


func apply_quality(profile_id: String, persist: bool = true) -> void:
	if not profiles.has(profile_id):
		profile_id = DEFAULT_QUALITY
	quality_id = profile_id
	var p: QualityProfile = current_profile()
	if p == null:
		return
	p.apply_to_viewport(get_viewport())
	_apply_3d_scale()
	# O renderer só muda ao reiniciar. A troca automática entra na Fase 8 (docs/10).
	restart_required = p.renderer != QualityProfile.current_rendering_method()
	if restart_required:
		EventBus.renderer_restart_required.emit(p.renderer)
	EventBus.quality_changed.emit(quality_id)
	if persist:
		save()


## Com HiDPI ligado, a janela pode ter 4K de pixels reais. O 2D (texto) aproveita a nitidez,
## mas o 3D é limitado a ~1920 px de largura para não pesar na GPU (ADR-004).
func _apply_3d_scale() -> void:
	var p: QualityProfile = current_profile()
	if p == null:
		return
	var width: float = float(maxi(get_viewport().get_visible_rect().size.x, 1))
	var phys: float = float(maxi(DisplayServer.window_get_size().x, 1))
	var factor: float = clampf(1920.0 / phys, 0.5, 1.0) if phys > width else 1.0
	get_viewport().scaling_3d_scale = p.scaling_3d_scale * factor


func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("general", "locale", locale)
	cfg.set_value("graphics", "quality", quality_id)
	var err: Error = cfg.save(SETTINGS_PATH)
	if err != OK:
		push_warning("[settings] não foi possível salvar: %s" % error_string(err))


func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	locale = str(cfg.get_value("general", "locale", ""))
	quality_id = str(cfg.get_value("graphics", "quality", DEFAULT_QUALITY))


func _load_profiles() -> void:
	profiles.clear()
	var dir := DirAccess.open(QUALITY_DIR)
	if dir == null:
		push_error("[settings] pasta de perfis não encontrada: %s" % QUALITY_DIR)
		return
	for f: String in dir.get_files():
		var clean: String = f.trim_suffix(".remap")
		if clean.ends_with(".tres"):
			var p: QualityProfile = load(QUALITY_DIR.path_join(clean)) as QualityProfile
			if p != null:
				profiles[p.id] = p


func _detect_locale() -> String:
	var os_locale: String = OS.get_locale()  # ex.: "pt_BR", "en_US"
	if os_locale.begins_with("pt"):
		return "pt_BR"
	return "en"
