## Ajuda as seções a lidar com conteúdo ausente (ex.: expansão desinstalada).
## Itens com ID desconhecido NÃO são apagados: vão para a quarentena da seção,
## ficam fora do jogo e voltam se o conteúdo reaparecer. Ver docs/06, regra 5.
class_name Quarantine
extends RefCounted


## Separa uma lista de registros pelo campo `id_field`.
## Retorna { "known": Array, "quarantined": Array }.
static func split(records: Array, id_field: String, is_known: Callable) -> Dictionary:
	var known: Array = []
	var quarantined: Array = []
	for r: Variant in records:
		var id: String = str((r as Dictionary).get(id_field, "")) if r is Dictionary else str(r)
		if is_known.call(id):
			known.append(r)
		else:
			quarantined.append(r)
	return {"known": known, "quarantined": quarantined}
