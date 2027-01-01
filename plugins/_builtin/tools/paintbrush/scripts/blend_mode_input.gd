extends OptionButton

# TODO: localization strings
var items = [
	{
		title = "Normal",
		id = CanvasManager.BlendMode.NORMAL
	},
	{
		title = "Add",
		id = CanvasManager.BlendMode.ADD
	},
	{
		title = "Subtract",
		id = CanvasManager.BlendMode.SUBTRACT
	},
	{
		title = "Multiply",
		id = CanvasManager.BlendMode.MULTIPLY
	},
	{
		title = "Divide",
		id = CanvasManager.BlendMode.DIVIDE
	},
	{
		title = "---"
	},
	{
		title = "Screen",
		id = CanvasManager.BlendMode.SCREEN
	},
	{
		title = "Overlay",
		id = CanvasManager.BlendMode.OVERLAY
	},
	{
		title = "Darken",
		id = CanvasManager.BlendMode.DARKEN
	},
	{
		title = "Lighten",
		id = CanvasManager.BlendMode.LIGHTEN
	},
	{
		title = "---"
	},
	{
		title = "Color Dodge",
		id = CanvasManager.BlendMode.COLOR_DODGE
	},
	{
		title = "Color Burn",
		id = CanvasManager.BlendMode.COLOR_BURN
	},
	{
		title = "Hard Light",
		id = CanvasManager.BlendMode.HARD_LIGHT
	},
	{
		title = "Soft Light",
		id = CanvasManager.BlendMode.SOFT_LIGHT
	},
	{
		title = "---"
	},
	{
		title = "Difference",
		id = CanvasManager.BlendMode.DIFFERENCE
	},
	{
		title = "Exclusion",
		id = CanvasManager.BlendMode.EXCLUSION
	},
	{
		title = "---"
	},
	{
		title = "Hue",
		id = CanvasManager.BlendMode.HUE
	},
	{
		title = "Saturation",
		id = CanvasManager.BlendMode.SATURATION
	},
	{
		title = "Color",
		id = CanvasManager.BlendMode.COLOR
	},
	{
		title = "Luminosity",
		id = CanvasManager.BlendMode.LUMINOSITY
	},
	{
		title = "HSV Hue",
		id = CanvasManager.BlendMode.HSV_HUE
	},
	{
		title = "HSV Saturation",
		id = CanvasManager.BlendMode.HSV_SATURATION
	},
	{
		title = "HSV Color",
		id = CanvasManager.BlendMode.HSV_COLOR
	},
	{
		title = "HSV Value",
		id = CanvasManager.BlendMode.VALUE
	}
]

func _ready() -> void:
	for item in items:
		if (item.title == "---"):
			add_separator()
		else:
			add_item(item.title, item.id)
