extends Control

const Palette := preload("res://scripts/ui/pixel_palette.gd")

@export_enum("player", "elder", "mist_monster", "word_spirit") var sprite_kind := "player"

func _ready() -> void:
	custom_minimum_size = Vector2(96, 96)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var scale: float = min(size.x / 48.0, size.y / 48.0)
	var origin: Vector2 = (size - Vector2(48, 48) * scale) * 0.5
	draw_set_transform(origin, 0.0, Vector2(scale, scale))
	match sprite_kind:
		"player":
			_draw_player()
		"elder":
			_draw_elder()
		"mist_monster":
			_draw_mist_monster()
		"word_spirit":
			_draw_word_spirit()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _px(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _draw_player() -> void:
	_px(18, 6, 12, 8, Color("#2f5fb8"))
	_px(16, 14, 16, 10, Color("#f0bf8c"))
	_px(14, 24, 20, 16, Color("#3f6fd6"))
	_px(16, 40, 6, 6, Palette.WOOD_DARK)
	_px(28, 40, 6, 6, Palette.WOOD_DARK)

func _draw_elder() -> void:
	_px(17, 6, 14, 8, Color("#d8d8c8"))
	_px(15, 14, 18, 10, Color("#edc093"))
	_px(13, 24, 22, 18, Color("#7a4ba3"))
	_px(12, 38, 24, 5, Color("#d8d8c8"))

func _draw_mist_monster() -> void:
	_px(10, 16, 30, 20, Palette.MIST)
	_px(6, 22, 38, 14, Color("#73758f"))
	_px(16, 22, 5, 5, Color("#1d1c2e"))
	_px(30, 22, 5, 5, Color("#1d1c2e"))
	_px(20, 34, 12, 4, Color("#4f5068"))

func _draw_word_spirit() -> void:
	_px(18, 10, 14, 14, Palette.MAGIC)
	_px(14, 18, 22, 18, Color("#9be3ff"))
	_px(21, 17, 3, 3, Color("#102040"))
	_px(29, 17, 3, 3, Color("#102040"))
	_px(12, 36, 26, 4, Color("#ffffff"))
