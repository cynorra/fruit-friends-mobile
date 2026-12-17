extends Control

static var _rate_checked_session: bool = false

var logo: TextureRect
var play_label: Label
var level_btn: Button
var daily_chal_btn: Button
var coin_btn: Button
var star_btn: Button
var star_dot: Control
var daily_btn: TextureButton
var daily_dot: Control
var mission_btn: TextureButton
var mission_dot: Control
var invite_btn: Button
var fruits: Array[TextureRect] = []
var _t := 0.0


func _ready() -> void:
	var bg := TextureRect.new()
	bg.texture = Shop.bg_texture()
	var on_bg := func():
		if is_instance_valid(bg):
			bg.texture = Shop.bg_texture()
	Shop.changed.connect(on_bg)
	Shop.changed.connect(refresh_texts)
	tree_exiting.connect(func():
		if Shop.changed.is_connected(on_bg):
			Shop.changed.disconnect(on_bg)
		if Shop.changed.is_connected(refresh_texts):
			Shop.changed.disconnect(refresh_texts))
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
		var f := TextureRect.new()
		f.texture = Art.ITEMS[i]
		f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		f.size = Vector2(120, 120)
		f.pivot_offset = Vector2(60, 60)
		add_child(f)
		fruits.append(f)

	var play := UiKit.tex_button(Art.BTN_PLAY, Vector2(420, 150), _on_play)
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

	# Clickable Level pill (left) + Daily Challenge pill (right) above PLAY
	level_btn = Button.new()
	level_btn.focus_mode = Control.FOCUS_NONE
	level_btn.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	level_btn.offset_left = -310
	level_btn.offset_right = -10
	level_btn.offset_top = -505
	level_btn.offset_bottom = -440
	level_btn.add_theme_font_size_override("font_size", 28)
	level_btn.add_theme_color_override("font_color", Color.WHITE)
	level_btn.add_theme_color_override("font_outline_color", Color("#1b2f42"))
	level_btn.add_theme_constant_override("outline_size", 9)
	var lsb := StyleBoxFlat.new()
	lsb.bg_color = Color(0.16, 0.56, 0.88, 0.92)
	lsb.set_corner_radius_all(32)
	lsb.border_color = Color.WHITE
	lsb.set_border_width_all(4)
	for st in ["normal", "hover", "pressed"]:
		level_btn.add_theme_stylebox_override(st, lsb)
	level_btn.pressed.connect(func():
		Sfx.play("click")
		UiKit.open_level_select(self, _on_pick_level))
	add_child(level_btn)

	daily_chal_btn = Button.new()
	daily_chal_btn.focus_mode = Control.FOCUS_NONE
	daily_chal_btn.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	daily_chal_btn.offset_left = 10
	daily_chal_btn.offset_right = 310
	daily_chal_btn.offset_top = -505
	daily_chal_btn.offset_bottom = -440
	daily_chal_btn.add_theme_font_size_override("font_size", 26)
	daily_chal_btn.add_theme_color_override("font_color", Color.WHITE)
	daily_chal_btn.add_theme_color_override("font_outline_color", Color("#7a4a00"))
	daily_chal_btn.add_theme_constant_override("outline_size", 9)
	var dcsb := StyleBoxFlat.new()
	dcsb.bg_color = Color("#f59e0b")
	dcsb.set_corner_radius_all(32)
	dcsb.border_color = Color.WHITE
	dcsb.set_border_width_all(4)
	for st in ["normal", "hover", "pressed"]:
		daily_chal_btn.add_theme_stylebox_override(st, dcsb)
	daily_chal_btn.pressed.connect(func():
		Sfx.play("click")
		Ads.hide_banner()
		Sfx.pending_daily_challenge = true
		get_tree().change_scene_to_file("res://scenes/game.tscn"))
	add_child(daily_chal_btn)

	# Top-left Coins pill
	var shop_btn := Button.new()
	shop_btn.focus_mode = Control.FOCUS_NONE
	shop_btn.icon = Art.COIN
	shop_btn.expand_icon = true
	shop_btn.add_theme_constant_override("icon_max_width", 46)
	shop_btn.add_theme_font_size_override("font_size", 32)
	shop_btn.add_theme_color_override("font_color", Color("#e08a00"))
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color(1, 1, 1, 0.92)
	ssb.set_corner_radius_all(40)
	ssb.content_margin_left = 14
	ssb.content_margin_right = 20
	for st in ["normal", "hover", "pressed"]:
		shop_btn.add_theme_stylebox_override(st, ssb)
	shop_btn.position = Vector2(22, 48)
	shop_btn.custom_minimum_size = Vector2(185, 76)
	shop_btn.pressed.connect(func():
		Sfx.play("click")
		UiKit.open_shop(self))
	add_child(shop_btn)
	coin_btn = shop_btn

	# Clickable Total Stars / Star Chest pill next to Coins
	star_btn = Button.new()
	star_btn.focus_mode = Control.FOCUS_NONE
	star_btn.icon = Art.STAR
	star_btn.expand_icon = true
	star_btn.add_theme_constant_override("icon_max_width", 42)
	star_btn.add_theme_font_size_override("font_size", 30)
	star_btn.add_theme_color_override("font_color", Color("#e08a00"))
	var stsb := StyleBoxFlat.new()
	stsb.bg_color = Color(1, 1, 1, 0.92)
	stsb.set_corner_radius_all(38)
	stsb.content_margin_left = 12
	stsb.content_margin_right = 18
	for st in ["normal", "hover", "pressed"]:
		star_btn.add_theme_stylebox_override(st, stsb)
	star_btn.position = Vector2(218, 48)
	star_btn.custom_minimum_size = Vector2(130, 76)
	star_btn.pressed.connect(func():
		Sfx.play("click")
		UiKit.open_star_chest(self, refresh_texts))
	add_child(star_btn)
	star_dot = UiKit.badge(star_btn, "!")
	star_dot.add_theme_stylebox_override("normal", _dot_style())

	# Daily Reward button (bottom-right, above adaptive banner safe area)
	daily_btn = UiKit.tex_button(Art.SHOP_GIFT, Vector2(108, 108), func():
		UiKit.open_daily_reward(self, refresh_texts))
	daily_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	daily_btn.offset_left = -138
	daily_btn.offset_right = -30
	daily_btn.offset_top = -255
	daily_btn.offset_bottom = -147
	add_child(daily_btn)
	daily_dot = UiKit.badge(daily_btn, "!")
	daily_dot.add_theme_stylebox_override("normal", _dot_style())

	# Missions button (bottom-left, symmetric above adaptive banner safe area)
	mission_btn = UiKit.tex_button(Art.MEDAL, Vector2(108, 108), func():
		UiKit.open_missions(self, refresh_texts))
	mission_btn.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	mission_btn.offset_left = 30
	mission_btn.offset_right = 138
	mission_btn.offset_top = -255
	mission_btn.offset_bottom = -147
	add_child(mission_btn)
	mission_dot = UiKit.badge(mission_btn, "!")
	mission_dot.add_theme_stylebox_override("normal", _dot_style())

	# Invite Friends viral button (bottom-center, above adaptive banner safe area)
	invite_btn = UiKit._pill_button("", Color("#ec4899"), 300, func():
		UiKit.open_invite(self, refresh_texts))
	invite_btn.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	invite_btn.offset_left = -150
	invite_btn.offset_right = 150
	invite_btn.offset_top = -238
	invite_btn.offset_bottom = -162
	add_child(invite_btn)

	var skins := UiKit.tex_button(Art.BTN_SKINS, Vector2(92, 92), func(): UiKit.open_skins(self))
	skins.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	skins.offset_left = -222
	skins.offset_right = -130
	skins.offset_top = 42
	skins.offset_bottom = 134
	add_child(skins)

	var gear := UiKit.tex_button(Art.BTN_SETTINGS, Vector2(92, 92), func(): UiKit.open_settings(self, refresh_texts))
	gear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gear.offset_left = -114
	gear.offset_right = -22
	gear.offset_top = 42
	gear.offset_bottom = 134
	add_child(gear)
	refresh_texts()
	Sfx.play("chime", 0.1)
	Ads.show_banner()
	if not _rate_checked_session and Social.should_prompt_rate_on_launch():
		_rate_checked_session = true
		get_tree().create_timer(1.6).timeout.connect(func():
			if not is_inside_tree():
				return
			for ch in get_children():
				if ch.has_meta("box"):
					return
			if Social.should_prompt_rate_on_launch():
				UiKit.open_rate_us(self))


func _dot_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#ff3150")
	sb.set_corner_radius_all(18)
	sb.border_color = Color.WHITE
	sb.set_border_width_all(3)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	return sb


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		for i in range(get_child_count() - 1, -1, -1):
			var ch := get_child(i)
			if ch.has_meta("box"):
				ch.queue_free()
				return
		get_tree().quit()


func refresh_texts() -> void:
	if not is_instance_valid(play_label):
		return
	play_label.text = tr("PLAY")
	level_btn.text = (tr("LEVEL") % (int(Sfx.get_save("progress", "level", 0)) + 1)) + "  ▾"
	if is_instance_valid(daily_chal_btn):
		var done_mark: String = "✓ " if Sfx.is_daily_challenge_done_today() else "★ "
		daily_chal_btn.text = done_mark + tr("DAILY_CHAL")
	coin_btn.text = "%d  +" % Shop.coins()
	if is_instance_valid(star_btn):
		star_btn.text = "%d" % Sfx.get_total_stars()
	if is_instance_valid(star_dot):
		star_dot.visible = Sfx.can_open_star_chest()
	if is_instance_valid(daily_dot):
		daily_dot.visible = Sfx.can_claim_daily() or Sfx.can_free_spin()
	if is_instance_valid(mission_dot):
		mission_dot.visible = Sfx.has_claimable_mission()
	if is_instance_valid(invite_btn):
		var suffix: String = (" +%d" % Social.SHARE_DAILY_REWARD) if Social.can_claim_share_bonus() else ""
		invite_btn.text = tr("INVITE_BTN") + suffix


func _process(delta: float) -> void:
	_t += delta
	logo.rotation = 0.0
	logo.scale = Vector2.ONE * (1.0 + sin(_t * 2.0) * 0.012)
	if is_instance_valid(daily_btn) and (Sfx.can_claim_daily() or Sfx.can_free_spin()):
		daily_btn.scale = Vector2.ONE * (1.0 + absf(sin(_t * 3.5)) * 0.08)
	elif is_instance_valid(daily_btn):
		daily_btn.scale = Vector2.ONE
	if is_instance_valid(mission_btn) and Sfx.has_claimable_mission():
		mission_btn.scale = Vector2.ONE * (1.0 + absf(sin(_t * 3.5 + 1.0)) * 0.08)
	elif is_instance_valid(mission_btn):
		mission_btn.scale = Vector2.ONE
	var vs := size
	var n := fruits.size()
	var per := ceili(n / 2.0)
	for i in n:
		var f := fruits[i]
		var row := i / per
		var col := i % per
		var step := vs.x * 0.8 / per
		var x := vs.x * 0.1 + step * (col + 0.5) + (step * 0.5 if row == 1 else 0.0) - step * 0.25
		var y := vs.y * 0.43 + row * 125.0 + sin(_t * 1.4 + i * 0.7) * 7.0
		f.position = Vector2(x, y) - f.size / 2.0
		f.rotation = sin(_t * 0.9 + i) * 0.05


func _on_pick_level(idx: int) -> void:
	Ads.hide_banner()
	Sfx.pending_daily_challenge = false
	Sfx.set_save("progress", "level", idx)
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _on_play() -> void:
	Ads.hide_banner()
	Sfx.pending_daily_challenge = false
	get_tree().change_scene_to_file("res://scenes/game.tscn")
