## Seção de inventário simplificada, só para testes de save (o inventário real vem na Fase 3).
## Versão 2 do formato: itens são { def_id, count } (na v1 eram { id, qty }).
extends SaveSection

var items: Array = []          # [{ "def_id": String, "count": int }]
var quarantined: Array = []
var is_known: Callable = func(_id: String) -> bool: return true


func section_key() -> String:
	return "inventory"


func section_version() -> int:
	return 2


func serialize() -> Dictionary:
	return {"items": items.duplicate(true), "quarantined": quarantined.duplicate(true)}


func deserialize(data: Dictionary) -> void:
	var all_items: Array = []
	for raw: Variant in data.get("items", []):
		var d: Dictionary = raw
		all_items.append({"def_id": str(d.get("def_id", "")), "count": int(d.get("count", 0))})
	# itens que estavam em quarentena voltam se o conteúdo reapareceu
	for raw: Variant in data.get("quarantined", []):
		all_items.append(raw)
	var split: Dictionary = Quarantine.split(all_items, "def_id", is_known)
	items = split.known
	quarantined = split.quarantined


func reset() -> void:
	items = []
	quarantined = []


## Migração v1 -> v2: { id, qty } vira { def_id, count }.
static func migrate_v1_to_v2(data: Dictionary) -> Dictionary:
	var out: Array = []
	for raw: Variant in data.get("items", []):
		var d: Dictionary = raw
		out.append({"def_id": d.get("id", ""), "count": d.get("qty", 0)})
	return {"items": out, "quarantined": []}
