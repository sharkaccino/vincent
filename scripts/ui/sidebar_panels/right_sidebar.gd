extends "res://scripts/ui/components/draggable_items/draggable_item_carousel.gd"

func _ready() -> void:
	PanelManager.set_right_column(self)
