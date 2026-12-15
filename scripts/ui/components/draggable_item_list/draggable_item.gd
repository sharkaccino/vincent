extends Control

var _target_drag_type: String
var _current_tween: Tween
var _tween_target := 0.0

func _get_drag_data(at_position: Vector2) -> Variant:
	if (_target_drag_type == null): return
	
	# set up preview drag item
	var root_center = Control.new()
	var preview_node = duplicate()
	preview_node.propagate_call("set_script", [null])
	root_center.add_child(preview_node)
	set_drag_preview(root_center)
	
	preview_node.modulate.a = 0.5
	preview_node.position = (at_position) * -1
	preview_node.set_deferred("size", size)
	
	var iterate = 0
	var counted = 0
	var carousel = get_parent()
	while (iterate < carousel.get_child_count()):
		var child = carousel.get_child(iterate)
		
		if (not child.has_meta(DraggableItemCarousel._spacer_id)):
			counted += 1
		if (child == self):
			break
		
		iterate += 1
	
	var drag_data = {
		node = self,
		index = counted,
		preview = preview_node,
		size = size,
		pos = preview_node.position
	}
	
	StateManager.announce_drag(_target_drag_type, drag_data)
	
	return drag_data

func tween_to_size(new_size: float, instant: bool = false) -> void:
	if (_tween_target == new_size && instant == false): return
	_tween_target = new_size
	
	if _current_tween != null:
		_current_tween.kill()
	
	var target_size = Vector2(0,0)
	
	var carousel = get_parent()
	if (carousel.vertical):
		target_size.y = new_size
	else:
		target_size.x = new_size
	
	if (instant):
		custom_minimum_size = target_size
	else:
		var tree = get_tree()
		_current_tween = tree.create_tween()
		_current_tween.set_trans(Tween.TRANS_EXPO)
		_current_tween.set_ease(Tween.EASE_OUT)
		_current_tween.tween_property(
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
