## Números do NEXUS em dados (ajustáveis sem mudar código). Ver docs/12, seção 5.
class_name NexusRules
extends Resource

## Medidor de ressonância. A garantia dispara quando o próximo ganho mínimo encheria o medidor.
@export var resonance_capacity: int = 100
@export var gain_no_combo: int = 15
@export var gain_common: int = 10
@export var gain_uncommon: int = 10
## Nível mínimo garantido quando a ressonância enche.
@export var guaranteed_tier: NexusTypes.Tier = NexusTypes.Tier.RARE
@export var lock_cost_crystals: int = 1
@export var max_locks_per_spin: int = 1
## Teto do multiplicador de peso vindo de bônus (equipe etc.).
@export var bonus_cap: float = 1.5
## No resultado garantido, combinações ainda NÃO descobertas na campanha pesam mais
## (pilar da descoberta). Não se aplica às lendárias.
@export var undiscovered_bias: float = 4.0


func min_gain() -> int:
	return mini(gain_no_combo, mini(gain_common, gain_uncommon))


## Maior número possível de giros seguidos sem resultado garantido (para testes e simulação).
func max_spins_without_guarantee() -> int:
	return int(ceil(float(resonance_capacity) / float(min_gain())))
