extends Control

var _target_drag_type: String
var current_tween: Tween
var tween_target := 0.0
var real_target := 0.0

# this function is separate from _get_drag_data to 
# make it easier for other scripts to manually 
# activate dragging on this node if needed.
func start_drag() -> Dictionary:
	if (_target_drag_type == null): return {}
	
	var at_position = get_local_mouse_position()
	
	# set up preview drag item
	var root_center = Control.new()
	var preview_node = duplicate(DUPLICATE_DEFAULT - DUPLICATE_SCRIPTS)
	root_center.add_child(preview_node)
	set_drag_preview(root_center)
	
	preview_node.modulate.a = 0.5
	preview_node.position = (at_position) * -1
	preview_node.set_deferred("size", size)
	
	var last_spacer = 0
	var carousel = get_parent()
	for child in carousel.get_children():
		if (child.has_meta(DraggableItemCarousel._spacer_id)):
			last_spacer = child.get_index()
		elif (child == self):
			break
	
	var drag_data = {
		node = self,
		carousel = carousel,
		index = last_spacer,
		preview = preview_node,
		size = size,
		pos = preview_node.position
	}
	
	StateManager.announce_drag(_target_drag_type, drag_data)
	
	return drag_data

func _get_drag_data(_at_position: Vector2) -> Variant:
	var drag_data = start_drag()
	if (drag_data == {}): return null
	return drag_data

func tween_to_size(new_size: float, instant: bool = false) -> void:
	if (tween_target == new_size && instant == false): return
	tween_target = new_size
	
	if current_tween != null:
		current_tween.kill()
	
	var target_size = Vector2(0,0)
	
	#var result = roundi(new_size)
	var result = new_size
	
	var carousel = get_parent()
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

func _ready() -> void:
	var scroller = get_parent().get_parent()
	if (scroller == null): return
	if (scroller.has_meta("drag_type") == false): return
	
	var drag_type = scroller.get_meta("drag_type")
	_target_drag_type = drag_type
