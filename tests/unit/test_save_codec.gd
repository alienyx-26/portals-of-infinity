extends GutTest

const FakeInventory = preload("res://tests/unit/helpers/fake_inventory_section.gd")
const FIXTURE_V1: String = "res://tests/fixtures/saves/format1_inventory_v1.json"

var _campaign: CampaignState
var _inventory
var _migrator: SaveMigrator


func before_each() -> void:
	_campaign = CampaignState.new()
	_inventory = FakeInventory.new()
	_migrator = SaveMigrator.new()
	_migrator.register("inventory", 1, FakeInventory.migrate_v1_to_v2)


func _sections() -> Array[SaveSection]:
	var s: Array[SaveSection] = [_campaign, _inventory]
	return s


## Simula o caminho real: documento -> texto JSON -> documento (inteiros viram float).
func _through_json(doc: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(SaveStore.with_checksum(doc)))


func test_round_trip_all_sections() -> void:
	_campaign.chapter_id = "base:chapter.01"
	_campaign.set_flag("base:ch01_portal_opened")
	_campaign.playtime_seconds = 3600
	_inventory.items = [{"def_id": "base:item.crystal", "count": 7}]
	var doc: Dictionary = _through_json(SaveCodec.encode(_sections(), {"game_version": "0.1.0"}))

	var c2 := CampaignState.new()
	var i2 = FakeInventory.new()
	var target: Array[SaveSection] = [c2, i2]
	var r: Dictionary = SaveCodec.decode(doc, target, _migrator)
	assert_true(r.ok, r.error)
	assert_eq(c2.serialize(), _campaign.serialize())
	assert_eq(i2.items, _inventory.items)
	assert_typeof(i2.items[0].count, TYPE_INT, "tipos convertidos explicitamente")


func test_frozen_v1_fixture_migrates_to_current() -> void:
	var r: Dictionary = SaveStore.new().read_one(ProjectSettings.globalize_path(FIXTURE_V1))
	assert_true(r.ok, "fixture com checksum válido: %s" % r.error)
	var d: Dictionary = SaveCodec.decode(r.data, _sections(), _migrator)
	assert_true(d.ok, d.error)
	assert_eq(_campaign.chapter_id, "base:chapter.01")
	assert_true(_campaign.has_flag("base:ch01_intro_seen"))
	assert_eq(_inventory.items.size(), 2)
	assert_eq(_inventory.items[0], {"def_id": "base:item.crystal", "count": 3})


func test_missing_migration_fails_without_touching_state() -> void:
	_campaign.chapter_id = "base:chapter.09"
	var r: Dictionary = SaveStore.new().read_one(ProjectSettings.globalize_path(FIXTURE_V1))
	var no_migrations := SaveMigrator.new()
	var d: Dictionary = SaveCodec.decode(r.data, _sections(), no_migrations)
	assert_false(d.ok)
	assert_string_contains(d.error, "Falta migração")
	assert_eq(_campaign.chapter_id, "base:chapter.09", "nenhuma seção alterada após falha")


func test_save_from_newer_game_is_rejected() -> void:
	var doc: Dictionary = SaveCodec.encode(_sections(), {})
	doc.sections.inventory.section_version = 99
	var d: Dictionary = SaveCodec.decode(doc, _sections(), _migrator)
	assert_false(d.ok)
	assert_string_contains(d.error, "mais nova")


func test_missing_content_goes_to_quarantine_and_comes_back() -> void:
	_inventory.items = [
		{"def_id": "base:item.crystal", "count": 2},
		{"def_id": "exp1:item.relic", "count": 1},
	]
	var doc: Dictionary = _through_json(SaveCodec.encode(_sections(), {}))

	# Expansão desinstalada: itens exp1 não existem
	var without_exp := FakeInventory.new()
	without_exp.is_known = func(id: String) -> bool: return id.begins_with("base:")
	var t1: Array[SaveSection] = [CampaignState.new(), without_exp]
	assert_true(SaveCodec.decode(doc, t1, _migrator).ok)
	assert_eq(without_exp.items.size(), 1)
	assert_eq(without_exp.quarantined.size(), 1, "item da expansão preservado, não apagado")

	# Salva sem a expansão e reinstala: o item volta
	var doc2: Dictionary = _through_json(SaveCodec.encode(t1, {}))
	var with_exp := FakeInventory.new()
	var t2: Array[SaveSection] = [CampaignState.new(), with_exp]
	assert_true(SaveCodec.decode(doc2, t2, _migrator).ok)
	assert_eq(with_exp.items.size(), 2)
	assert_eq(with_exp.quarantined.size(), 0)


func test_unknown_sections_are_preserved() -> void:
	var doc: Dictionary = SaveCodec.encode(_sections(), {})
	doc.sections["exp1_bestiary"] = {"section_version": 1, "data": {"seen": ["exp1:creature.a"]}}
	var only_campaign: Array[SaveSection] = [CampaignState.new()]
	var d: Dictionary = SaveCodec.decode(doc, only_campaign, _migrator)
	assert_true(d.ok)
	assert_true(d.orphans.has("exp1_bestiary"))
	assert_true(d.orphans.has("inventory"))
	var again: Dictionary = SaveCodec.encode(only_campaign, {}, d.orphans)
	assert_true(again.sections.has("exp1_bestiary"), "regravada sem perda")


func test_missing_section_uses_initial_state() -> void:
	var doc: Dictionary = SaveCodec.encode([_campaign] as Array[SaveSection], {})
	_inventory.items = [{"def_id": "base:x", "count": 1}]
	var d: Dictionary = SaveCodec.decode(doc, _sections(), _migrator)
	assert_true(d.ok)
	assert_eq(_inventory.items.size(), 0)
	assert_eq(d.warnings.size(), 1)


func test_unsupported_format_is_rejected() -> void:
	var doc: Dictionary = SaveCodec.encode(_sections(), {})
	doc.envelope.format_version = 2
	assert_false(SaveCodec.decode(doc, _sections(), _migrator).ok)
