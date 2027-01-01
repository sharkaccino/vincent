extends Node

# TODO: docs

var displayed_chunks: Array[Texture2DRD] = []
var rd = RenderingServer.get_rendering_device()
var _overlay_container

const compiler_shader_file: RDShaderFile = preload("res://resources/chunk_builder.glsl")
var compiler_wg_size = 32
#var _compiling = false

var shader_size = 32
var rd_groups = ceili(float(VincentProject.chunk_size) / shader_size)

enum ChannelFilter {
	ALL,
	COLOR,
	RED,
	GREEN,
	BLUE,
	ALPHA
}

enum BlendMode {
	NORMAL,
	ADD,
	SUBTRACT,
	MULTIPLY,
	DIVIDE,
	SCREEN,
	OVERLAY,
	DARKEN,
	LIGHTEN,
	COLOR_DODGE,
	COLOR_BURN,
	HARD_LIGHT,
	SOFT_LIGHT,
	DIFFERENCE,
	EXCLUSION,
	HUE,
	SATURATION,
	COLOR,
	LUMINOSITY,
	HSV_HUE,
	HSV_SATURATION,
	HSV_COLOR,
	VALUE,
	NO_BLEND
}

# blend normal shader
const shader_file_blend_normal: RDShaderFile = preload("res://resources/shaders/blend_normal.glsl")
var shader_normal := rd.shader_create_from_spirv(shader_file_blend_normal.get_spirv())
var pipeline_shader_normal := rd.compute_pipeline_create(shader_normal)

# blend add shader
const shader_file_blend_add: RDShaderFile = preload("res://resources/shaders/blend_add.glsl")
var shader_add := rd.shader_create_from_spirv(shader_file_blend_add.get_spirv())
var pipeline_shader_add := rd.compute_pipeline_create(shader_add)

# blend subtract shader
const shader_file_blend_subtract: RDShaderFile = preload("res://resources/shaders/blend_subtract.glsl")
var shader_subtract := rd.shader_create_from_spirv(shader_file_blend_subtract.get_spirv())
var pipeline_shader_subtract := rd.compute_pipeline_create(shader_subtract)

# blend multiply shader
const shader_file_blend_multiply: RDShaderFile = preload("res://resources/shaders/blend_multiply.glsl")
var shader_multiply := rd.shader_create_from_spirv(shader_file_blend_multiply.get_spirv())
var pipeline_shader_multiply := rd.compute_pipeline_create(shader_multiply)

# blend divide shader
const shader_file_blend_divide: RDShaderFile = preload("res://resources/shaders/blend_divide.glsl")
var shader_divide := rd.shader_create_from_spirv(shader_file_blend_divide.get_spirv())
var pipeline_shader_divide := rd.compute_pipeline_create(shader_divide)

# blend screen shader
const shader_file_blend_screen: RDShaderFile = preload("res://resources/shaders/blend_screen.glsl")
var shader_screen := rd.shader_create_from_spirv(shader_file_blend_screen.get_spirv())
var pipeline_shader_screen := rd.compute_pipeline_create(shader_screen)

# blend overlay shader
const shader_file_blend_overlay: RDShaderFile = preload("res://resources/shaders/blend_overlay.glsl")
var shader_overlay := rd.shader_create_from_spirv(shader_file_blend_overlay.get_spirv())
var pipeline_shader_overlay := rd.compute_pipeline_create(shader_overlay)

# blend darken shader
const shader_file_blend_darken: RDShaderFile = preload("res://resources/shaders/blend_darken.glsl")
var shader_darken := rd.shader_create_from_spirv(shader_file_blend_darken.get_spirv())
var pipeline_shader_darken := rd.compute_pipeline_create(shader_darken)

# blend lighten shader
const shader_file_blend_lighten: RDShaderFile = preload("res://resources/shaders/blend_lighten.glsl")
var shader_lighten := rd.shader_create_from_spirv(shader_file_blend_lighten.get_spirv())
var pipeline_shader_lighten := rd.compute_pipeline_create(shader_lighten)

# blend color dodge shader
const shader_file_blend_color_dodge: RDShaderFile = preload("res://resources/shaders/blend_color_dodge.glsl")
var shader_color_dodge := rd.shader_create_from_spirv(shader_file_blend_color_dodge.get_spirv())
var pipeline_shader_color_dodge := rd.compute_pipeline_create(shader_color_dodge)

# blend color burn shader
const shader_file_blend_color_burn: RDShaderFile = preload("res://resources/shaders/blend_color_burn.glsl")
var shader_color_burn := rd.shader_create_from_spirv(shader_file_blend_color_burn.get_spirv())
var pipeline_shader_color_burn := rd.compute_pipeline_create(shader_color_burn)

# blend hard light shader
const shader_file_blend_hard_light: RDShaderFile = preload("res://resources/shaders/blend_hard_light.glsl")
var shader_hard_light := rd.shader_create_from_spirv(shader_file_blend_hard_light.get_spirv())
var pipeline_shader_hard_light := rd.compute_pipeline_create(shader_hard_light)

# blend soft light shader
const shader_file_blend_soft_light: RDShaderFile = preload("res://resources/shaders/blend_soft_light.glsl")
var shader_soft_light := rd.shader_create_from_spirv(shader_file_blend_soft_light.get_spirv())
var pipeline_shader_soft_light := rd.compute_pipeline_create(shader_soft_light)

# blend difference shader
const shader_file_blend_difference: RDShaderFile = preload("res://resources/shaders/blend_difference.glsl")
var shader_difference := rd.shader_create_from_spirv(shader_file_blend_difference.get_spirv())
var pipeline_shader_difference := rd.compute_pipeline_create(shader_difference)

# blend soft light shader
const shader_file_blend_exclusion: RDShaderFile = preload("res://resources/shaders/blend_exclusion.glsl")
var shader_exclusion := rd.shader_create_from_spirv(shader_file_blend_exclusion.get_spirv())
var pipeline_shader_exclusion := rd.compute_pipeline_create(shader_exclusion)

# blend hue shader
const shader_file_blend_hue: RDShaderFile = preload("res://resources/shaders/blend_hue.glsl")
var shader_hue := rd.shader_create_from_spirv(shader_file_blend_hue.get_spirv())
var pipeline_shader_hue := rd.compute_pipeline_create(shader_hue)

# blend saturation shader
const shader_file_blend_saturation: RDShaderFile = preload("res://resources/shaders/blend_saturation.glsl")
var shader_saturation := rd.shader_create_from_spirv(shader_file_blend_saturation.get_spirv())
var pipeline_shader_saturation := rd.compute_pipeline_create(shader_saturation)

# blend color shader
const shader_file_blend_color: RDShaderFile = preload("res://resources/shaders/blend_color.glsl")
var shader_color := rd.shader_create_from_spirv(shader_file_blend_color.get_spirv())
var pipeline_shader_color := rd.compute_pipeline_create(shader_color)

# blend luminosity shader
const shader_file_blend_luminosity: RDShaderFile = preload("res://resources/shaders/blend_luminosity.glsl")
var shader_luminosity := rd.shader_create_from_spirv(shader_file_blend_luminosity.get_spirv())
var pipeline_shader_luminosity := rd.compute_pipeline_create(shader_luminosity)

# blend hsv hue shader
const shader_file_blend_hsv_hue: RDShaderFile = preload("res://resources/shaders/blend_hsv_hue.glsl")
var shader_hsv_hue := rd.shader_create_from_spirv(shader_file_blend_hsv_hue.get_spirv())
var pipeline_shader_hsv_hue := rd.compute_pipeline_create(shader_hsv_hue)

# blend hsv saturation shader
const shader_file_blend_hsv_saturation: RDShaderFile = preload("res://resources/shaders/blend_hsv_saturation.glsl")
var shader_hsv_saturation := rd.shader_create_from_spirv(shader_file_blend_hsv_saturation.get_spirv())
var pipeline_shader_hsv_saturation := rd.compute_pipeline_create(shader_hsv_saturation)

# blend hsv color shader
const shader_file_blend_hsv_color: RDShaderFile = preload("res://resources/shaders/blend_hsv_color.glsl")
var shader_hsv_color := rd.shader_create_from_spirv(shader_file_blend_hsv_color.get_spirv())
var pipeline_shader_hsv_color := rd.compute_pipeline_create(shader_hsv_color)

# blend value shader
const shader_file_blend_value: RDShaderFile = preload("res://resources/shaders/blend_value.glsl")
var shader_value := rd.shader_create_from_spirv(shader_file_blend_value.get_spirv())
var pipeline_shader_value := rd.compute_pipeline_create(shader_value)

class WorkspaceChunk extends RefCounted:
	var x := 0
	var y := 0
	var width := 1
	var height := 1
	var index := 0
	var rid: RID
	var base_rid: RID

var workspace_chunks: Array[WorkspaceChunk] = []

var oob_chunk: RID

# TODO: move these to user config
var grid_size = 12
var color_a = Color(1, 1, 1)
var color_b = Color(0.8, 0.8, 0.8)
var checkerboard: ImageTexture

signal chunks_rebuilt
signal chunk_update
@warning_ignore("unused_signal")
signal canvas_update
#signal _compilation_finish

func add_overlay(node: Node) -> void:
	_overlay_container.add_child(node)

func redraw_chunk(x: int, y: int) -> void:
	var project = StateManager.get_active_project()
	if (project.id == 0): return
	var index = Utils.grid_coord_to_index(x, y, project.chunks)
	if (index < 0): return
	# TODO: compile chunks from all layers
	var chunk: Image = project.layers[0].chunks[index]
	rd.texture_update(displayed_chunks[index].texture_rd_rid, 0, chunk.get_data())
	chunk_update.emit(x, y)

func rebuild_chunks() -> void:
	for tex in displayed_chunks:
		if (tex == null): continue
		rd.free_rid(tex.texture_rd_rid)
	
	displayed_chunks.clear()
	var project = StateManager.get_active_project()
	if (project.id == 0): 
		chunks_rebuilt.emit()
		return
	
	for y in range(project.chunks.y):
		for x in range(project.chunks.x):
			var index = Utils.grid_coord_to_index(x, y, project.chunks)
			# TODO: compile chunks from all layers
			var chunk: Image = project.layers[0].chunks[index]
			
			if (chunk == null): 
				displayed_chunks.append(null)
				continue
			
			var texture_view := RDTextureView.new()
			var texture_format := RDTextureFormat.new()
			texture_format.width = chunk.get_width()
			texture_format.height = chunk.get_height()
			texture_format.format = RenderingDevice.DATA_FORMAT_R16G16B16A16_UNORM
			texture_format.usage_bits = (
				RenderingDevice.TEXTURE_USAGE_CAN_UPDATE_BIT +
				RenderingDevice.TEXTURE_USAGE_STORAGE_BIT +
				RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT +
				RenderingDevice.TEXTURE_USAGE_CAN_COPY_TO_BIT +
				RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT
			)
			
			#var cstart = Time.get_ticks_usec()
			var rd_texture = rd.texture_create(texture_format, texture_view, [chunk.get_data()])
			#var cend = Time.get_ticks_usec()
			#print("texture creation time: ", float(cend - cstart) / 1000, "ms")
			
			var t2drd = Texture2DRD.new()
			t2drd.texture_rd_rid = rd_texture
			displayed_chunks.append(t2drd)
			
	#print("chunk count: ", displayed_chunks.size())
	chunks_rebuilt.emit()

func get_displayed_chunk(x: int, y: int) -> RID:
	var project = StateManager.get_active_project()
	
	var displayed_chunk_index = Utils.grid_coord_to_index(x, y, project.chunks)
	if (displayed_chunk_index < 0): return oob_chunk
	
	var existing_chunk = displayed_chunks[displayed_chunk_index]
	if (existing_chunk != null):
		return existing_chunk.texture_rd_rid
	
	# TODO: use chunk size from config
	var chunk_size = VincentProject.chunk_size
	var width = chunk_size
	var height = chunk_size
	if (float(chunk_size * (x + 1)) / project.size.x) > 1.0:
		width = project.size.x % chunk_size
	if (float(chunk_size * (y + 1)) / project.size.y) > 1.0:
		height = project.size.y % chunk_size
	
	var blank_data = PackedByteArray([])
	blank_data.resize(width * height * 8)
	blank_data.fill(0)
	
	var texture_view := RDTextureView.new()
	var texture_format := RDTextureFormat.new()
	texture_format.width = width
	texture_format.height = height
	texture_format.format = RenderingDevice.DATA_FORMAT_R16G16B16A16_UNORM
	texture_format.usage_bits = (
		RenderingDevice.TEXTURE_USAGE_CAN_UPDATE_BIT +
		RenderingDevice.TEXTURE_USAGE_STORAGE_BIT +
		RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT +
		RenderingDevice.TEXTURE_USAGE_CAN_COPY_TO_BIT +
		RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT
	)
	
	var id = rd.texture_create(texture_format, texture_view, [blank_data])
	var t2drd = Texture2DRD.new()
	t2drd.texture_rd_rid = id
	displayed_chunks[displayed_chunk_index] = t2drd
	#prints("new chunk created at index", displayed_chunk_index)
	
	return id

func get_workspace_chunk(x: int, y: int) -> RID:
	var project = StateManager.get_active_project()
	
	var displayed_chunk_index = Utils.grid_coord_to_index(x, y, project.chunks)
	if (displayed_chunk_index < 0): return oob_chunk
	
	for find_chunk in workspace_chunks:
		if (find_chunk.x == x && find_chunk.y == y):
			return find_chunk.rid
	
	# TODO: use chunk size from config
	var chunk_size = VincentProject.chunk_size
	var width = chunk_size
	var height = chunk_size
	if (float(chunk_size * (x + 1)) / project.size.x) > 1.0:
		width = project.size.x % chunk_size
	if (float(chunk_size * (y + 1)) / project.size.y) > 1.0:
		height = project.size.y % chunk_size
	
	var blank_data = PackedByteArray([])
	blank_data.resize(width * height * 8)
	blank_data.fill(0)
	
	var texture_view := RDTextureView.new()
	var texture_format := RDTextureFormat.new()
	texture_format.width = width
	texture_format.height = height
	texture_format.format = RenderingDevice.DATA_FORMAT_R16G16B16A16_UNORM
	texture_format.usage_bits = (
		RenderingDevice.TEXTURE_USAGE_CAN_UPDATE_BIT +
		RenderingDevice.TEXTURE_USAGE_STORAGE_BIT +
		RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT +
		RenderingDevice.TEXTURE_USAGE_CAN_COPY_TO_BIT +
		RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT
	)
	
	var ws_chunk = WorkspaceChunk.new()
	ws_chunk.x = x
	ws_chunk.y = y
	ws_chunk.width = width
	ws_chunk.height = height
	ws_chunk.rid = rd.texture_create(texture_format, texture_view, [blank_data])
	
	#prints("created ws chunk (", width, "x", height, ") at", x, y)
	
	# TODO: use current layer
	var displayed_chunk := get_displayed_chunk(x, y)
	var base_chunk = rd.texture_create(texture_format, texture_view, [blank_data])
	
	var result = rd.texture_copy(
		displayed_chunk, 
		base_chunk, 
		Vector3(0, 0, 0),
		Vector3(0, 0, 0),
		Vector3(width, height, 1),
		0, 
		0, 
		0, 
		0
	)
	
	if (result != OK): 
		printerr(error_string(result))
	
	ws_chunk.base_rid = base_chunk
	ws_chunk.index = displayed_chunk_index
	workspace_chunks.append(ws_chunk)
	return ws_chunk.rid

func draw_ws_chunk(x: int, y: int, blend: BlendMode) -> void:
	var ws_chunk: WorkspaceChunk = null
	for find_chunk in workspace_chunks:
		if (find_chunk.x == x && find_chunk.y == y):
			ws_chunk = find_chunk
			break
	if (ws_chunk == null): return
	
	var project = StateManager.get_active_project()
	var displayed_chunk := get_displayed_chunk(x, y)
	
	# TODO: use chunk size from config
	var chunk_size = VincentProject.chunk_size
	var width = chunk_size
	var height = chunk_size
	if (float(chunk_size * (x + 1)) / project.size.x) > 1.0:
		width = project.size.x % chunk_size
	if (float(chunk_size * (y + 1)) / project.size.y) > 1.0:
		height = project.size.y % chunk_size
	
	var base_image_uniform := RDUniform.new()
	base_image_uniform.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
	base_image_uniform.binding = 0
	base_image_uniform.add_id(ws_chunk.base_rid)
	
	var ws_image_uniform := RDUniform.new()
	ws_image_uniform.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
	ws_image_uniform.binding = 1
	ws_image_uniform.add_id(ws_chunk.rid)
	
	var output_image_uniform := RDUniform.new()
	output_image_uniform.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
	output_image_uniform.binding = 2
	output_image_uniform.add_id(displayed_chunk)
	
	var target_shader: RID
	var target_shader_pipeline: RID
	
	if (blend == BlendMode.NORMAL):
		target_shader = shader_normal
		target_shader_pipeline = pipeline_shader_normal
	
	if (blend == BlendMode.ADD):
		target_shader = shader_add
		target_shader_pipeline = pipeline_shader_add
	
	if (blend == BlendMode.SUBTRACT):
		target_shader = shader_subtract
		target_shader_pipeline = pipeline_shader_subtract
	
	if (blend == BlendMode.MULTIPLY):
		target_shader = shader_multiply
		target_shader_pipeline = pipeline_shader_multiply
	
	if (blend == BlendMode.DIVIDE):
		target_shader = shader_divide
		target_shader_pipeline = pipeline_shader_divide
	
	if (blend == BlendMode.SCREEN):
		target_shader = shader_screen
		target_shader_pipeline = pipeline_shader_screen
	
	if (blend == BlendMode.OVERLAY):
		target_shader = shader_overlay
		target_shader_pipeline = pipeline_shader_overlay
	
	if (blend == BlendMode.DARKEN):
		target_shader = shader_darken
		target_shader_pipeline = pipeline_shader_darken
	
	if (blend == BlendMode.LIGHTEN):
		target_shader = shader_lighten
		target_shader_pipeline = pipeline_shader_lighten
	
	if (blend == BlendMode.COLOR_DODGE):
		target_shader = shader_color_dodge
		target_shader_pipeline = pipeline_shader_color_dodge
	
	if (blend == BlendMode.COLOR_BURN):
		target_shader = shader_color_burn
		target_shader_pipeline = pipeline_shader_color_burn
	
	if (blend == BlendMode.HARD_LIGHT):
		target_shader = shader_hard_light
		target_shader_pipeline = pipeline_shader_hard_light
	
	if (blend == BlendMode.SOFT_LIGHT):
		target_shader = shader_soft_light
		target_shader_pipeline = pipeline_shader_soft_light
	
	if (blend == BlendMode.DIFFERENCE):
		target_shader = shader_difference
		target_shader_pipeline = pipeline_shader_difference
	
	if (blend == BlendMode.EXCLUSION):
		target_shader = shader_exclusion
		target_shader_pipeline = pipeline_shader_exclusion
	
	if (blend == BlendMode.HUE):
		target_shader = shader_hue
		target_shader_pipeline = pipeline_shader_hue
		
	if (blend == BlendMode.SATURATION):
		target_shader = shader_saturation
		target_shader_pipeline = pipeline_shader_saturation
	
	if (blend == BlendMode.COLOR):
		target_shader = shader_color
		target_shader_pipeline = pipeline_shader_color
	
	if (blend == BlendMode.LUMINOSITY):
		target_shader = shader_luminosity
		target_shader_pipeline = pipeline_shader_luminosity
	
	if (blend == BlendMode.HSV_HUE):
		target_shader = shader_hsv_hue
		target_shader_pipeline = pipeline_shader_hsv_hue
	
	if (blend == BlendMode.HSV_SATURATION):
		target_shader = shader_hsv_saturation
		target_shader_pipeline = pipeline_shader_hsv_saturation
	
	if (blend == BlendMode.HSV_COLOR):
		target_shader = shader_hsv_color
		target_shader_pipeline = pipeline_shader_hsv_color
	
	if (blend == BlendMode.VALUE):
		target_shader = shader_value
		target_shader_pipeline = pipeline_shader_value
	
	if (target_shader == RID()):
		rd.texture_copy(
			ws_chunk.rid, 
			displayed_chunk, 
			Vector3(0,0,0), 
			Vector3(0,0,0), 
			Vector3(
				width,
				height,
				1
			), 0, 0, 0, 0
		)
	else:
		var uniform_set := rd.uniform_set_create([
			base_image_uniform,
			ws_image_uniform,
			output_image_uniform
		], target_shader, 0)
		
		var compute_list := rd.compute_list_begin()
		rd.compute_list_bind_compute_pipeline(compute_list, target_shader_pipeline)
		rd.compute_list_bind_uniform_set(compute_list, uniform_set, 0)
		rd.compute_list_dispatch(compute_list, rd_groups, rd_groups, 1)
		rd.compute_list_end()
		
		rd.free_rid(uniform_set)
	
	chunk_update.emit(x, y)

func bake_ws_chunks() -> void:
	var project = StateManager.get_active_project()
	if (project.id == 0): return
	if (workspace_chunks.size() == 0): return
	
	var finished = 0
	for ws_chunk in workspace_chunks:
		# FIXME: the async version of this method
		# would probably be more ideal, but my initial 
		# implementation caused a SIGABRT when
		# too many chunks were selected.
		var data = rd.texture_get_data(displayed_chunks[ws_chunk.index].texture_rd_rid, 0)
		#print("update chunk at ", index)
		var saved_chunk: Image = project.layers[0].chunks[ws_chunk.index]
		
		if (saved_chunk != null):
			saved_chunk.set_data(
				saved_chunk.get_width(),
				saved_chunk.get_height(),
				false,
				Image.FORMAT_RGBA16,
				data
			)
		else:
			# TODO: use chunk size from config
			var chunk_size = VincentProject.chunk_size
			var width = chunk_size
			var height = chunk_size
			if (float(chunk_size * (ws_chunk.x + 1)) / project.size.x) > 1.0:
				width = project.size.x % chunk_size
			if (float(chunk_size * (ws_chunk.y + 1)) / project.size.y) > 1.0:
				height = project.size.y % chunk_size
			
			var new_chunk_img = Image.create_from_data(
				width, 
				height, 
				false, 
				Image.FORMAT_RGBA16,
				data
			)
			
			project.layers[0].chunks[ws_chunk.index] = new_chunk_img
		
		rd.free_rid(ws_chunk.base_rid)
		rd.free_rid(ws_chunk.rid)
		
		finished += 1
		if (finished == workspace_chunks.size()):
			canvas_update.emit()
			workspace_chunks.clear()

func bake_chunks(coord_array: Array[Vector2i]) -> void:
	var project = StateManager.get_active_project()
	if (project.id == 0): return
	
	var finished = 0
	for coord in coord_array:
		var index = Utils.grid_coord_to_index(coord.x, coord.y, project.chunks)
		if (index < 0): continue
		
		# FIXME: the async version of this method
		# would be more ideal, but my initial 
		# implementation caused a SIGABRT when
		# too many chunks were selected.
		var data = rd.texture_get_data(displayed_chunks[index].texture_rd_rid, 0)
		#print("update chunk at ", index)
		var saved_chunk: Image = project.layers[0].chunks[index]
		saved_chunk.set_data(
			saved_chunk.get_width(),
			saved_chunk.get_height(),
			false,
			Image.FORMAT_RGBA16,
			data
		)
		
		finished += 1
		if (finished == coord_array.size()):
			canvas_update.emit()
	
#func _compile_image() -> void:
	#var project = StateManager.get_active_project()
	#_compiling = true
	#var compiler_shader := rd.shader_create_from_spirv(compiler_shader_file.get_spirv())
	#var compiler_pipeline := rd.compute_pipeline_create(compiler_shader)
	#var wg_size := Vector2i(
		#ceili(float(project.size.x) / compiler_wg_size),
		#ceili(float(project.size.y) / compiler_wg_size)
	#)
	#
	#var compiled_image := Image.create_empty(
		#project.size.x, 
		#project.size.y, 
		#false, 
		#Image.FORMAT_RGBA16
	#)
	#
	#var init_buffer = PackedFloat32Array()
	#init_buffer.resize(5)
	#init_buffer.fill(0.0)
	#init_buffer = init_buffer.to_byte_array()
	#
	#var rd_data_buffer := rd.storage_buffer_create(init_buffer.size(), init_buffer)
	#
	#var output_texture_view := RDTextureView.new()
	#var output_texture_format := RDTextureFormat.new()
	#output_texture_format.width = project.size.x
	#output_texture_format.height = project.size.y
	#output_texture_format.format = RenderingDevice.DATA_FORMAT_R16G16B16A16_UNORM
	#output_texture_format.usage_bits = (
		#RenderingDevice.TEXTURE_USAGE_CAN_UPDATE_BIT +
		#RenderingDevice.TEXTURE_USAGE_STORAGE_BIT +
		#RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT +
		#RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT
	#)
	#
	#var output_texture = rd.texture_create(
		#output_texture_format,
		#output_texture_view,
		#[compiled_image.get_data()]
	#)
	#
	#for y in range(project.chunks.y):
		#for x in range(project.chunks.x):
			#var chunk_tex := displayed_chunks[(project.chunks.x * y) + x].texture_rd_rid
			#
			#var chunk_data := PackedFloat32Array([
				#x,
				#y,
				#VincentProject.chunk_size,
				#project.size.x,
				#project.size.y
			#]).to_byte_array()
			#
			#rd.buffer_update(rd_data_buffer, 0, chunk_data.size(), chunk_data)
			#
			#var data_uniform := RDUniform.new()
			#data_uniform.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
			#data_uniform.binding = 0
			#data_uniform.add_id(rd_data_buffer)
			#
			#var chunk_uniform := RDUniform.new()
			#chunk_uniform.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
			#chunk_uniform.binding = 1
			#chunk_uniform.add_id(chunk_tex)
			#
			#var output_uniform := RDUniform.new()
			#output_uniform.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
			#output_uniform.binding = 2
			#output_uniform.add_id(output_texture)
			#
			#var uniform_set := rd.uniform_set_create([
				#data_uniform,
				#chunk_uniform,
				#output_uniform
			#], compiler_shader, 0)
			#
			#var compute_list := rd.compute_list_begin()
			#rd.compute_list_bind_compute_pipeline(compute_list, compiler_pipeline)
			#rd.compute_list_bind_uniform_set(compute_list, uniform_set, 0)
			#rd.compute_list_dispatch(compute_list, wg_size.x, wg_size.y, 1)
			#rd.compute_list_end()
			#
	#var callback = func(data):
		#compiled_image.set_data(
			#project.size.x,
			#project.size.y,
			#false,
			#Image.FORMAT_RGBA16,
			#data
		#)
		#
		#rd.free_rid(compiler_shader)
		#rd.free_rid(rd_data_buffer)
		#rd.free_rid(output_texture)
		#
		#_compilation_finish.emit.call_deferred(compiled_image)
		#_compiling = false
	#
	#rd.texture_get_data_async(output_texture, 0, callback)
	#
	##var final_texture := rd.texture_get_data(output_texture, 0)
#
#func get_image() -> Image:
	##var project = StateManager.get_active_project()
	##if (project.id == 0):
		##return
	#
	#if (_compiling == false):
		#_compile_image()
		#
	## TODO: cache the result of this
	#var result = await _compilation_finish
	#return result

func get_alpha_checkerboard() -> ImageTexture:
	return checkerboard
	
func build_alpha_checkerboard() -> void:
	# we're using a texture here instead of a shader
	# so rotated canvases dont have tons of aliasing

	var img = Image.create_empty(grid_size, grid_size, false, Image.FORMAT_RGBA8)
	img.fill(color_a)
	@warning_ignore("integer_division")
	var block = grid_size / 2
	img.fill_rect(Rect2i(0, 0, block, block), color_b)
	img.fill_rect(Rect2i(block, block, block, block), color_b)
	
	checkerboard = ImageTexture.create_from_image(img)

func build_oob_chunk() -> void:
	# TODO: use chunk size from config
	var chunk_size = VincentProject.chunk_size
	var width = chunk_size
	var height = chunk_size
	
	var blank_data = PackedByteArray([])
	blank_data.resize(width * height * 8)
	blank_data.fill(0)
	
	var texture_view := RDTextureView.new()
	var texture_format := RDTextureFormat.new()
	texture_format.width = width
	texture_format.height = height
	texture_format.format = RenderingDevice.DATA_FORMAT_R16G16B16A16_UNORM
	texture_format.usage_bits = (
		RenderingDevice.TEXTURE_USAGE_CAN_UPDATE_BIT +
		RenderingDevice.TEXTURE_USAGE_STORAGE_BIT +
		RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT +
		RenderingDevice.TEXTURE_USAGE_CAN_COPY_TO_BIT +
		RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT
	)
	
	oob_chunk = rd.texture_create(texture_format, texture_view, [blank_data])

func _ready() -> void:
	build_alpha_checkerboard()
	build_oob_chunk()
	StateManager.active_project_changed.connect(rebuild_chunks)
