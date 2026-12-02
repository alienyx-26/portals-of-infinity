## Ferramenta de desenvolvimento: abre as telas e salva capturas em user://captures/.
## Uso: godot --path . res://tools/dev/capture_ui.tscn   (precisa de tela/GPU; não roda headless)
extends Control

const OUT: String = "user://captures"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	DirAccess.make_dir_recursive_absolute(OUT)
	GameState.new_campaign(4242)
	# As telas viram filhas deste nó (sem SceneRouter, que liberaria este próprio script).
	var menu: Node = load("res://game/scenes/boot/boot.tscn").instantiate()
	add_child(menu)
	(menu as Control).set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _wait(1.0)
	await _shot("menu")
	menu.queue_free()
	var s: Control = load("res://game/scenes/nexus/nexus_screen.tscn").instantiate()
	add_child(s)
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _wait(1.2)
	s.call("_on_spin")
	await _wait(2.6)
	await _shot("nexus_giro1")
	# Forçar ressonância cheia para ver a revelação de um Raro
	GameState.nexus.resonance = GameState.nexus_rules.resonance_capacity
	s.call("_refresh_hud")
	s.call("_on_spin")
	await _wait(1.9)
	await _shot("nexus_raro_suspense")
	await _wait(1.6)
	await _shot("nexus_raro")
	s.call("_show_resources")
	await _wait(0.5)
	await _shot("nexus_recursos")
	s.call("_show_codex")
	await _wait(0.5)
	await _shot("nexus_codice")
	s.queue_free()
	var ex: Node3D = load("res://game/scenes/dev/expedition_test.tscn").instantiate()
	add_child(ex)
	await _wait(1.5)
	await _shot("expedicao_inicio")
	var p: PlayerController = ex.get("player")
	p.global_position = Vector3(0, 0.1, -9)
	await _wait(1.2)
	await _shot("expedicao_portal")
	get_tree().quit()


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png(OUT.path_join(name + ".png"))
	print("[capture] ", ProjectSettings.globalize_path(OUT.path_join(name + ".png")))
