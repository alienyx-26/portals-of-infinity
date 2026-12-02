extends GutTest
## Toda recompensa do conteúdo base precisa virar texto traduzido (nunca a chave crua).


func test_every_content_reward_has_translated_title_and_hint() -> void:
	var wallet := Wallet.new()
	var rewards: Array[Dictionary] = []
	for d: ContentDef in ContentRegistry.list("nexus_combo"):
		for r: Dictionary in (d as NexusComboDef).rewards:
			rewards.append(r)
	for d: ContentDef in ContentRegistry.list("nexus_frequency"):
		for m: Dictionary in (d as NexusFrequencyDef).codex_milestones:
			for r: Dictionary in m.get("rewards", []):
				rewards.append(r)
	assert_gt(rewards.size(), 10, "conteúdo base tem recompensas")
	for locale: String in ["pt_BR", "en"]:
		TranslationServer.set_locale(locale)
		for r: Dictionary in rewards:
			var d: Dictionary = NexusRewardText.describe(r, wallet)
			var title: String = d.title
			var hint: String = d.hint
			assert_false(title.begins_with("REWARD_") or title.contains("RES_"), "%s: título traduzido (%s)" % [locale, title])
			assert_ne(hint, "", "%s: dica presente para %s" % [locale, r.get("type")])
			assert_false(hint.begins_with("REWARD_"), "%s: dica traduzida (%s)" % [locale, hint])
	TranslationServer.set_locale(Settings.locale)


func test_hint_shows_current_total() -> void:
	TranslationServer.set_locale("pt_BR")
	var wallet := Wallet.new()
	wallet.crystals = 7
	var d: Dictionary = NexusRewardText.describe({"type": "crystal", "amount": 3}, wallet)
	assert_string_contains(d.title, "+3")
	assert_string_contains(d.hint, "7")
	TranslationServer.set_locale(Settings.locale)
