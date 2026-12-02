## Contrato de todo módulo do domínio que tem estado salvo. Ver docs/06-salvamento.md.
## Regras: guardar ESTADO, não definições; IDs completos com namespace; nunca índices.
class_name SaveSection
extends RefCounted


## Chave única da seção no arquivo (ex.: "inventory").
func section_key() -> String:
	push_error("SaveSection.section_key() não implementado")
	return ""


## Versão atual do formato desta seção. Aumente ao mudar o formato e registre a migração.
func section_version() -> int:
	return 1


## Estado atual -> Dictionary somente com tipos JSON (String, int/float, bool, Array, Dictionary).
func serialize() -> Dictionary:
	return {}


## Dictionary já migrado para section_version() -> estado. Converter tipos explicitamente
## (o JSON lê inteiros como float).
func deserialize(_data: Dictionary) -> void:
	pass


## Volta ao estado de "jogo novo" (usado antes de carregar e ao começar campanha).
func reset() -> void:
	pass
