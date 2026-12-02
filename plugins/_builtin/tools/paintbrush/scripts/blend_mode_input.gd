extends OptionButton

func _ready() -> void:
	for key: String in Enums.BlendMode.keys():
		var enum_id = Enums.BlendMode.get(key)
		if enum_id == Enums.BlendMode.NO_BLEND: continue
		var readable = key.capitalize()
		add_item(readable, enum_id)
	select(0)
