## Valida todos os pacotes de conteúdo sem abrir o editor.
## Uso: godot --headless --path . -s res://tools/validate_content.gd
extends SceneTree


func _init() -> void:
	var catalog := ContentCatalog.new()
	ContentLoader.load_into(catalog, "res://game/content")
	var errors: PackedStringArray = catalog.validate()
	print("[validate_content] pacotes: %s | definições: %d" % [catalog.pack_ids(), catalog.def_count()])
	if errors.is_empty():
		print("[validate_content] OK — nenhum problema encontrado")
		quit(0)
	else:
		for e: String in errors:
			printerr("[validate_content] ERRO: %s" % e)
		quit(1)
