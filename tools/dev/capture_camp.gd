## Ferramenta de desenvolvimento: capturas da Vigília em vários níveis. Uso como capture_ui.
extends Control

const OUT: String = "user://captures"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	DirAccess.make_dir_recursive_absolute(OUT)
	TranslationServer.set_locale("pt_BR")
	GameState.new_campaign(4242)
	var ex: Node3D = load("res://game/scenes/dev/expedition_test.tscn").instantiate()
	add_child(ex)
	await _wait(1.2)
	await _shot("vigilia_nivel0")
	var c: CampState = GameState.camp
	c.levels = {"base:camp.hearth": 3, "base:camp.forge": 2, "base:camp.sanctum": 1, "base:camp.spire": 1}
	ex.call("refresh_camp")
	var p: PlayerController = ex.get("player")
	p.global_position = Vector3(0, 0.1, 1)
	await _wait(1.2)
	await _shot("vigilia_niveis")
	GameState.wallet.add_resource("scrap", 9)
	var panel: CampPanel = ex.get("_panel")
	panel.open_building(ContentRegistry.get_def("base:camp.forge") as CampBuildingDef)
	await _wait(0.5)
	await _shot("vigilia_painel")
	get_tree().quit()


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT.path_join(n + ".png"))
	print("[capture] ", n)
