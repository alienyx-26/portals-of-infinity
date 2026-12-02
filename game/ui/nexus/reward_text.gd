## Transforma uma recompensa do NEXUS em texto claro para o jogador:
## o que ganhou (título) + o que isso faz / quanto tem agora (dica).
## Lógica pura (sem nós), testada em tests/unit/test_nexus_reward_text.gd.
class_name NexusRewardText
extends RefCounted


static func describe(reward: Dictionary, wallet: Wallet) -> Dictionary:
	var type: String = str(reward.get("type", ""))
	var target: String = str(reward.get("target", ""))
	var amount: int = int(reward.get("amount", 1))
	var out: Dictionary = {"title": type, "hint": "", "color": AlienyxTheme.ANCIENT_LIGHT}
	match type:
		"crystal":
			out.title = _t("REWARD_GAIN") % [amount, _t("NEXUS_CRYSTALS")]
			out.hint = _t("REWARD_HINT_CRYSTAL") % wallet.crystals
			out.color = AlienyxTheme.VIOLET_LIGHT
		"resource":
			out.title = _t("REWARD_GAIN") % [amount, _t("RES_" + target.to_upper())]
			out.hint = _t("REWARD_HINT_RESOURCE") % wallet.get_resource(target)
			out.color = AlienyxTheme.OLD_GOLD
		"item":
			out.title = _t("REWARD_GAIN") % [amount, _t("RES_" + target.to_upper())]
			out.hint = _t("REWARD_HINT_ITEM") % wallet.get_resource("item:" + target)
			out.color = AlienyxTheme.GOLD_LIGHT
		"decipher":
			var s: NexusSymbolDef = ContentRegistry.get_def(target) as NexusSymbolDef
			out.title = _t("REWARD_DECIPHER") % (_t(s.name_key) if s != null else target)
			out.hint = _t("REWARD_HINT_DECIPHER")
			out.color = AlienyxTheme.ANCIENT_LIGHT
		"coordinates":
			out.title = _t("REWARD_COORDINATES")
			out.hint = _t("REWARD_HINT_COORDINATES")
			out.color = AlienyxTheme.ANCIENT_LIGHT
		"event":
			out.title = _t("REWARD_EVENT")
			out.hint = _t("REWARD_HINT_EVENT")
		"bond":
			out.title = _t("REWARD_BOND")
			out.hint = _t("REWARD_HINT_BOND")
			out.color = AlienyxTheme.VIOLET_LIGHT
		"tactical_resonance":
			out.title = _t("REWARD_TACTICAL")
			out.hint = _t("REWARD_HINT_TACTICAL")
			out.color = AlienyxTheme.VIOLET_LIGHT
		"legendary_charge":
			out.title = _t("REWARD_LEGENDARY_CHARGE")
			out.hint = _t("REWARD_HINT_LEGENDARY_CHARGE")
			out.color = AlienyxTheme.GOLD_LIGHT
	return out


static func _t(key: String) -> String:
	return TranslationServer.translate(key)
