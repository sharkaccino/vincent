extends Control

@onready var carousel = get_parent()

var target_drag_type: String
var base_spacer_size = 0.0
var current_tween: Tween
var tween_target := 0.0
var real_target := 0.0
var is_end_cap := false

func _notification(type: int) -> void:
	if (type != NOTIFICATION_DRAG_END): return
	visible = false

func tween_to_size(new_size: float, instant: bool = false) -> void:
	if (tween_target == new_size && instant == false): return
	tween_target = new_size
	
	if current_tween != null:
		current_tween.kill()
	
	var target_size = Vector2(0,0)
	var margin = (base_spacer_size * 2)
	if (new_size == 0):
		margin = base_spacer_size
	
	var index = get_index()
	is_end_cap = true
	for i: int in range(index + 1, carousel.get_child_count()):
		var sibling_ahead = carousel.get_child(i)
		if (sibling_ahead.is_queued_for_deletion()): continue
		if (sibling_ahead.visible == false): continue
		is_end_cap = false
		break
	if (index == 0 || is_end_cap):
		margin -= base_spacer_size
	
	#var result = roundi(new_size + margin)
	var result = new_size + margin
	
	if (carousel.vertical):
		target_size.y = result
	else:
		target_size.x = result
	
	real_target = result
	
	if (instant):
		custom_minimum_size = target_size
	else:
		var tree = get_tree()
		current_tween = tree.create_tween()
		current_tween.set_trans(Tween.TRANS_EXPO)
		current_tween.set_ease(Tween.EASE_OUT)
		current_tween.tween_property(
			self, 
			"custom_minimum_size", 
			target_size, 
			0.2
		)

func on_drag_announced(type: String) -> void:
	if (type != target_drag_type): return
	visible = true
	
func _ready() -> void:
	target_drag_type = carousel.get_parent().get_meta("drag_type")
	var currently_dragging = StateManager.dragging
	var same_type = StateManager.current_drag_type == target_drag_type
	if (not currently_dragging || not same_type):
		visible = false
	
	if (carousel is SplitContainer):
		if (carousel.vertical):
			var stylebox = Utils.get_theme_stylebox(carousel, "split_bar_background")
			add_theme_stylebox_override("panel", stylebox)
		else:
			var stylebox = Utils.get_theme_stylebox(carousel, "split_bar_background")
			add_theme_stylebox_override("panel", stylebox)
	
	base_spacer_size = get_meta("_separation")
	
	# set starting size of spacer
	#if (has_meta("_expand_immediate")):
		#if (carousel.vertical):
			#tween_to_size.call_deferred(StateManager.current_drag_data.size.y, true)
		#else:
			#tween_to_size.call_deferred(StateManager.current_drag_data.size.x, true)
	#else:
	tween_to_size(0, true)
	
	size_flags_horizontal = Control.SIZE_FILL
	size_flags_vertical = Control.SIZE_FILL

	StateManager.drag_announced.connect(on_drag_announced)
