## Troca de cenas com transição de portal. Ver docs/02 (SceneRouter).
## Uso: await SceneRouter.change_to("res://game/scenes/…/x.tscn")
extends Node

const TRANSITION_TIME: float = 0.45
const PORTAL_SHADER: Shader = preload("res://game/shaders/portal_transition.gdshader")

var is_changing: bool = false

var _layer: CanvasLayer
var _overlay: ColorRect
var _material: ShaderMaterial


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.layer = 100
	add_child(_layer)
	_material = ShaderMaterial.new()
	_material.shader = PORTAL_SHADER
	_overlay = ColorRect.new()
	_overlay.material = _material
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_overlay)
	_set_progress(0.0)
	get_viewport().size_changed.connect(_update_aspect)
	_update_aspect()


## Troca para a cena em `path`. Retorna OK ou o erro de carregamento.
func change_to(path: String, animated: bool = true) -> Error:
	if is_changing:
		return ERR_BUSY
	if not ResourceLoader.exists(path):
		push_error("[router] cena não encontrada: %s" % path)
		return ERR_FILE_NOT_FOUND
	is_changing = true
	EventBus.scene_change_started.emit(path)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	if animated:
		await _animate(0.0, 1.0)
	var err: Error = get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("[router] falha ao trocar para %s: %s" % [path, error_string(err)])
	await get_tree().process_frame
	await get_tree().process_frame
	if animated:
		await _animate(1.0, 0.0)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_changing = false
	if err == OK:
		EventBus.scene_changed.emit(path)
	return err


func _animate(from: float, to: float) -> void:
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(_set_progress, from, to, TRANSITION_TIME)
	await tween.finished


func _set_progress(value: float) -> void:
	_material.set_shader_parameter("progress", value)
	_overlay.visible = value > 0.0


func _update_aspect() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	if size.y > 0.0:
		_material.set_shader_parameter("aspect", Vector2(size.x / size.y, 1.0))
