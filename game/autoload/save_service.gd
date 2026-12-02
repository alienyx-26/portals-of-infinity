## Orquestra salvamento e carregamento. Não conhece regras de nenhum módulo:
## cada módulo implementa SaveSection e se registra aqui. Ver docs/06-salvamento.md.
extends Node

const GAME_VERSION: String = "0.1.0"
const SAVE_ROOT: String = "user://saves"
const PROFILE_PATH: String = "user://profile.json"
const AUTOSAVE_SLOT: int = 0
const MANUAL_SLOTS: int = 5

var migrator: SaveMigrator = SaveMigrator.new()
var store: SaveStore = SaveStore.new()

var _sections: Array[SaveSection] = []
var _profile: ProfileData
var _orphans: Dictionary = {}
var _created_at: Dictionary = {}  # slot -> created_at


func register_section(section: SaveSection) -> void:
	for s: SaveSection in _sections:
		if s.section_key() == section.section_key():
			push_error("[save] seção duplicada: %s" % section.section_key())
			return
	_sections.append(section)


func set_profile(profile: ProfileData) -> void:
	_profile = profile
	load_profile()


func reset_sections() -> void:
	for s: SaveSection in _sections:
		s.reset()
	_orphans = {}


func slot_path(slot: int) -> String:
	return SAVE_ROOT.path_join("slot_%d" % slot).path_join("campaign.json")


func has_save(slot: int) -> bool:
	return store.exists_any(ProjectSettings.globalize_path(slot_path(slot)))


func save_campaign(slot: int, summary: Dictionary = {}) -> Error:
	var meta: Dictionary = {
		"game_version": GAME_VERSION,
		"content_packs": ContentRegistry.pack_versions(),
		"created_at": _created_at.get(slot, Time.get_datetime_string_from_system(true)),
		"playtime_seconds": GameState.campaign.playtime_seconds,
		"summary": summary if not summary.is_empty() else _default_summary(),
	}
	var doc: Dictionary = SaveCodec.encode(_sections, meta, _orphans)
	var err: Error = store.write_atomic(ProjectSettings.globalize_path(slot_path(slot)), doc)
	if err == OK:
		_created_at[slot] = doc.envelope.created_at
		EventBus.save_completed.emit(slot)
	else:
		EventBus.save_failed.emit(slot, error_string(err))
	return err


func load_campaign(slot: int) -> bool:
	var r: Dictionary = store.read_with_fallback(ProjectSettings.globalize_path(slot_path(slot)))
	if not r.ok:
		EventBus.load_failed.emit(slot, r.error)
		return false
	var d: Dictionary = SaveCodec.decode(r.data, _sections, migrator)
	if not d.ok:
		EventBus.load_failed.emit(slot, d.error)
		return false
	_orphans = d.orphans
	_created_at[slot] = str((d.envelope as Dictionary).get("created_at", ""))
	for w: String in d.warnings:
		push_warning("[save] %s" % w)
	EventBus.load_completed.emit(slot, r.source)
	return true


## Lê só o resumo (para a tela "Carregar jogo"), sem aplicar nada.
func read_summary(slot: int) -> Dictionary:
	var r: Dictionary = store.read_with_fallback(ProjectSettings.globalize_path(slot_path(slot)))
	if not r.ok:
		return {}
	var doc: Dictionary = r.data
	return {"summary": doc.get("summary", {}), "envelope": doc.get("envelope", {}), "source": r.source}


func save_profile() -> Error:
	if _profile == null:
		return ERR_UNCONFIGURED
	var single: Array[SaveSection] = [_profile]
	var doc: Dictionary = SaveCodec.encode(single, {"game_version": GAME_VERSION, "content_packs": ContentRegistry.pack_versions()})
	var err: Error = store.write_atomic(ProjectSettings.globalize_path(PROFILE_PATH), doc)
	if err == OK:
		EventBus.profile_saved.emit()
	return err


func load_profile() -> bool:
	if _profile == null:
		return false
	var path: String = ProjectSettings.globalize_path(PROFILE_PATH)
	if not store.exists_any(path):
		_profile.reset()
		return true
	var r: Dictionary = store.read_with_fallback(path)
	if not r.ok:
		push_warning("[save] perfil ilegível: %s" % r.error)
		return false
	var single: Array[SaveSection] = [_profile]
	return SaveCodec.decode(r.data, single, migrator).ok


func _default_summary() -> Dictionary:
	return {
		"chapter_id": GameState.campaign.chapter_id,
		"location_id": GameState.campaign.location_id,
	}
