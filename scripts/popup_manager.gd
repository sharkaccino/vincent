extends Node

# TODO: docs

# TODO: rename this to WindowManager

# TODO: update to allow popup messages within subwindows

# TODO: ensure only 1 subwindow is open at a time

# TODO: move opening/closing logic to this manager

# TODO: generic popup message generator
func create_popup(type: Enums.PopupType = Enums.PopupType.INFO) -> void:
	pass

# TODO: rename this to create_subwindow
func create(scene_name: String) -> Window:
	var template = get_tree().current_scene.get_node("%PopupWindowTemplate")
	var new_popup = template.duplicate()
	new_popup.set_meta("target_scene", scene_name)
	return new_popup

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
