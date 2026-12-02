## Estado da campanha: capítulo atual, local, flags de narrativa, tempo de jogo.
## Primeira seção real de save; os módulos de equipe, inventário etc. chegam nas próximas fases.
class_name CampaignState
extends SaveSection

var chapter_id: String = ""          # ex.: "base:chapter.01"
var location_id: String = ""         # ex.: "base:planet.velarion"
var flags: Dictionary = {}           # "base:ch01_portal_opened" -> true / int / String
var playtime_seconds: int = 0


func section_key() -> String:
	return "campaign"


func section_version() -> int:
	return 1


func serialize() -> Dictionary:
	return {
		"chapter_id": chapter_id,
		"location_id": location_id,
		"flags": flags.duplicate(true),
		"playtime_seconds": playtime_seconds,
	}


func deserialize(data: Dictionary) -> void:
	chapter_id = str(data.get("chapter_id", ""))
	location_id = str(data.get("location_id", ""))
	flags = (data.get("flags", {}) as Dictionary).duplicate(true)
	playtime_seconds = int(data.get("playtime_seconds", 0))


func reset() -> void:
	chapter_id = ""
	location_id = ""
	flags = {}
	playtime_seconds = 0


func set_flag(flag_id: String, value: Variant = true) -> void:
	flags[flag_id] = value


func has_flag(flag_id: String) -> bool:
	return flags.has(flag_id) and flags[flag_id] != false
