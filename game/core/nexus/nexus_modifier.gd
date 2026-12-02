## Bônus que altera pesos dos símbolos (ex.: membro da equipe aumenta Artefato).
## Fase 2: usado por testes; Fase 3 conecta à equipe real.
class_name NexusModifier
extends RefCounted

var source_id: String = ""
var category: int = -1          # NexusTypes.Category, ou -1 para nenhum
var multiplier: float = 1.0


static func create(source: String, cat: int, mult: float) -> NexusModifier:
	var m := NexusModifier.new()
	m.source_id = source
	m.category = cat
	m.multiplier = mult
	return m
