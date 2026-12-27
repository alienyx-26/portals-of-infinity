## Teste de fumaça: liga o jogo de verdade (com os autoloads) e percorre o fluxo da Fase 1.
## Uso: godot --headless --path . res://tests/smoke/smoke.tscn
## Sai com código 0 se tudo passar, 1 se algo falhar.
extends Node

const SMOKE_SLOT: int = 99
const PORTAL_SCENE: String = "res://game/scenes/dev/portal_test.tscn"
const BOOT_SCENE: String = "res://game/scenes/boot/boot.tscn"
const EXPEDITION_SCENE: String = "res://game/scenes/dev/expedition_test.tscn"
const NEXUS_SCENE: String = "res://game/scenes/nexus/nexus_screen.tscn"

var _failures: PackedStringArray = PackedStringArray()


func _ready() -> void:
	# Sobrevive às trocas de cena: vira filho direto da raiz.
	get_parent().remove_child.call_deferred(self)
	get_tree().root.add_child.call_deferred(self)
	_run.call_deferred()


func _check(cond: bool, label: String) -> void:
	print("[smoke] %s %s" % ["OK  " if cond else "FAIL", label])
	if not cond:
		_failures.append(label)


func _run() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var old_locale: String = Settings.locale
	var old_quality: String = Settings.quality_id

	# Autoloads
	for n: String in ["EventBus", "Settings", "ContentRegistry", "SaveService", "GameState", "SceneRouter"]:
		_check(get_tree().root.has_node(n), "autoload %s ativo" % n)

	# Conteúdo
	_check(ContentRegistry.errors.is_empty(), "conteúdo sem erros")
	_check(ContentRegistry.pack_versions().has("base"), "pacote base carregado")

	# Idiomas
	Settings.apply_locale("en")
	_check(tr("MENU_BACK") == "Back", "idioma en")
	Settings.apply_locale("pt_BR")
	_check(tr("MENU_BACK") == "Voltar", "idioma pt_BR")

	# Perfis de qualidade
	_check(Settings.profile_ids().size() == 4, "4 perfis de qualidade")
	Settings.apply_quality("medium", false)
	_check(Settings.current_profile().renderer == "mobile", "perfil Médio = Mobile")

	# Salvar e carregar pelo serviço
	GameState.new_campaign()
	GameState.campaign.chapter_id = "base:chapter.smoke"
	GameState.campaign.set_flag("base:smoke_flag")
	_check(SaveService.save_campaign(SMOKE_SLOT) == OK, "salvar campanha")
	GameState.new_campaign()
	_check(GameState.campaign.chapter_id == "", "estado limpo antes de carregar")
	_check(SaveService.load_campaign(SMOKE_SLOT), "carregar campanha")
	_check(GameState.campaign.chapter_id == "base:chapter.smoke", "capítulo restaurado")
	_check(GameState.campaign.has_flag("base:smoke_flag"), "flag restaurada")
	_check(not SaveService.read_summary(SMOKE_SLOT).is_empty(), "resumo do save legível")
	GameState.profile.unlock_achievement("smoke_test")
	_check(SaveService.save_profile() == OK, "salvar perfil")

	# NEXUS: girar pelo jogo de verdade, salvar e carregar
	GameState.new_campaign(31337)
	_check(GameState.nexus.unlocked_frequencies.has(GameState.FIRST_FREQUENCY), "NEXUS: frequência inicial liberada")
	var nm: NexusMachine = GameState.nexus_machine()
	var energy_before: int = GameState.wallet.energy
	var spin: NexusSpinResult = nm.spin(GameState.FIRST_FREQUENCY)
	_check(spin.ok and GameState.wallet.energy == energy_before - 1, "NEXUS: giro consome 1 energia")
	for i: int in 8:
		nm.spin(GameState.FIRST_FREQUENCY)
	var reels_before: PackedStringArray = GameState.nexus.last_reels[GameState.FIRST_FREQUENCY]
	_check(SaveService.save_campaign(SMOKE_SLOT) == OK, "NEXUS: salvar campanha")
	GameState.new_campaign()
	_check(SaveService.load_campaign(SMOKE_SLOT), "NEXUS: carregar campanha")
	_check(GameState.nexus.spins == 9 and GameState.nexus.last_reels[GameState.FIRST_FREQUENCY] == reels_before, "NEXUS: estado restaurado")
	var err0: Error = await SceneRouter.change_to(NEXUS_SCENE)
	_check(err0 == OK and get_tree().current_scene.name == "NexusScreen", "NEXUS: tela abre")

	var err_exp: Error = await SceneRouter.change_to(EXPEDITION_SCENE)
	_check(err_exp == OK and get_tree().current_scene.name == "ExpeditionTest", "expedição: cena abre")
	var exp_scene: Node = get_tree().current_scene
	_check(exp_scene.get("player") != null and exp_scene.get("portal") != null, "expedição: jogador e portal criados")
	_check((exp_scene.get("slots") as Dictionary).size() == 5, "Vigília: 5 lugares de construção")
	_check(SaveService.has_method("save_campaign") and GameState.camp != null, "Vigília: seção de save 'camp' existe")

	# Troca de cenas com transição de portal
	var err: Error = await SceneRouter.change_to(PORTAL_SCENE)
	_check(err == OK and get_tree().current_scene.name == "PortalTest", "portal -> cena de teste")
	err = await SceneRouter.change_to(BOOT_SCENE)
	_check(err == OK and get_tree().current_scene.name == "Boot", "portal -> volta ao menu")
	print("[smoke] (o ERROR a seguir é esperado: testa a recusa de cena inexistente)")
	_check(await SceneRouter.change_to("res://nao/existe.tscn") == ERR_FILE_NOT_FOUND, "cena inexistente é recusada")

	# Limpeza: não deixar rastros do teste nos dados do jogador
	_cleanup_slot()
	GameState.profile.achievements.erase("smoke_test")
	SaveService.save_profile()
	Settings.apply_locale(old_locale)
	Settings.apply_quality(old_quality, false)
	GameState.new_campaign()

	if _failures.is_empty():
		print("[smoke] RESULTADO: TUDO OK")
		get_tree().quit(0)
	else:
		print("[smoke] RESULTADO: %d FALHA(S): %s" % [_failures.size(), ", ".join(_failures)])
		get_tree().quit(1)


func _cleanup_slot() -> void:
	var dir_path: String = ProjectSettings.globalize_path(SaveService.slot_path(SMOKE_SLOT).get_base_dir())
	var d := DirAccess.open(dir_path)
	if d == null:
		return
	for f: String in d.get_files():
		d.remove(f)
	DirAccess.remove_absolute(dir_path)
