## Lê pacotes de uma pasta-raiz (ex.: res://game/content) para um ContentCatalog.
## Cada subpasta com um pack.tres é um pacote; todo .tres abaixo dela que seja
## ContentDef entra no pacote.
class_name ContentLoader
extends RefCounted

const MANIFEST_FILE: String = "pack.tres"


static func load_into(catalog: ContentCatalog, root_dir: String) -> void:
	var dir := DirAccess.open(root_dir)
	if dir == null:
		catalog.add_error("Pasta de conteúdo não encontrada: %s" % root_dir)
		return
	var pack_dirs: PackedStringArray = dir.get_directories()
	var manifests: Array[PackManifest] = []
	var paths: Dictionary = {}
	for sub: String in pack_dirs:
		var pack_path: String = root_dir.path_join(sub)
		var manifest_path: String = pack_path.path_join(MANIFEST_FILE)
		if not ResourceLoader.exists(manifest_path):
			continue
		var m: PackManifest = load(manifest_path) as PackManifest
		if m == null:
			catalog.add_error("pack.tres inválido em %s" % pack_path)
			continue
		manifests.append(m)
		paths[m.id] = pack_path
	manifests.sort_custom(func(a: PackManifest, b: PackManifest) -> bool:
		return a.load_order < b.load_order if a.load_order != b.load_order else a.id < b.id)
	for m: PackManifest in manifests:
		if catalog.register_pack(m):
			for res_path: String in _list_resources(paths[m.id]):
				if res_path.get_file() == MANIFEST_FILE:
					continue
				var res: Resource = load(res_path)
				if res is ContentDef:
					catalog.add_def(m.id, res as ContentDef)


static func _list_resources(dir_path: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return out
	for f: String in dir.get_files():
		# Em builds exportados, recursos aparecem como .tres.remap
		var clean: String = f.trim_suffix(".remap")
		if clean.ends_with(".tres") or clean.ends_with(".res"):
			out.append(dir_path.path_join(clean))
	for sub: String in dir.get_directories():
		out.append_array(_list_resources(dir_path.path_join(sub)))
	return out
