## Gravação e leitura segura de arquivos JSON de save.
## Escrita atômica: grava .tmp -> confere -> rotaciona backups -> renomeia.
## Leitura com recuperação: principal -> .bak1 -> .bak2.
## O checksum detecta corrupção; NÃO é antitrapaça.
class_name SaveStore
extends RefCounted

const BACKUP_COUNT: int = 2


## Grava `payload` (sem o campo checksum) dentro de um envelope com checksum.
## Retorna OK ou o código de erro; em caso de erro o arquivo anterior fica intacto.
func write_atomic(path: String, document: Dictionary) -> Error:
	var dir_path: String = path.get_base_dir()
	var mk: Error = DirAccess.make_dir_recursive_absolute(dir_path)
	if mk != OK and not DirAccess.dir_exists_absolute(dir_path):
		return mk

	var text: String = JSON.stringify(with_checksum(document), "\t", true)
	var tmp_path: String = path + ".tmp"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(text)
	f.flush()
	var write_err: Error = f.get_error()
	f.close()
	if write_err != OK:
		DirAccess.remove_absolute(tmp_path)
		return write_err

	# Confere o que foi gravado antes de substituir o arquivo bom.
	var check: Dictionary = read_one(tmp_path)
	if not check.ok:
		DirAccess.remove_absolute(tmp_path)
		return ERR_FILE_CORRUPT

	_rotate_backups(path)
	var err: Error = DirAccess.rename_absolute(tmp_path, path)
	if err != OK:
		return err
	return OK


## Lê com recuperação. Retorna { ok, data, source ("main"/"bak1"/"bak2"), error }.
func read_with_fallback(path: String) -> Dictionary:
	var candidates: Array[Array] = [[path, "main"]]
	for i: int in range(1, BACKUP_COUNT + 1):
		candidates.append([backup_path(path, i), "bak%d" % i])
	var errors: PackedStringArray = PackedStringArray()
	for c: Array in candidates:
		var r: Dictionary = read_one(c[0])
		if r.ok:
			r["source"] = c[1]
			r["recovered"] = c[1] != "main"
			r["errors"] = errors
			return r
		errors.append("%s: %s" % [c[1], r.error])
	return {"ok": false, "data": {}, "source": "", "error": "; ".join(errors), "recovered": false, "errors": errors}


## Lê um único arquivo e confere o checksum.
func read_one(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "data": {}, "error": "arquivo não existe"}
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		return {"ok": false, "data": {}, "error": "arquivo vazio"}
	var json := JSON.new()
	if json.parse(text) != OK:
		return {"ok": false, "data": {}, "error": "JSON inválido (linha %d)" % json.get_error_line()}
	if typeof(json.data) != TYPE_DICTIONARY:
		return {"ok": false, "data": {}, "error": "conteúdo não é um objeto"}
	var doc: Dictionary = json.data
	var envelope: Dictionary = doc.get("envelope", {})
	var stored: String = str(envelope.get("checksum_sha256", ""))
	if stored == "" or stored != compute_checksum(doc):
		return {"ok": false, "data": {}, "error": "checksum inválido"}
	return {"ok": true, "data": doc, "error": ""}


func exists_any(path: String) -> bool:
	if FileAccess.file_exists(path):
		return true
	for i: int in range(1, BACKUP_COUNT + 1):
		if FileAccess.file_exists(backup_path(path, i)):
			return true
	return false


static func backup_path(path: String, index: int) -> String:
	return "%s.bak%d" % [path, index]


## Checksum calculado sobre o documento inteiro sem o campo checksum, com chaves ordenadas.
## O documento passa por um ciclo texto -> JSON -> texto antes do hash porque o leitor de
## JSON do Godot transforma inteiros em float (1 -> 1.0); assim gravação e leitura geram
## exatamente o mesmo texto.
static func compute_checksum(document: Dictionary) -> String:
	var copy: Dictionary = document.duplicate(true)
	if copy.has("envelope"):
		(copy["envelope"] as Dictionary).erase("checksum_sha256")
	var normalized: Variant = JSON.parse_string(JSON.stringify(copy, "", true))
	return JSON.stringify(normalized, "", true).sha256_text()


static func with_checksum(document: Dictionary) -> Dictionary:
	var copy: Dictionary = document.duplicate(true)
	if not copy.has("envelope"):
		copy["envelope"] = {}
	(copy["envelope"] as Dictionary)["checksum_sha256"] = compute_checksum(copy)
	return copy


func _rotate_backups(path: String) -> void:
	for i: int in range(BACKUP_COUNT, 0, -1):
		var src: String = path if i == 1 else backup_path(path, i - 1)
		var dst: String = backup_path(path, i)
		if FileAccess.file_exists(src):
			if FileAccess.file_exists(dst):
				DirAccess.remove_absolute(dst)
			DirAccess.copy_absolute(src, dst)
