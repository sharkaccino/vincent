extends Window

var scene_template: PackedScene
var popup_contents: Control
var current_focus: Control

func match_window_size() -> void:
	size = popup_contents.get_size()

func reset_contents() -> void:
	if (popup_contents != null):
		popup_contents.queue_free()
	
	popup_contents = scene_template.instantiate()
	add_child(popup_contents)
	
	match_window_size()
	
	if (unresizable):
		popup_contents.resized.connect(match_window_size)
	else:
		min_size = popup_contents.get_combined_minimum_size()
		popup_contents.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func on_about_to_popup() -> void:
	reset_contents()
	
	# set starting position of popup to center of main window
	var main_window = get_tree().get_root()
	position.x = main_window.position.x + (float(main_window.size.x) / 2) - (float(size.x) / 2)
	position.y = main_window.position.y + (float(main_window.size.y) / 2) - (float(size.y) / 2)

func _input(event: InputEvent):
	if (current_focus == null): return
	
	if (event is InputEventMouseButton and event.is_pressed()):
		var local = current_focus.make_input_local(event)
		if (Rect2(Vector2(0,0), current_focus.size).has_point(local.position) == false):
			if (current_focus is SpinBox):
				current_focus.get_line_edit().release_focus()
			else:
				current_focus.release_focus()
			current_focus = null

func on_focus_change(node) -> void:
	if (node is SpinBox || node is LineEdit):
		current_focus = node

func on_visibility_changed() -> void:
	if (visible):
		grab_focus()

func _ready() -> void:
	var target = get_meta("target_scene")
	if (target.length() == 0): return
	
	scene_template = load(target) as PackedScene
	
	about_to_popup.connect(on_about_to_popup)
	visibility_changed.connect(on_visibility_changed)
	close_requested.connect(hide)
	gui_focus_changed.connect(on_focus_change)
