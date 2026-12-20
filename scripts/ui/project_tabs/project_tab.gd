extends "res://scripts/ui/components/draggable_items/draggable_item.gd"

@onready var project_id = get_meta("project_id")

func on_project_removed(removed_id: int) -> void:
	if (removed_id == project_id):
		queue_free() 

func on_pressed() -> void:
	if (StateManager.active_project_id != project_id):
		StateManager.set_active_project(project_id)
	else:
		self.button_pressed = true

func on_active_project_changed() -> void:
	self.button_pressed = (StateManager.active_project_id == project_id)

func _ready() -> void:
	super()
	on_active_project_changed()
	
	var this_project = StateManager.get_project_data(project_id)
	tooltip_text = this_project.name
	
	StateManager.project_removed.connect(on_project_removed)
	StateManager.active_project_changed.connect(on_active_project_changed)
	self.pressed.connect(on_pressed)
