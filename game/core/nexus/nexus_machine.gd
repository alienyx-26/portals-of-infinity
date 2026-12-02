## Regras do NEXUS: um giro completo (docs/12, seção 2). Classe pura, sem telas.
class_name NexusMachine
extends RefCounted

const FORCE_ATTEMPTS: int = 24

var catalog: ContentCatalog
var rules: NexusRules
var state: NexusState
var wallet: Wallet
var campaign: CampaignState
var profile: ProfileData
var modifiers: Array[NexusModifier] = []

var _odds_cache: Dictionary = {}


func _init(p_catalog: ContentCatalog, p_rules: NexusRules, p_state: NexusState, p_wallet: Wallet,
		p_campaign: CampaignState, p_profile: ProfileData) -> void:
	catalog = p_catalog
	rules = p_rules
	state = p_state
	wallet = p_wallet
	campaign = p_campaign
	profile = p_profile


func frequency(freq_id: String) -> NexusFrequencyDef:
	return catalog.get_def(freq_id) as NexusFrequencyDef


## Probabilidades exatas da frequência com os modificadores atuais (com cache).
func odds(freq_id: String) -> Dictionary:
	var key: String = freq_id + "|" + _modifier_signature()
	if not _odds_cache.has(key):
		_odds_cache[key] = NexusOdds.compute(frequency(freq_id), catalog, modifiers, rules.bonus_cap)
	return _odds_cache[key]


func can_lock(freq_id: String) -> bool:
	return rules.max_locks_per_spin > 0 and state.last_reels.has(freq_id) \
		and wallet.crystals >= rules.lock_cost_crystals


## Próximo giro será garantido? Retorna "", "resonance" ou "legendary_charge".
func next_forced_reason() -> String:
	if state.legendary_charges > 0:
		return "legendary_charge"
	if state.resonance + rules.min_gain() >= rules.resonance_capacity:
		return "resonance"
	return ""


func spin(freq_id: String, lock_index: int = -1) -> NexusSpinResult:
	var freq: NexusFrequencyDef = frequency(freq_id)
	if freq == null:
		return NexusSpinResult.failure("unknown_frequency", freq_id)
	if not state.unlocked_frequencies.has(freq_id):
		return NexusSpinResult.failure("locked_frequency", freq_id)
	if wallet.energy < freq.energy_cost:
		return NexusSpinResult.failure("no_energy", freq_id)
	if lock_index >= 0 and (lock_index >= NexusTypes.REEL_COUNT or not can_lock(freq_id)):
		return NexusSpinResult.failure("cannot_lock", freq_id)

	var r := NexusSpinResult.new()
	r.ok = true
	r.frequency_id = freq_id
	r.lock_index = lock_index
	r.resonance_before = state.resonance

	wallet.energy -= freq.energy_cost
	if lock_index >= 0:
		wallet.crystals -= rules.lock_cost_crystals

	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.rng_seed)
	rng.state = int(state.rng_state)

	var weights: Array[Dictionary] = []
	for reel: Dictionary in freq.reels:
		weights.append(NexusOdds.effective_weights(reel, catalog, modifiers, rules.bonus_cap))
	var previous: PackedStringArray = state.last_reels.get(freq_id, PackedStringArray())

	var reason: String = next_forced_reason()
	var reels: PackedStringArray = PackedStringArray()
	if reason != "":
		var min_tier: int = NexusTypes.Tier.LEGENDARY if reason == "legendary_charge" else rules.guaranteed_tier
		var forced: Dictionary = _forced_reels(freq, weights, previous, lock_index, min_tier, rng)
		if forced.ok:
			reels = forced.reels
			r.forced = true
			r.forced_reason = reason
			if forced.lock_released:
				r.lock_refunded = true
				r.lock_index = -1
				wallet.crystals += rules.lock_cost_crystals
			if reason == "legendary_charge":
				state.legendary_charges -= 1
	if reels.is_empty():
		for i: int in NexusTypes.REEL_COUNT:
			if i == r.lock_index:
				reels.append(previous[i])
			else:
				reels.append(_weighted_pick(weights[i], rng))
	r.reels = reels

	var combo: NexusComboDef = NexusOdds.evaluate(NexusOdds.sorted_combos(freq, catalog), _symbols(reels))
	if combo != null:
		r.combo_id = combo.full_id()
		r.tier = combo.tier
		for reward: Dictionary in combo.rewards:
			NexusRewardApplier.apply(reward, wallet, campaign, state)
			r.rewards.append(reward.duplicate())
		if not state.discovered_combos.has(r.combo_id):
			state.discovered_combos.append(r.combo_id)
			r.first_in_campaign = true
		if profile != null:
			r.first_in_codex = profile.discover_codex_entry(r.combo_id)

	# Ressonância: Raro ou melhor zera; resultado fraco enche mais.
	if r.tier >= NexusTypes.Tier.RARE:
		state.resonance = 0
	else:
		var gain: int = rules.gain_no_combo
		if r.tier == NexusTypes.Tier.COMMON:
			gain = rules.gain_common
		elif r.tier == NexusTypes.Tier.UNCOMMON:
			gain = rules.gain_uncommon
		state.resonance = mini(state.resonance + gain, rules.resonance_capacity)
	r.resonance_after = state.resonance

	_check_milestones(freq, r)
	state.last_reels[freq_id] = reels
	state.spins += 1
	state.rng_state = str(rng.state)
	return r


## Quantas combinações desta frequência já foram descobertas na campanha.
func discovered_count(freq: NexusFrequencyDef) -> int:
	var n: int = 0
	for cid: String in freq.combos:
		if state.discovered_combos.has(cid):
			n += 1
	return n


func _check_milestones(freq: NexusFrequencyDef, r: NexusSpinResult) -> void:
	var count: int = discovered_count(freq)
	for m: Dictionary in freq.codex_milestones:
		var required: int = int(m.get("required", 0))
		var key: String = "%s#%d" % [freq.full_id(), required]
		if count >= required and not state.claimed_milestones.has(key):
			state.claimed_milestones.append(key)
			for reward: Dictionary in m.get("rewards", []):
				NexusRewardApplier.apply(reward, wallet, campaign, state)
			r.milestones_reached.append(m.duplicate(true))


## Monta 3 símbolos que garantem nível >= min_tier, respeitando a trava se possível.
## Escolhe a combinação-alvo com peso pela probabilidade natural (lendária continua mais rara),
## favorecendo as ainda não descobertas (rules.undiscovered_bias).
func _forced_reels(freq: NexusFrequencyDef, weights: Array[Dictionary], previous: PackedStringArray,
		lock_index: int, min_tier: int, rng: RandomNumberGenerator) -> Dictionary:
	var natural: Dictionary = odds(freq.full_id())
	var sorted: Array[NexusComboDef] = NexusOdds.sorted_combos(freq, catalog)
	var candidates: Array[NexusComboDef] = []
	for c: NexusComboDef in sorted:
		if c.tier >= min_tier:
			candidates.append(c)
	if candidates.is_empty():
		return {"ok": false}

	var lock_released: bool = false
	if lock_index >= 0:
		var locked_sym: NexusSymbolDef = catalog.get_def(previous[lock_index]) as NexusSymbolDef
		var compatible: Array[NexusComboDef] = candidates.filter(func(c: NexusComboDef) -> bool:
			return c.matches_position(lock_index, locked_sym))
		if compatible.is_empty():
			lock_released = true
			lock_index = -1
		else:
			candidates = compatible

	for _attempt: int in FORCE_ATTEMPTS:
		var target: NexusComboDef = _pick_combo(candidates, natural, rng)
		var reels: PackedStringArray = PackedStringArray()
		var feasible: bool = true
		for i: int in NexusTypes.REEL_COUNT:
			if i == lock_index:
				reels.append(previous[i])
				continue
			var options: Dictionary = {}
			for sid: String in weights[i].keys():
				if target.matches_position(i, catalog.get_def(sid) as NexusSymbolDef):
					options[sid] = weights[i][sid]
			if options.is_empty():
				feasible = false
				break
			reels.append(_weighted_pick(options, rng))
		if not feasible:
			continue
		var hit: NexusComboDef = NexusOdds.evaluate(sorted, _symbols(reels))
		if hit != null and hit.tier >= min_tier:
			return {"ok": true, "reels": reels, "lock_released": lock_released}
	return {"ok": false}


func _pick_combo(candidates: Array[NexusComboDef], natural: Dictionary, rng: RandomNumberGenerator) -> NexusComboDef:
	var w: Dictionary = {}
	var total: float = 0.0
	for c: NexusComboDef in candidates:
		var p: float = float(natural.get(c.full_id(), 0.0))
		if c.tier < NexusTypes.Tier.LEGENDARY and not state.discovered_combos.has(c.full_id()):
			p *= rules.undiscovered_bias
		w[c.full_id()] = p
		total += p
	if total <= 0.0:
		return candidates[rng.randi_range(0, candidates.size() - 1)]
	var pick: String = _weighted_pick(w, rng)
	return catalog.get_def(pick) as NexusComboDef


func _weighted_pick(weights: Dictionary, rng: RandomNumberGenerator) -> String:
	var keys: Array = weights.keys()
	keys.sort()   # ordem estável = determinismo
	var total: float = 0.0
	for k: String in keys:
		total += float(weights[k])
	var roll: float = rng.randf() * total
	for k: String in keys:
		roll -= float(weights[k])
		if roll < 0.0:
			return k
	return keys[keys.size() - 1]


func _symbols(ids: PackedStringArray) -> Array[NexusSymbolDef]:
	var out: Array[NexusSymbolDef] = []
	for sid: String in ids:
		out.append(catalog.get_def(sid) as NexusSymbolDef)
	return out


func _modifier_signature() -> String:
	var parts: PackedStringArray = PackedStringArray()
	for m: NexusModifier in modifiers:
		parts.append("%d:%.3f" % [m.category, m.multiplier])
	return ",".join(parts)
