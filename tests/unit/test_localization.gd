extends GutTest

const CSV_PATH: String = "res://game/localization/strings.csv"
const LOCALES: PackedStringArray = ["pt_BR", "en"]


func test_every_key_has_every_language() -> void:
	var f := FileAccess.open(CSV_PATH, FileAccess.READ)
	assert_not_null(f)
	var header: PackedStringArray = f.get_csv_line()
	for loc: String in LOCALES:
		assert_true(header.has(loc), "coluna %s existe" % loc)
	var keys: Dictionary = {}
	while not f.eof_reached():
		var row: PackedStringArray = f.get_csv_line()
		if row.size() <= 1 and (row.is_empty() or row[0] == ""):
			continue
		var key: String = row[0]
		assert_false(keys.has(key), "chave duplicada: %s" % key)
		keys[key] = true
		for loc: String in LOCALES:
			var col: int = header.find(loc)
			assert_true(col < row.size() and row[col].strip_edges() != "", "%s sem texto em %s" % [key, loc])
	assert_gt(keys.size(), 10)


func test_translations_are_loaded() -> void:
	TranslationServer.set_locale("pt_BR")
	assert_eq(TranslationServer.translate("MENU_BACK"), "Voltar")
	TranslationServer.set_locale("en")
	assert_eq(TranslationServer.translate("MENU_BACK"), "Back")


func test_all_content_text_keys_exist() -> void:
	var keys: Dictionary = {}
	var f := FileAccess.open(CSV_PATH, FileAccess.READ)
	f.get_csv_line()
	while not f.eof_reached():
		var row: PackedStringArray = f.get_csv_line()
		if row.size() > 0 and row[0] != "":
			keys[row[0]] = true
	var catalog := ContentCatalog.new()
	ContentLoader.load_into(catalog, "res://game/content")
	var missing: PackedStringArray = PackedStringArray()
	for d: ContentDef in catalog.list():
		for prop: String in ["name_key", "lore_key", "hint_key"]:
			if prop in d:
				var k: String = str(d.get(prop))
				if k != "" and not keys.has(k):
					missing.append("%s.%s=%s" % [d.full_id(), prop, k])
	assert_eq(missing, PackedStringArray(), "chaves de tradução faltando")
