extends AutoworkTest

const TMP_FGD_DIR := "user://trenchbroom_test_fgd_export"
const LOCAL_CONFIG_PATH := "user://trenchbroom_config.json"

var _saved_local_config := ""
var _had_local_config := false


func _before_each() -> void:
	note_orphan_baseline()
	_had_local_config = FileAccess.file_exists(LOCAL_CONFIG_PATH)
	if _had_local_config:
		_saved_local_config = FileAccess.get_file_as_string(LOCAL_CONFIG_PATH)
	_remove_dir_recursive(TMP_FGD_DIR)


func _after_each() -> void:
	_remove_dir_recursive(TMP_FGD_DIR)
	if _had_local_config:
		var f: FileAccess = FileAccess.open(LOCAL_CONFIG_PATH, FileAccess.WRITE)
		if f:
			f.store_string(_saved_local_config)
	elif FileAccess.file_exists(LOCAL_CONFIG_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LOCAL_CONFIG_PATH))
	free_all()
	assert_no_new_orphans("No orphan instances should remain after FGD test")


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


func test_fgd_base_and_entity_class_properties_and_def_text() -> void:
	var base: BlaziumFGDBaseClass = BlaziumFGDBaseClass.new()
	assert_eq(base.get_prefix(), "@BaseClass")
	base.set_classname("Targetable")
	base.set_description("Entities that can be targeted")
	base.set_class_properties({
		"targetname": "",
		"delay": 0.5,
		"count": 3,
		"active": true,
		"offset2": Vector2(1.0, 2.0),
		"offset3": Vector3(1.0, 2.0, 3.0),
		"tint": Color(1.0, 0.5, 0.0, 1.0),
		"mode": {"Off": 0, "On": 1},
		"spawnflags": [["Silent", 1, false], ["StartOn", 2, true]],
		"target": NodePath(""),
	})
	base.set_class_property_descriptions({
		"targetname": "Name of this entity",
		"mode": ["Initial mode", 1],
	})

	var base_text: String = base.build_def_text(BlaziumFGDFile.EDITOR_TRENCHBROOM)
	assert_string_starts_with(base_text, "@BaseClass = Targetable")
	assert_string_contains(base_text, "targetname(string)")
	assert_string_contains(base_text, "delay(float)")
	assert_string_contains(base_text, "count(integer)")
	assert_string_contains(base_text, "active(choices)")
	assert_string_contains(base_text, "tint(color255)")
	assert_string_contains(base_text, "mode(choices)")
	assert_string_contains(base_text, "spawnflags(flags)")
	assert_string_contains(base_text, "target(target_destination)")

	var child: BlaziumFGDEntityClass = BlaziumFGDEntityClass.new()
	child.set_prefix("@PointClass")
	child.set_classname("custom_relay")
	child.set_description("Test relay")
	child.set_base_classes([base])
	child.set_class_properties({"custom_key": "abc"})
	child.set_class_property_descriptions({"custom_key": "Custom description"})
	child.set_node_class("Node3D")
	child.set_name_property("targetname")
	child.set_node_groups(PackedStringArray(["relays"]))
	child.set_auto_apply_to_matching_node_properties(true)

	assert_eq(child.get_node_class(), "Node3D")
	assert_eq(child.get_name_property(), "targetname")
	assert_eq(child.get_node_groups(), PackedStringArray(["relays"]))
	assert_true(child.get_auto_apply_to_matching_node_properties())

	var all_props: Dictionary = child.retrieve_all_class_properties()
	assert_has(all_props, "custom_key")
	assert_has(all_props, "targetname")
	assert_has(all_props, "count")

	var all_descs: Dictionary = child.retrieve_all_class_property_descriptions()
	assert_has(all_descs, "custom_key")
	assert_has(all_descs, "targetname")

	var child_text: String = child.build_def_text(BlaziumFGDFile.EDITOR_TRENCHBROOM)
	assert_string_contains(child_text, "base(Targetable)")
	assert_string_contains(child_text, "= custom_relay")


func test_fgd_solid_class_properties_and_def_text() -> void:
	var solid: BlaziumFGDSolidClass = BlaziumFGDSolidClass.new()
	assert_eq(solid.get_prefix(), "@SolidClass")
	assert_eq(solid.get_spawn_type(), BlaziumFGDSolidClass.SPAWN_ENTITY)
	assert_eq(solid.get_origin_type(), BlaziumFGDSolidClass.ORIGIN_AVERAGED)
	assert_true(solid.get_build_visuals())
	assert_false(solid.get_build_occlusion())
	assert_eq(solid.get_collision_shape_type(), BlaziumFGDSolidClass.COLLISION_CONVEX)

	solid.set_classname("func_wall")
	solid.set_spawn_type(BlaziumFGDSolidClass.SPAWN_MERGE_WORLDSPAWN)
	solid.set_origin_type(BlaziumFGDSolidClass.ORIGIN_BOUNDS_CENTER)
	solid.set_build_visuals(true)
	solid.set_build_occlusion(true)
	solid.set_render_layers(3)
	solid.set_collision_shape_type(BlaziumFGDSolidClass.COLLISION_CONCAVE)
	solid.set_collision_layer(2)
	solid.set_collision_mask(4)
	solid.set_collision_priority(2.5)
	solid.set_collision_shape_margin(0.08)
	solid.set_add_textures_metadata(true)
	solid.set_add_vertex_metadata(true)
	solid.set_add_face_position_metadata(true)
	solid.set_add_face_normal_metadata(true)
	solid.set_add_collision_shape_to_face_indices_metadata(true)
	solid.set_meta_properties({
		"color": Color(0.2, 0.4, 0.8, 1.0),
		"size": AABB(Vector3(-8, -8, -8), Vector3(8, 8, 8)),
		"model": "\"ignored.glb\"",
	})

	assert_eq(solid.get_spawn_type(), BlaziumFGDSolidClass.SPAWN_MERGE_WORLDSPAWN)
	assert_eq(solid.get_origin_type(), BlaziumFGDSolidClass.ORIGIN_BOUNDS_CENTER)
	assert_true(solid.get_build_occlusion())
	assert_eq(solid.get_render_layers(), 3)
	assert_eq(solid.get_collision_layer(), 2)
	assert_eq(solid.get_collision_mask(), 4)
	assert_almost_eq(solid.get_collision_priority(), 2.5, 0.001)
	assert_almost_eq(solid.get_collision_shape_margin(), 0.08, 0.001)
	assert_true(solid.get_add_textures_metadata())
	assert_true(solid.get_add_vertex_metadata())
	assert_true(solid.get_add_face_position_metadata())
	assert_true(solid.get_add_face_normal_metadata())
	assert_true(solid.get_add_collision_shape_to_face_indices_metadata())

	var text: String = solid.build_def_text(BlaziumFGDFile.EDITOR_TRENCHBROOM)
	assert_string_starts_with(text, "@SolidClass")
	assert_string_contains(text, "= func_wall")
	assert_false(text.contains("size("), "@SolidClass should omit size() meta property")
	assert_false(text.contains("model("), "@SolidClass should omit model() meta property")


func test_fgd_point_class_and_display_descriptors() -> void:
	var desc_default: BlaziumFGDPointClassDisplayDescriptor = BlaziumFGDPointClassDisplayDescriptor.new()
	desc_default.set_display_asset_path("\"models/crate.glb\"")
	desc_default.set_scale("32")
	desc_default.set_skin("0")
	desc_default.set_frame("1")

	assert_eq(desc_default.get_display_asset_path(), "\"models/crate.glb\"")
	assert_eq(desc_default.get_scale(), "32")
	assert_eq(desc_default.get_skin(), "0")
	assert_eq(desc_default.get_frame(), "1")
	assert_eq(desc_default.get_conditional(), "")

	var desc_cond: BlaziumFGDPointClassDisplayDescriptor = BlaziumFGDPointClassDisplayDescriptor.new()
	desc_cond.set_display_asset_path("\"models/crate_alt.glb\"")
	desc_cond.set_conditional("variant == 1")
	assert_eq(desc_cond.get_conditional(), "variant == 1")

	var point: BlaziumFGDPointClass = BlaziumFGDPointClass.new()
	assert_eq(point.get_prefix(), "@PointClass")
	assert_true(point.get_apply_rotation_on_map_build())
	assert_true(point.get_apply_scale_on_map_build())

	point.set_classname("prop_crate")
	point.set_apply_rotation_on_map_build(false)
	point.set_apply_scale_on_map_build(false)
	var descriptors: Array[BlaziumFGDPointClassDisplayDescriptor] = [desc_cond, desc_default]
	point.set_display_descriptors(descriptors)

	assert_false(point.get_apply_rotation_on_map_build())
	assert_false(point.get_apply_scale_on_map_build())

	var tb_text: String = point.build_def_text(BlaziumFGDFile.EDITOR_TRENCHBROOM)
	assert_string_contains(tb_text, "@PointClass")
	assert_string_contains(tb_text, "model({{variant == 1 ->")
	assert_string_contains(tb_text, "\"models/crate.glb\"")

	var other_text: String = point.build_def_text(BlaziumFGDFile.EDITOR_OTHER)
	assert_string_contains(other_text, "studio(\"models/crate_alt.glb\")")
	assert_false(other_text.contains("model("), "Non-TrenchBroom editors should not emit model()")


func test_fgd_model_point_class_properties_and_def_text() -> void:
	var model_point: BlaziumFGDModelPointClass = BlaziumFGDModelPointClass.new()
	assert_eq(model_point.get_prefix(), "@PointClass")
	assert_eq(model_point.get_target_map_editor(), BlaziumFGDModelPointClass.EDITOR_GENERIC)
	assert_false(model_point.get_generate_size_property())
	assert_false(model_point.get_model_generation_enabled())

	model_point.set_classname("prop_barrel")
	model_point.set_target_map_editor(BlaziumFGDModelPointClass.EDITOR_TRENCHBROOM)
	model_point.set_models_sub_folder("props")
	model_point.set_scale_expression("16")
	model_point.set_generate_size_property(true)
	model_point.set_rotation_offset(Vector3(0.0, 90.0, 0.0))
	model_point.set_model_generation_enabled(false)

	assert_eq(model_point.get_target_map_editor(), BlaziumFGDModelPointClass.EDITOR_TRENCHBROOM)
	assert_eq(model_point.get_models_sub_folder(), "props")
	assert_eq(model_point.get_scale_expression(), "16")
	assert_true(model_point.get_generate_size_property())
	assert_eq(model_point.get_rotation_offset(), Vector3(0.0, 90.0, 0.0))

	var def_text: String = model_point.build_def_text(BlaziumFGDFile.EDITOR_TRENCHBROOM)
	assert_string_contains(def_text, "@PointClass")
	assert_string_contains(def_text, "= prop_barrel")


func test_fgd_file_build_definitions_export_and_duplicate_validation() -> void:
	var base: BlaziumFGDBaseClass = BlaziumFGDBaseClass.new()
	base.set_classname("SharedProps")
	base.set_class_properties({"health": 100})

	var point: BlaziumFGDPointClass = BlaziumFGDPointClass.new()
	point.set_classname("info_spawn")
	point.set_base_classes([base])
	point.set_class_properties({"team": 1})

	var internal_ent: BlaziumFGDPointClass = BlaziumFGDPointClass.new()
	internal_ent.set_classname("internal_only")
	internal_ent.set_blazium_internal(true)

	var fgd: BlaziumFGDFile = BlaziumFGDFile.new()
	assert_eq(fgd.get_fgd_name(), "Blazium")
	assert_eq(fgd.get_target_map_editor(), BlaziumFGDFile.EDITOR_TRENCHBROOM)

	fgd.set_fgd_name("test_game")
	fgd.set_generate_model_point_class_models(false)
	fgd.set_entity_definitions([base, point, internal_ent])

	assert_eq(fgd.get_fgd_classes().size(), 3)

	var defs: Dictionary = fgd.get_entity_definitions()
	assert_has(defs, "info_spawn", "Point classes should be returned by get_entity_definitions()")
	assert_does_not_have(defs, "SharedProps", "Base classes alone should not be spawned as entity defs")
	var resolved_spawn: BlaziumFGDEntityClass = defs["info_spawn"]
	assert_has(resolved_spawn.get_class_properties(), "health", "Base class properties should merge into entity def")
	assert_has(resolved_spawn.get_class_properties(), "team")

	var class_text: String = fgd.build_class_text(BlaziumFGDFile.EDITOR_TRENCHBROOM)
	assert_string_contains(class_text, "@BaseClass = SharedProps")
	assert_string_contains(class_text, "@PointClass base(SharedProps) = info_spawn")
	assert_false(class_text.contains("internal_only"), "blazium_internal classes should be excluded from FGD text")

	# Direct export via do_export_file
	var abs_out_dir: String = ProjectSettings.globalize_path(TMP_FGD_DIR)
	var err: Error = fgd.do_export_file(BlaziumFGDFile.EDITOR_TRENCHBROOM, abs_out_dir)
	assert_eq(err, OK, "do_export_file should succeed to temp dir")

	var exported_path: String = abs_out_dir.path_join("test_game.fgd")
	assert_file_exists(exported_path, "Exported .fgd file should exist")
	assert_file_not_empty(exported_path, "Exported .fgd file should not be empty")
	var exported_text: String = FileAccess.get_file_as_string(exported_path)
	assert_string_contains(exported_text, "info_spawn")

	# Export via export_fgd() using TrenchbroomLocalConfig
	var local_cfg: TrenchbroomLocalConfig = TrenchbroomLocalConfig.new()
	local_cfg.set_fgd_output_folder(abs_out_dir)
	local_cfg.export_trenchbroom_settings()
	fgd.set_fgd_name("test_game_via_config")
	fgd.export_fgd()
	assert_file_exists(abs_out_dir.path_join("test_game_via_config.fgd"), "export_fgd() should write using local config")

	# Duplicate classname detection returns empty string
	var dup: BlaziumFGDPointClass = BlaziumFGDPointClass.new()
	dup.set_classname("info_spawn")
	var bad_fgd: BlaziumFGDFile = BlaziumFGDFile.new()
	bad_fgd.set_entity_definitions([point, dup])
	assert_eq(bad_fgd.build_class_text(BlaziumFGDFile.EDITOR_TRENCHBROOM), "", "Duplicate classnames should fail build_class_text()")
