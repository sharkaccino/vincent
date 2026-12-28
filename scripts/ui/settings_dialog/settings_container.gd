extends MarginContainer

func _ready() -> void:
	var first_found = false
	
	for page in get_children():
		if (not first_found):
			page.visible = true
			first_found = true
		else:
			page.visible = false
