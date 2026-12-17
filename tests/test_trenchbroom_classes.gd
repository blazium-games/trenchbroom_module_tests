extends AutoworkTest


func _before_each() -> void:
	note_orphan_baseline()


func _after_each() -> void:
	free_all()
	assert_no_new_orphans("No orphan instances should remain after trenchbroom class test")


func test_runtime_classes_registered_and_instantiable() -> void:
	var runtime_classes := {
		"TrenchbroomMap": "Node3D",
		"TrenchbroomMapSettings": "Resource",
		"TrenchbroomDefaults": "Object",
		"TrenchbroomGameConfig": "Resource",
		"TrenchbroomLocalConfig": "Resource",
		"TrenchbroomTag": "Resource",
		"BlaziumFGDFile": "Resource",
		"BlaziumFGDBaseClass": "BlaziumFGDEntityClass",
		"BlaziumFGDEntityClass": "Resource",
		"BlaziumFGDPointClass": "BlaziumFGDEntityClass",
		"BlaziumFGDPointClassDisplayDescriptor": "Resource",
		"BlaziumFGDModelPointClass": "BlaziumFGDPointClass",
		"BlaziumFGDSolidClass": "BlaziumFGDEntityClass",
		"QuakeMapFile": "Resource",
		"QuakePaletteFile": "Resource",
		"QuakeWadFile": "Resource",
		"NetRadiantCustomGamePackConfig": "Resource",
		"NetRadiantCustomShader": "Resource",
	}

	for cls_name in runtime_classes:
		var expected_parent: String = runtime_classes[cls_name]
		assert_true(ClassDB.class_exists(cls_name), "%s should be registered in ClassDB" % cls_name)
		assert_true(
			ClassDB.is_parent_class(cls_name, expected_parent),
			"%s should inherit from %s" % [cls_name, expected_parent]
		)
		assert_true(ClassDB.can_instantiate(cls_name), "%s should be instantiable" % cls_name)


func test_editor_classes_registered_and_instantiable() -> void:
	var editor_classes := {
		"ResourceImporterQuakeMap": "ResourceImporter",
		"ResourceImporterQuakePalette": "ResourceImporter",
		"ResourceImporterQuakeWad": "ResourceImporter",
		"ResourceImporterQuakeWal": "ResourceImporter",
		"TrenchbroomEditorPlugin": "EditorPlugin",
	}

	for cls_name in editor_classes:
		var expected_parent: String = editor_classes[cls_name]
		assert_true(ClassDB.class_exists(cls_name), "%s should be registered in ClassDB under --editor" % cls_name)
		assert_true(
			ClassDB.is_parent_class(cls_name, expected_parent),
			"%s should inherit from %s" % [cls_name, expected_parent]
		)
		assert_true(ClassDB.can_instantiate(cls_name), "%s should be instantiable under --editor" % cls_name)


func test_enum_and_bitfield_constants() -> void:
	# TrenchbroomMap.BuildFlags
	assert_eq(TrenchbroomMap.UNWRAP_UV2, 1)
	assert_eq(TrenchbroomMap.SHOW_PROFILE_INFO, 2)
	assert_eq(TrenchbroomMap.DISABLE_SMOOTHING, 4)
	assert_eq(TrenchbroomMap.INCLUDE_CORDON_VOLUMES, 8)

	# TrenchbroomLocalConfig.Property
	assert_eq(TrenchbroomLocalConfig.PROPERTY_FGD_OUTPUT_FOLDER, 0)
	assert_eq(TrenchbroomLocalConfig.PROPERTY_TRENCHBROOM_GAME_CONFIG_FOLDER, 1)
	assert_eq(TrenchbroomLocalConfig.PROPERTY_NETRADIANT_CUSTOM_GAMEPACKS_FOLDER, 2)
	assert_eq(TrenchbroomLocalConfig.PROPERTY_MAP_EDITOR_GAME_PATH, 3)

	# TrenchbroomGameConfig.GameConfigVersion
	assert_eq(TrenchbroomGameConfig.CONFIG_LATEST, 0)
	assert_eq(TrenchbroomGameConfig.CONFIG_VERSION4, 1)
	assert_eq(TrenchbroomGameConfig.CONFIG_VERSION8, 2)
	assert_eq(TrenchbroomGameConfig.CONFIG_VERSION9, 3)

	# TrenchbroomTag.TagMatchType
	assert_eq(TrenchbroomTag.TAG_MATCH_TEXTURE, 0)
	assert_eq(TrenchbroomTag.TAG_MATCH_CLASSNAME, 1)

	# BlaziumFGDFile.TargetMapEditor
	assert_eq(BlaziumFGDFile.EDITOR_OTHER, 0)
	assert_eq(BlaziumFGDFile.EDITOR_TRENCHBROOM, 1)
	assert_eq(BlaziumFGDFile.EDITOR_JACK, 2)
	assert_eq(BlaziumFGDFile.EDITOR_NET_RADIANT_CUSTOM, 3)

	# BlaziumFGDSolidClass enums
	assert_eq(BlaziumFGDSolidClass.SPAWN_WORLDSPAWN, 0)
	assert_eq(BlaziumFGDSolidClass.SPAWN_MERGE_WORLDSPAWN, 1)
	assert_eq(BlaziumFGDSolidClass.SPAWN_ENTITY, 2)

	assert_eq(BlaziumFGDSolidClass.ORIGIN_AVERAGED, 0)
	assert_eq(BlaziumFGDSolidClass.ORIGIN_ABSOLUTE, 1)
	assert_eq(BlaziumFGDSolidClass.ORIGIN_RELATIVE, 2)
	assert_eq(BlaziumFGDSolidClass.ORIGIN_BRUSH, 3)
	assert_eq(BlaziumFGDSolidClass.ORIGIN_BOUNDS_CENTER, 4)
	assert_eq(BlaziumFGDSolidClass.ORIGIN_BOUNDS_MINS, 5)
	assert_eq(BlaziumFGDSolidClass.ORIGIN_BOUNDS_MAXS, 6)

	assert_eq(BlaziumFGDSolidClass.COLLISION_NONE, 0)
	assert_eq(BlaziumFGDSolidClass.COLLISION_CONVEX, 1)
	assert_eq(BlaziumFGDSolidClass.COLLISION_CONCAVE, 2)

	# BlaziumFGDModelPointClass.TargetMapEditor
	assert_eq(BlaziumFGDModelPointClass.EDITOR_GENERIC, 0)
	assert_eq(BlaziumFGDModelPointClass.EDITOR_TRENCHBROOM, 1)

	# NetRadiantCustomGamePackConfig.NetRadiantCustomMapType
	assert_eq(NetRadiantCustomGamePackConfig.MAP_TYPE_QUAKE_1, 0)
	assert_eq(NetRadiantCustomGamePackConfig.MAP_TYPE_QUAKE_3, 1)


func test_editor_project_settings_registered() -> void:
	assert_true(ProjectSettings.has_setting("blazium/trenchbroom/defaults_path"))
	assert_true(ProjectSettings.has_setting("blazium/trenchbroom/default_map_settings"))
	assert_true(ProjectSettings.has_setting("blazium/trenchbroom/default_inverse_scale_factor"))
	assert_true(ProjectSettings.has_setting("blazium/trenchbroom/model_point_class_save_path"))
	assert_almost_eq(float(ProjectSettings.get_setting("blazium/trenchbroom/default_inverse_scale_factor")), 32.0, 0.001)
