extends Control

const Palette := preload("res://scripts/ui/pixel_palette.gd")

@export_enum("main_menu", "route_select", "village_dialogue", "forest_battle", "result", "home") var background_kind := "main_menu"
@export var virtual_width := 320
@export var virtual_height := 180

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var scale: float = min(size.x / float(virtual_width), size.y / float(virtual_height))
	var origin: Vector2 = (size - Vector2(virtual_width, virtual_height) * scale) * 0.5
	draw_set_transform(origin, 0.0, Vector2(scale, scale))
	_draw_pixel_scene()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _tile(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _draw_pixel_scene() -> void:
	_tile(0, 0, virtual_width, virtual_height, Palette.SKY)
	match background_kind:
		"main_menu":
			_draw_village(true)
		"route_select":
			_draw_route_field()
		"village_dialogue":
			_draw_village(false)
		"forest_battle":
			_draw_forest_battle()
		"result":
			_draw_result_glade()
		"home":
			_draw_home_room()

func _draw_village(with_title_space: bool) -> void:
	_tile(0, 58, virtual_width, 122, Palette.GRASS)
	_tile(0, 122, virtual_width, 18, Palette.GRASS_LIGHT)
	_tile(0, 108, virtual_width, 18, Palette.WOOD_LIGHT)
	_tile(136, 58, 34, 122, Palette.WOOD_LIGHT)
	_draw_house(28, 64, 52, 38)
	_draw_house(210, 55, 68, 48)
	_tile(230, 124, 90, 56, Palette.WATER)
	_tile(238, 118, 74, 8, Palette.GRASS_LIGHT)
	_draw_tree(14, 74)
	_draw_tree(92, 130)
	_draw_tree(282, 96)
	_draw_field(184, 122)
	if with_title_space:
		_tile(42, 18, 236, 28, Color(0, 0, 0, 0.18))

func _draw_route_field() -> void:
	_tile(0, 52, virtual_width, 128, Palette.GRASS_DARK)
	_tile(0, 100, virtual_width, 22, Palette.WOOD_LIGHT)
	for i in range(6):
		_draw_sign(22 + i * 47, 74, i == 0)
	_draw_tree(12, 118)
	_draw_tree(284, 116)

func _draw_forest_battle() -> void:
	_tile(0, 0, virtual_width, virtual_height, Color("#274333"))
	_tile(0, 106, virtual_width, 74, Palette.GRASS_DARK)
	for x in range(0, 320, 34):
		_draw_tree(x, 38 + int(x % 3) * 8)
	_tile(32, 122, 92, 28, Color("#496b42"))
	_tile(200, 118, 92, 34, Color("#496b42"))
	_tile(0, 150, virtual_width, 30, Color("#203226"))

func _draw_result_glade() -> void:
	_tile(0, 0, virtual_width, virtual_height, Color("#314d3d"))
	_tile(0, 98, virtual_width, 82, Palette.GRASS)
	_tile(56, 70, 208, 72, Color("#6e9a58"))
	_draw_tree(20, 54)
	_draw_tree(270, 54)
	_tile(145, 84, 30, 32, Palette.MAGIC)

func _draw_home_room() -> void:
	_tile(0, 0, virtual_width, virtual_height, Color("#3a2922"))
	_tile(0, 112, virtual_width, 68, Palette.WOOD)
	_tile(24, 38, 78, 52, Palette.WALL)
	_tile(28, 42, 70, 10, Palette.ROOF)
	_tile(206, 42, 70, 42, Palette.PARCHMENT)
	_tile(214, 50, 54, 4, Palette.WOOD)
	_tile(214, 62, 42, 4, Palette.WOOD)

func _draw_house(x: int, y: int, w: int, h: int) -> void:
	_tile(x, y, w, 10, Palette.ROOF)
	_tile(x + 6, y + 10, w - 12, h - 10, Palette.WALL)
	_tile(x + int(w / 2) - 4, y + h - 16, 8, 16, Palette.WOOD_DARK)
	_tile(x + 10, y + 20, 10, 8, Palette.SKY)

func _draw_tree(x: int, y: int) -> void:
	_tile(x + 10, y + 22, 8, 20, Palette.WOOD_DARK)
	_tile(x, y + 10, 28, 22, Palette.GRASS_DARK)
	_tile(x + 4, y, 22, 18, Palette.GRASS)
	_tile(x + 9, y + 4, 12, 8, Palette.GRASS_LIGHT)

func _draw_field(x: int, y: int) -> void:
	_tile(x, y, 42, 34, Palette.FIELD)
	for row in range(3):
		for col in range(4):
			_tile(x + 6 + col * 9, y + 6 + row * 8, 4, 5, Palette.GRASS_DARK)

func _draw_sign(x: int, y: int, active: bool) -> void:
	var color := Palette.PARCHMENT if active else Palette.STONE
	_tile(x + 12, y + 26, 6, 20, Palette.WOOD_DARK)
	_tile(x, y, 30, 24, color)
	_tile(x, y, 30, 3, Palette.OUTLINE)
	_tile(x, y + 21, 30, 3, Palette.OUTLINE)
