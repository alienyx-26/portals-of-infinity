## Índice de todo o conteúdo carregado, com IDs de namespace.
## Classe pura (sem nós/cenas): o autoload ContentRegistry apenas a alimenta.
class_name ContentCatalog
extends RefCounted

const ID_PATTERN: String = "^[a-z0-9][a-z0-9_.\\-]*$"

var _packs: Dictionary = {}        # pack_id -> PackManifest
var _defs: Dictionary = {}         # full_id -> ContentDef
var _errors: PackedStringArray = PackedStringArray()
var _id_regex: RegEx = RegEx.create_from_string(ID_PATTERN)


## Registra um erro vindo de fora (ex.: do ContentLoader ao ler arquivos).
func add_error(message: String) -> void:
	_errors.append(message)


func register_pack(manifest: PackManifest) -> bool:
	if manifest == null:
		_errors.append("Manifesto nulo")
		return false
	if not _id_regex.search(manifest.id):
		_errors.append("Pacote com ID inválido: '%s'" % manifest.id)
		return false
	if _packs.has(manifest.id):
		_errors.append("Pacote duplicado: '%s'" % manifest.id)
		return false
	if not Semver.is_valid(manifest.version):
		_errors.append("Pacote '%s' com versão inválida: '%s'" % [manifest.id, manifest.version])
	_packs[manifest.id] = manifest
	return true


func add_def(pack_id: String, def: ContentDef) -> bool:
	if not _packs.has(pack_id):
		_errors.append("Definição para pacote não registrado: '%s'" % pack_id)
		return false
	if def == null:
		_errors.append("Definição nula no pacote '%s'" % pack_id)
		return false
	if def.id.contains(":"):
		_errors.append("ID local não pode conter ':' — use só o ID local: '%s'" % def.id)
		return false
	if not _id_regex.search(def.id):
		_errors.append("ID inválido no pacote '%s': '%s'" % [pack_id, def.id])
		return false
	def.pack_id = pack_id
	var fid: String = def.full_id()
	if _defs.has(fid):
		_errors.append("ID duplicado: '%s'" % fid)
		return false
	_defs[fid] = def
	return true


func has_def(full_id: String) -> bool:
	return _defs.has(full_id)


func get_def(full_id: String) -> ContentDef:
	return _defs.get(full_id, null)


func list(kind: String = "") -> Array[ContentDef]:
	var out: Array[ContentDef] = []
	for fid: String in _sorted_ids():
		var d: ContentDef = _defs[fid]
		if kind == "" or d.kind() == kind:
			out.append(d)
	return out


func pack_ids() -> PackedStringArray:
	var ids: Array = _packs.keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		var la: int = (_packs[a] as PackManifest).load_order
		var lb: int = (_packs[b] as PackManifest).load_order
		return la < lb if la != lb else a < b)
	return PackedStringArray(ids)


func get_pack(pack_id: String) -> PackManifest:
	return _packs.get(pack_id, null)


func pack_versions() -> Dictionary:
	var out: Dictionary = {}
	for pid: String in pack_ids():
		out[pid] = (_packs[pid] as PackManifest).version
	return out


func def_count() -> int:
	return _defs.size()


## Erros de registro + verificação de dependências e referências.
func validate() -> PackedStringArray:
	var errors: PackedStringArray = _errors.duplicate()
	for pid: String in pack_ids():
		var m: PackManifest = _packs[pid]
		for dep: String in m.requires.keys():
			var min_version: String = str(m.requires[dep])
			if not _packs.has(dep):
				errors.append("Pacote '%s' exige '%s', que não está instalado" % [pid, dep])
			elif Semver.compare((_packs[dep] as PackManifest).version, min_version) < 0:
				errors.append("Pacote '%s' exige '%s' >= %s (instalado: %s)" % [
					pid, dep, min_version, (_packs[dep] as PackManifest).version])
	for fid: String in _sorted_ids():
		var d: ContentDef = _defs[fid]
		for ref: String in d.get_references():
			if not ref.contains(":"):
				errors.append("'%s' referencia '%s' sem namespace de pacote" % [fid, ref])
			elif not _defs.has(ref):
				errors.append("'%s' referencia '%s', que não existe" % [fid, ref])
		for e: String in d.validate(self):
			errors.append("'%s': %s" % [fid, e])
	return errors


func _sorted_ids() -> Array:
	var ids: Array = _defs.keys()
	ids.sort()
	return ids
