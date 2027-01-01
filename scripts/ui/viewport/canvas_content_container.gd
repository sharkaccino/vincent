extends Control

var ci_rid
var chunks_rendered: Array[Vector2i] = []

func update_view_mode(new_value: CanvasManager.ChannelFilter) -> void:
	# default values
	material.set_shader_parameter("single_channel", false)
	material.set_shader_parameter("red_enabled", true)
	material.set_shader_parameter("green_enabled", true)
	material.set_shader_parameter("blue_enabled", true)
	material.set_shader_parameter("alpha_enabled", true)
	match (new_value):
		CanvasManager.ChannelFilter.COLOR:
			material.set_shader_parameter("alpha_enabled", false)
		CanvasManager.ChannelFilter.RED:
			material.set_shader_parameter("single_channel", true)
			material.set_shader_parameter("green_enabled", false)
			material.set_shader_parameter("blue_enabled", false)
			material.set_shader_parameter("alpha_enabled", false)
		CanvasManager.ChannelFilter.GREEN:
			material.set_shader_parameter("single_channel", true)
			material.set_shader_parameter("red_enabled", false)
			material.set_shader_parameter("blue_enabled", false)
			material.set_shader_parameter("alpha_enabled", false)
		CanvasManager.ChannelFilter.BLUE:
			material.set_shader_parameter("single_channel", true)
			material.set_shader_parameter("red_enabled", false)
			material.set_shader_parameter("green_enabled", false)
			material.set_shader_parameter("alpha_enabled", false)
		CanvasManager.ChannelFilter.ALPHA:
			material.set_shader_parameter("single_channel", true)
			material.set_shader_parameter("red_enabled", false)
			material.set_shader_parameter("green_enabled", false)
			material.set_shader_parameter("blue_enabled", false)

func on_resized() -> void:
	var active_project = StateManager.get_active_project()
	
	var rect = get_rect()
	var width_diff = rect.size.x / active_project.size.x
	var height_diff = rect.size.y / active_project.size.y
	
	if width_diff <= 1.0 || height_diff <= 1.0:
		RenderingServer.canvas_item_set_default_texture_filter(
			ci_rid, 
			RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		)
	else:
		RenderingServer.canvas_item_set_default_texture_filter(
			ci_rid, 
			RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		)
	
	var xform = Transform2D().scaled(Vector2(width_diff, height_diff))
	RenderingServer.canvas_item_set_transform(ci_rid, xform)

func build_chunk_single(x, y) -> void:
	var project = StateManager.get_active_project()
	if (project.id == 0): return
	
	if (chunks_rendered.has(Vector2i(x, y))): return
	var index = Utils.grid_coord_to_index(x, y, project.chunks)
	if (index < 0): return
	var chunk = CanvasManager.displayed_chunks[index]
	
	if (chunk == null): return
	
	RenderingServer.canvas_item_add_texture_rect(
		ci_rid, 
		Rect2(
			VincentProject.chunk_size * x,
			VincentProject.chunk_size * y,
			chunk.get_width(),
			chunk.get_height()
		), 
		chunk
	)
	
	chunks_rendered.append(Vector2i(x, y))
	RenderingServer.canvas_item_reset_physics_interpolation(ci_rid)

func build_chunks() -> void:
	RenderingServer.canvas_item_clear(ci_rid)
	chunks_rendered.clear()
	var project = StateManager.get_active_project()
	if (project.id == 0): return
	
	for y in range(project.chunks.y):
		for x in range(project.chunks.x):
			build_chunk_single(x, y)
			
	on_resized() # ensure large canvases are loaded in at the correct scale

func _ready() -> void:
	ci_rid = RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(ci_rid, get_canvas_item())
	RenderingServer.canvas_item_set_material(ci_rid, material)
	
	CanvasManager.chunks_rebuilt.connect(build_chunks)
	CanvasManager.chunk_update.connect(build_chunk_single)
	StateManager.view_mode_changed.connect(update_view_mode)
	resized.connect(on_resized)
