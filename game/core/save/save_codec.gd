## Monta e desmonta o documento de save a partir das seções registradas.
## Formato descrito em docs/06-salvamento.md:
##   { envelope: {...}, summary: {...}, sections: { key: { section_version, data } } }
class_name SaveCodec
extends RefCounted

const FORMAT_VERSION: int = 1
## Seções presentes no arquivo mas sem módulo correspondente no jogo atual
## (ex.: expansão desinstalada) são guardadas aqui e regravadas sem alteração.
const ORPHAN_KEY: String = "_orphan_sections"


## Cria o documento a partir das seções. `meta` traz game_version, content_packs,
## created_at, playtime_seconds e summary.
static func encode(sections: Array[SaveSection], meta: Dictionary, orphans: Dictionary = {}) -> Dictionary:
	var out_sections: Dictionary = {}
	for s: SaveSection in sections:
		out_sections[s.section_key()] = {
			"section_version": s.section_version(),
			"data": s.serialize(),
		}
	for key: String in orphans.keys():
		if not out_sections.has(key):
			out_sections[key] = orphans[key]
	return {
		"envelope": {
			"format_version": FORMAT_VERSION,
			"game_version": str(meta.get("game_version", "0.0.0")),
			"content_packs": meta.get("content_packs", {}),
			"created_at": str(meta.get("created_at", Time.get_datetime_string_from_system(true))),
			"saved_at": Time.get_datetime_string_from_system(true),
			"playtime_seconds": int(meta.get("playtime_seconds", 0)),
		},
		"summary": meta.get("summary", {}),
		"sections": out_sections,
	}


## Aplica o documento às seções (já validado pelo SaveStore).
## Retorna { ok, error, warnings, orphans, envelope, summary }.
## Em caso de erro, nenhuma seção é alterada (tudo é migrado antes de aplicar).
static func decode(document: Dictionary, sections: Array[SaveSection], migrator: SaveMigrator) -> Dictionary:
	var envelope: Dictionary = document.get("envelope", {})
	var fmt: int = int(envelope.get("format_version", 0))
	if fmt <= 0 or fmt > FORMAT_VERSION:
		return _fail("Formato de save não suportado: %d" % fmt)

	var file_sections: Dictionary = document.get("sections", {})
	var migrated: Dictionary = {}
	var warnings: PackedStringArray = PackedStringArray()

	for s: SaveSection in sections:
		var key: String = s.section_key()
		if not file_sections.has(key):
			warnings.append("Seção '%s' ausente no save: usando estado inicial" % key)
			continue
		var entry: Dictionary = file_sections[key]
		var from_v: int = int(entry.get("section_version", 0))
		var data: Dictionary = entry.get("data", {})
		var r: Dictionary = migrator.migrate(key, data, from_v, s.section_version())
		if not r.ok:
			return _fail(r.error)
		migrated[key] = r.data

	# Só aplica depois que todas as migrações deram certo.
	for s: SaveSection in sections:
		s.reset()
		if migrated.has(s.section_key()):
			s.deserialize(migrated[s.section_key()])

	var known: Dictionary = {}
	for s: SaveSection in sections:
		known[s.section_key()] = true
	var orphans: Dictionary = {}
	for key: String in file_sections.keys():
		if not known.has(key):
			orphans[key] = file_sections[key]
			warnings.append("Seção '%s' sem módulo no jogo atual: preservada" % key)

	return {
		"ok": true, "error": "", "warnings": warnings, "orphans": orphans,
		"envelope": envelope, "summary": document.get("summary", {}),
	}


static func _fail(msg: String) -> Dictionary:
	return {"ok": false, "error": msg, "warnings": PackedStringArray(), "orphans": {}, "envelope": {}, "summary": {}}
