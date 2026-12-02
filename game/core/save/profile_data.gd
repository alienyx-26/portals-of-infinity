## Perfil do jogador: vale para todas as campanhas (docs/06, seção 2).
## Conquistas e Códice do NEXUS ficam aqui para não se perderem ao começar campanha nova.
class_name ProfileData
extends SaveSection

var achievements: Dictionary = {}       # achievement_id -> unlocked_at (ISO 8601)
var codex_entries: Dictionary = {}      # full_id da combinação -> discovered_at
var seen_packs: PackedStringArray = PackedStringArray()


func section_key() -> String:
	return "profile"


func section_version() -> int:
	return 1


func serialize() -> Dictionary:
	return {
		"achievements": achievements.duplicate(),
		"codex_entries": codex_entries.duplicate(),
		"seen_packs": Array(seen_packs),
	}


func deserialize(data: Dictionary) -> void:
	achievements = (data.get("achievements", {}) as Dictionary).duplicate()
	codex_entries = (data.get("codex_entries", {}) as Dictionary).duplicate()
	seen_packs = PackedStringArray(data.get("seen_packs", []))


func reset() -> void:
	achievements = {}
	codex_entries = {}
	seen_packs = PackedStringArray()


func unlock_achievement(achievement_id: String) -> bool:
	if achievements.has(achievement_id):
		return false
	achievements[achievement_id] = Time.get_datetime_string_from_system(true)
	return true


func discover_codex_entry(full_id: String) -> bool:
	if codex_entries.has(full_id):
		return false
	codex_entries[full_id] = Time.get_datetime_string_from_system(true)
	return true
