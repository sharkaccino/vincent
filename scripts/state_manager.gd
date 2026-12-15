extends Node

var projects: Array[VincentProject] = []
var active_project_id := 0

var dragging := false
var current_drag_type := ""
var current_drag_data: Variant

var _viewport_overlay_container

var primary_color := Color(0,0,0,1)
var secondary_color := Color(1,1,1,1)

var canvas_visible_rect := Rect2(0,0,1,1)

var _preview_tween_target: Vector2 = Vector2(0,0)
var _preview_tween: Tween = null

signal projects_changed
signal project_added
signal project_removed
signal active_project_changed
signal drag_announced
signal rotation_changed
signal zoom_level_changed
@warning_ignore("unused_signal")
signal autofit_zoom_level_changed
signal canvas_position_changed
signal canvas_flipped
signal autofit_changed
@warning_ignore("unused_signal")
signal pointer_down
@warning_ignore("unused_signal")
signal pointer_move
@warning_ignore("unused_signal")
signal pointer_up
@warning_ignore("unused_signal")
signal view_mode_changed
signal primary_color_changed
signal secondary_color_changed
@warning_ignore("unused_signal")
signal canvas_visible_rect_changed

var blank_project = VincentProject.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8))

func get_project_data(target_project_id) -> VincentProject:
	for i in projects.size():
		var project = projects[i]
		if project.id == target_project_id:
			return project
	return blank_project

func set_active_project(project_id: int) -> void:
	var found = false
	for i in projects.size():
		if projects[i].id == project_id:
			found = true
			break
	
	if found:
		active_project_id = project_id
	else:
		active_project_id = 0
	
	print(active_project_id)
	
	active_project_changed.emit()

func create_project(project_name: String, base_image: Image) -> void:
	var new_project: VincentProject = VincentProject.new(base_image, project_name)
	projects.append(new_project)
	
	set_active_project(new_project.id)
	
	projects_changed.emit()
	project_added.emit(new_project.id)

func remove_project(target_project_id: int) -> void:
	for i in projects.size():
		var project = projects[i]
		if project.id == target_project_id:
			projects.remove_at(i)
			projects_changed.emit()
			project_removed.emit(project.id)
			
			if target_project_id == active_project_id:
				if projects.size() != 0:
					if i == projects.size():
						# switch to previous tab
						set_active_project(projects[i-1].id)
					else:
						# switch to next tab
						set_active_project(projects[i].id)
				else:
					# no other tabs available
					set_active_project(0)
			break

func load_project_file(path: String) -> void:
	# TODO: support custom project files
	var image = Image.load_from_file(path)
	create_project(path.get_file(), image)

func get_active_project() -> VincentProject:
	return get_project_data(active_project_id)

func move_project(target_project_id: int, target_position: int) -> void:
	var old_pos
	for i in projects.size():
		var project = projects[i]
		if project.id == target_project_id:
			old_pos = i
			break
	
	if old_pos == target_position:
		print("no difference between target position and original position")
		projects_changed.emit()
		return
			
	if (old_pos == null):
		printerr("invalid target project id: %s" % target_project_id)
	else:
		projects.insert(target_position, projects[old_pos])
		
		for i in projects.size():
			if i == target_position:
				continue
			if projects[i].id == target_project_id:
				projects.remove_at(i)
				break
		
		#if old_pos > target_position:
			#projects.remove_at(old_pos + 1)
		#else:
			#projects.remove_at(maxi(0, old_pos - 1))
	
	projects_changed.emit()

func announce_drag(type: String, data: Variant) -> void:
	assert(not dragging, "drag announced while already dragging")
	current_drag_data = data
	current_drag_type = type
	dragging = true
	drag_announced.emit(type)

func _notification(what: int) -> void:
	if (what == NOTIFICATION_DRAG_END):
		dragging = false

func set_viewport_position(new_pos: Vector2) -> void:
	var active_project = get_active_project()
	var zoom = active_project.viewport.zoom
	
	var new_x = clampf(new_pos.x, 0, active_project.size.x * zoom)
	var new_y = clampf(new_pos.y, 0, active_project.size.y * zoom)
	
	var changed = false
	if (active_project.viewport.x != new_x):
		active_project.viewport.x = new_x
		changed = true
	
	if (active_project.viewport.y != new_y):
		active_project.viewport.y = new_y
		changed = true
	
	if (changed == false): return
	canvas_position_changed.emit()

func set_zoom_level(new_value: float) -> void:
	var active_project = get_active_project()
	var new_zoom = clampf(new_value / 100, 0.05, 32)
	
	if active_project.viewport.zoom != new_zoom:
		var old_zoom = active_project.viewport.zoom
		var zoom_change_ratio = (new_zoom / old_zoom)
		var old_pos = Vector2(
			active_project.viewport.x,
			active_project.viewport.y
		)
			
		active_project.viewport.zoom = new_zoom
		set_autofit(false)
		set_viewport_position(old_pos * zoom_change_ratio)
		zoom_level_changed.emit()
		
func set_rotation(degrees: float) -> void:
	var active_project = get_active_project()
	if (active_project.viewport.rotate != degrees):
		active_project.viewport.rotate = degrees
		rotation_changed.emit()

func set_autofit(new_value: bool) -> void:
	var active_project = get_active_project()
	if (active_project.viewport.autofit != new_value):
		active_project.viewport.autofit = new_value
		autofit_changed.emit()

func set_flip_horizontal(flip: bool) -> void:
	var active_project = get_active_project()
	active_project.viewport.flip_x = flip
	canvas_flipped.emit()

func set_flip_vertical(flip: bool) -> void:
	var active_project = get_active_project()
	active_project.viewport.flip_y = flip
	canvas_flipped.emit()

func add_viewport_overlay(node: Node) -> void:
	_viewport_overlay_container.add_child(node)

func set_primary_color(new_color: Color) -> void:
	primary_color = new_color
	primary_color_changed.emit()

func set_secondary_color(new_color: Color) -> void:
	secondary_color = new_color
	secondary_color_changed.emit()

func tween_drag_preview_size(new_size: Vector2, instant: bool = false) -> void:
	if (current_drag_data == null): return
	if (current_drag_data.preview == null): return
	if (_preview_tween_target == new_size && instant == false): return
	_preview_tween_target = new_size
	
	if (_preview_tween != null):
		_preview_tween.kill()
	
	var tree = get_tree()
	_preview_tween = tree.create_tween()
	_preview_tween.set_trans(Tween.TRANS_EXPO)
	_preview_tween.set_ease(Tween.EASE_OUT)
	_preview_tween.tween_property(
		current_drag_data.preview, 
		"size", 
		new_size, 
		0.2
	)
