extends Control

@onready var spacer: Panel = get_parent()
@onready var carousel = spacer.get_parent()

var target_drag_type: String
var is_vertical = false
var base_spacer_size = 0.0
var current_tween: Tween
var tween_target := 0.0

var prev_sibling: Control = null
var next_sibling: Control = null

func _notification(type: int) -> void:
	if (type != NOTIFICATION_DRAG_END): return
	spacer.visible = false

func tween_to_size(new_size: float, instant: bool) -> void:
	prints("tween:", new_size, instant)
	if current_tween != null:
		current_tween.kill()
	
	var target_size = Vector2(0,0)
	var margin = (base_spacer_size * 2)
	if (new_size == 0):
		margin = base_spacer_size
	
	print("is first: ", spacer.has_meta("_is_first"))
	if (spacer.has_meta("_is_first")):
		margin -= base_spacer_size
	
	if (is_vertical):
		target_size.y = new_size + margin
	else:
		target_size.x = new_size + margin
		
	prints("set size:", target_size)
	
	if (instant):
		spacer.custom_minimum_size = target_size
	else:
		var tree = get_tree()
		current_tween = tree.create_tween()
		current_tween.set_trans(Tween.TRANS_EXPO)
		current_tween.set_ease(Tween.EASE_OUT)
		current_tween.tween_property(
			spacer, 
			"custom_minimum_size", 
			target_size, 
			0.2
		)

func set_tween_target(target: float, instant: bool = false) -> void:
	if tween_target == target: return
	tween_target = target
	tween_to_size(target, instant)

func _can_drop_data(_a, data: Variant) -> bool:
	var dragging = StateManager.dragging
	var drag_type_valid = StateManager.current_drag_type == target_drag_type
	if (StateManager.dragging && drag_type_valid):
		if (is_vertical):
			set_tween_target(data.size.y)
		else:
			set_tween_target(data.size.x)
		return true
	return false

func _drop_data(_a, data: Variant) -> void:
	carousel.move_child(data.node, spacer.get_index())

func on_prev_sibling_resized() -> void:
	var sibling_rect := prev_sibling.get_rect()
	if (is_vertical):
		offset_top = -(sibling_rect.size.y / 2)
	else:
		offset_left = -(sibling_rect.size.x / 2)

func on_next_sibling_resized() -> void:
	var sibling_rect := next_sibling.get_rect()
	if (is_vertical):
		offset_bottom = (sibling_rect.size.y / 2)
	else:
		offset_right = (sibling_rect.size.x / 2)

# TODO: not sure if this is necessary? 
# godot might already handle signal disconnects
# automatically, but just to be sure, i'm adding 
# this anyway. plus it's only like 4 lines of code
func _exit_tree() -> void:
	if (prev_sibling != null):
		prev_sibling.resized.disconnect(on_prev_sibling_resized)
	if (next_sibling != null):
		next_sibling.resized.disconnect(on_next_sibling_resized)

func on_mouse_leave() -> void:
	if (not StateManager.dragging): return
	if (StateManager.current_drag_type != target_drag_type): return
	set_tween_target(0)

func on_drag_announced(type: String) -> void:
	if (type != target_drag_type): return
	spacer.visible = true

func get_siblings() -> void:
	# iterate over siblings to find the index 
	# of the nearest *visible* node in the tree
	var spacer_index = spacer.get_index()
	var test_prev_index = (spacer_index - 1)
	while (test_prev_index >= 0):
		var test_sibling = carousel.get_child(test_prev_index)
		
		if (test_sibling.visible == false):
			test_prev_index -= 1
		else:
			if (prev_sibling != null):
				var connected = prev_sibling.resized.is_connected(on_prev_sibling_resized)
				if (connected): prev_sibling.resized.disconnect(on_prev_sibling_resized)
			prev_sibling = test_sibling
			on_prev_sibling_resized()
			prev_sibling.resized.connect(on_prev_sibling_resized)
			break
	
	var test_next_index = (spacer_index + 1)
	var limit = carousel.get_child_count()
	while (test_next_index < limit):
		var test_sibling = carousel.get_child(test_next_index)
		
		if (test_sibling.visible == false):
			test_next_index += 1
		else:
			if (next_sibling != null):
				var connected = next_sibling.resized.is_connected(on_next_sibling_resized)
				if (connected): next_sibling.resized.disconnect(on_next_sibling_resized)
			next_sibling = test_sibling
			on_next_sibling_resized()
			next_sibling.resized.connect(on_next_sibling_resized)
			break

func _ready() -> void:
	target_drag_type = carousel.get_parent().get_meta("drag_type")
	var currently_dragging = StateManager.dragging
	var same_type = StateManager.current_drag_type == target_drag_type
	if (not currently_dragging || not same_type):
		spacer.visible = false
	
	if (carousel is SplitContainer):
		if (carousel.vertical):
			is_vertical = true
			
			var stylebox = Utils.get_theme_stylebox(carousel, "split_bar_background")
			spacer.add_theme_stylebox_override("panel", stylebox)
			
			var grabber_size = Utils.get_theme_constant(carousel, "separation")
			base_spacer_size = grabber_size
		else:
			var stylebox = Utils.get_theme_stylebox(carousel, "split_bar_background")
			spacer.add_theme_stylebox_override("panel", stylebox)
			
			var grabber_size = Utils.get_theme_constant(carousel, "separation")
			base_spacer_size = grabber_size
	
	elif (carousel is BoxContainer):
		is_vertical = carousel.vertical
		
		base_spacer_size = spacer.get_meta("_box_container_spacing")
	
	# set starting size of spacer
	if (spacer.has_meta("_expand_immediate")):
		if (is_vertical):
			set_tween_target(StateManager.current_drag_data.size.y, true)
		else:
			set_tween_target(StateManager.current_drag_data.size.x, true)
	else:
		tween_to_size(0, true)
	
	spacer.size_flags_horizontal = Control.SIZE_FILL
	spacer.size_flags_vertical = Control.SIZE_FILL
	
	offset_left = 0.0
	offset_top = 0.0
	offset_right = 0.0
	offset_bottom = 0.0
	
	get_siblings()
	
	spacer.get_parent().child_order_changed.connect(get_siblings)
	mouse_exited.connect(on_mouse_leave)
	StateManager.drag_announced.connect(on_drag_announced)
