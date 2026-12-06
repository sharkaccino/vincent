class_name DraggableItemCarousel

var _spacer_template: PackedScene = preload("res://scenes/components/draggable_item_spacer.tscn")
static var _spacer_id := "_list_spacer"

var _carousel: Control
var _target_drag_type: String
var _dragging := false
var _mouse_filter_states: Array[Dictionary] = []
var _spacers: Array[Control] = []
var _box_separation := 0

func relay_notification(what: int) -> void:
	if (what != Node.NOTIFICATION_DRAG_END): return
	if (StateManager.current_drag_type != _target_drag_type): return
	
	set_dragging(false)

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
		elif (_carousel is BoxContainer):
			_carousel.add_theme_constant_override("separation", 0)
	else:
		if (_carousel is SplitContainer):
			_carousel.collapsed = false
			_carousel.dragger_visibility = SplitContainer.DRAGGER_VISIBLE
		elif (_carousel is BoxContainer):
			_carousel.add_theme_constant_override("separation", _box_separation)

func rebuild_spacers() -> void:
	_spacers.clear()
	
	for child in _carousel.get_children():
		if (child.has_meta(_spacer_id)):
			child.queue_free()
	
	var template: Control = _spacer_template.instantiate()
	template.propagate_call("set_meta", [_spacer_id, true])
	template.set_meta("_box_container_spacing", _box_separation)
	
	var last_spacer: Control = template
	var signal_sent = false
	
	for child in _carousel.get_children():
		if (not child.visible): continue
		if (child.has_meta(_spacer_id)): continue
		
		var send_signal = false
		
		if (_dragging):
			var same_drag_type = StateManager.current_drag_type == _target_drag_type
			if (same_drag_type):
				var iterate = child.get_index() + 1
				while (iterate < _carousel.get_child_count()):
					var next_sibling = _carousel.get_child(iterate)
					if (next_sibling.is_queued_for_deletion()): 
						iterate += 1
						continue
					if (next_sibling.visible): break
					
					if (next_sibling == StateManager.current_drag_data.node):
						send_signal = true
						break
						
					iterate += 1
				
		var spacer = template.duplicate()
		if (send_signal):
			spacer.set_meta("_expand_immediate", true)
			signal_sent = true
		
		child.add_sibling(spacer)
		_spacers.append(spacer)
		last_spacer = spacer
	
	if (_dragging and (not signal_sent)):
		template.set_meta("_expand_immediate", true)
	
	template.set_meta("_is_first", true)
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
	
	for child in _carousel.get_children():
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
	rebuild_filter_states.call_deferred()

func child_removed(child: Node) -> void:
	if (child.has_meta(_spacer_id)): return
	rebuild_filter_states.call_deferred()

func drag_announced(type: String) -> void:
	if (type != _target_drag_type): return
	set_dragging(true)
	
	if (StateManager.current_drag_data.node.get_parent() == _carousel):
		rebuild_spacers()

func _init(carousel: Control, drag_type: String):
	_carousel = carousel
	_target_drag_type = drag_type
	
	if (_carousel is BoxContainer):
		var sep = Utils.get_theme_constant(_carousel, "separation")
		_box_separation = sep
		
	rebuild_filter_states()
	
	_carousel.child_entered_tree.connect(child_added)
	_carousel.child_exiting_tree.connect(child_removed)
	StateManager.drag_announced.connect(drag_announced)
