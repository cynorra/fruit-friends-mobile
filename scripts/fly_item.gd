
extends Sprite2D


func setup(color_id: int, px_size: float) -> void :
	texture = Art.ITEMS[color_id]
	scale = Vector2.ONE * px_size / texture.get_width()
