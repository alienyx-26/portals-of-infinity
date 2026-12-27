## Estado da Vigília na campanha (seção de save "camp").
class_name CampState
extends SaveSection

var levels: Dictionary = {}                                  # "base:camp.forge" -> 2
var collected: PackedStringArray = PackedStringArray()       # coletáveis do mapa já pegos (não voltam)
var diaries_found: PackedStringArray = PackedStringArray()   # páginas de diário encontradas


func section_key() -> String:
	return "camp"


func serialize() -> Dictionary:
	return {"levels": levels.duplicate(), "collected": Array(collected), "diaries_found": Array(diaries_found)}


func deserialize(data: Dictionary) -> void:
	levels = {}
	var raw: Dictionary = data.get("levels", {})
	for k: String in raw.keys():
		levels[k] = int(raw[k])
	collected = PackedStringArray(data.get("collected", []))
	diaries_found = PackedStringArray(data.get("diaries_found", []))


func reset() -> void:
	levels = {}
	collected = PackedStringArray()
	diaries_found = PackedStringArray()


func level_of(building_id: String) -> int:
	return int(levels.get(building_id, 0))
