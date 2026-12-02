## Registro de migrações de formato por seção. Cada passo vai de vN para vN+1.
## Exemplo: register("inventory", 1, func(d: Dictionary) -> Dictionary: ...)
class_name SaveMigrator
extends RefCounted

var _steps: Dictionary = {}  # section_key -> { from_version: Callable }


func register(section_key: String, from_version: int, step: Callable) -> void:
	if not _steps.has(section_key):
		_steps[section_key] = {}
	_steps[section_key][from_version] = step


## Retorna { "ok": bool, "data": Dictionary, "error": String }.
func migrate(section_key: String, data: Dictionary, from_version: int, to_version: int) -> Dictionary:
	if from_version > to_version:
		return {"ok": false, "data": data, "error": "Seção '%s' v%d é mais nova que o jogo (v%d)" % [section_key, from_version, to_version]}
	var current: Dictionary = data.duplicate(true)
	var v: int = from_version
	while v < to_version:
		var steps: Dictionary = _steps.get(section_key, {})
		if not steps.has(v):
			return {"ok": false, "data": data, "error": "Falta migração '%s' v%d -> v%d" % [section_key, v, v + 1]}
		current = (steps[v] as Callable).call(current)
		v += 1
	return {"ok": true, "data": current, "error": ""}
