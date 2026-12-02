extends GutTest

const FakeDef = preload("res://tests/unit/helpers/fake_def.gd")


func _manifest(id: String, version: String = "1.0.0", requires: Dictionary = {}, order: int = 0) -> PackManifest:
	var m := PackManifest.new()
	m.id = id
	m.version = version
	m.requires = requires
	m.load_order = order
	return m


func _def(id: String, kind: String = "fake", refs: PackedStringArray = PackedStringArray()) -> ContentDef:
	var d = FakeDef.new()
	d.id = id
	d.fake_kind = kind
	d.refs = refs
	return d


func test_registers_and_resolves_namespaced_ids() -> void:
	var c := ContentCatalog.new()
	c.register_pack(_manifest("base"))
	assert_true(c.add_def("base", _def("char.aria", "character")))
	assert_true(c.has_def("base:char.aria"))
	assert_eq(c.get_def("base:char.aria").pack_id, "base")
	assert_null(c.get_def("char.aria"), "sem namespace não resolve")
	assert_eq(c.list("character").size(), 1)
	assert_eq(c.validate().size(), 0)


func test_same_local_id_in_two_packs_is_allowed() -> void:
	var c := ContentCatalog.new()
	c.register_pack(_manifest("base"))
	c.register_pack(_manifest("exp1", "1.0.0", {"base": "1.0.0"}, 10))
	assert_true(c.add_def("base", _def("planet.x")))
	assert_true(c.add_def("exp1", _def("planet.x")))
	assert_eq(c.def_count(), 2)


func test_rejects_duplicates_and_bad_ids() -> void:
	var c := ContentCatalog.new()
	c.register_pack(_manifest("base"))
	c.add_def("base", _def("char.aria"))
	assert_false(c.add_def("base", _def("char.aria")), "duplicado")
	assert_false(c.add_def("base", _def("Char Aria")), "maiúscula e espaço")
	assert_false(c.add_def("base", _def("base:char.zed")), "ID local com ':'")
	assert_false(c.add_def("ghost", _def("char.zed")), "pacote inexistente")
	assert_false(c.register_pack(_manifest("base")), "pacote duplicado")
	assert_eq(c.validate().size(), 5)


func test_validates_dependencies() -> void:
	var c := ContentCatalog.new()
	c.register_pack(_manifest("base", "1.0.0"))
	c.register_pack(_manifest("exp1", "1.0.0", {"base": "1.2.0"}, 10))
	c.register_pack(_manifest("exp2", "1.0.0", {"missing": "1.0.0"}, 20))
	var errors: PackedStringArray = c.validate()
	assert_eq(errors.size(), 2)
	assert_string_contains(errors[0], "base")
	assert_string_contains(errors[1], "missing")


func test_validates_references() -> void:
	var c := ContentCatalog.new()
	c.register_pack(_manifest("base"))
	c.add_def("base", _def("planet.velarion", "planet"))
	c.add_def("base", _def("chapter.01", "chapter", PackedStringArray(["base:planet.velarion"])))
	assert_eq(c.validate().size(), 0)
	c.add_def("base", _def("chapter.02", "chapter", PackedStringArray(["base:planet.nope", "planet.velarion"])))
	assert_eq(c.validate().size(), 2, "referência inexistente + referência sem namespace")


func test_pack_order_follows_load_order() -> void:
	var c := ContentCatalog.new()
	c.register_pack(_manifest("exp2", "1.0.0", {}, 20))
	c.register_pack(_manifest("base", "1.0.0", {}, 0))
	c.register_pack(_manifest("exp1", "1.0.0", {}, 10))
	assert_eq(c.pack_ids(), PackedStringArray(["base", "exp1", "exp2"]))


func test_real_content_folder_is_valid() -> void:
	var c := ContentCatalog.new()
	ContentLoader.load_into(c, "res://game/content")
	assert_true(c.pack_ids().has("base"), "pacote base existe")
	assert_eq(c.validate(), PackedStringArray(), "conteúdo real sem erros")
