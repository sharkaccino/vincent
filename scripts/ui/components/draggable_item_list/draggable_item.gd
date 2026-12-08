extends Control

var target_drag_type: String

func _notification(what: int) -> void:
	if (target_drag_type == null): return
	if (what != NOTIFICATION_DRAG_END): return
	visible = true

func _get_drag_data(at_position: Vector2) -> Variant:
	if (target_drag_type == null): return
	
	# set up preview drag item
	var root_center = Control.new()
	var first_child = get_child(0)
	var preview_node = first_child.duplicate()
	preview_node.modulate.a = 0.5
	preview_node.size = first_child.size
	preview_node.position = (at_position - first_child.position) * -1
	root_center.add_child(preview_node)
	set_drag_preview(root_center)
	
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
		size = size,
		pos = preview_node.position
	}
	
	StateManager.announce_drag(target_drag_type, drag_data)
	
	# set this node (the one in the carousel) to be invisible
	# otherwise there'd be two of them on screen at the same time
	# and that'd probably be really confusing
	visible = false

	return drag_data

func _ready() -> void:
	var scroller = get_parent().get_parent()
	if (scroller == null): return
	if (scroller.has_meta("drag_type") == false): return
	
	var drag_type = scroller.get_meta("drag_type")
	target_drag_type = drag_type
