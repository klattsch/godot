extends SceneTree
## Headless check that the baker works end-to-end:
##
##   godot --headless -s test/bake_test.gd
##
## Bakes voice_lines.csv to a scratch directory and asserts every row produced
## a RIFF WAV. Needs Node.js, like any bake.

const OUT_DIR := "res://.bake_test_out"


func _initialize() -> void:
	var failures := 0

	var count := KlattschBaker.bake("res://voice_lines.csv", OUT_DIR)
	if count <= 0:
		push_error("bake returned %d" % count)
		failures += 1

	var dir := DirAccess.open(OUT_DIR)
	var wavs: PackedStringArray = dir.get_files() if dir else PackedStringArray()
	if wavs.size() != count:
		push_error("expected %d WAVs, found %d" % [count, wavs.size()])
		failures += 1
	for wav in wavs:
		var f := FileAccess.open(OUT_DIR.path_join(wav), FileAccess.READ)
		var magic := f.get_buffer(4).get_string_from_ascii() if f else ""
		if magic != "RIFF":
			push_error("%s is not a WAV (magic: %s)" % [wav, magic])
			failures += 1

	# Scratch cleanup so the test never dirties the project.
	if dir:
		for wav in wavs:
			dir.remove(wav)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(OUT_DIR))

	if failures == 0:
		print("PASS: baked %d line(s)" % count)
	quit(1 if failures else 0)
