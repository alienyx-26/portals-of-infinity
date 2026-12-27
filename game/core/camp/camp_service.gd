## Regras da Vigília: o que falta, construir, desbloqueios. Lógica pura, sem nós (testada).
## Construir é imediato quando há material: sem cronômetros e sem pular espera (docs/15, regra 1).
class_name CampService
extends RefCounted

const SANCTUM := "base:camp.sanctum"
const HEARTH := "base:camp.hearth"
const FORGE := "base:camp.forge"
const SCRIPTORIUM := "base:camp.scriptorium"
const SPIRE := "base:camp.spire"


## Quanto do material o jogador tem.
static func owned(wallet: Wallet, key: String) -> int:
	if key == "crystal":
		return wallet.crystals
	if key == "relic_fragment":
		return wallet.get_resource("item:relic_fragment")
	return wallet.get_resource(key)


## Material que falta para o próximo nível: { "alloy": 3 }. Vazio = dá para pagar.
static func missing(def: CampBuildingDef, state: CampState, wallet: Wallet) -> Dictionary:
	var lv: Dictionary = def.next_level_data(state.level_of(def.full_id()))
	var out: Dictionary = {}
	for k: String in (lv.get("cost", {}) as Dictionary).keys():
		var need: int = int(lv.cost[k]) - owned(wallet, k)
		if need > 0:
			out[k] = need
	return out


## Requisitos de outras construções ainda não cumpridos: { "base:camp.sanctum": 1 }.
static func unmet_requirements(def: CampBuildingDef, state: CampState) -> Dictionary:
	var lv: Dictionary = def.next_level_data(state.level_of(def.full_id()))
	var out: Dictionary = {}
	for req: String in (lv.get("requires", {}) as Dictionary).keys():
		if state.level_of(req) < int(lv.requires[req]):
			out[req] = int(lv.requires[req])
	return out


static func is_maxed(def: CampBuildingDef, state: CampState) -> bool:
	return state.level_of(def.full_id()) >= def.max_level()


static func can_build(def: CampBuildingDef, state: CampState, wallet: Wallet) -> bool:
	return not is_maxed(def, state) and missing(def, state, wallet).is_empty() and unmet_requirements(def, state).is_empty()


## Constrói o próximo nível. Retorna { ok, level, effect_key } ou { ok=false, reason }.
static func build(def: CampBuildingDef, state: CampState, wallet: Wallet) -> Dictionary:
	if is_maxed(def, state):
		return {"ok": false, "reason": "maxed"}
	if not unmet_requirements(def, state).is_empty():
		return {"ok": false, "reason": "requires"}
	if not missing(def, state, wallet).is_empty():
		return {"ok": false, "reason": "cost"}
	var lv: Dictionary = def.next_level_data(state.level_of(def.full_id()))
	for k: String in (lv.get("cost", {}) as Dictionary).keys():
		var n: int = int(lv.cost[k])
		if k == "crystal":
			wallet.crystals -= n
		elif k == "relic_fragment":
			wallet.add_resource("item:relic_fragment", -n)
		else:
			wallet.add_resource(k, -n)
	var new_level: int = state.level_of(def.full_id()) + 1
	state.levels[def.full_id()] = new_level
	return {"ok": true, "level": new_level, "effect_key": str(lv.get("effect_key", ""))}


# --- Efeitos que outros sistemas consultam -------------------------------------------------

## Santuário nível 1+: o NEXUS reage com falas.
static func nexus_speaks(state: CampState) -> bool:
	return state.level_of(SANCTUM) >= 1


## Santuário nível 2+: o Códice mostra a silhueta das combinações ainda não descobertas.
static func codex_shows_silhouettes(state: CampState) -> bool:
	return state.level_of(SANCTUM) >= 2


## Fogueira: vagas da tripulação (o recrutamento chega na Fase 3).
static func crew_capacity(state: CampState) -> int:
	return [1, 2, 4, 6][clampi(state.level_of(HEARTH), 0, 3)]


## Scriptorium nível 1+: os diários encontrados podem ser lidos.
static func can_read_diaries(state: CampState) -> bool:
	return state.level_of(SCRIPTORIUM) >= 1
