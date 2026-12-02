## Perfil de qualidade gráfica (Baixo, Médio, Alto, Ultra). Ver docs/10 e ADR-004.
## Mudar a qualidade = trocar o perfil, nunca editar cenas.
class_name QualityProfile
extends Resource

@export var id: String = ""
@export var name_key: String = ""
## "gl_compatibility", "mobile" ou "forward_plus". Trocar exige reiniciar o jogo.
@export_enum("gl_compatibility", "mobile", "forward_plus") var renderer: String = "mobile"
@export_range(0.5, 2.0, 0.05) var scaling_3d_scale: float = 1.0
@export var msaa_3d: Viewport.MSAA = Viewport.MSAA_DISABLED
@export var shadow_size: int = 2048
@export var ssao: bool = false
@export var glow: bool = true
@export var volumetric_fog: bool = false
@export var sdfgi: bool = false
@export_range(0.0, 4.0, 0.25) var mesh_lod_threshold: float = 1.0


## Aplica o que pode mudar com o jogo rodando.
func apply_to_viewport(vp: Viewport) -> void:
	vp.scaling_3d_scale = scaling_3d_scale
	vp.msaa_3d = msaa_3d
	vp.mesh_lod_threshold = mesh_lod_threshold
	RenderingServer.directional_shadow_atlas_set_size(shadow_size, true)
	vp.positional_shadow_atlas_size = shadow_size


## Liga/desliga efeitos do ambiente conforme o perfil. Cada cena chama isto no seu Environment.
## Efeitos não suportados pelo renderer atual ficam desligados (evita avisos).
func apply_to_environment(env: Environment) -> void:
	var method: String = current_rendering_method()
	env.glow_enabled = glow
	env.ssao_enabled = ssao and method != "mobile"
	env.volumetric_fog_enabled = volumetric_fog and method == "forward_plus"
	env.sdfgi_enabled = sdfgi and method == "forward_plus"


static func current_rendering_method() -> String:
	if RenderingServer.has_method("get_current_rendering_method"):
		return str(RenderingServer.call("get_current_rendering_method"))
	return str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "mobile"))
