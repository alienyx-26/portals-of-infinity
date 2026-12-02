extends GutTest

const DIR: String = "res://game/config/quality"


func _load_all() -> Dictionary:
	var out: Dictionary = {}
	for f: String in DirAccess.get_files_at(DIR):
		if f.ends_with(".tres"):
			var p: QualityProfile = load(DIR.path_join(f))
			out[p.id] = p
	return out


func test_four_profiles_exist_with_unique_ids() -> void:
	var all: Dictionary = _load_all()
	for id: String in ["low", "medium", "high", "ultra"]:
		assert_true(all.has(id), "perfil %s existe" % id)
	assert_eq(all.size(), 4)


func test_profiles_follow_adr_004() -> void:
	var all: Dictionary = _load_all()
	assert_eq((all["low"] as QualityProfile).renderer, "gl_compatibility")
	assert_eq((all["medium"] as QualityProfile).renderer, "mobile")
	assert_eq((all["high"] as QualityProfile).renderer, "forward_plus")
	assert_eq((all["ultra"] as QualityProfile).renderer, "forward_plus")


func test_project_default_renderer_is_medium_profile() -> void:
	assert_eq(ProjectSettings.get_setting("rendering/renderer/rendering_method"), "mobile")


func test_environment_effects_respect_renderer() -> void:
	var env := Environment.new()
	var high: QualityProfile = _load_all()["high"]
	high.apply_to_environment(env)
	var method: String = QualityProfile.current_rendering_method()
	assert_eq(env.ssao_enabled, method != "mobile", "SSAO só fora do Mobile")
	assert_eq(env.volumetric_fog_enabled, method == "forward_plus")
