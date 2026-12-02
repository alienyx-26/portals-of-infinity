## Definição de conteúdo usada apenas nos testes.
extends ContentDef

var refs: PackedStringArray = PackedStringArray()
var fake_kind: String = "fake"


func kind() -> String:
	return fake_kind


func get_references() -> PackedStringArray:
	return refs
