extends AutoworkTest

const TMP_ROOT := "user://trenchbroom_test_configs"
const LOCAL_CONFIG_PATH := "user://trenchbroom_config.json"

var _saved_local_config := ""
var _had_local_config := false


func _before_each() -> void:
	note_orphan_baseline()
	_had_local_config = FileAccess.file_exists(LOCAL_CONFIG_PATH)
	if _had_local_config:
		_saved_local_config = FileAccess.get_file_as_string(LOCAL_CONFIG_PATH)
	_remove_dir_recursive(TMP_ROOT)


func _after_each() -> void:
	_remove_dir_recursive(TMP_ROOT)
	if _had_local_config:
		var f: FileAccess = FileAccess.open(LOCAL_CONFIG_PATH, FileAccess.WRITE)
		if f:
			f.store_string(_saved_local_config)
	elif FileAccess.file_exists(LOCAL_CONFIG_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LOCAL_CONFIG_PATH))
	free_all()
	assert_no_new_orphans("No orphan instances should remain after config/defaults test")


func _remove_dir_recursive(dir_path: String) -> void:
	var abs_path: String = ProjectSettings.globalize_path(dir_path)
	if not DirAccess.dir_exists_absolute(abs_path):
		return
	var dir: DirAccess = DirAccess.open(abs_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var item: String = dir.get_next()
	while not item.is_empty():
		if item != "." and item != "..":
			var child_path: String = abs_path.path_join(item)
			if dir.current_is_dir():
				_remove_dir_recursive(child_path)
			else:
				DirAccess.remove_absolute(child_path)
		item = dir.get_next()
	dir.list_dir_end()
	DirAccess.remove_absolute(abs_path)


func test_map_settings_defaults_scale_and_normalization() -> void:
	var settings: TrenchbroomMapSettings = TrenchbroomMapSettings.new()
	assert_almost_eq(settings.get_inverse_scale_factor(), 32.0, 0.0001)
	assert_almost_eq(settings.get_scale_factor(), 1.0 / 32.0, 0.0001)
	assert_false(settings.get_use_groups_hierarchy())
	assert_almost_eq(settings.get_uv_unwrap_texel_size(), 2.0, 0.0001)
	assert_eq(settings.get_entity_smoothing_property(), "_phong")
	assert_eq(settings.get_entity_smoothing_angle_property(), "_phong_angle")
	assert_eq(settings.get_vertex_merge_distance_property(), "_vertex_merge_distance")
	assert_eq(settings.get_cull_interior_faces_property(), "_cull_interior_faces")
	assert_eq(settings.get_clip_texture(), "clip")
	assert_eq(settings.get_skip_texture(), "skip")
	assert_eq(settings.get_origin_texture(), "origin")
	assert_eq(settings.get_material_file_extension(), "tres")
	assert_true(settings.get_save_generated_materials())

	settings.set_inverse_scale_factor(16.0)
	assert_almost_eq(settings.get_inverse_scale_factor(), 16.0, 0.0001)
	assert_almost_eq(settings.get_scale_factor(), 1.0 / 16.0, 0.0001)

	# Setting inverse scale factor to 0 should be rejected without changing current value
	settings.set_inverse_scale_factor(0.0)
	assert_almost_eq(settings.get_inverse_scale_factor(), 16.0, 0.0001)

	# Special textures are normalized to lowercase
	settings.set_clip_texture("TOOLS/CLIP")
	settings.set_skip_texture("TOOLS/SKIP")
	settings.set_origin_texture("TOOLS/ORIGIN")
	assert_eq(settings.get_clip_texture(), "tools/clip")
	assert_eq(settings.get_skip_texture(), "tools/skip")
	assert_eq(settings.get_origin_texture(), "tools/origin")


func test_trenchbroom_defaults_factories_and_path_resolution() -> void:
	assert_eq(TrenchbroomDefaults.resolve_defaults_path(""), "")
	assert_eq(TrenchbroomDefaults.resolve_defaults_path("res://custom.tres"), "res://custom.tres")
	assert_eq(TrenchbroomDefaults.resolve_defaults_path("user://custom.tres"), "user://custom.tres")
	assert_eq(TrenchbroomDefaults.get_defaults_dir(), TrenchbroomDefaults.get_module_defaults_dir())
	assert_string_ends_with(TrenchbroomDefaults.get_default_texture_path(), "textures/default_texture.png")
	assert_string_ends_with(TrenchbroomDefaults.get_default_palette_path(), "palette.lmp")
	assert_string_ends_with(TrenchbroomDefaults.get_quake2_palette_path(), "quake2_palette.lmp")

	var face_tag: TrenchbroomTag = TrenchbroomDefaults.make_face_tag("Clip", "clip")
	assert_not_null(face_tag)
	assert_eq(face_tag.get_tag_name(), "Clip")
	assert_eq(face_tag.get_tag_pattern(), "clip")
	assert_eq(face_tag.get_tag_match_type(), TrenchbroomTag.TAG_MATCH_TEXTURE)
	assert_has(face_tag.get_tag_attributes(), "transparent")

	var brush_tag: TrenchbroomTag = TrenchbroomDefaults.make_brush_tag("Func", "func*")
	assert_not_null(brush_tag)
	assert_eq(brush_tag.get_tag_name(), "Func")
	assert_eq(brush_tag.get_tag_pattern(), "func*")
	assert_eq(brush_tag.get_tag_match_type(), TrenchbroomTag.TAG_MATCH_CLASSNAME)

	var fgd: BlaziumFGDFile = TrenchbroomDefaults.create_default_fgd()
	assert_not_null(fgd)
	assert_gt(fgd.get_fgd_classes().size(), 0)
	var defs: Dictionary = fgd.get_entity_definitions()
	assert_has(defs, "worldspawn")
	assert_has(defs, "func_geo")
	assert_has(defs, "func_detail")

	var map_settings: TrenchbroomMapSettings = TrenchbroomDefaults.create_default_map_settings()
	assert_not_null(map_settings)
	assert_not_null(map_settings.get_entity_fgd())
	assert_not_null(map_settings.get_default_material())

	var game_cfg: TrenchbroomGameConfig = TrenchbroomDefaults.create_default_game_config()
	assert_not_null(game_cfg)
	assert_eq(game_cfg.get_game_name(), "Blazium")
	assert_not_null(game_cfg.get_fgd_file())
	assert_ge(game_cfg.get_brush_tags().size(), 2)
	assert_ge(game_cfg.get_brushface_tags().size(), 3)


func test_trenchbroom_tag_properties_and_match_keys() -> void:
	var tag: TrenchbroomTag = TrenchbroomTag.new()
	assert_eq(tag.get_tag_match_type(), TrenchbroomTag.TAG_MATCH_TEXTURE)
	tag.set_tag_name("Trigger")
	tag.set_tag_pattern("trigger*")
	tag.set_tag_match_type(TrenchbroomTag.TAG_MATCH_CLASSNAME)
	var tag_attrs: Array[String] = ["transparent"]
	tag.set_tag_attributes(tag_attrs)
	tag.set_texture_name("textures/trigger")

	assert_eq(tag.get_tag_name(), "Trigger")
	assert_eq(tag.get_tag_pattern(), "trigger*")
	assert_eq(tag.get_tag_match_type(), TrenchbroomTag.TAG_MATCH_CLASSNAME)
	assert_eq(tag.get_texture_name(), "textures/trigger")
	assert_eq(TrenchbroomTag.get_match_key(TrenchbroomTag.TAG_MATCH_TEXTURE), "material")
	assert_eq(TrenchbroomTag.get_match_key(TrenchbroomTag.TAG_MATCH_CLASSNAME), "classname")


func test_local_config_export_reload_and_get_setting() -> void:
	var abs_root: String = ProjectSettings.globalize_path(TMP_ROOT)
	var cfg: TrenchbroomLocalConfig = TrenchbroomLocalConfig.new()
	cfg.set_fgd_output_folder(abs_root.path_join("fgd"))
	cfg.set_trenchbroom_game_config_folder(abs_root.path_join("tb"))
	cfg.set_netradiant_custom_gamepacks_folder(abs_root.path_join("nrc"))
	cfg.set_map_editor_game_path(abs_root.path_join("game"))
	cfg.export_trenchbroom_settings()

	var reloaded: TrenchbroomLocalConfig = TrenchbroomLocalConfig.new()
	reloaded.reload_trenchbroom_settings()
	assert_eq(reloaded.get_fgd_output_folder(), abs_root.path_join("fgd"))
	assert_eq(reloaded.get_trenchbroom_game_config_folder(), abs_root.path_join("tb"))
	assert_eq(reloaded.get_netradiant_custom_gamepacks_folder(), abs_root.path_join("nrc"))
	assert_eq(reloaded.get_map_editor_game_path(), abs_root.path_join("game"))

	assert_eq(
		TrenchbroomLocalConfig.get_setting(TrenchbroomLocalConfig.PROPERTY_FGD_OUTPUT_FOLDER),
		abs_root.path_join("fgd")
	)
	assert_eq(
		TrenchbroomLocalConfig.get_setting(TrenchbroomLocalConfig.PROPERTY_TRENCHBROOM_GAME_CONFIG_FOLDER),
		abs_root.path_join("tb")
	)


func test_game_config_versions_and_export_file() -> void:
	var cfg: TrenchbroomGameConfig = TrenchbroomDefaults.create_default_game_config()
	cfg.set_generate_model_point_class_models(false)

	cfg.set_game_config_version(TrenchbroomGameConfig.CONFIG_VERSION4)
	var v4_text: String = cfg.build_class_text()
	assert_string_contains(v4_text, "\"version\": 4")
	assert_string_contains(v4_text, "\"textures\":")

	cfg.set_game_config_version(TrenchbroomGameConfig.CONFIG_VERSION8)
	var v8_text: String = cfg.build_class_text()
	assert_string_contains(v8_text, "\"version\": 8")

	cfg.set_game_config_version(TrenchbroomGameConfig.CONFIG_VERSION9)
	var v9_text: String = cfg.build_class_text()
	assert_string_contains(v9_text, "\"version\": 9")
	assert_string_contains(v9_text, "\"materials\":")

	var abs_tb_dir: String = ProjectSettings.globalize_path(TMP_ROOT).path_join("tb_export")
	var local_cfg: TrenchbroomLocalConfig = TrenchbroomLocalConfig.new()
	local_cfg.set_trenchbroom_game_config_folder(abs_tb_dir)
	local_cfg.export_trenchbroom_settings()

	cfg.export_file()
	assert_file_exists(abs_tb_dir.path_join("GameConfig.cfg"), "GameConfig.cfg should be exported")
	assert_file_not_empty(abs_tb_dir.path_join("GameConfig.cfg"))
	assert_file_exists(abs_tb_dir.path_join(cfg.get_fgd_file().get_fgd_name() + ".fgd"), "Bundled .fgd should be exported")


func test_netradiant_shader_and_gamepack_config_export() -> void:
	var shader: NetRadiantCustomShader = NetRadiantCustomShader.new()
	shader.set_texture_path("textures/custom_clip")
	var shader_attrs: Array[String] = ["qer_trans 0.5", "surfaceparm nodraw"]
	shader.set_shader_attributes(shader_attrs)
	assert_eq(shader.get_texture_path(), "textures/custom_clip")
	assert_eq(shader.get_shader_attributes().size(), 2)

	var gp: NetRadiantCustomGamePackConfig = NetRadiantCustomGamePackConfig.new()
	assert_eq(gp.get_gamepack_name(), "blazium")
	assert_eq(gp.get_game_name(), "Blazium")
	assert_eq(gp.get_map_type(), NetRadiantCustomGamePackConfig.MAP_TYPE_QUAKE_3)
	assert_ge(gp.get_netradiant_custom_shaders().size(), 3)

	gp.set_gamepack_name("TestPack")
	assert_eq(gp.get_gamepack_name(), "testpack", "gamepack_name should be lowercased")
	gp.set_game_name("TestGame")
	gp.set_base_game_path("base")
	gp.set_map_type(NetRadiantCustomGamePackConfig.MAP_TYPE_QUAKE_1)
	gp.set_generate_model_point_class_models(false)
	gp.set_fgd_file(TrenchbroomDefaults.create_default_fgd())
	var shaders: Array[NetRadiantCustomShader] = [shader]
	gp.set_netradiant_custom_shaders(shaders)
	gp.set_default_build_menu_variables({"MapFile": "[MapFile]"})
	gp.set_default_build_menu_commands({"Build": ["echo ok"]})

	var abs_root: String = ProjectSettings.globalize_path(TMP_ROOT)
	var abs_nrc_dir: String = abs_root.path_join("nrc_packs")
	var abs_game_dir: String = abs_root.path_join("game_dir")
	DirAccess.make_dir_recursive_absolute(abs_nrc_dir.path_join("games"))
	DirAccess.make_dir_recursive_absolute(abs_game_dir)

	var local_cfg: TrenchbroomLocalConfig = TrenchbroomLocalConfig.new()
	local_cfg.set_netradiant_custom_gamepacks_folder(abs_nrc_dir)
	local_cfg.set_map_editor_game_path(abs_game_dir)
	local_cfg.export_trenchbroom_settings()

	gp.export_file()
	assert_file_exists(abs_nrc_dir.path_join("games/testpack.game"))
	assert_file_exists(abs_nrc_dir.path_join("testpack.game/scripts/testpack.shader"))
	assert_file_exists(abs_nrc_dir.path_join("testpack.game/scripts/shaderlist.txt"))
	assert_file_exists(abs_nrc_dir.path_join("testpack.game/default_build_menu.xml"))
	assert_file_exists(abs_game_dir.path_join("scripts/testpack.shader"))
	assert_file_exists(abs_nrc_dir.path_join("testpack.game/base/blazium.fgd"))
