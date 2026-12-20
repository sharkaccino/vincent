extends ScrollContainer

@onready var v_scrollbar := get_v_scroll_bar()
@onready var h_scrollbar := get_h_scroll_bar()
@onready var viewport := get_viewport()

@onready var target_drag_type: String = get_meta("drag_type")

var left_drag_triggered := false
var right_drag_triggered := false
var top_drag_triggered := false
var bottom_drag_triggered := false
var do_scroll := false
var v_scroll_speed: float = 0
var h_scroll_speed: float = 0

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		reset_triggers()

func _process(delta: float) -> void:
	if (do_scroll == false): return
	
	if (horizontal_scroll_mode != SCROLL_MODE_DISABLED):
		if (left_drag_triggered):
			h_scrollbar.value = h_scrollbar.value - ((500 * h_scroll_speed) * delta)
		if (right_drag_triggered):
			h_scrollbar.value = h_scrollbar.value + ((500 * h_scroll_speed) * delta)
	if (vertical_scroll_mode != SCROLL_MODE_DISABLED):
		if (top_drag_triggered):
			v_scrollbar.value = v_scrollbar.value - ((500 * v_scroll_speed) * delta)
		if (bottom_drag_triggered):
			v_scrollbar.value = v_scrollbar.value + ((500 * v_scroll_speed) * delta)
	viewport.update_mouse_cursor_state()

func reset_triggers() -> void:
	left_drag_triggered = false
	right_drag_triggered = false
	top_drag_triggered = false
	bottom_drag_triggered = false
	do_scroll = false

func _input(event: InputEvent) -> void:
	if (event is not InputEventMouseMotion): return
	if (StateManager.dragging == false): return
	if (StateManager.current_drag_type != target_drag_type): return
	
	var rect = get_global_rect()
	
	var h_trigger_size = min(128, rect.size.x / 6)
	var v_trigger_size = min(128, rect.size.y / 6)
	var left_trigger = event.position.x < (rect.position.x + h_trigger_size)
	var right_trigger = event.position.x > (rect.end.x - h_trigger_size)
	var top_trigger = event.position.y < (rect.position.y + v_trigger_size)
	var bottom_trigger = event.position.y > (rect.end.y - v_trigger_size)
	
	if ((left_trigger || right_trigger || top_trigger || bottom_trigger) == false):
		reset_triggers()
		return
	
	left_drag_triggered = false
	right_drag_triggered = false
	top_drag_triggered = false
	bottom_drag_triggered = false
	do_scroll = true
	
	if (left_trigger):
		left_drag_triggered = true
		h_scroll_speed = clampf(
			1 - ((event.position.x - rect.position.x) / h_trigger_size),
			0,
			2
		)
		
	if (right_trigger):
		right_drag_triggered = true
		h_scroll_speed = clampf(
			1 - ((rect.end.x - event.position.x) / h_trigger_size),
			0,
			2
		)
		
	if (top_trigger):
		top_drag_triggered = true
		v_scroll_speed = clampf(
			1 - ((event.position.y - rect.position.y) / v_trigger_size),
			0,
			2
		)
	
	if (bottom_trigger):
		bottom_drag_triggered = true
		v_scroll_speed = clampf(
			1 - ((rect.end.y - event.position.y) / v_trigger_size),
			0,
			2
		)

func on_scrolled() -> void:
	viewport.update_mouse_cursor_state()

func _ready() -> void:
	if (not has_meta("drag_type")):
		push_error("missing drag type metadata on node ", self)
	
	if (get_meta("drag_type") == ""):
		push_warning("drag type is set to default value on node ", self)
	
	h_scrollbar.scrolling.connect(on_scrolled)
	v_scrollbar.scrolling.connect(on_scrolled)
