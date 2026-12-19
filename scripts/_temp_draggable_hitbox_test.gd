extends Button

@onready var drag_item_root = get_parent().get_parent()

func _get_drag_data(_at_position: Vector2) -> Variant:
	return drag_item_root.start_drag()
