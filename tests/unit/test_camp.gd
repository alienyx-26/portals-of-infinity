extends GutTest
## Vigília: custos, construção, requisitos, efeitos, save e conteúdo (docs/15).

var state: CampState
var wallet: Wallet


func before_each() -> void:
	state = CampState.new()
	wallet = Wallet.new()


func _def(id: String) -> CampBuildingDef:
	return ContentRegistry.get_def(id) as CampBuildingDef


func test_five_buildings_with_three_levels_and_unique_slots() -> void:
	var defs: Array[ContentDef] = ContentRegistry.list("camp_building")
	assert_eq(defs.size(), 5, "5 construções no lançamento")
	var used: Array[int] = []
	for d: ContentDef in defs:
		var b: CampBuildingDef = d as CampBuildingDef
		assert_eq(b.max_level(), 3, "%s tem 3 níveis" % b.full_id())
		assert_false(used.has(b.slot), "lugar %d único" % b.slot)
		used.append(b.slot)
		assert_eq(b.validate(ContentRegistry.catalog).size(), 0, "%s válido" % b.full_id())


func test_missing_and_build_deducts_exact_cost() -> void:
	var hearth: CampBuildingDef = _def(CampService.HEARTH)
	assert_eq(CampService.missing(hearth, state, wallet), {"scrap": 6})
	assert_false(CampService.build(hearth, state, wallet).ok, "sem material não constrói")
	wallet.add_resource("scrap", 7)
	var r: Dictionary = CampService.build(hearth, state, wallet)
	assert_true(r.ok)
	assert_eq(r.level, 1)
	assert_eq(wallet.get_resource("scrap"), 1, "gastou exatamente 6")
	assert_eq(state.level_of(CampService.HEARTH), 1)


func test_crystals_and_relics_come_from_the_right_place() -> void:
	var spire: CampBuildingDef = _def(CampService.SPIRE)
	state.levels[CampService.SANCTUM] = 1
	wallet.add_resource("alloy", 6)
	wallet.crystals = 2
	assert_true(CampService.build(spire, state, wallet).ok)
	assert_eq(wallet.crystals, 0, "cristais saem de Wallet.crystals")
	state.levels[CampService.SANCTUM] = 1
	var sanctum: CampBuildingDef = _def(CampService.SANCTUM)
	state.levels[CampService.SANCTUM] = 1
	wallet.add_resource("alloy", 8)
	wallet.add_resource("item:relic_fragment", 1)
	assert_true(CampService.build(sanctum, state, wallet).ok)
	assert_eq(wallet.get_resource("item:relic_fragment"), 0, "fragmentos saem de item:relic_fragment")


func test_requirements_block_until_met() -> void:
	var spire: CampBuildingDef = _def(CampService.SPIRE)
	wallet.add_resource("alloy", 50)
	wallet.crystals = 20
	assert_eq(CampService.unmet_requirements(spire, state), {CampService.SANCTUM: 1})
	assert_false(CampService.can_build(spire, state, wallet))
	assert_eq(CampService.build(spire, state, wallet).reason, "requires")
	state.levels[CampService.SANCTUM] = 1
	assert_true(CampService.can_build(spire, state, wallet))


func test_max_level_stops() -> void:
	var hearth: CampBuildingDef = _def(CampService.HEARTH)
	state.levels[CampService.HEARTH] = 3
	assert_true(CampService.is_maxed(hearth, state))
	assert_eq(CampService.build(hearth, state, wallet).reason, "maxed")


func test_effects_follow_levels() -> void:
	assert_false(CampService.nexus_speaks(state))
	assert_eq(CampService.crew_capacity(state), 1)
	assert_false(CampService.can_read_diaries(state))
	state.levels[CampService.SANCTUM] = 2
	state.levels[CampService.HEARTH] = 3
	state.levels[CampService.SCRIPTORIUM] = 1
	assert_true(CampService.nexus_speaks(state))
	assert_true(CampService.codex_shows_silhouettes(state))
	assert_eq(CampService.crew_capacity(state), 6)
	assert_true(CampService.can_read_diaries(state))


func test_save_roundtrip() -> void:
	state.levels[CampService.FORGE] = 2
	state.collected.append("plateau.bio1")
	state.diaries_found.append("DIARY_1897_1")
	var data: Dictionary = JSON.parse_string(JSON.stringify(state.serialize()))
	var back := CampState.new()
	back.deserialize(data)
	assert_eq(back.level_of(CampService.FORGE), 2, "nível volta como int")
	assert_typeof(back.levels[CampService.FORGE], TYPE_INT)
	assert_true(back.collected.has("plateau.bio1"))
	assert_true(back.diaries_found.has("DIARY_1897_1"))


func test_every_level_text_is_translated() -> void:
	for d: ContentDef in ContentRegistry.list("camp_building"):
		var b: CampBuildingDef = d as CampBuildingDef
		for key: String in [b.name_key, b.desc_key]:
			assert_ne(tr(key), key, "%s traduzido" % key)
		for lv: Dictionary in b.levels:
			assert_ne(tr(str(lv.effect_key)), str(lv.effect_key), "%s traduzido" % lv.effect_key)
