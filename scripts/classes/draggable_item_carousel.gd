class_name DraggableItemCarousel

var _spacer_template: PackedScene = preload("res://scenes/components/draggable_items/draggable_item_spacer.tscn")
static var _spacer_id := "_list_spacer"

var _carousel: Control
var _target_drag_type: String
var _dragging := false
var _mouse_filter_states: Array[Dictionary] = []
var _spacers: Array[Control] = []
var _separation := 0
var _drop_pos: int = 0
var _drag_sibling: Control = null
var _starting_pos: int = 0
var _keep_original_drag_pos := false

func relay_notification(what: int) -> void:
	if (what != Node.NOTIFICATION_DRAG_END): return
	if (StateManager.current_drag_type != _target_drag_type): return
	
	var drag_data: Dictionary = StateManager.current_drag_data
	if (drag_data.carousel == _carousel):
		drag_data.node.visible = true
	
	set_dragging(false)

func relay_can_drop_data(_at_position: Vector2, _data: Variant) -> bool:
	return (_dragging && StateManager.current_drag_type == _target_drag_type)

func relay_drop_data(_at_position: Vector2, data: Variant) -> void:
	if (data.node.get_parent() != _carousel):
		data.node.reparent(_carousel)
	_carousel.move_child(data.node, _drop_pos)
	
	data.node.visible = true
	rebuild_filter_states.call_deferred()
	
	if (_carousel is SplitContainer):
		if (_carousel.vertical):
			data.node.tween_to_size(StateManager.preview_tween_target.y, true)
		else:
			data.node.tween_to_size(StateManager.preview_tween_target.x, true)
			
		_carousel.set_deferred("split_offsets", calc_split_offsets(_carousel.get_children()))

func recalc_drop_pos_split_container(instant: bool) -> void:
	var mouse_pos = _carousel.get_local_mouse_position()
	var drag_data: Dictionary = StateManager.current_drag_data
	var drag_size = drag_data.size
	var drag_offset: Vector2 = drag_data.pos
	var item_start_pos: Vector2 = (mouse_pos + drag_offset)
	var item_start = 0
	if (_carousel.vertical):
		item_start = item_start_pos.y
	else:
		item_start = item_start_pos.x

	var carousel_rect = _carousel.get_rect()
	carousel_rect.position = Vector2(0,0)
	
	# set all items to their default sizes
	
	for child: Control in _carousel.get_children():
		if (child.is_queued_for_deletion()): 
			continue
		if (not child.visible): continue
		if (child.has_meta(_spacer_id)):
			child.tween_to_size(0, instant)
			continue
		
		if (_keep_original_drag_pos):
			if (child.has_meta("_before_resize")):
				child.tween_to_size(child.get_meta("_before_resize"), instant)
				continue
		child.tween_to_size(child.get_meta("_pre_drag_size"), instant)
	
	# stop here if mouse position is not within carousel bounds
	
	if (carousel_rect.has_point(mouse_pos) == false):
		if (_keep_original_drag_pos && drag_data.carousel == _carousel):
			# since we're out of bounds, discard 
			# the initial drag position
			_keep_original_drag_pos = false
		return
	
	_drop_pos = 0
	var last_spacer: Control = null
	var nearest_item: Control = null
	var nearest_spacer: Control = null
	var total_offset = 0
	var drop_pos_offset = 0
	
	if (_keep_original_drag_pos):
		_drop_pos = _starting_pos
		var last_item: Control = null
		var next_item: Control = null
		var drag_item_found := false
		
		for child: Control in _carousel.get_children():
			if (child.is_queued_for_deletion()): 
				continue
			if (not child.visible && child != drag_data.node): 
				continue
			if (child.has_meta(_spacer_id)):
				last_spacer = child
				continue
			
			if (child == drag_data.node):
				if (_carousel.vertical):
					last_spacer.tween_to_size(drag_size.y, true)
				else:
					last_spacer.tween_to_size(drag_size.x, true)
				drag_item_found = true
			elif (drag_item_found):
				next_item = child
				break
			else:
				last_item = child
		
		if (last_item == null && next_item == null):
			# last spacer already automatically fills 
			# the remaining space, so making room for
			# the drag item will typically just extend
			# the carousel beyond the container bounds
			last_spacer.tween_to_size(0, true)
		
		if (last_item != null):
			var last_item_rect = last_item
			var last_item_half_mark = 0
			
			if (_carousel.vertical):
				last_item_half_mark = last_item_rect.position.y + (last_item_rect.size.y / 2)
			else:
				last_item_half_mark = last_item_rect.position.x + (last_item_rect.size.x / 2)
			
			if (item_start < last_item_half_mark):
				_keep_original_drag_pos = false
		
		if (next_item != null):
			var next_item_rect = next_item
			var next_item_half_mark = 0
			
			if (_carousel.vertical):
				next_item_half_mark = next_item_rect.position.y + next_item_rect.size.y - (next_item_rect.size.y / 2)
			else:
				next_item_half_mark = next_item_rect.position.x + next_item_rect.size.x - (next_item_rect.size.y / 2)
			
			if (item_start > next_item_half_mark):
				_keep_original_drag_pos = false
		
		if (_keep_original_drag_pos):
			return

	# calculate drop position
	# also find nearest item and spacer
	# to the dragged item position
	for child: Control in _carousel.get_children():
		if (child.is_queued_for_deletion()): 
			drop_pos_offset += 1
			continue
		if (not child.visible): continue
		if (child.has_meta(_spacer_id)):
			_drop_pos = child.get_index() - drop_pos_offset
			
			if (last_spacer != null):
				total_offset += child.base_spacer_size
			
			last_spacer = child
			
			if (nearest_item != null):
				nearest_spacer = child
				break
			continue
				
		var pre_drag_size = child.get_meta("_pre_drag_size")
		var full_add_offset = total_offset + pre_drag_size
		var half_add_offset = total_offset + ((pre_drag_size / 2) - _separation)
		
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

	if (nearest_item == null || nearest_spacer == null): 
		if (last_spacer != null):
			# if we reach this point, there are 
			# no items in the carousel. so we
			# need to set the preview size to 
			# take up the entire carousel.
			StateManager.tween_drag_preview_size.call_deferred(
				last_spacer.size, 
				instant
			)
		
		return
	
	# the following sets up the nearest item 
	# and spacer to resize and make room for
	# the dragged item.
	
	var near_item_width = nearest_item.get_meta("_pre_drag_size")
	
	var min_near_item_size = Vector2(0, 0)
	var min_drag_item_size = drag_data.preview.get_combined_minimum_size()
	
	var min_near_item_width = 0
	var min_drag_item_width = 0
	
	if (nearest_item.has_meta("_pre_drag_min_size")):
		min_near_item_size = nearest_item.get_meta("_pre_drag_min_size")
		
	if (_carousel.vertical):
		min_near_item_width = min_near_item_size.y
		min_drag_item_width = min_drag_item_size.y
	else:
		min_near_item_width = min_near_item_size.x
		min_drag_item_width = min_drag_item_size.x
	
	# set initial width of drag item
	var drag_item_target_width = (near_item_width / 2)
	drag_item_target_width = max(drag_item_target_width, min_drag_item_width)
	
	# subtract near item width by drag item width
	var near_item_target_width = (near_item_width - drag_item_target_width)
	near_item_target_width = max(near_item_target_width, min_near_item_width)
	
	# additional resizing logic to attempt fitting 
	# both items into the near item's initial size 
	# as best as possible
	var offset_after_fit = abs(drag_item_target_width - near_item_target_width)
	if (offset_after_fit > 0):
		if (drag_item_target_width == min_drag_item_width):
			# drag item already at minimum size, try resizing near item
			near_item_target_width = max(near_item_target_width - offset_after_fit, min_near_item_width)
		else:
			# near item already at minimum size, try resizing drag item
			drag_item_target_width = max(drag_item_target_width - offset_after_fit, min_drag_item_width)
	
	nearest_item.tween_to_size(near_item_target_width, instant)
	nearest_spacer.tween_to_size(drag_item_target_width, instant)
	
	if (_carousel.vertical):
		drag_size.y = drag_item_target_width
	else:
		drag_size.x = drag_item_target_width
	
	# finally resize the dragged item in-place
	# to visually fit within the new space
	StateManager.tween_drag_preview_size.call_deferred(drag_size, instant)
	
	# check for container overflow
	var remaining_reduction = 0
	if (_carousel.vertical):
		remaining_reduction = _carousel.get_parent().get_parent().size.y
	else:
		remaining_reduction = _carousel.get_parent().get_parent().size.x
	
	for child in _carousel.get_children():
		if (child.is_queued_for_deletion()): continue
		if (not child.visible): continue
		# real_target is the items full, intended size 
		# after the tween function finishes. so we use
		# this instead of the actual size property
		# since the tween could still be in transition.
		remaining_reduction -= child.real_target
	
	# the following iterates over the closest 
	# neighbors, resizing them as needed to 
	# ensure every item fits within the entire 
	# carousel container space, starting with 
	# the bottom/right sibling.
	
	# FIXME: need to figure out why this is 
	# occasionally over-correcting
	
	if (remaining_reduction < 0):
		remaining_reduction = abs(remaining_reduction)
		
		# shared resizing logic
		var try_resize := func(child) -> float:
			if (child.is_queued_for_deletion()): 
				return remaining_reduction
			if (not child.visible): 
				return remaining_reduction
			if (child.has_meta(_spacer_id)): 
				return remaining_reduction
			
			var child_min_size = Vector2(0,0)
			if (child.has_meta("_pre_drag_min_size")):
				child_min_size = child.get_meta("_pre_drag_min_size")
			
			var min_value = 0
			if (_carousel.vertical):
				min_value = child_min_size.y
			else:
				min_value = child_min_size.x
			
			if (child.real_target <= min_value):
				return remaining_reduction
			
			var target_reduction = (child.real_target - remaining_reduction)
			var clamped_reduction = max(target_reduction, min_value)
			var clamped_difference = abs(target_reduction - clamped_reduction)
			
			child.tween_to_size(clamped_reduction, instant)
			return clamped_difference
		
		# iterate over bottom/right siblings
		for i in range(nearest_item.get_index(), _carousel.get_child_count()):
			var child = _carousel.get_child(i)
			remaining_reduction = try_resize.call(child)
			if (remaining_reduction <= 0): break
		
		# if we still need to make room,
		# iterate over top/left siblings
		if (remaining_reduction <= 0): return
		
		for i in range(nearest_item.get_index(), 0, -1):
			var child = _carousel.get_child(i)
			remaining_reduction = try_resize.call(child)
			if (remaining_reduction <= 0): break

func recalc_drop_pos_box_container(instant: bool) -> void:
	var mouse_pos = _carousel.get_local_mouse_position()
	var drag_data: Dictionary = StateManager.current_drag_data
	var drag_offset: Vector2 = drag_data.pos
	var item_start: Vector2 = (mouse_pos + drag_offset)
	var item_size: Vector2 = drag_data.size
	
	var carousel_rect = _carousel.get_rect()
	carousel_rect.position = Vector2(0,0)
	
	var vis_sibling_offset: float = 0
	var last_spacer = _spacers[0]
	
	for spacer in _spacers:
		spacer.tween_to_size(0, instant)
	
	if (carousel_rect.has_point(mouse_pos) == false):
		return
	
	_drop_pos = 0
	var position_found = false
	
	for child: Control in _carousel.get_children():
		if (not child.visible): continue
		if (child.is_queued_for_deletion()): 
			continue
		if (child.has_meta(_spacer_id)):
			last_spacer = child
			_drop_pos = last_spacer.get_index()
			vis_sibling_offset += child.base_spacer_size
			continue
		
		if (_carousel.vertical):
			if ((vis_sibling_offset + (child.size.y / 2)) >= item_start.y):
				last_spacer.tween_to_size(item_size.y, instant)
				position_found = true
				break
			
			vis_sibling_offset += child.size.y
		else:
			if ((vis_sibling_offset + (child.size.x / 2)) >= item_start.x):
				last_spacer.tween_to_size(item_size.x, instant)
				position_found = true
				break
				
			vis_sibling_offset += child.size.x
	
	if (position_found == true): return
	
	# if we've reached this point, the cursor
	# should be at the end of the item list
	if (_carousel.vertical):
		last_spacer.tween_to_size(item_size.y, instant)
	else:
		last_spacer.tween_to_size(item_size.x, instant)

func recalc_drop_pos(instant: bool = false) -> void:
	if (_dragging == false): return
	if (StateManager.current_drag_type != _target_drag_type): return
	
	if (_carousel is SplitContainer):
		recalc_drop_pos_split_container(instant)
	elif (_carousel is BoxContainer):
		recalc_drop_pos_box_container(instant)

func relay_input(event: InputEvent) -> void:
	if (event is not InputEventMouseMotion): return
	recalc_drop_pos.call_deferred()

func calc_split_offsets(nodes: Array[Node]) -> Array[int]:
	if (_carousel is not SplitContainer): return []
	
	var offsets: Array[int] = []
	var current_offset: int = 0
	for child in nodes:
		if (not child.visible): 
			continue
		if (child.is_queued_for_deletion()): 
			continue
		if (child.has_meta(_spacer_id)): 
			continue
		if (child.get_class() == "SplitContainerDragger"): 
			continue
		
		current_offset += child.real_target
		offsets.append(current_offset)
		current_offset += _separation
	
	return offsets

func set_dragging(dragging: bool) -> void:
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
			if (_drag_sibling != null):
				if (_carousel.get_viewport().gui_is_drag_successful() == false):
					var resize_target = _drag_sibling.get_meta("_before_resize")
					
					_drag_sibling.tween_to_size(resize_target, true)
					if (_carousel.vertical):
						_drag_sibling.size.y = resize_target
					else:
						_drag_sibling.size.x = resize_target
					_drag_sibling = null
			
			_carousel.collapsed = false
			_carousel.dragger_visibility = SplitContainer.DRAGGER_VISIBLE
			
			for child: Control in _carousel.get_children():
				if (child.has_meta(_spacer_id)): continue
				if (child.current_tween != null):
					child.current_tween.kill() 
				
				if (_carousel.vertical):
					child.size_flags_vertical = Control.SIZE_FILL
				else:
					child.size_flags_horizontal = Control.SIZE_FILL
				
				var min_size_target = Vector2(0,0)
				if (child.has_meta("_pre_drag_min_size")):
					min_size_target = child.get_meta("_pre_drag_min_size")	
				
				child.custom_minimum_size = min_size_target
				
			var offsets = calc_split_offsets(_carousel.get_children())
			_carousel.split_offsets = offsets
		elif (_carousel is BoxContainer):
			_carousel.add_theme_constant_override("separation", _separation)
			
	_dragging = dragging

func rebuild_spacers() -> void:
	_spacers.clear()
	
	for child in _carousel.get_children():
		if (child.has_meta(_spacer_id)):
			child.queue_free()
	
	var template: Control = _spacer_template.instantiate()
	template.propagate_call("set_meta", [_spacer_id, true])
	template.set_meta("_separation", _separation)
	template.visible = _dragging
	
	var last_spacer: Control = template
	var last_item: Control = null
	
	for child in _carousel.get_children():
		if (not child.visible): continue
		if (child.has_meta(_spacer_id)): continue
		if (child.get_class() == "SplitContainerDragger"): continue
		
		last_item = child
		
		if (_carousel.vertical):
			child.size_flags_vertical = Control.SIZE_FILL
		else:
			child.size_flags_horizontal = Control.SIZE_FILL

		var spacer = template.duplicate()
		child.add_sibling(spacer)
		_spacers.append(spacer)
		last_spacer = spacer
	
	_carousel.add_child(template)
	_carousel.move_child(template, 0)
	_spacers.append(template)
	
	if (_carousel is SplitContainer && last_item != null):
		if (_carousel.vertical):
			last_item.size_flags_vertical = Control.SIZE_EXPAND_FILL
		else:
			last_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	if (_carousel is BoxContainer):
		if (_carousel.vertical):
			last_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		else:
			last_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	if (_dragging): 
		recalc_drop_pos.call_deferred(true)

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
	if (child.get_class() == "SplitContainerDragger"): return
	rebuild_filter_states.call_deferred()

func child_removed(child: Node) -> void:
	if (child.has_meta(_spacer_id)): return
	if (child.get_class() == "SplitContainerDragger"): return
	rebuild_filter_states.call_deferred()

func drag_announced(type: String) -> void:
	if (type != _target_drag_type): return
	
	var drag_data: Dictionary = StateManager.current_drag_data
	
	_drag_sibling = null
	
	if (drag_data.node.get_parent() == _carousel):
		_keep_original_drag_pos = true
		_starting_pos = drag_data.index
	
	if (_carousel is SplitContainer):	
		# record all original item sizes in metadata.
		# this is needed for the unique drop position
		# calculation done for SplitContainers.
		for child: Control in _carousel.get_children():
			if (not child.visible): continue
			if (child.get_class() == "SplitContainerDragger"): continue
			if (child.has_meta(_spacer_id)): continue
			
			if (child.has_meta("_before_resize")):
				child.remove_meta("_before_resize")
			
			child.set_meta("_pre_drag_min_size", child.get_combined_minimum_size())
			
			if (_carousel.vertical):
				child.set_meta("_pre_drag_size", child.size.y)
			else:
				child.set_meta("_pre_drag_size", child.size.x)
				
		if (drag_data.carousel == _carousel):
			# resize the nearest visible sibling, if it 
			# exists, to fill the space left by the drag 
			# target. the previous (top/left) sibling 
			# takes priority.
			var target_found := false
			var nearest_visible: Control = null
			for child in _carousel.get_children():
				if (not child.visible): continue
				if (child.get_class() == "SplitContainerDragger"): continue
				if (child.has_meta(_spacer_id)): continue
				
				if (child == drag_data.node):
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
			
			_drag_sibling = nearest_visible
			
			if (nearest_visible != null):
				if (_carousel.vertical):
					var adjusted_sibling_size = nearest_visible.size.y + drag_data.size.y
					adjusted_sibling_size += _separation
					
					nearest_visible.set_meta("_before_resize", nearest_visible.size.y)
					nearest_visible.set_meta("_pre_drag_size", adjusted_sibling_size)
					nearest_visible.custom_minimum_size.y = adjusted_sibling_size
				else:
					var adjusted_sibling_size = nearest_visible.size.x + drag_data.size.x
					adjusted_sibling_size += _separation
					
					nearest_visible.set_meta("_before_resize", nearest_visible.size.x)
					nearest_visible.set_meta("_pre_drag_size", adjusted_sibling_size)
					nearest_visible.custom_minimum_size.x = adjusted_sibling_size
		
	set_dragging(true)
		
	if (drag_data.carousel == _carousel):
		# set the drag target (the one in the carousel) to be invisible
		# otherwise there'd be two of them on screen at the same time
		# and that'd probably be really confusing
		drag_data.node.visible = false
	else:
		rebuild_spacers()

func _init(carousel: Control, drag_type: String):
	_carousel = carousel
	_target_drag_type = drag_type
	
	var scroller = _carousel.get_parent().get_parent()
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
