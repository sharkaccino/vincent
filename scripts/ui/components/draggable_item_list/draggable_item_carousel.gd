extends Control

var carousel_instance: DraggableItemCarousel

func _notification(what: int) -> void:
	if (carousel_instance == null): return
	carousel_instance.relay_notification(what)

func _ready() -> void:
	carousel_instance = DraggableItemCarousel.new(
		self, 
		get_parent().get_meta("drag_type")
	)
