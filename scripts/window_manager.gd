extends Node

# TODO: docs

# TODO: ensure only 1 subwindow is open at a time

# TODO: move opening/closing logic to this manager

var subwindow_script: GDScript = preload("res://scripts/ui/subwindow.gd")
var subwindows: Array[Window] = []

enum PopupType {
	INFO,
	WARN,
	ERROR
}

# TODO: generic popup message generator
func create_popup(type: PopupType = PopupType.INFO) -> void:
	pass

func create_subwindow(scene_name: String) -> Window:
	var subwindow = Window.new()
	subwindow.set_script(subwindow_script)
	subwindow.disable_3d = true
	subwindow.visible = false
	subwindow.set_meta("target_scene", scene_name)
	
	subwindow.about_to_popup.connect(dim_main_window)
	subwindow.visibility_changed.connect(func(): dim_check())
	
	subwindows.append(subwindow)
	return subwindow

func dim_check() -> void:
	for subwindow in subwindows:
		if (subwindow.visible): return
	undim_main_window()

func dim_main_window() -> void:
	var tree = get_tree()
	var tween = tree.create_tween()
	var target = tree.current_scene
	get_viewport().gui_disable_input = true
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(target, "modulate", Color(0.6, 0.6, 0.6, 1), 0.5)

func undim_main_window() -> void:
	var tree = get_tree()
	var tween = tree.create_tween()
	var target = tree.current_scene
	get_viewport().gui_disable_input = false
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(target, "modulate", Color(1,1,1,1), 0.5)
