extends GutTest


func test_profile_round_trip_and_idempotent_unlocks() -> void:
	var p := ProfileData.new()
	assert_true(p.unlock_achievement("first_portal"))
	assert_false(p.unlock_achievement("first_portal"), "não desbloqueia duas vezes")
	assert_true(p.discover_codex_entry("base:combo.warrior_weapon"))
	var p2 := ProfileData.new()
	p2.deserialize(JSON.parse_string(JSON.stringify(p.serialize())))
	assert_eq(p2.achievements, p.achievements)
	assert_eq(p2.codex_entries, p.codex_entries)


func test_campaign_flags_and_reset() -> void:
	var c := CampaignState.new()
	c.set_flag("base:a")
	c.set_flag("base:b", false)
	assert_true(c.has_flag("base:a"))
	assert_false(c.has_flag("base:b"))
	assert_false(c.has_flag("base:c"))
	c.reset()
	assert_eq(c.flags.size(), 0)
	assert_eq(c.chapter_id, "")


func test_campaign_playtime_is_int_after_json() -> void:
	var c := CampaignState.new()
	c.playtime_seconds = 42
	var c2 := CampaignState.new()
	c2.deserialize(JSON.parse_string(JSON.stringify(c.serialize())))
	assert_typeof(c2.playtime_seconds, TYPE_INT)
	assert_eq(c2.playtime_seconds, 42)
