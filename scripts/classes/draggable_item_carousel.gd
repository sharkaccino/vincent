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
var _drop_size: float = 0
var _temp_drag_sibling: Control = null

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
	rebuild_spacers()
	
	if (_carousel is SplitContainer):
		if (_carousel.vertical):
			data.node.custom_minimum_size.y = _drop_size
			data.node.size.y = _drop_size
		else:
			data.node.custom_minimum_size.x = _drop_size
			data.node.size.x = _drop_size
		_carousel.split_offsets = calc_split_offsets(_carousel.get_children())

# TODO: add instant arg to be used by rebuild_spacers()

func recalc_drop_pos_split_container() -> void:
	var mouse_pos = _carousel.get_local_mouse_position()
	var drag_offset: Vector2 = StateManager.current_drag_data.pos
	var item_start_pos: Vector2 = (mouse_pos + drag_offset)
	var item_start = 0
	if (_carousel.vertical):
		item_start = item_start_pos.y
	else:
		item_start = item_start_pos.x

	var carousel_rect = _carousel.get_rect()
	carousel_rect.position = Vector2(0,0)
	
	var drag_preview_size = StateManager.current_drag_data.size
	
	for child: Control in _carousel.get_children():
		if (not child.visible): continue
		if (child.has_meta(_spacer_id)):
			child.tween_to_size(0)
			continue
		child.tween_to_size(child.get_meta("_temp_pre_drag_size"))
	
	if (StateManager.current_drag_data.node.get_parent() == _carousel):
		StateManager.tween_drag_preview_size(drag_preview_size)
	
	if (carousel_rect.has_point(mouse_pos) == false):
		return
	
	_drop_pos = 0
	var last_spacer: Control = null
	var nearest_item: Control = null
	var nearest_spacer: Control = null
	var total_offset = 0
	
	for child: Control in _carousel.get_children():
		if (not child.visible): continue
		if (child.has_meta(_spacer_id)):
			_drop_pos = child.get_index()
			
			if (last_spacer != null):
				total_offset += child.base_spacer_size
			
			last_spacer = child
			
			if (nearest_item != null):
				nearest_spacer = child
				break
			continue
		
		var pre_drag_size = child.get_meta("_temp_pre_drag_size")
		var full_add_offset = total_offset + pre_drag_size
		var half_add_offset = total_offset + (pre_drag_size / 2)
		
		if (half_add_offset >= item_start):
			# held item is over first half of this target
			nearest_item = child
			nearest_spacer = last_spacer
			break
		elif (full_add_offset >= item_start):
			# held item is over second half of this target
			# we need to find the next spacer, so we wont
			# break the loop yet
			nearest_item = child
		else:
			total_offset = full_add_offset

	if (nearest_item == null || nearest_spacer == null): return
		
	var near_item_size = (nearest_item.get_meta("_temp_pre_drag_size") / 2)
	nearest_item.tween_to_size(near_item_size - _separation)
	nearest_spacer.tween_to_size(near_item_size)
	
	if (_carousel.vertical):
		drag_preview_size.y = near_item_size
	else:
		drag_preview_size.x = near_item_size
	
	_drop_size = near_item_size
	
	StateManager.tween_drag_preview_size.call_deferred(drag_preview_size)

func recalc_drop_pos_box_container() -> void:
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

func recalc_drop_pos() -> void:
	if (_dragging == false): return
	if (StateManager.current_drag_type != _target_drag_type): return
	
	if (_carousel is SplitContainer):
		recalc_drop_pos_split_container()
	else:
		recalc_drop_pos_box_container()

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
		if (child.owner == null): continue
		if (_carousel.vertical):
			current_offset += child.size.y
		else:
			current_offset += child.size.x
		
		offsets.append(current_offset)
		current_offset += _separation
		
	return offsets

func set_dragging(dragging: bool) -> void:
	_dragging = dragging
	
	# enable (or disable) mouse inputs for all non-spacer nodes in the carousel
	# this ensures the contents of the node do not interfere with drop targets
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
			if (_temp_drag_sibling != null):
				if (_carousel.get_viewport().gui_is_drag_successful() == false):
					var resize_target = _temp_drag_sibling.get_meta("_temp_before_resize")
					
					_temp_drag_sibling.tween_to_size(resize_target, true)
					if (_carousel.vertical):
						_temp_drag_sibling.size.y = resize_target
					else:
						_temp_drag_sibling.size.x = resize_target
					_temp_drag_sibling = null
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
	
	var drag_target: Control = null
	var last_spacer: Control = template
	var signal_sent = false
	
	if (_dragging):
		drag_target = StateManager.current_drag_data.node
	
	for child in _carousel.get_children():
		if (not child.visible): continue
		if (child.has_meta(_spacer_id)): continue
		if (child.owner == null): continue
		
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
					if (next_sibling == drag_target):
						send_signal = true
						break
				
		var spacer = template.duplicate()
		if (send_signal):
			spacer.set_meta("_expand_immediate", true)
			signal_sent = true
		
		child.add_sibling(spacer)
		_spacers.append(spacer)
		last_spacer = spacer
	
	if (_dragging and drag_target.get_parent() == _carousel):
		if (not signal_sent):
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
	
	_temp_drag_sibling = null
	
	var drag_target: Control = StateManager.current_drag_data.node
	
	if (_carousel is SplitContainer):	
		# record all original item sizes in metadata.
		# this is needed for the unique drop position
		# calculation done for SplitContainers.
		for child: Control in _carousel.get_children():
			if (not child.visible): continue
			if (child.owner == null): continue
			if (child.has_meta(_spacer_id)): continue
			if (_carousel.vertical):
				child.set_meta("_temp_pre_drag_size", child.size.y)
			else:
				child.set_meta("_temp_pre_drag_size", child.size.x)
				
		if (drag_target.get_parent() == _carousel):
			# resize the nearest visible sibling, if it 
			# exists, to fill the space left by the drag 
			# target. the previous (top/left) sibling 
			# takes priority.
			var target_found := false
			var nearest_visible: Control = null
			for child in _carousel.get_children():
				if (not child.visible): continue
				if (child.owner == null): continue
				if (child.has_meta(_spacer_id)): continue
				
				if (child == drag_target):
					target_found = true
					# loop stops here if drag target has been
					# found, AND the nearest visible sibling
					# before the target has also been found.
					# otherwise, we continue looking for the
					# nearest visible sibling in the other
					# direction.
					if (nearest_visible == null): continue
					break
				
				nearest_visible = child
				if (target_found): break
			
			_temp_drag_sibling = nearest_visible
			
			if (nearest_visible != null):
				if (_carousel.vertical):
					var adjusted_sibling_size = nearest_visible.size.y + drag_target.size.y
					adjusted_sibling_size += _separation
					
					nearest_visible.set_meta("_temp_before_resize", nearest_visible.size.y)
					nearest_visible.set_meta("_temp_pre_drag_size", adjusted_sibling_size)
					nearest_visible.custom_minimum_size.y = adjusted_sibling_size
				else:
					var adjusted_sibling_size = nearest_visible.size.x + drag_target.size.x
					adjusted_sibling_size += _separation
					
					nearest_visible.set_meta("_temp_before_resize", nearest_visible.size.x)
					nearest_visible.set_meta("_temp_pre_drag_size", adjusted_sibling_size)
					nearest_visible.custom_minimum_size.x = adjusted_sibling_size
		
	set_dragging(true)
		
	if (drag_target.get_parent() != _carousel):
		# set the drag target (the one in the carousel) to be invisible
		# otherwise there'd be two of them on screen at the same time
		# and that'd probably be really confusing
		drag_target.visible = false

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
