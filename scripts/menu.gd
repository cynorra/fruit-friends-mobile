
extends Control

var logo: TextureRect
var play_label: Label
var level_label: Label
var coin_btn: Button
var fruits: Array[TextureRect] = []
var _t: = 0.0


func _ready() -> void :
	var bg: = TextureRect.new()
	bg.texture = Shop.bg_texture()
	var on_bg: = func():
		if is_instance_valid(bg):
			bg.texture = Shop.bg_texture()
	Shop.changed.connect(on_bg)
	tree_exiting.connect( func(): Shop.changed.disconnect(on_bg))
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	logo = TextureRect.new()
	logo.texture = Art.LOGO
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.set_anchors_preset(Control.PRESET_CENTER_TOP)
	logo.offset_left = -330
	logo.offset_right = 330
	logo.offset_top = 150
	logo.offset_bottom = 490
	logo.pivot_offset = Vector2(330, 170)
	add_child(logo)


	for i in Art.ITEMS.size():
		var f: = TextureRect.new()
		f.texture = Art.ITEMS[i]
		f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		f.size = Vector2(120, 120)
		f.pivot_offset = Vector2(60, 60)
		add_child(f)
		fruits.append(f)

	var play: = UiKit.tex_button(Art.BTN_PLAY, Vector2(420, 150), _on_play)
	play.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	play.offset_left = -210
	play.offset_right = 210
	play.offset_top = -420
	play.offset_bottom = -270
	add_child(play)
	play_label = UiKit.label(58, Color.WHITE, Color("#0b3d1d"), 14)
	play_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	play_label.offset_top = -14
	play.add_child(play_label)
	level_label = UiKit.label(36, Color.WHITE, Color("#1b2f42"), 12)
	level_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	level_label.offset_left = -200
	level_label.offset_right = 200
	level_label.offset_top = -485
	level_label.offset_bottom = -430
	add_child(level_label)


	var shop_btn: = Button.new()
	shop_btn.focus_mode = Control.FOCUS_NONE
	shop_btn.icon = Art.COIN
	shop_btn.expand_icon = true
	shop_btn.add_theme_constant_override("icon_max_width", 48)
	shop_btn.add_theme_font_size_override("font_size", 34)
	shop_btn.add_theme_color_override("font_color", Color("#e08a00"))
	var ssb: = StyleBoxFlat.new()
	ssb.bg_color = Color(1, 1, 1, 0.92)
	ssb.set_corner_radius_all(40)
	ssb.content_margin_left = 14
	ssb.content_margin_right = 22
	for st in ["normal", "hover", "pressed"]:
		shop_btn.add_theme_stylebox_override(st, ssb)
	shop_btn.position = Vector2(24, 50)
	shop_btn.custom_minimum_size = Vector2(200, 80)
	shop_btn.pressed.connect( func():
		Sfx.play("click")
		UiKit.open_shop(self))
	add_child(shop_btn)
	coin_btn = shop_btn
	Shop.changed.connect(refresh_texts)

	var skins: = UiKit.tex_button(Art.BTN_SKINS, Vector2(96, 96), func(): UiKit.open_skins(self))
	skins.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	skins.offset_left = -232
	skins.offset_right = -136
	skins.offset_top = 40
	skins.offset_bottom = 136
	add_child(skins)

	var gear: = UiKit.tex_button(Art.BTN_SETTINGS, Vector2(96, 96), func(): UiKit.open_settings(self, refresh_texts))
	gear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gear.offset_left = -120
	gear.offset_right = -24
	gear.offset_top = 40
	gear.offset_bottom = 136
	add_child(gear)
	refresh_texts()
	Sfx.play("chime", 0.1)


func refresh_texts() -> void :
	play_label.text = tr("PLAY")
	level_label.text = tr("LEVEL") % (int(Sfx.get_save("progress", "level", 0)) + 1)
	coin_btn.text = "%d  +" % Shop.coins()


func _process(delta: float) -> void :
	_t += delta
	logo.rotation = 0.0
	logo.scale = Vector2.ONE * (1.0 + sin(_t * 2.0) * 0.01)
	var vs: = size

	var n: = fruits.size()
	var per: = ceili(n / 2.0)
	for i in n:
		var f: = fruits[i]
		var row: = i / per
		var col: = i % per
		var step: = vs.x * 0.8 / per
		var x: = vs.x * 0.1 + step * (col + 0.5) + (step * 0.5 if row == 1 else 0.0) - step * 0.25
		var y: = vs.y * 0.43 + row * 125.0 + sin(_t * 1.4 + i * 0.7) * 7.0
		f.position = Vector2(x, y) - f.size / 2.0
		f.rotation = sin(_t * 0.9 + i) * 0.05

func _on_play() -> void :
	get_tree().change_scene_to_file("res://scenes/game.tscn")
