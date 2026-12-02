## Ponto único de acesso ao conteúdo do jogo. Ver docs/07-expansoes-e-conteudo.md.
## Proibido carregar conteúdo por caminho fixo: use ContentRegistry.get_def("base:char.x").
extends Node

const CONTENT_ROOT: String = "res://game/content"

var catalog: ContentCatalog = ContentCatalog.new()
var errors: PackedStringArray = PackedStringArray()


func _ready() -> void:
	reload()


func reload() -> void:
	catalog = ContentCatalog.new()
	ContentLoader.load_into(catalog, CONTENT_ROOT)
	errors = catalog.validate()
	if not errors.is_empty():
		for e: String in errors:
			push_error("[content] %s" % e)
		EventBus.content_errors.emit(errors)
	EventBus.content_ready.emit(catalog.pack_ids().size(), catalog.def_count())


func get_def(full_id: String) -> ContentDef:
	return catalog.get_def(full_id)


func has_def(full_id: String) -> bool:
	return catalog.has_def(full_id)


func list(kind: String = "") -> Array[ContentDef]:
	return catalog.list(kind)


func pack_versions() -> Dictionary:
	return catalog.pack_versions()
