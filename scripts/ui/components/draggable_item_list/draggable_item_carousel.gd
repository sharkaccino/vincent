extends Control

var carousel_instance: DraggableItemCarousel

func _notification(what: int) -> void:
	if (carousel_instance == null): return
	carousel_instance.relay_notification(what)

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if (carousel_instance == null): return false
	return carousel_instance.relay_can_drop_data(at_position, data)

func _drop_data(at_position: Vector2, data: Variant) -> void:
	if (carousel_instance == null): return
	carousel_instance.relay_drop_data(at_position, data)

func _input(event: InputEvent) -> void:
	if (carousel_instance == null): return
	carousel_instance.relay_input(event)

func _ready() -> void:
	carousel_instance = DraggableItemCarousel.new(
		self, 
		get_parent().get_parent().get_meta("drag_type")
	)
