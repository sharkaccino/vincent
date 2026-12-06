extends Node

func get_bounding_box_size(initial_box_size: Vector2, angle_radians: float) -> Vector2:
	var halfWidth = initial_box_size.x / 2
	var halfHeight = initial_box_size.y / 2
	var newWidth = abs(halfWidth * cos(angle_radians)) + abs(halfHeight * sin(angle_radians))
	var newHeight = abs(halfWidth * sin(angle_radians)) + abs(halfHeight * cos(angle_radians))
	return Vector2(newWidth * 2, newHeight * 2)

func color_to_hsl(hsv: Color) -> Vector4:
	var hsl = Vector4(0,0,0,1)
	
	var lightness = hsv.v * (1.0 - (hsv.s / 2.0))
	var saturation = (hsv.v - lightness) / min(lightness, 1.0 - lightness)
	if (lightness == 0 || lightness == 1):
		saturation = 0.0
	
	hsl.x = hsv.h
	hsl.y = saturation
	hsl.z = lightness
	hsl.w = hsv.a
	
	return hsl

func hsl_to_color(hsl: Vector4) -> Color:
	var hsv = Color(0,0,0,1)
	
	var value = hsl.z + (hsl.y * min(hsl.z, 1.0 - hsl.z))
	var saturation = 2.0 * (1.0 - (hsl.z / value))
	
	if (value == 0):
		saturation = 0.0
	
	hsv.a = hsl.w
	hsv.v = value
	hsv.s = saturation
	hsv.h = hsl.x
	
	return hsv

func get_grid_lines(canvas_size: Vector2i, canvas_zoom: float, cell_size: int = 1) -> PackedVector2Array:
	var lines: PackedVector2Array = []
	
	var canvas_pixel_width = canvas_zoom
	var canvas_pixel_height = canvas_zoom
	
	var visible_rect = StateManager.canvas_visible_rect
	var v_line_start = max(0.0, visible_rect.position.x)
	var v_line_end = min(canvas_size.x + 1, visible_rect.position.x + visible_rect.size.x)
	var h_line_start = max(0.0, visible_rect.position.y)
	var h_line_end = min(canvas_size.y + 1, visible_rect.position.y + visible_rect.size.y)
	
	for i in range(v_line_start, v_line_end):
		if i % cell_size != 0: continue
		var pos_x = (canvas_pixel_width * i)
		var start = Vector2(pos_x, 0)
		var end = Vector2(pos_x, canvas_size.y * canvas_zoom)
		lines.append(start)
		lines.append(end)
	
	for i in range(h_line_start, h_line_end):
		if i % cell_size != 0: continue
		var pos_y = (canvas_pixel_height * i)
		var start = Vector2(0, pos_y)
		var end = Vector2(canvas_size.x * canvas_zoom, pos_y)
		lines.append(start)
		lines.append(end)
	
	return lines

## Converts 2D coordinates into a 1D index. 
## Returns -1 if given coord is out-of-bounds, or grid size is <1 on either dimension.
func grid_coord_to_index(x: int, y: int, grid_size: Vector2i) -> int:
	if x < 0: return -1
	if y < 0: return -1
	if x >= grid_size.x: return -1
	if y >= grid_size.y: return -1
	if grid_size.x < 1: return -1
	if grid_size.y < 1: return -1
	return (grid_size.x * y) + x

func get_theme_constant(node: Control, constant: String) -> int:
	# check overrides
	print("check override")
	if (node.has_theme_constant_override(constant)):
		var con = node.get_theme_constant(constant)
		print("got theme constant override: ", con)
		return con
	
	# check custom theme
	print("check custom theme")
	var custom_global = ThemeDB.get_project_theme()
	var theme_var = node.theme_type_variation
	if custom_global.has_constant(name, theme_var):
		var custom_constant = custom_global.get_constant(name, theme_var)
		return custom_constant
	
	# settle for godot's default values for this node
	print("defaulting to godot values for ", node.get_class())
	var default_global = ThemeDB.get_default_theme()
	print(default_global.get_constant_list(node.get_class()))
	return default_global.get_constant(name, node.get_class())

func get_theme_stylebox(node: Control, stylebox: String) -> StyleBox:
	# check overrides
	if (node.has_theme_stylebox_override(stylebox)):
		var style = node.get_theme_stylebox(stylebox)
		print("get theme stylebox override: ", style)
		return style
	
	# check custom theme
	var custom_global = ThemeDB.get_project_theme()
	var theme_var = node.theme_type_variation
	var custom_stylebox = custom_global.get_stylebox(name, theme_var)
	if (custom_stylebox != null): return custom_stylebox
	
	# settle for godot's default values for this node
	var default_global = ThemeDB.get_default_theme()
	return default_global.get_stylebox(name, node.get_class())
