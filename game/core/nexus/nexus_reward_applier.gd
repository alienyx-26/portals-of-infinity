## Aplica recompensas do NEXUS ao estado da campanha. Ver NexusTypes.REWARD_TYPES.
class_name NexusRewardApplier
extends RefCounted


static func apply(reward: Dictionary, wallet: Wallet, campaign: CampaignState, state: NexusState) -> void:
	var type: String = str(reward.get("type", ""))
	var target: String = str(reward.get("target", ""))
	var amount: int = int(reward.get("amount", 1))
	match type:
		"resource":
			wallet.add_resource(target, amount)
		"item":
			wallet.add_resource("item:" + target, amount)   # inventário real chega na Fase 3
		"crystal":
			wallet.crystals += amount
		"coordinates":
			campaign.set_flag("coordinates:" + target)
		"event":
			campaign.set_flag("event:" + target)
		"bond":
			wallet.add_resource("bond:" + target, amount)   # vínculos reais chegam na Fase 3
		"tactical_resonance":
			wallet.add_resource("tactical:" + target, amount)
		"decipher":
			if not state.deciphered.has(target):
				state.deciphered.append(target)
		"legendary_charge":
			state.legendary_charges += amount
		_:
			push_error("[nexus] tipo de recompensa desconhecido: %s" % type)
