@tool
class_name KlattschBaker
extends RefCounted
## Bakes dialog lines from a CSV into WAV files with the klattsch CLI.
##
## CSV columns: id, voice, text
##   id     output filename (id.wav)
##   voice  klattsch directives prepended to the line, e.g. "b95 r180"
##   text   an ARPABET phoneme string
##
## Requires Node.js; baking invokes the klattsch CLI through npx.

const KLATTSCH_PACKAGE := "klattsch@0.7"
const DEFAULT_CSV := "res://voice_lines.csv"
const DEFAULT_OUT_DIR := "res://voice"


## Bakes every row of the CSV. Returns the number of lines baked, or -1 on error.
static func bake(csv_path := DEFAULT_CSV, out_dir := DEFAULT_OUT_DIR) -> int:
	var file := FileAccess.open(csv_path, FileAccess.READ)
	if file == null:
		push_error("klattsch: cannot open %s (%s)" % [csv_path, error_string(FileAccess.get_open_error())])
		return -1

	var header := file.get_csv_line()
	var id_col := header.find("id")
	var voice_col := header.find("voice")
	var text_col := header.find("text")
	if id_col == -1 or text_col == -1:
		push_error("klattsch: %s needs 'id' and 'text' columns (header is: %s)" % [csv_path, ", ".join(header)])
		return -1

	var abs_out := ProjectSettings.globalize_path(out_dir)
	DirAccess.make_dir_recursive_absolute(abs_out)

	var count := 0
	while file.get_position() < file.get_length():
		var row := file.get_csv_line()
		if row.size() <= text_col or row[id_col].strip_edges().is_empty():
			continue  # blank/short row
		var id := row[id_col].strip_edges()
		var voice := row[voice_col].strip_edges() if voice_col != -1 and row.size() > voice_col else ""
		var phonemes := (voice + " " + row[text_col].strip_edges()).strip_edges()
		var out_path := abs_out.path_join(id + ".wav")
		if not _run_cli(phonemes, out_path):
			return -1
		print("klattsch: baked %s" % out_path)
		count += 1
	return count


## Renders one phoneme string to a WAV file. Returns true on success.
static func _run_cli(phonemes: String, out_path: String) -> bool:
	var args := PackedStringArray(["--yes", KLATTSCH_PACKAGE, phonemes, out_path])
	var output := []
	var exit_code: int
	if OS.get_name() == "Windows":
		# npx is a batch file, so it has to go through the command interpreter.
		var win_args := PackedStringArray(["/c", "npx"])
		win_args.append_array(args)
		exit_code = OS.execute("cmd.exe", win_args, output, true)
	else:
		exit_code = OS.execute("npx", args, output, true)
	if exit_code != 0:
		push_error("klattsch: npx exited with %d for \"%s\"\n%s" % [exit_code, phonemes, "".join(PackedStringArray(output))])
		if exit_code == -1:
			push_error("klattsch: is Node.js installed? The bake shells out to npx.")
		return false
	return true
