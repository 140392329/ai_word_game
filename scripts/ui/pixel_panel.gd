extends PanelContainer

const Palette := preload("res://scripts/ui/pixel_palette.gd")

@export_enum("parchment", "wood") var panel_kind := "parchment"

func _ready() -> void:
	add_theme_stylebox_override("panel", _make_stylebox())

func _make_stylebox() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Palette.PARCHMENT if panel_kind == "parchment" else Palette.WOOD
	box.border_color = Palette.OUTLINE
	box.border_width_left = 4
	box.border_width_right = 4
	box.border_width_top = 4
	box.border_width_bottom = 4
	box.corner_radius_top_left = 0
	box.corner_radius_top_right = 0
	box.corner_radius_bottom_left = 0
	box.corner_radius_bottom_right = 0
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 18
	box.content_margin_bottom = 18
	box.shadow_color = Color(0, 0, 0, 0.25)
	box.shadow_size = 4
	return box
