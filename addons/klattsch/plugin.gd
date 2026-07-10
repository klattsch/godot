@tool
extends EditorPlugin

const MENU_ITEM := "Bake klattsch dialog"


func _enter_tree() -> void:
	add_tool_menu_item(MENU_ITEM, _bake)


func _exit_tree() -> void:
	remove_tool_menu_item(MENU_ITEM)


func _bake() -> void:
	var count := KlattschBaker.bake()
	if count >= 0:
		print("klattsch: baked %d line(s) to %s" % [count, KlattschBaker.DEFAULT_OUT_DIR])
		# Pick up the new WAVs so they import without an editor restart.
		EditorInterface.get_resource_filesystem().scan()
