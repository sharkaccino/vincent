extends Button

var linked_page_node: Control = null

func _toggled(toggled_on: bool) -> void:
	if (linked_page_node == null): return
	linked_page_node.visible = toggled_on

func _ready() -> void:
	if (not has_meta("linked_page")): return
	
	var path: NodePath = get_meta("linked_page")
	if (path.is_empty()): return
	
	linked_page_node = get_node(get_meta("linked_page"))
