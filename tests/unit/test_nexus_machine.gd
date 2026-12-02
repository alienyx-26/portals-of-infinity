extends GutTest

const FREQ: String = "base:nexus.freq.primordial"
const RULES_PATH: String = "res://game/config/nexus_rules.tres"

var catalog: ContentCatalog
var rules: NexusRules


func before_all() -> void:
	catalog = ContentCatalog.new()
	ContentLoader.load_into(catalog, "res://game/content")
	rules = load(RULES_PATH)


func _machine(seed_value: int = 1234, energy: int = 100000, crystals: int = 0) -> NexusMachine:
	var st := NexusState.new()
	st.start(seed_value, FREQ)
	var w := Wallet.new()
	w.energy = energy
	w.crystals = crystals
	return NexusMachine.new(catalog, rules, st, w, CampaignState.new(), ProfileData.new())


func _sym(name: String) -> String:
	return "base:nexus.sym." + name


func test_content_is_valid() -> void:
	assert_eq(catalog.validate(), PackedStringArray())
	assert_eq(catalog.list("nexus_symbol").size(), 16)
	assert_eq(catalog.list("nexus_combo").size(), 12)


func test_odds_sum_to_one_and_hit_design_targets() -> void:
	var m := _machine()
	var o: Dictionary = m.odds(FREQ)
	var total: float = 0.0
	for v: float in o.values():
		total += v
	assert_almost_eq(total, 1.0, 1e-9)
	assert_almost_eq(float(o[""]), 0.624, 0.01, "~62% sem combinação")
	assert_almost_eq(NexusOdds.probability_at_least(o, catalog, NexusTypes.Tier.RARE), 0.0223, 0.003)
	assert_almost_eq(float(o["base:nexus.combo.awakening"]), 0.00153, 0.0003, "lendária ~0,15%")


func test_spin_costs_energy_and_fails_cleanly_without_it() -> void:
	var m := _machine(1, 1)
	var r: NexusSpinResult = m.spin(FREQ)
	assert_true(r.ok)
	assert_eq(m.wallet.energy, 0)
	var spins_before: int = m.state.spins
	var r2: NexusSpinResult = m.spin(FREQ)
	assert_false(r2.ok)
	assert_eq(r2.error, "no_energy")
	assert_eq(m.state.spins, spins_before, "giro recusado não altera nada")


func test_locked_frequency_is_rejected() -> void:
	var m := _machine()
	m.state.unlocked_frequencies = PackedStringArray()
	assert_eq(m.spin(FREQ).error, "locked_frequency")


func test_same_seed_gives_same_results() -> void:
	var a := _machine(777)
	var b := _machine(777)
	for i: int in 300:
		var ra: NexusSpinResult = a.spin(FREQ)
		var rb: NexusSpinResult = b.spin(FREQ)
		assert_eq(ra.reels, rb.reels)
		if ra.reels != rb.reels:
			return
	assert_ne(_machine(778).spin(FREQ).reels, _machine(777).spin(FREQ).reels, "seeds diferentes divergem (muito provável)")


func test_never_more_than_nine_spins_without_rare() -> void:
	var m := _machine(42)
	var streak: int = 0
	var worst: int = 0
	var forced_count: int = 0
	for i: int in 5000:
		var r: NexusSpinResult = m.spin(FREQ)
		if r.forced:
			forced_count += 1
		if r.tier >= NexusTypes.Tier.RARE:
			streak = 0
		else:
			streak += 1
			worst = maxi(worst, streak)
	assert_lte(worst, rules.max_spins_without_guarantee() - 1)
	assert_gt(forced_count, 0, "a garantia foi acionada")


func test_lock_keeps_symbol_and_costs_crystal() -> void:
	var m := _machine(5, 100, 3)
	assert_eq(m.spin(FREQ, 0).error, "cannot_lock", "sem giro anterior não há o que travar")
	var first: NexusSpinResult = m.spin(FREQ)
	m.state.resonance = 0
	var crystals_before: int = m.wallet.crystals
	var r: NexusSpinResult = m.spin(FREQ, 1)
	assert_true(r.ok)
	assert_eq(r.reels[1], first.reels[1])
	assert_eq(m.wallet.crystals, crystals_before - rules.lock_cost_crystals + _crystals_from(r))


func test_lock_without_crystals_fails() -> void:
	var m := _machine(5, 100, 0)
	m.spin(FREQ)
	assert_eq(m.spin(FREQ, 0).error, "cannot_lock")


func test_guarantee_refunds_incompatible_lock() -> void:
	var m := _machine(9, 100, 1)
	m.state.last_reels[FREQ] = PackedStringArray([_sym("spark"), _sym("spark"), _sym("spark")])
	m.state.resonance = 95
	var r: NexusSpinResult = m.spin(FREQ, 0)
	assert_true(r.forced)
	assert_true(r.lock_refunded, "Centelha na 1ª posição não combina com nenhuma rara")
	assert_gte(r.tier, NexusTypes.Tier.RARE)


func test_guarantee_respects_compatible_lock() -> void:
	var m := _machine(9, 100, 1)
	m.state.last_reels[FREQ] = PackedStringArray([_sym("gate"), _sym("spark"), _sym("spark")])
	m.state.resonance = 95
	var r: NexusSpinResult = m.spin(FREQ, 0)
	assert_true(r.forced)
	assert_false(r.lock_refunded)
	assert_eq(r.reels[0], _sym("gate"))
	assert_gte(r.tier, NexusTypes.Tier.RARE)
	assert_eq(r.resonance_after, 0, "resultado raro zera a ressonância")


func test_legendary_charge_forces_legendary_once() -> void:
	var m := _machine(3)
	m.state.legendary_charges = 1
	var r: NexusSpinResult = m.spin(FREQ)
	assert_true(r.forced)
	assert_eq(r.forced_reason, "legendary_charge")
	assert_eq(r.combo_id, "base:nexus.combo.awakening")
	assert_eq(m.state.legendary_charges, 0)


func test_modifier_bonus_is_capped() -> void:
	var m := _machine()
	m.modifiers = [NexusModifier.create("test", NexusTypes.Category.ARTIFACT, 3.0)]
	var freq: NexusFrequencyDef = m.frequency(FREQ)
	var w: Dictionary = NexusOdds.effective_weights(freq.reels[0], catalog, m.modifiers, rules.bonus_cap)
	assert_almost_eq(float(w[_sym("compass")]), 6.0 * rules.bonus_cap, 1e-6)
	assert_almost_eq(float(w[_sym("spark")]), 11.0, 1e-6, "outras categorias não mudam")
	var base_relic: float = float(_machine().odds(FREQ)["base:nexus.combo.relic_trace"])
	assert_gt(float(m.odds(FREQ)["base:nexus.combo.relic_trace"]), base_relic, "bônus aumenta a chance")


func test_nexus_never_gives_energy() -> void:
	var m := _machine(11, 3000)
	var last: int = m.wallet.energy
	for i: int in 2000:
		m.spin(FREQ)
		assert_lt(m.wallet.energy, last)
		last = m.wallet.energy


func test_rewards_and_decipher() -> void:
	var m := _machine(13)
	m.state.legendary_charges = 1
	var r: NexusSpinResult = m.spin(FREQ)
	assert_true(m.state.deciphered.has(_sym("crown")))
	assert_true(m.campaign.has_flag("coordinates:base:planet.hidden_01"))
	assert_true(r.first_in_campaign)
	assert_true(r.first_in_codex)
	assert_true(m.profile.codex_entries.has("base:nexus.combo.awakening"))


func test_codex_milestones_grant_fixed_rewards_once() -> void:
	var m := _machine(21)
	var freq: NexusFrequencyDef = m.frequency(FREQ)
	for cid: String in freq.combos:
		if cid != "base:nexus.combo.awakening":
			m.state.discovered_combos.append(cid)
	var r: NexusSpinResult = m.spin(FREQ)
	assert_eq(r.milestones_reached.size(), 3, "marcos de 6, 8 e 11 descobertas")
	assert_true(m.state.deciphered.has(_sym("eye")))
	assert_eq(m.state.legendary_charges, 2, "marcos de 8 e 11 dão 1 carga lendária cada")
	var r2: NexusSpinResult = m.spin(FREQ)
	assert_eq(r2.milestones_reached.size(), 0, "não repete")


func test_state_save_round_trip_keeps_rng() -> void:
	var a := _machine(99)
	for i: int in 25:
		a.spin(FREQ)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(a.state.serialize()))
	var restored := NexusState.new()
	restored.deserialize(saved)
	var w := Wallet.new()
	w.energy = 100000
	var b := NexusMachine.new(catalog, rules, restored, w, CampaignState.new(), ProfileData.new())
	for i: int in 50:
		assert_eq(b.spin(FREQ).reels, a.spin(FREQ).reels, "continua idêntico após salvar/carregar")


func test_validation_rejects_forbidden_content() -> void:
	var c := ContentCatalog.new()
	var m := PackManifest.new()
	m.id = "t"
	c.register_pack(m)
	var bad := NexusComboDef.new()
	bad.id = "bad"
	bad.tier = NexusTypes.Tier.RARE
	bad.pattern = PackedStringArray(["$a", "$a", "any"])
	var rw: Array[Dictionary] = [{"type": "resource", "target": "energy", "amount": 5}, {"type": "purchase", "target": "x", "amount": 1}]
	bad.rewards = rw
	bad.name_key = "X"
	bad.lore_key = "Y"
	c.add_def("t", bad)
	var errors: PackedStringArray = c.validate()
	var text: String = "\n".join(errors)
	assert_string_contains(text, "variáveis")
	assert_string_contains(text, "energia")
	assert_string_contains(text, "purchase")


func _crystals_from(r: NexusSpinResult) -> int:
	var n: int = 0
	for rw: Dictionary in r.rewards:
		if str(rw.type) == "crystal":
			n += int(rw.amount)
	return n
