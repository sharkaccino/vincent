extends Control

var canvas_size := Vector2i(1,1)
var canvas_zoom = 1.0

var line_color = Color(0, 0, 0, 1)
var line_width = 1

var lines: PackedVector2Array = []

func _draw() -> void:
	if (canvas_zoom < 4.0): return
	if (lines.size() == 0): return
	
	draw_multiline(lines, line_color, line_width, true)

func recalc_lines() -> void:
	lines = Utils.get_grid_lines(
		canvas_size, 
		canvas_zoom
	)
	queue_redraw()

func on_project_changed() -> void:
	var active_project = StateManager.get_active_project()
	canvas_size = active_project.size
	canvas_zoom = active_project.viewport.zoom
	recalc_lines()
	
func on_zoom_level_changed() -> void:
	var active_project = StateManager.get_active_project()
	canvas_zoom = active_project.viewport.zoom
	recalc_lines()
	
func _ready() -> void:
	StateManager.active_project_changed.connect(on_project_changed)
	StateManager.zoom_level_changed.connect(on_zoom_level_changed)
	StateManager.autofit_zoom_level_changed.connect(on_zoom_level_changed)
	StateManager.canvas_visible_rect_changed.connect(recalc_lines)
