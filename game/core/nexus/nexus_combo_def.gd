## Uma combinação de 3 posições. Cada posição é:
##   "any"            — qualquer símbolo
##   "sym:<full_id>"  — símbolo exato (ex.: "sym:base:nexus.sym.eye")
##   "cat:<categoria>" — qualquer símbolo da categoria (ex.: "cat:portal")
##   "$a", "$b"…      — variável: posições com a mesma variável precisam ter a MESMA categoria
##                      (ex.: ["$a","$a","any"] = dois primeiros da mesma categoria — "Eco")
## Combinações Raras ou melhores não podem usar variáveis (a garantia monta símbolos posição a posição).
class_name NexusComboDef
extends ContentDef

@export var pattern: PackedStringArray = PackedStringArray(["any", "any", "any"])
## Maior prioridade vence quando mais de uma combinação casa.
@export var priority: int = 0
@export var tier: NexusTypes.Tier = NexusTypes.Tier.COMMON
## [{ "type": "resource", "target": "scrap", "amount": 2 }, ...] — tipos em NexusTypes.REWARD_TYPES
@export var rewards: Array[Dictionary] = []
@export var name_key: String = ""
@export var lore_key: String = ""
## Pista mostrada no Códice antes da descoberta (usada nas lendárias).
@export var hint_key: String = ""


func kind() -> String:
	return "nexus_combo"


func get_references() -> PackedStringArray:
	var refs: PackedStringArray = PackedStringArray()
	for p: String in pattern:
		if p.begins_with("sym:"):
			refs.append(p.substr(4))
	for r: Dictionary in rewards:
		if str(r.get("type", "")) == "decipher":
			refs.append(str(r.get("target", "")))
	return refs


## Confere se os 3 símbolos casam com o padrão.
func matches(symbols: Array[NexusSymbolDef]) -> bool:
	if symbols.size() != pattern.size():
		return false
	var vars: Dictionary = {}
	for i: int in pattern.size():
		var p: String = pattern[i]
		if p.begins_with("$"):
			var cat: int = symbols[i].category
			if vars.has(p) and int(vars[p]) != cat:
				return false
			vars[p] = cat
		elif not matches_position(i, symbols[i]):
			return false
	return true


func uses_variables() -> bool:
	for p: String in pattern:
		if p.begins_with("$"):
			return true
	return false


func matches_position(i: int, s: NexusSymbolDef) -> bool:
	var p: String = pattern[i]
	if p == "any" or p.begins_with("$"):
		return true   # variáveis são conferidas em matches()
	if p.begins_with("sym:"):
		return s.full_id() == p.substr(4)
	if p.begins_with("cat:"):
		return NexusTypes.CATEGORY_NAMES[s.category] == p.substr(4)
	return false


func validate(catalog: ContentCatalog) -> PackedStringArray:
	var e: PackedStringArray = PackedStringArray()
	if pattern.size() != NexusTypes.REEL_COUNT:
		e.append("padrão precisa ter %d posições" % NexusTypes.REEL_COUNT)
	for p: String in pattern:
		var ok: bool = p == "any" or p.begins_with("$") or p.begins_with("sym:") \
			or (p.begins_with("cat:") and NexusTypes.category_from_name(p.substr(4)) >= 0)
		if not ok:
			e.append("posição inválida no padrão: '%s'" % p)
		if p.begins_with("sym:") and not (catalog.get_def(p.substr(4)) is NexusSymbolDef):
			e.append("'%s' não é um símbolo do NEXUS" % p)
	if tier >= NexusTypes.Tier.RARE and uses_variables():
		e.append("combinações Raras ou melhores não podem usar variáveis ($)")
	if rewards.is_empty():
		e.append("combinação sem recompensa")
	for r: Dictionary in rewards:
		var t: String = str(r.get("type", ""))
		if not NexusTypes.REWARD_TYPES.has(t):
			e.append("tipo de recompensa proibido ou desconhecido: '%s'" % t)
		if t == "resource" and str(r.get("target", "")) == "energy":
			e.append("o NEXUS não pode dar energia (docs/04, regra 1)")
		if int(r.get("amount", 1)) <= 0:
			e.append("quantidade de recompensa deve ser positiva")
	if name_key == "" or lore_key == "":
		e.append("falta name_key ou lore_key")
	return e
