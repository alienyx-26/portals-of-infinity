## Uma frequência = um conjunto de 3 faixas de rolo + as combinações possíveis nela.
## Novas frequências são encontradas explorando planetas (pilar da exploração).
class_name NexusFrequencyDef
extends ContentDef

## 3 faixas: cada uma { full_id_do_símbolo: peso_inteiro }.
@export var reels: Array[Dictionary] = [{}, {}, {}]
## IDs completos das combinações válidas nesta frequência.
@export var combos: PackedStringArray = PackedStringArray()
@export var energy_cost: int = 1
@export var name_key: String = ""
@export var lore_key: String = ""
## Marcos do Códice (recompensas FIXAS, sem sorte): ao descobrir N combinações desta
## frequência na campanha, recebe as recompensas uma única vez.
## [{ "required": 11, "rewards": [{ "type": "legendary_charge", "amount": 1 }] }]
@export var codex_milestones: Array[Dictionary] = []


func kind() -> String:
	return "nexus_frequency"


func get_references() -> PackedStringArray:
	var refs: PackedStringArray = PackedStringArray()
	for reel: Dictionary in reels:
		for sid: String in reel.keys():
			if not refs.has(sid):
				refs.append(sid)
	refs.append_array(combos)
	return refs


func validate(catalog: ContentCatalog) -> PackedStringArray:
	var e: PackedStringArray = PackedStringArray()
	if reels.size() != NexusTypes.REEL_COUNT:
		e.append("precisa de %d faixas de rolo" % NexusTypes.REEL_COUNT)
	for i: int in reels.size():
		if (reels[i] as Dictionary).is_empty():
			e.append("faixa %d vazia" % (i + 1))
		for sid: String in reels[i].keys():
			if not (catalog.get_def(sid) is NexusSymbolDef):
				e.append("faixa %d: '%s' não é símbolo" % [i + 1, sid])
			if int(reels[i][sid]) <= 0:
				e.append("faixa %d: peso de '%s' deve ser positivo" % [i + 1, sid])
	var last_priority_by_tier: Dictionary = {}
	for cid: String in combos:
		var c: NexusComboDef = catalog.get_def(cid) as NexusComboDef
		if c == null:
			e.append("'%s' não é combinação" % cid)
			continue
		last_priority_by_tier[c.tier] = maxi(int(last_priority_by_tier.get(c.tier, -999999)), c.priority)
	# Nível maior deve ter prioridade maior (senão um resultado raro poderia ser "engolido").
	var tiers: Array = last_priority_by_tier.keys()
	tiers.sort()
	for cid: String in combos:
		var c: NexusComboDef = catalog.get_def(cid) as NexusComboDef
		if c == null:
			continue
		for t: int in tiers:
			if t < c.tier and int(last_priority_by_tier[t]) >= c.priority:
				e.append("'%s' (nível %s) tem prioridade menor ou igual a uma combinação de nível menor" % [cid, NexusTypes.tier_name(c.tier)])
	if energy_cost < 1:
		e.append("custo de energia deve ser >= 1")
	for m: Dictionary in codex_milestones:
		if int(m.get("required", 0)) < 1 or int(m.get("required", 0)) > combos.size():
			e.append("marco do Códice com 'required' fora do intervalo")
		for r: Dictionary in m.get("rewards", []):
			if not NexusTypes.MILESTONE_REWARD_TYPES.has(str(r.get("type", ""))):
				e.append("marco do Códice com recompensa inválida: '%s'" % str(r.get("type", "")))
	if name_key == "":
		e.append("falta name_key")
	return e
