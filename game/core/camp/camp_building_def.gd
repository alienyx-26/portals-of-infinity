## Uma construção da Vigília (docs/15-base-proposta.md). Lugar fixo no acampamento, 3 níveis.
## Cada nível: { "cost": { "scrap": 6, "alloy": 2, "biosample": 1, "relic_fragment": 1, "crystal": 2 },
##               "effect_key": "CAMP_HEARTH_L1",
##               "requires": { "base:camp.sanctum": 1 } }   # opcional: nível mínimo de outra construção
class_name CampBuildingDef
extends ContentDef

## Materiais aceitos nos custos. "crystal" sai de Wallet.crystals; os outros de Wallet.resources.
const COST_KEYS: PackedStringArray = ["scrap", "alloy", "biosample", "relic_fragment", "crystal"]

@export var name_key: String = ""
@export var desc_key: String = ""
## Posição fixa no acampamento (0 = mais perto do portal). Cada construção tem a sua.
@export var slot: int = 0
@export var levels: Array[Dictionary] = []


func kind() -> String:
	return "camp_building"


func max_level() -> int:
	return levels.size()


## Dados do nível que será construído a partir de `current_level` (0 = ainda não construído).
func next_level_data(current_level: int) -> Dictionary:
	if current_level < 0 or current_level >= levels.size():
		return {}
	return levels[current_level]


func get_references() -> PackedStringArray:
	var refs: PackedStringArray = PackedStringArray()
	for lv: Dictionary in levels:
		for req: String in (lv.get("requires", {}) as Dictionary).keys():
			refs.append(req)
	return refs


func validate(_catalog: ContentCatalog) -> PackedStringArray:
	var errs: PackedStringArray = PackedStringArray()
	if name_key == "":
		errs.append("%s: name_key vazio" % full_id())
	if levels.is_empty():
		errs.append("%s: sem níveis" % full_id())
	for i: int in levels.size():
		var lv: Dictionary = levels[i]
		var cost: Dictionary = lv.get("cost", {})
		if cost.is_empty():
			errs.append("%s: nível %d sem custo" % [full_id(), i + 1])
		for k: String in cost.keys():
			if not COST_KEYS.has(k):
				errs.append("%s: nível %d usa material desconhecido '%s'" % [full_id(), i + 1, k])
			elif int(cost[k]) <= 0:
				errs.append("%s: nível %d tem custo não positivo em '%s'" % [full_id(), i + 1, k])
		if str(lv.get("effect_key", "")) == "":
			errs.append("%s: nível %d sem effect_key" % [full_id(), i + 1])
	return errs
