extends "res://scripts/ui/components/draggable_items/draggable_item_carousel.gd"

var project_tab_template = preload("res://scenes/components/project_tabs/project_tab.tscn")

func on_project_created(project_id: int) -> void:
	var tab = project_tab_template.instantiate()
	tab.set_meta("project_id", project_id)
	add_child(tab)
	tab.owner = owner

func _ready() -> void:
	StateManager.project_added.connect(on_project_created)
