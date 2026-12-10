class_name DraggableItemCarousel

var _spacer_template: PackedScene = preload("res://scenes/components/draggable_item_spacer.tscn")
static var _spacer_id := "_list_spacer"

var _carousel: Control
var _target_drag_type: String
var _dragging := false
var _mouse_filter_states: Array[Dictionary] = []
var _spacers: Array[Control] = []
var _separation := 0
var _drop_pos: int = 0

func relay_notification(what: int) -> void:
	if (what != Node.NOTIFICATION_DRAG_END): return
	if (StateManager.current_drag_type != _target_drag_type): return
	
	var dragged_node = StateManager.current_drag_data.node
	if (dragged_node.get_parent() == _carousel):
		dragged_node.visible = true
	
	set_dragging(false)

func relay_can_drop_data(_at_position: Vector2, _data: Variant) -> bool:
	return (_dragging && StateManager.current_drag_type == _target_drag_type)

func relay_drop_data(_at_position: Vector2, data: Variant) -> void:
	if (data.node.get_parent() != _carousel):
		data.node.reparent(_carousel)
	_carousel.move_child(data.node, _drop_pos)
	
	data.node.visible = true
	
	if (_carousel is SplitContainer):
		_carousel.split_offsets = calc_split_offsets(_carousel.get_children())

func recalc_drop_pos() -> void:
	if (_dragging == false): return
	if (StateManager.current_drag_type != _target_drag_type): return
	
	var mouse_pos = _carousel.get_local_mouse_position()
	var drag_offset: Vector2 = StateManager.current_drag_data.pos
	var item_start: Vector2 = (mouse_pos + drag_offset)
	#var item_start: Vector2 = mouse_pos
	var item_size: Vector2 = StateManager.current_drag_data.size
	
	var carousel_rect = _carousel.get_rect()
	carousel_rect.position = Vector2(0,0)
	
	var vis_sibling_offset: float = 0
	var last_spacer = _spacers[0]
	
	for spacer in _spacers:
		spacer.tween_to_size(0)
	
	if (carousel_rect.has_point(mouse_pos) == false):
		return
	
	_drop_pos = 0
	var position_found = false
	
	for child: Control in _carousel.get_children():
		if (not child.visible): continue
		
		if (child.has_meta(_spacer_id)):
			last_spacer = child
			_drop_pos = last_spacer.get_index()
			vis_sibling_offset += child.base_spacer_size
			continue
		
		if (_carousel.vertical):
			if ((vis_sibling_offset + (child.size.y / 2)) >= item_start.y):
				last_spacer.tween_to_size(item_size.y)
				position_found = true
				break
			
			vis_sibling_offset += child.size.y
		else:
			if ((vis_sibling_offset + (child.size.x / 2)) >= item_start.x):
				last_spacer.tween_to_size(item_size.x)
				position_found = true
				break
				
			vis_sibling_offset += child.size.x
	
	
	if (position_found == true): return
	
	# if we've reached this point, the cursor
	# should be at the end of the item list
	if (_carousel.vertical):
		last_spacer.tween_to_size(item_size.y)
	else:
		last_spacer.tween_to_size(item_size.x)

func relay_input(event: InputEvent) -> void:
	if (event is not InputEventMouseMotion): return
	recalc_drop_pos()

func calc_split_offsets(nodes: Array[Node]) -> Array[int]:
	if (_carousel is not SplitContainer): return []
	
	var offsets: Array[int] = []
	var current_offset: int = 0
	for child in nodes:
		if (not child.visible): continue
		if (child.has_meta(_spacer_id)): continue
		if (_carousel.vertical):
			current_offset += child.size.y
		else:
			current_offset += child.size.x
		
		offsets.append(current_offset)
		current_offset += _separation
		
	return offsets

func set_dragging(dragging: bool) -> void:
	# enable (or disable) mouse inputs for all non-spacer nodes in the carousel
	# this ensures the contents of the node do not interfere with drop targets
	_dragging = dragging
	for data in _mouse_filter_states:
		if (dragging):
			data.node.set_mouse_filter(Control.MOUSE_FILTER_IGNORE)
		else:
			data.node.set_mouse_filter(data.filter_mode)
	
	if (dragging):
		if (_carousel is SplitContainer):
			_carousel.collapsed = true
			_carousel.dragger_visibility = SplitContainer.DRAGGER_HIDDEN_COLLAPSED
			
			for child: Control in _carousel.get_children():
				if (child.has_meta(_spacer_id)): continue
				if (child.visible == false): continue
				child.custom_minimum_size = child.size
		elif (_carousel is BoxContainer):
			_carousel.add_theme_constant_override("separation", 0)
	else:
		if (_carousel is SplitContainer):
			var offsets = calc_split_offsets(_carousel.get_children())
			
			_carousel.collapsed = false
			_carousel.dragger_visibility = SplitContainer.DRAGGER_VISIBLE
			
			for child: Control in _carousel.get_children():
				if (child.has_meta(_spacer_id)): continue
				child.custom_minimum_size = Vector2(0, 0)
			
			_carousel.split_offsets = offsets
		elif (_carousel is BoxContainer):
			_carousel.add_theme_constant_override("separation", _separation)

func rebuild_spacers() -> void:
	_spacers.clear()
	
	for child in _carousel.get_children():
		if (child.has_meta(_spacer_id)):
			child.queue_free()
	
	var template: Control = _spacer_template.instantiate()
	template.propagate_call("set_meta", [_spacer_id, true])
	template.set_meta("_separation", _separation)
	
	var last_spacer: Control = template
	var signal_sent = false
	
	for child in _carousel.get_children():
		if (not child.visible): continue
		if (child.has_meta(_spacer_id)): continue
		
		var index = child.get_index()
		var send_signal = false
		
		if (_dragging):
			var same_drag_type = StateManager.current_drag_type == _target_drag_type
			if (same_drag_type):
				var iterate = index + 1
				while (iterate < _carousel.get_child_count()):
					var next_sibling = _carousel.get_child(iterate)
					iterate += 1
					
					if (next_sibling.is_queued_for_deletion()): continue
					if (next_sibling.visible): break
					if (next_sibling == StateManager.current_drag_data.node):
						send_signal = true
						break
				
		var spacer = template.duplicate()
		if (send_signal):
			spacer.set_meta("_expand_immediate", true)
			signal_sent = true
		
		child.add_sibling(spacer)
		_spacers.append(spacer)
		last_spacer = spacer
	
	if (_dragging and (not signal_sent)):
		template.set_meta("_expand_immediate", true)
	
	_carousel.add_child(template)
	_carousel.move_child(template, 0)
	_spacers.append(template)
	
	if (_carousel.vertical):
		last_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	else:
		last_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func on_child_visibility_change() -> void:
	rebuild_spacers()

func rebuild_filter_states() -> void:
	_mouse_filter_states.clear()
	
	for child: Control in _carousel.get_children():
		if (child.has_meta(_spacer_id)):
			child.queue_free()
			continue
			
		var connected = child.is_connected(
			"visibility_changed", 
			on_child_visibility_change
		)
		
		if (not connected):
			child.visibility_changed.connect(on_child_visibility_change)
			
			
	if (_carousel.get_child_count() == 0): return
	
	for child: Control in _carousel.find_children("*", "", true):
		_mouse_filter_states.append({
			node = child,
			filter_mode = child.mouse_filter
		})
	
	rebuild_spacers()

# we have to defer the function calls in
# both of the following event handlers
# because otherwise we create a race
# condition that results in all of the
# items in the carousel to be permanently
# unselectable after moving a node. 
# 
# also godot throws a fit about nodes 
# still being set up if you move one to 
# a different carousel.

func child_added(child: Node) -> void:
	if (child.has_meta(_spacer_id)): return
	if (child.owner == null): return
	rebuild_filter_states.call_deferred()

func child_removed(child: Node) -> void:
	if (child.has_meta(_spacer_id)): return
	if (child.owner == null): return
	rebuild_filter_states.call_deferred()

func drag_announced(type: String) -> void:
	if (type != _target_drag_type): return
	set_dragging(true)
	
	# set this node (the one in the carousel) to be invisible
	# otherwise there'd be two of them on screen at the same time
	# and that'd probably be really confusing
	StateManager.current_drag_data.node.visible = false

func _init(carousel: Control, drag_type: String):
	_carousel = carousel
	_target_drag_type = drag_type
	
	var scroller = _carousel.get_parent()
	var v_scrollbar = scroller.get_v_scroll_bar()
	var h_scrollbar = scroller.get_h_scroll_bar()
	
	if (carousel is SplitContainer):
		if (carousel.vertical):
			_separation = Utils.get_theme_constant(_carousel, "separation")
		else:
			_separation = Utils.get_theme_constant(_carousel, "separation")
	
	if (_carousel is BoxContainer):
		var sep = Utils.get_theme_constant(_carousel, "separation")
		_separation = sep
		
	rebuild_filter_states()
	
	_carousel.child_entered_tree.connect(child_added)
	_carousel.child_exiting_tree.connect(child_removed)
	v_scrollbar.value_changed.connect(func(_v):
		recalc_drop_pos()
	)
	h_scrollbar.value_changed.connect(func(_v):
		recalc_drop_pos()
	)
	StateManager.drag_announced.connect(drag_announced)
