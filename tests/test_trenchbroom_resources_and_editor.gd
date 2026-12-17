extends AutoworkTest

const VALID_MAP_PATH := "res://tests/fixtures/valid_valve220.map"
const PALETTE_PATH := "res://tests/fixtures/test_palette.pal"


func _before_each() -> void:
	note_orphan_baseline()


func _after_each() -> void:
	free_all()
	assert_no_new_orphans("No orphan instances should remain after resources/editor test")


func test_quake_map_file_resource() -> void:
	var map_file: QuakeMapFile = QuakeMapFile.new()
	assert_eq(map_file.get_revision(), 0, "Default revision should be 0")
	assert_eq(map_file.get_map_data(), "", "Default map_data should be empty")

	var raw_text: String = FileAccess.get_file_as_string(VALID_MAP_PATH)
	assert_false(raw_text.is_empty(), "Fixture map file should be readable")

	map_file.set_revision(4)
	map_file.set_map_data(raw_text)
	assert_eq(map_file.get_revision(), 4)
	assert_string_contains(map_file.get_map_data(), "worldspawn")
	assert_string_contains(map_file.get_map_data(), "info_player_start")


func test_quake_palette_file_from_fixture_bytes() -> void:
	var pal: QuakePaletteFile = QuakePaletteFile.new()
	assert_eq(pal.get_colors().size(), 0, "Default palette colors should be empty")

	var raw_bytes: PackedByteArray = FileAccess.get_file_as_bytes(PALETTE_PATH)
	assert_eq(raw_bytes.size(), 768, "Quake palette fixture must be exactly 768 bytes (256 RGB triplets)")

	var colors: PackedColorArray = PackedColorArray()
	colors.resize(256)
	for i in range(256):
		var r: float = float(raw_bytes[i * 3]) / 255.0
		var g: float = float(raw_bytes[i * 3 + 1]) / 255.0
		var b: float = float(raw_bytes[i * 3 + 2]) / 255.0
		colors[i] = Color(r, g, b, 1.0)

	pal.set_colors(colors)
	var stored: PackedColorArray = pal.get_colors()
	assert_eq(stored.size(), 256)
	assert_almost_eq(stored[0].r, 0.0, 0.005)
	assert_almost_eq(stored[0].g, 1.0, 0.005)
	assert_almost_eq(stored[255].r, 1.0, 0.005)
	assert_almost_eq(stored[255].g, 0.0, 0.005)


func test_quake_wad_file_resource() -> void:
	var wad: QuakeWadFile = QuakeWadFile.new()
	assert_eq(wad.get_textures(), {}, "Default WAD textures dictionary should be empty")

	var img: Image = Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.2, 0.6, 0.9, 1.0))
	var tex: ImageTexture = ImageTexture.create_from_image(img)

	wad.set_textures({"brick01": tex})
	var stored: Dictionary = wad.get_textures()
	assert_eq(stored.size(), 1)
	assert_has(stored, "brick01")
	assert_same(stored["brick01"], tex)


func test_editor_importers_instantiate() -> void:
	var importer_names := [
		"ResourceImporterQuakeMap",
		"ResourceImporterQuakePalette",
		"ResourceImporterQuakeWad",
		"ResourceImporterQuakeWal",
	]
	for imp_name in importer_names:
		var imp: Object = ClassDB.instantiate(imp_name)
		assert_not_null(imp, "%s should instantiate under --editor" % imp_name)
		assert_is(imp, "ResourceImporter", "%s should inherit ResourceImporter" % imp_name)


func test_trenchbroom_editor_plugin_instantiates_and_handles_callbacks() -> void:
	var plugin: Object = ClassDB.instantiate("TrenchbroomEditorPlugin")
	assert_not_null(plugin, "TrenchbroomEditorPlugin should instantiate under --editor")
	autofree(plugin)
	assert_is(plugin, "EditorPlugin")

	assert_has_method(plugin, "_on_build_progress")
	assert_has_method(plugin, "_on_build_finished")
	assert_has_method(plugin, "_on_build_failed")

	# Callbacks should execute safely even before entering the editor dock tree
	plugin.call("_on_build_progress", "parsing", 0.5)
	plugin.call("_on_build_finished")
	plugin.call("_on_build_failed")
	pass_test("TrenchbroomEditorPlugin callbacks executed safely")
