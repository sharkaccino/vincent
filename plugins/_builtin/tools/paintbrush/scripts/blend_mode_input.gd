extends OptionButton

# TODO: localization strings
var items = [
	{
		title = "Normal",
		id = Enums.BlendMode.NORMAL
	},
	{
		title = "Add",
		id = Enums.BlendMode.ADD
	},
	{
		title = "Subtract",
		id = Enums.BlendMode.SUBTRACT
	},
	{
		title = "Multiply",
		id = Enums.BlendMode.MULTIPLY
	},
	{
		title = "Divide",
		id = Enums.BlendMode.DIVIDE
	},
	{
		title = "---"
	},
	{
		title = "Screen",
		id = Enums.BlendMode.SCREEN
	},
	{
		title = "Overlay",
		id = Enums.BlendMode.OVERLAY
	},
	{
		title = "Darken",
		id = Enums.BlendMode.DARKEN
	},
	{
		title = "Lighten",
		id = Enums.BlendMode.LIGHTEN
	},
	{
		title = "---"
	},
	{
		title = "Color Dodge",
		id = Enums.BlendMode.COLOR_DODGE
	},
	{
		title = "Color Burn",
		id = Enums.BlendMode.COLOR_BURN
	},
	{
		title = "Hard Light",
		id = Enums.BlendMode.HARD_LIGHT
	},
	{
		title = "Soft Light",
		id = Enums.BlendMode.SOFT_LIGHT
	},
	{
		title = "---"
	},
	{
		title = "Difference",
		id = Enums.BlendMode.DIFFERENCE
	},
	{
		title = "Exclusion",
		id = Enums.BlendMode.EXCLUSION
	},
	{
		title = "---"
	},
	{
		title = "Hue",
		id = Enums.BlendMode.HUE
	},
	{
		title = "Saturation",
		id = Enums.BlendMode.SATURATION
	},
	{
		title = "Color",
		id = Enums.BlendMode.COLOR
	},
	{
		title = "Luminosity",
		id = Enums.BlendMode.LUMINOSITY
	},
	{
		title = "HSV Hue",
		id = Enums.BlendMode.HSV_HUE
	},
	{
		title = "HSV Saturation",
		id = Enums.BlendMode.HSV_SATURATION
	},
	{
		title = "HSV Color",
		id = Enums.BlendMode.HSV_COLOR
	},
	{
		title = "HSV Value",
		id = Enums.BlendMode.VALUE
	}
]

func _ready() -> void:
	for item in items:
		if (item.title == "---"):
			add_separator()
		else:
			add_item(item.title, item.id)
