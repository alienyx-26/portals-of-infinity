## Probabilidades EXATAS de um giro natural (sem garantia), calculadas enumerando todas
## as combinações das 3 faixas. Alimenta o painel "Leituras do NEXUS" (docs/04, regra 5).
class_name NexusOdds
extends RefCounted


## Pesos efetivos de uma faixa, aplicando modificadores com teto.
static func effective_weights(reel: Dictionary, catalog: ContentCatalog, modifiers: Array[NexusModifier], bonus_cap: float) -> Dictionary:
	var mult_by_cat: Dictionary = {}
	for m: NexusModifier in modifiers:
		if m.category >= 0:
			mult_by_cat[m.category] = float(mult_by_cat.get(m.category, 1.0)) * m.multiplier
	var out: Dictionary = {}
	for sid: String in reel.keys():
		var sym: NexusSymbolDef = catalog.get_def(sid) as NexusSymbolDef
		if sym == null:
			continue
		var mult: float = clampf(float(mult_by_cat.get(sym.category, 1.0)), 0.0, bonus_cap)
		out[sid] = float(reel[sid]) * mult
	return out


## Retorna { combo_full_id: probabilidade, "": probabilidade_de_nada } (soma = 1).
static func compute(freq: NexusFrequencyDef, catalog: ContentCatalog, modifiers: Array[NexusModifier] = [], bonus_cap: float = 1.5) -> Dictionary:
	var combos: Array[NexusComboDef] = sorted_combos(freq, catalog)
	var reels: Array[Dictionary] = []
	var totals: Array[float] = []
	for r: Dictionary in freq.reels:
		var w: Dictionary = effective_weights(r, catalog, modifiers, bonus_cap)
		reels.append(w)
		var t: float = 0.0
		for v: float in w.values():
			t += v
		totals.append(t)
	var result: Dictionary = {"": 0.0}
	for c: NexusComboDef in combos:
		result[c.full_id()] = 0.0
	var syms: Array[NexusSymbolDef] = [null, null, null]
	for a: String in reels[0].keys():
		syms[0] = catalog.get_def(a)
		var pa: float = reels[0][a] / totals[0]
		for b: String in reels[1].keys():
			syms[1] = catalog.get_def(b)
			var pb: float = pa * reels[1][b] / totals[1]
			for c3: String in reels[2].keys():
				syms[2] = catalog.get_def(c3)
				var p: float = pb * reels[2][c3] / totals[2]
				var hit: NexusComboDef = evaluate(combos, syms)
				var key: String = hit.full_id() if hit != null else ""
				result[key] = float(result[key]) + p
	return result


## Combinações da frequência em ordem de prioridade (maior primeiro).
static func sorted_combos(freq: NexusFrequencyDef, catalog: ContentCatalog) -> Array[NexusComboDef]:
	var out: Array[NexusComboDef] = []
	for cid: String in freq.combos:
		var c: NexusComboDef = catalog.get_def(cid) as NexusComboDef
		if c != null:
			out.append(c)
	out.sort_custom(func(x: NexusComboDef, y: NexusComboDef) -> bool:
		return x.priority > y.priority if x.priority != y.priority else x.full_id() < y.full_id())
	return out


static func evaluate(sorted: Array[NexusComboDef], syms: Array[NexusSymbolDef]) -> NexusComboDef:
	for c: NexusComboDef in sorted:
		if c.matches(syms):
			return c
	return null


## Probabilidade natural de sair nível >= tier.
static func probability_at_least(odds: Dictionary, catalog: ContentCatalog, tier: int) -> float:
	var total: float = 0.0
	for cid: String in odds.keys():
		if cid == "":
			continue
		var c: NexusComboDef = catalog.get_def(cid) as NexusComboDef
		if c != null and c.tier >= tier:
			total += float(odds[cid])
	return total
