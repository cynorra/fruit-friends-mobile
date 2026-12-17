
class_name UiKit
extends RefCounted

const LANG_NAMES: = {"en": "English", "az": "Azərbaycan", "tr": "Türkçe", "ru": "Русский", 
	"es": "Español", "pt": "Português", "de": "Deutsch", "fr": "Français"}
const LOCALES: = ["en", "az", "tr", "ru", "es", "pt", "de", "fr"]


static func label(size: int, color: Color, outline: = Color.BLACK, outline_size: = 0) -> Label:
	var l: = Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outline_size > 0:
		l.add_theme_color_override("font_outline_color", outline)
		l.add_theme_constant_override("outline_size", outline_size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func tex_button(tex: Texture2D, size: Vector2, cb: Callable) -> TextureButton:
	var b: = TextureButton.new()
	b.texture_normal = tex
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = size
	b.size = size
	b.pivot_offset = size / 2.0
	b.button_down.connect( func(): b.create_tween().tween_property(b, "scale", Vector2(0.88, 0.88), 0.06))
	b.button_up.connect( func(): b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK))
	b.pressed.connect( func():
		Sfx.play("click")
		cb.call())
	return b


static func badge(parent: Control, text: String, color: = Color("#ff3150")) -> Label:
	var l: = label(24, Color.WHITE, Color("#1b2f42"), 6)
	var sb: = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(18)
	sb.border_color = Color.WHITE
	sb.set_border_width_all(3)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	l.add_theme_stylebox_override("normal", sb)
	l.text = text
	l.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	l.offset_left = -44
	l.offset_right = 4
	l.offset_top = -4
	l.offset_bottom = 34
	parent.add_child(l)
	return l


static func popup_frame(parent: Control, title: String, box_size: = Vector2(560, 640)) -> Control:
	for ch in parent.get_children():
		if ch.has_meta("box") and not ch.is_queued_for_deletion():
			ch.queue_free()
	var layer: = Control.new()
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(layer)
	var dim: = ColorRect.new()
	dim.color = Color(0.1, 0.03, 0.12, 0.5)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var center: = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var box: = Control.new()
	box.custom_minimum_size = box_size
	box.pivot_offset = box_size / 2.0
	center.add_child(box)
	var panel: = NinePatchRect.new()
	panel.texture = Art.PANEL
	for m in ["patch_margin_left", "patch_margin_right", "patch_margin_top", "patch_margin_bottom"]:
		panel.set(m, 60)
	panel.position = Vector2(0, 70)
	panel.size = box_size - Vector2(0, 70)
	box.add_child(panel)
	var rib: = TextureRect.new()
	rib.texture = Art.RIBBON
	rib.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rib.position = Vector2(-10, 20)
	rib.size = Vector2(box_size.x + 20, 151)
	box.add_child(rib)
	var t: = label(50, Color.WHITE, Color("#173a5c"), 14)
	t.text = title
	t.position = Vector2(-10, 20)
	t.size = Vector2(box_size.x + 20, 125)
	t.name = "Title"
	box.add_child(t)
	box.scale = Vector2(0.6, 0.6)
	box.create_tween().tween_property(box, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	layer.set_meta("box", box)
	return layer


static func open_settings(parent: Control, on_change: = Callable()) -> void :
	var layer: = popup_frame(parent, tr_("SETTINGS"), Vector2(560, 700))
	var box: Control = layer.get_meta("box")
	var rows: = [["music", Art.BTN_MUSIC, "MUSIC"], ["sound", Art.BTN_SOUND, "SOUND"], ["vibration", Art.BTN_VIBRATE, "VIBRATION"]]
	var y: = 190.0
	for r in rows:
		var key: String = r[0]
		var lab: = label(34, Color("#2f4858"))
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		lab.position = Vector2(190, y)
		lab.size = Vector2(320, 100)
		box.add_child(lab)
		var holder: = {}
		var refresh: = func():
			var on: bool = Sfx.get(key + "_on")
			holder["btn"].modulate = Color.WHITE if on else Color(0.55, 0.55, 0.6, 0.8)
			lab.text = tr_(r[2]) + ("" if on else "  ✕")
		var btn: = tex_button(r[1], Vector2(100, 100), func():
			Sfx.set_setting(key, not Sfx.get(key + "_on"))
			refresh.call())
		holder["btn"] = btn
		btn.position = Vector2(70, y)
		box.add_child(btn)
		refresh.call()
		y += 115
	var lang_lab: = label(34, Color("#2f4858"))
	lang_lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	lang_lab.position = Vector2(190, y)
	lang_lab.size = Vector2(320, 100)
	box.add_child(lang_lab)
	var lang_refresh: = func():
		lang_lab.text = LANG_NAMES.get(TranslationServer.get_locale().substr(0, 2), "English")
		(box.get_node("Title") as Label).text = tr_("SETTINGS")
	var lb: = tex_button(Art.BTN_LANG, Vector2(100, 100), func():
		var cur: = TranslationServer.get_locale().substr(0, 2)
		Sfx.set_setting("locale", LOCALES[(LOCALES.find(cur) + 1) % LOCALES.size()])
		lang_refresh.call()
		if on_change.is_valid():
			on_change.call())
	lb.position = Vector2(70, y)
	box.add_child(lb)
	lang_refresh.call()
	var close: = tex_button(Art.BTN_CLOSE, Vector2(100, 100), func(): layer.queue_free())
	close.position = Vector2(230, 640)
	box.add_child(close)
	var rate_btn := _pill_button("★ " + tr_("RATE_US"), Color("#f59e0b"), 240, func():
		Social.open_store_rating())
	rate_btn.position = Vector2(160, 530)
	box.add_child(rate_btn)
	var ver_lbl := label(20, Color("#7c91a3"))
	ver_lbl.text = "v%s  •  %s" % [Config.APP_VERSION, Social.get_invite_code()]
	ver_lbl.position = Vector2(40, 610)
	ver_lbl.size = Vector2(480, 28)
	box.add_child(ver_lbl)


static func tr_(key: String) -> String:
	return TranslationServer.translate(key)


static func fake_rewarded_ad(parent: Control, on_done: Callable) -> void :

	var layer: = popup_frame(parent, tr_("FREE"), Vector2(520, 460))
	var box: Control = layer.get_meta("box")
	var l: = label(30, Color("#2f4858"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = tr_("AD_PLACEHOLDER")
	l.position = Vector2(40, 180)
	l.size = Vector2(440, 160)
	box.add_child(l)
	var ic: = TextureRect.new()
	ic.texture = Art.BTN_AD
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.size = Vector2(110, 110)
	ic.position = Vector2(205, 330)
	box.add_child(ic)
	await parent.get_tree().create_timer(2.0).timeout
	layer.queue_free()
	on_done.call()




static func _pill_button(text: String, color: Color, w: float, cb: Callable) -> Button:
	var b: = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w, 76)
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb: = StyleBoxFlat.new()
		sb.bg_color = color.darkened(0.15) if st == "pressed" else (Color(0.7, 0.7, 0.72) if st == "disabled" else color)
		sb.set_corner_radius_all(38)
		sb.border_color = Color.WHITE
		sb.set_border_width_all(4)
		sb.shadow_color = Color(0, 0, 0, 0.25)
		sb.shadow_size = 4
		sb.shadow_offset = Vector2(0, 4)
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_font_size_override("font_size", 30)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(c, Color.WHITE)
	b.add_theme_color_override("font_outline_color", color.darkened(0.5))
	b.add_theme_constant_override("outline_size", 8)
	b.pressed.connect( func():
		Sfx.play("click")
		cb.call())
	return b


static func open_shop(parent: Control) -> void :
	var layer: = popup_frame(parent, tr_("SHOP"), Vector2(640, 1120))
	var box: Control = layer.get_meta("box")
	var list: = VBoxContainer.new()
	list.position = Vector2(40, 170)
	list.size = Vector2(560, 760)
	list.add_theme_constant_override("separation", 12)
	box.add_child(list)
	var status: = label(26, Color("#2f4858"))
	status.position = Vector2(40, 935)
	status.size = Vector2(560, 50)
	box.add_child(status)
	var rebuild: = func(): pass
	var holder: = {}

	var add_row: = func(icon: Texture2D, title: String, sub: String, btn: Control, gold: = false):
		var row: = PanelContainer.new()
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color("#fff4c2") if gold else Color(1, 1, 1, 0.95)
		sb.set_corner_radius_all(26)
		sb.border_color = Color("#ffb800") if gold else Color("#d6e4ee")
		sb.set_border_width_all(4 if gold else 2)
		sb.content_margin_left = 12
		sb.content_margin_right = 14
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		row.add_theme_stylebox_override("panel", sb)
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		row.add_child(h)
		var ic: = TextureRect.new()
		ic.texture = icon
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.custom_minimum_size = Vector2(100, 100)
		h.add_child(ic)
		var v: = VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(v)
		var t: = label(32, Color("#24394a"))
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		t.text = title
		v.add_child(t)
		if sub != "":
			var s: = label(21, Color("#6b8193"))
			s.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			s.custom_minimum_size = Vector2(230, 0)
			s.text = sub
			v.add_child(s)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(btn)
		list.add_child(row)

	var buy_btn: = func(id: String) -> Control:
		if not Shop.PRODUCTS[id]["consumable"] and Shop.owns(id):
			var b: Button = _pill_button(tr_("OWNED"), Color("#9aa0a6"), 150, func(): pass)
			b.disabled = true
			return b
		return _pill_button(Shop.prices[id], Color("#22b84f"), 150, func():
			status.text = "..."
			Shop.buy(id))

	rebuild = func():
		for c in list.get_children():
			c.queue_free()
		if not Shop.owns("starter_pack"):
			add_row.call(Art.SHOP_GIFT, tr_("STARTER"), tr_("STARTER_DESC") % [Shop.STARTER_COINS, Shop.STARTER_HINTS], buy_btn.call("starter_pack"), true)
		add_row.call(Art.SHOP_NOADS, tr_("NO_ADS"), tr_("NO_ADS_DESC"), buy_btn.call("no_ads"))
		var icons: = [Art.SHOP_COINS[0], Art.SHOP_COINS[1], Art.SHOP_COINS[2]]
		var ids: = ["coins_500", "coins_1500", "coins_4000"]
		for i in 3:
			var n: int = Shop.PRODUCTS[ids[i]]["coins"]
			add_row.call(icons[i], tr_("COINS_N") % n, tr_("BEST_VALUE") if i == 2 else "", buy_btn.call(ids[i]))
		var hb: Button = _pill_button("%d" % Shop.HINT_PACK_COST, Color("#ffa000"), 150, func():
			if Shop.buy_hints_with_coins():
				Sfx.play("seal")
				status.text = tr_("THANKS")
			else:
				Sfx.play("error")
				status.text = tr_("NOT_ENOUGH"))
		hb.icon = Art.COIN
		hb.expand_icon = true
		hb.add_theme_constant_override("icon_max_width", 40)
		add_row.call(Art.BTN_HINT, tr_("HINTS_N") % Shop.HINT_PACK, "", hb)
	holder["rebuild"] = rebuild
	rebuild.call()

	var on_done: = func(id: String, ok: bool):
		if not is_instance_valid(layer):
			return
		status.text = tr_("THANKS") if ok else ""
		if ok:
			Sfx.play("win")
		holder["rebuild"].call()
	Shop.purchase_done.connect(on_done)
	var on_changed: = func():
		if is_instance_valid(layer):
			holder["rebuild"].call()
	Shop.changed.connect(on_changed)
	layer.tree_exiting.connect( func():
		Shop.purchase_done.disconnect(on_done)
		Shop.changed.disconnect(on_changed))

	var restore: = Button.new()
	restore.flat = true
	restore.text = tr_("RESTORE")
	restore.focus_mode = Control.FOCUS_NONE
	restore.add_theme_font_size_override("font_size", 24)
	restore.add_theme_color_override("font_color", Color("#2a7ad8"))
	restore.position = Vector2(40, 975)
	restore.size = Vector2(560, 40)
	restore.pressed.connect( func(): Shop.restore())
	box.add_child(restore)
	if Shop.is_test_mode():
		var tm: = label(20, Color("#c0392b"))
		tm.text = tr_("TEST_MODE")
		tm.position = Vector2(40, 1012)
		tm.size = Vector2(560, 30)
		box.add_child(tm)
	var close: = tex_button(Art.BTN_CLOSE, Vector2(100, 100), func(): layer.queue_free())
	close.position = Vector2(270, 1050)
	box.add_child(close)


static func open_offer(parent: Control, title: String, icon: Texture2D, message: String, cost: int, 
		on_coins: Callable, on_ad: = Callable(), on_restart: = Callable()) -> Control:

	var h: = 640.0 if message != "" else 560.0
	var layer: = popup_frame(parent, title, Vector2(560, h))
	var box: Control = layer.get_meta("box")
	var ic: = TextureRect.new()
	ic.texture = icon
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.size = Vector2(130, 130)
	ic.position = Vector2(215, 165)
	box.add_child(ic)
	var y: = 330.0
	if message != "":
		var l: = label(26, Color("#2f4858"))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.text = message
		l.position = Vector2(40, 300)
		l.size = Vector2(480, 80)
		box.add_child(l)
		y = 400.0
	var two: = on_ad.is_valid()
	var cb: Button = _pill_button("%d" % cost, Color("#f2a93b"), 220, func():
		layer.queue_free()
		on_coins.call())
	cb.icon = Art.COIN
	cb.expand_icon = true
	cb.add_theme_constant_override("icon_max_width", 40)
	cb.position = Vector2(40 if two else 170, y)
	box.add_child(cb)
	if two:
		var ab: Button = _pill_button(tr_("FREE"), Color("#2fae5f"), 220, func():
			layer.queue_free()
			on_ad.call())
		ab.icon = Art.BTN_AD
		ab.expand_icon = true
		ab.add_theme_constant_override("icon_max_width", 44)
		ab.position = Vector2(300, y)
		box.add_child(ab)
	var by: = y + 120.0
	if on_restart.is_valid():
		var rb: = tex_button(Art.BTN_RESTART, Vector2(90, 90), func():
			layer.queue_free()
			on_restart.call())
		rb.position = Vector2(170, by)
		box.add_child(rb)
	var close: = tex_button(Art.BTN_CLOSE, Vector2(90, 90), func(): layer.queue_free())
	close.position = Vector2(300 if on_restart.is_valid() else 235, by)
	box.add_child(close)
	return layer


static func open_hint_offer(parent: Control, on_ad: Callable, on_coins: Callable) -> void :

	open_offer(parent, tr_("HINTS_N") % Shop.HINT_PACK, Art.BTN_HINT, "", Shop.HINT_PACK_COST, on_coins, on_ad)


static func open_skins(parent: Control) -> void :

	var layer: = popup_frame(parent, tr_("SKINS"), Vector2(640, 1060))
	var box: Control = layer.get_meta("box")
	var status: = label(26, Color("#2f4858"))
	status.position = Vector2(40, 905)
	status.size = Vector2(560, 40)
	box.add_child(status)
	var holder: = {}
	var build: = func():
		for c in box.get_children():
			if c.has_meta("skin_ui"):
				c.queue_free()
		var y: = 165.0
		for kind in ["box", "bg"]:
			var head: = label(30, Color("#24394a"))
			head.text = tr_("SKIN_BOXES" if kind == "box" else "SKIN_BACKGROUNDS")
			head.position = Vector2(40, y)
			head.size = Vector2(560, 44)
			head.set_meta("skin_ui", true)
			box.add_child(head)
			y += 50.0
			var i: = 0
			for e in Shop.SKINS[kind]:
				var id: String = e[0]
				var x: = 40.0 + i * 142.0
				var tex: Texture2D = Art.BOX_SKINS[id] if kind == "box" else Art.BG_SKINS[id]
				var b: = TextureButton.new()
				b.texture_normal = tex
				b.ignore_texture_size = true
				b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED if kind == "box" else TextureButton.STRETCH_KEEP_ASPECT_COVERED
				b.position = Vector2(x + 6, y)
				b.size = Vector2(118, 250)
				b.set_meta("skin_ui", true)
				var sel: = Shop.skin_selected(kind) == id
				if sel:
					var fr: = ReferenceRect.new()
					fr.border_color = Color("#2fae5f")
					fr.border_width = 6
					fr.editor_only = false
					fr.position = Vector2(x, y - 6)
					fr.size = Vector2(130, 262)
					fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
					fr.set_meta("skin_ui", true)
					box.add_child(fr)
				b.pressed.connect( func():
					Sfx.play("click")
					if Shop.use_skin(kind, id):
						status.text = ""
					else:
						Sfx.play("error")
						status.text = tr_("NOT_ENOUGH"))
				box.add_child(b)
				var tag: = label(24, Color.WHITE, Color("#1b2f42"), 6)
				tag.position = Vector2(x, y + 256)
				tag.size = Vector2(130, 36)
				tag.set_meta("skin_ui", true)
				if sel:
					tag.text = tr_("SKIN_ON")
				elif Shop.skin_owned(kind, id):
					tag.text = tr_("SKIN_USE")
				else:
					tag.text = "%d" % e[1]
					var ci: = TextureRect.new()
					ci.texture = Art.COIN
					ci.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					ci.size = Vector2(30, 30)
					ci.position = Vector2(x + 14, y + 259)
					ci.set_meta("skin_ui", true)
					box.add_child(ci)
				box.add_child(tag)
				i += 1
			y += 310.0
	holder["build"] = build
	build.call()
	var on_changed: = func():
		if is_instance_valid(layer):
			holder["build"].call()
	Shop.changed.connect(on_changed)
	layer.tree_exiting.connect( func(): Shop.changed.disconnect(on_changed))
	var close: = tex_button(Art.BTN_CLOSE, Vector2(100, 100), func(): layer.queue_free())
	close.position = Vector2(270, 955)
	box.add_child(close)


static func open_daily_reward(parent: Control, on_claimed: Callable = Callable()) -> void :
	var layer := popup_frame(parent, tr_("DAILY_REWARD"), Vector2(580, 770))
	var box: Control = layer.get_meta("box")
	var can_claim := Sfx.can_claim_daily()
	var streak := Sfx.get_daily_streak()
	var day_num := (streak % Sfx.DAILY_REWARDS.size()) + 1
	var reward := Sfx.get_next_daily_reward()

	var ic := TextureRect.new()
	ic.texture = Art.SHOP_GIFT
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.size = Vector2(140, 140)
	ic.position = Vector2(220, 160)
	box.add_child(ic)

	var day_lbl := label(34, Color("#24394a"))
	day_lbl.text = tr_("STREAK_DAY") % day_num
	day_lbl.position = Vector2(40, 310)
	day_lbl.size = Vector2(500, 46)
	box.add_child(day_lbl)

	var rew_row := HBoxContainer.new()
	rew_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rew_row.position = Vector2(90, 362)
	rew_row.size = Vector2(400, 62)
	rew_row.add_theme_constant_override("separation", 10)
	box.add_child(rew_row)
	var ci := TextureRect.new()
	ci.texture = Art.COIN
	ci.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ci.custom_minimum_size = Vector2(52, 52)
	rew_row.add_child(ci)
	var rl := label(44, Color("#ffb800"), Color("#7a4a00"), 10)
	rl.text = "+%d" % reward
	rew_row.add_child(rl)

	if can_claim:
		var claim_btn := _pill_button(tr_("CLAIM"), Color("#22b84f"), 320, func():
			var got := Sfx.claim_daily()
			if got > 0:
				Shop.add_coins(got)
				Sfx.play("win")
				Sfx.vibrate(50)
				Firebase.log_daily_reward(day_num, got)
				Backend.request_sync()
				if on_claimed.is_valid():
					on_claimed.call()
			layer.queue_free())
		claim_btn.position = Vector2(130, 442)
		box.add_child(claim_btn)
	else:
		var done_lbl := label(28, Color("#6b8193"))
		done_lbl.text = tr_("CLAIMED")
		done_lbl.position = Vector2(40, 452)
		done_lbl.size = Vector2(500, 46)
		box.add_child(done_lbl)

	var spin_suffix: String = " ★" if Sfx.can_free_spin() else ""
	var spin_btn := _pill_button(tr_("LUCKY_SPIN") + spin_suffix, Color("#f59e0b"), 320, func():
		layer.queue_free()
		open_lucky_spin(parent, on_claimed))
	spin_btn.position = Vector2(130, 534)
	box.add_child(spin_btn)

	var close := tex_button(Art.BTN_CLOSE, Vector2(96, 96), func(): layer.queue_free())
	close.position = Vector2(242, 650)
	box.add_child(close)


static func open_level_select(parent: Control, on_select: Callable) -> void :
	var layer := popup_frame(parent, tr_("LEVELS"), Vector2(640, 1020))
	var box: Control = layer.get_meta("box")
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(36, 175)
	scroll.size = Vector2(568, 700)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)

	var max_unlocked := Sfx.get_max_unlocked_level()
	var total := LevelData.LEVELS.size()
	for i in total:
		var unlocked := i <= max_unlocked
		var stars := Sfx.get_level_stars(i)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(126, 126)
		btn.focus_mode = Control.FOCUS_NONE
		btn.disabled = not unlocked
		var bg_col := Color("#2a8fe0") if unlocked else Color("#9aa9b5")
		for st in ["normal", "hover", "pressed", "disabled"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = bg_col.darkened(0.15) if st == "pressed" else bg_col
			sb.set_corner_radius_all(24)
			sb.border_color = Color("#ffd21f") if (unlocked and stars == 3) else Color.WHITE
			sb.set_border_width_all(4)
			btn.add_theme_stylebox_override(st, sb)
		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(vb)
		var num := label(36, Color.WHITE, Color("#173a5c"), 8)
		num.text = str(i + 1)
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(num)
		var srow := HBoxContainer.new()
		srow.alignment = BoxContainer.ALIGNMENT_CENTER
		srow.add_theme_constant_override("separation", 2)
		srow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(srow)
		for s in 3:
			var si := TextureRect.new()
			si.texture = Art.STAR if s < stars else Art.STAR_EMPTY
			si.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			si.custom_minimum_size = Vector2(26, 26)
			si.mouse_filter = Control.MOUSE_FILTER_IGNORE
			srow.add_child(si)
		if unlocked:
			var idx := i
			btn.pressed.connect(func():
				Sfx.play("click")
				layer.queue_free()
				on_select.call(idx))
		grid.add_child(btn)

	var close := tex_button(Art.BTN_CLOSE, Vector2(96, 96), func(): layer.queue_free())
	close.position = Vector2(272, 900)
	box.add_child(close)


static func open_invite(parent: Control, on_updated: Callable = Callable()) -> void :
	var layer := popup_frame(parent, tr_("INVITE_TITLE"), Vector2(640, 1040))
	var box: Control = layer.get_meta("box")

	var desc := label(24, Color("#2f4858"))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.text = tr_("INVITE_DESC") % [Social.SHARE_DAILY_REWARD, Social.REFERRAL_REWARD_COINS]
	desc.position = Vector2(40, 168)
	desc.size = Vector2(560, 86)
	box.add_child(desc)

	# Player's own invite code box
	var code_lbl := label(22, Color("#6b8193"))
	code_lbl.text = tr_("YOUR_CODE")
	code_lbl.position = Vector2(40, 258)
	code_lbl.size = Vector2(560, 32)
	box.add_child(code_lbl)

	var status := label(24, Color("#1d873b"))
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.position = Vector2(40, 622)
	status.size = Vector2(560, 48)
	box.add_child(status)

	var code_str: String = Social.get_invite_code()
	var code_btn := _pill_button(code_str, Color("#2a8fe0"), 340, func():
		DisplayServer.clipboard_set(code_str)
		status.text = tr_("SHARE_COPIED")
		Sfx.play("chime"))
	code_btn.position = Vector2(150, 294)
	box.add_child(code_btn)

	var on_share_done := func(bonus: int):
		if bonus > 0:
			status.text = tr_("SHARE_BONUS_GOT") % bonus
			Sfx.play("win")
			Sfx.vibrate(45)
		else:
			status.text = tr_("SHARE_COPIED")
			Sfx.play("chime")
		if on_updated.is_valid():
			on_updated.call()

	# 2x2 Social Share buttons
	var wa_btn := _pill_button("WhatsApp", Color("#25d366"), 260, func():
		on_share_done.call(Social.share_to_whatsapp(Social.build_invite_message())))
	wa_btn.position = Vector2(48, 396)
	box.add_child(wa_btn)

	var tg_btn := _pill_button("Telegram", Color("#229ed9"), 260, func():
		on_share_done.call(Social.share_to_telegram(Social.build_invite_message())))
	tg_btn.position = Vector2(332, 396)
	box.add_child(tg_btn)

	var x_btn := _pill_button("X / Twitter", Color("#1f2937"), 260, func():
		on_share_done.call(Social.share_to_x(Social.build_invite_message())))
	x_btn.position = Vector2(48, 494)
	box.add_child(x_btn)

	var cp_btn := _pill_button(tr_("COPY_LINK"), Color("#f59e0b"), 260, func():
		on_share_done.call(Social.copy_share_text(Social.build_invite_message())))
	cp_btn.position = Vector2(332, 494)
	box.add_child(cp_btn)

	# Redeem friend's invite code section
	var ref_lbl := label(22, Color("#6b8193"))
	ref_lbl.text = tr_("HAVE_CODE")
	ref_lbl.position = Vector2(40, 684)
	ref_lbl.size = Vector2(560, 34)
	box.add_child(ref_lbl)

	if Social.has_redeemed_referral():
		var already := label(26, Color("#22b84f"))
		already.text = tr_("REF_REDEEMED")
		already.position = Vector2(40, 730)
		already.size = Vector2(560, 50)
		box.add_child(already)
	else:
		var inp := LineEdit.new()
		inp.placeholder_text = "FF-XXXXXX"
		inp.max_length = 9
		inp.alignment = HORIZONTAL_ALIGNMENT_CENTER
		inp.position = Vector2(48, 728)
		inp.size = Vector2(310, 72)
		inp.add_theme_font_size_override("font_size", 30)
		inp.add_theme_color_override("font_color", Color("#24394a"))
		var isb := StyleBoxFlat.new()
		isb.bg_color = Color("#f0f5fa")
		isb.set_corner_radius_all(20)
		isb.border_color = Color("#b8cbe0")
		isb.set_border_width_all(3)
		inp.add_theme_stylebox_override("normal", isb)
		inp.add_theme_stylebox_override("focus", isb)
		box.add_child(inp)

		var red_btn := _pill_button(tr_("REDEEM"), Color("#8b5cf6"), 210, func():
			var res: String = Social.redeem_invite_code(inp.text)
			if res == "OK":
				status.text = tr_("REF_SUCCESS") % [Social.REFERRAL_REWARD_COINS, Social.REFERRAL_REWARD_HINTS]
				Sfx.play("win")
				Sfx.vibrate(55)
				inp.editable = false
				if on_updated.is_valid():
					on_updated.call()
			else:
				status.text = tr_(res)
				Sfx.play("error"))
		red_btn.position = Vector2(376, 726)
		box.add_child(red_btn)

	var close := tex_button(Art.BTN_CLOSE, Vector2(96, 96), func(): layer.queue_free())
	close.position = Vector2(272, 916)
	box.add_child(close)


static func open_share_win(parent: Control, msg: String, on_bonus: Callable = Callable()) -> void :
	var layer := popup_frame(parent, tr_("SHARE_SCORE"), Vector2(600, 560))
	var box: Control = layer.get_meta("box")

	var status := label(23, Color("#1d873b"))
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.text = (tr_("INVITE_DESC") % [Social.SHARE_DAILY_REWARD, Social.REFERRAL_REWARD_COINS]) if Social.can_claim_share_bonus() else tr_("SHARE_CHALLENGE")
	status.position = Vector2(36, 158)
	status.size = Vector2(528, 66)
	box.add_child(status)

	var on_done := func(bonus: int):
		if bonus > 0:
			status.text = tr_("SHARE_BONUS_GOT") % bonus
			Sfx.play("win")
			Sfx.vibrate(45)
			if on_bonus.is_valid():
				on_bonus.call(bonus)
		else:
			status.text = tr_("SHARE_COPIED")
			Sfx.play("chime")

	var wa_btn := _pill_button("WhatsApp", Color("#25d366"), 248, func():
		on_done.call(Social.share_to_whatsapp(msg)))
	wa_btn.position = Vector2(40, 240)
	box.add_child(wa_btn)

	var tg_btn := _pill_button("Telegram", Color("#229ed9"), 248, func():
		on_done.call(Social.share_to_telegram(msg)))
	tg_btn.position = Vector2(312, 240)
	box.add_child(tg_btn)

	var x_btn := _pill_button("X / Twitter", Color("#1f2937"), 248, func():
		on_done.call(Social.share_to_x(msg)))
	x_btn.position = Vector2(40, 336)
	box.add_child(x_btn)

	var cp_btn := _pill_button(tr_("COPY_LINK"), Color("#f59e0b"), 248, func():
		on_done.call(Social.copy_share_text(msg)))
	cp_btn.position = Vector2(312, 336)
	box.add_child(cp_btn)

	var close := tex_button(Art.BTN_CLOSE, Vector2(92, 92), func(): layer.queue_free())
	close.position = Vector2(254, 444)
	box.add_child(close)


static func open_rate_us(parent: Control) -> void :
	var layer := popup_frame(parent, tr_("RATE_US"), Vector2(590, 820))
	var box: Control = layer.get_meta("box")

	# Warm rotating sunburst behind mascot
	var burst := TextureRect.new()
	burst.texture = Art.SUNBURST
	burst.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	burst.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	burst.size = Vector2(210, 210)
	burst.pivot_offset = Vector2(105, 105)
	burst.position = Vector2(190, 114)
	burst.modulate = Color(1.0, 0.9, 0.4, 0.45)
	box.add_child(burst)
	var bt := layer.create_tween().set_loops()
	bt.tween_property(burst, "rotation", TAU, 14.0).from(0.0)

	# Cute bouncing fruit mascot
	var fruit_ic := TextureRect.new()
	fruit_ic.texture = Art.ITEMS[1]
	fruit_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fruit_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fruit_ic.size = Vector2(114, 114)
	fruit_ic.pivot_offset = Vector2(57, 57)
	fruit_ic.position = Vector2(238, 162)
	box.add_child(fruit_ic)
	var ft := layer.create_tween().set_loops()
	ft.tween_property(fruit_ic, "position:y", 152.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ft.tween_property(fruit_ic, "position:y", 164.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Animated 5 Golden Stars row (purely decorative, policy-compliant)
	for i in 5:
		var st := TextureRect.new()
		st.texture = Art.STAR
		st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st.size = Vector2(68, 68)
		st.pivot_offset = Vector2(34, 34)
		st.position = Vector2(101 + i * 80, 286)
		st.scale = Vector2.ZERO
		box.add_child(st)
		var st_tw := layer.create_tween()
		st_tw.tween_interval(0.06 + i * 0.08)
		st_tw.tween_property(st, "scale", Vector2(1.12, 1.12), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		st_tw.tween_property(st, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE)

	var msg := label(25, Color("#2f4858"))
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.text = tr_("RATE_DESC")
	msg.position = Vector2(40, 366)
	msg.size = Vector2(510, 134)
	box.add_child(msg)

	var rb := _pill_button("★  " + tr_("RATE_NOW"), Color("#22b84f"), 400, func():
		Social.open_store_rating()
		layer.queue_free())
	rb.position = Vector2(95, 510)
	box.add_child(rb)

	var lb := _pill_button(tr_("RATE_LATER"), Color("#6495c4"), 400, func():
		Social.defer_rate_prompt()
		layer.queue_free())
	lb.position = Vector2(95, 600)
	box.add_child(lb)

	var nb := Button.new()
	nb.flat = true
	nb.focus_mode = Control.FOCUS_NONE
	nb.text = tr_("RATE_NEVER")
	nb.add_theme_font_size_override("font_size", 22)
	nb.add_theme_color_override("font_color", Color("#7c91a3"))
	nb.position = Vector2(95, 684)
	nb.size = Vector2(400, 38)
	nb.pressed.connect(func():
		Sfx.play("click")
		Social.dismiss_rate_forever()
		layer.queue_free())
	box.add_child(nb)

	var close := tex_button(Art.BTN_CLOSE, Vector2(90, 90), func():
		Social.defer_rate_prompt()
		layer.queue_free())
	close.position = Vector2(250, 728)
	box.add_child(close)


static func open_missions(parent: Control, on_claimed: Callable = Callable()) -> void :
	var layer := popup_frame(parent, tr_("MISSIONS"), Vector2(640, 1020))
	var box: Control = layer.get_meta("box")

	# Compact lifetime stats summary bar
	var sp := PanelContainer.new()
	var spsb := StyleBoxFlat.new()
	spsb.bg_color = Color("#eaf4ff")
	spsb.set_corner_radius_all(20)
	spsb.border_color = Color("#b8d7f5")
	spsb.set_border_width_all(2)
	spsb.content_margin_left = 12
	spsb.content_margin_right = 12
	spsb.content_margin_top = 6
	spsb.content_margin_bottom = 6
	sp.add_theme_stylebox_override("panel", spsb)
	sp.position = Vector2(36, 166)
	sp.size = Vector2(568, 48)
	box.add_child(sp)
	var sl := label(22, Color("#24394a"))
	sl.text = tr_("STATS_BAR") % [Sfx.get_stat("wins"), Sfx.get_win_streak(), Sfx.get_total_stars(), Sfx.get_daily_challenge_wins()]
	sp.add_child(sl)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(36, 224)
	scroll.size = Vector2(568, 650)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 12)
	scroll.add_child(list)

	var holder := {}
	var rebuild := func():
		for ch in list.get_children():
			ch.queue_free()
		for m in Sfx.get_missions():
			var row := PanelContainer.new()
			var ready: bool = not bool(m["claimed"]) and int(m["cur"]) >= int(m["goal"])
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color("#fff4c2") if ready else Color(1, 1, 1, 0.95)
			sb.set_corner_radius_all(24)
			sb.border_color = Color("#ffb800") if ready else Color("#d6e4ee")
			sb.set_border_width_all(4 if ready else 2)
			sb.content_margin_left = 14
			sb.content_margin_right = 14
			sb.content_margin_top = 10
			sb.content_margin_bottom = 10
			row.add_theme_stylebox_override("panel", sb)

			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 12)
			row.add_child(h)

			var v := VBoxContainer.new()
			v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			v.alignment = BoxContainer.ALIGNMENT_CENTER
			h.add_child(v)

			var tl := label(26, Color("#24394a"))
			tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			tl.text = tr_(str(m["title"]))
			v.add_child(tl)

			var cur_val: int = mini(int(m["cur"]), int(m["goal"]))
			var pl := label(22, Color("#6b8193"))
			pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			pl.text = "%d / %d" % [cur_val, int(m["goal"])]
			v.add_child(pl)

			var mid: String = str(m["id"])
			var btn: Button
			if bool(m["claimed"]):
				btn = _pill_button(tr_("DONE"), Color("#9aa0a6"), 156, func(): pass)
				btn.disabled = true
			elif ready:
				btn = _pill_button("+%d" % int(m["reward"]), Color("#22b84f"), 156, func():
					var got: int = Sfx.claim_mission(mid)
					if got > 0:
						Shop.add_coins(got)
						Sfx.play("win")
						Sfx.vibrate(45)
						Firebase.log_event("mission_claimed", {"mission_id": mid, "coins": got})
						Backend.request_sync()
						if on_claimed.is_valid():
							on_claimed.call()
						holder["rebuild"].call())
				btn.icon = Art.COIN
				btn.expand_icon = true
				btn.add_theme_constant_override("icon_max_width", 36)
			else:
				btn = _pill_button("+%d" % int(m["reward"]), Color("#b0bec5"), 156, func(): pass)
				btn.disabled = true
				btn.icon = Art.COIN
				btn.expand_icon = true
				btn.add_theme_constant_override("icon_max_width", 36)
			btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(btn)
			list.add_child(row)
	holder["rebuild"] = rebuild
	rebuild.call()

	var close := tex_button(Art.BTN_CLOSE, Vector2(96, 96), func(): layer.queue_free())
	close.position = Vector2(272, 900)
	box.add_child(close)


static func open_star_chest(parent: Control, on_opened: Callable = Callable()) -> void :
	var layer := popup_frame(parent, tr_("STAR_CHEST"), Vector2(580, 700))
	var box: Control = layer.get_meta("box")

	var ic := TextureRect.new()
	ic.texture = Art.SHOP_GIFT
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.size = Vector2(140, 140)
	ic.position = Vector2(220, 160)
	box.add_child(ic)

	var desc := label(24, Color("#2f4858"))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.text = tr_("STAR_CHEST_DESC") % [Sfx.STAR_CHEST_STEP, Sfx.STAR_CHEST_COINS, Sfx.STAR_CHEST_HINTS]
	desc.position = Vector2(40, 305)
	desc.size = Vector2(500, 74)
	box.add_child(desc)

	var prog: int = Sfx.get_star_chest_progress()
	var step: int = Sfx.STAR_CHEST_STEP
	var ratio: float = clampf(float(prog) / float(step), 0.0, 1.0)

	var bar_bg := Panel.new()
	var bgsb := StyleBoxFlat.new()
	bgsb.bg_color = Color("#e2ebf3")
	bgsb.set_corner_radius_all(22)
	bgsb.border_color = Color("#c2d4e6")
	bgsb.set_border_width_all(3)
	bar_bg.add_theme_stylebox_override("panel", bgsb)
	bar_bg.position = Vector2(60, 392)
	bar_bg.size = Vector2(460, 44)
	box.add_child(bar_bg)

	if ratio > 0.0:
		var bar_fill := Panel.new()
		var fsb := StyleBoxFlat.new()
		fsb.bg_color = Color("#ffb800")
		fsb.set_corner_radius_all(19)
		bar_fill.add_theme_stylebox_override("panel", fsb)
		bar_fill.position = Vector2(63, 395)
		bar_fill.size = Vector2(maxf(38.0, 454.0 * ratio), 38)
		box.add_child(bar_fill)

	var plbl := label(26, Color("#24394a"), Color.WHITE, 6)
	plbl.text = "★ %d / %d" % [mini(prog, step), step]
	plbl.position = Vector2(60, 392)
	plbl.size = Vector2(460, 44)
	box.add_child(plbl)

	var status := label(24, Color("#1d873b"))
	status.position = Vector2(40, 446)
	status.size = Vector2(500, 36)
	box.add_child(status)

	if Sfx.can_open_star_chest():
		var open_btn := _pill_button(tr_("OPEN_CHEST"), Color("#22b84f"), 320, func():
			if Sfx.open_star_chest():
				Shop.add_coins(Sfx.STAR_CHEST_COINS)
				Shop.add_hints(Sfx.STAR_CHEST_HINTS)
				Sfx.play("win")
				Sfx.vibrate(60)
				Firebase.log_event("star_chest_opened", {"count": Sfx.get_star_chests_opened()})
				Backend.request_sync()
				if on_opened.is_valid():
					on_opened.call()
				layer.queue_free())
		open_btn.position = Vector2(130, 488)
		box.add_child(open_btn)
	else:
		var need_lbl := label(24, Color("#6b8193"))
		need_lbl.text = tr_("CHEST_NEED") % (step - prog)
		need_lbl.position = Vector2(40, 496)
		need_lbl.size = Vector2(500, 42)
		box.add_child(need_lbl)

	var close := tex_button(Art.BTN_CLOSE, Vector2(92, 92), func(): layer.queue_free())
	close.position = Vector2(244, 588)
	box.add_child(close)


static func open_lucky_spin(parent: Control, on_won: Callable = Callable()) -> void :
	var layer := popup_frame(parent, tr_("LUCKY_SPIN"), Vector2(600, 860))
	var box: Control = layer.get_meta("box")

	var prizes: Array[Dictionary] = [
		{"kind": "coins", "amount": 30, "label": "+30", "color": Color("#3b82f6")},
		{"kind": "hints", "amount": 1, "label": "+1 💡", "color": Color("#10b981")},
		{"kind": "coins", "amount": 60, "label": "+60", "color": Color("#f59e0b")},
		{"kind": "coins", "amount": 100, "label": "+100", "color": Color("#ec4899")},
		{"kind": "hints", "amount": 2, "label": "+2 💡", "color": Color("#8b5cf6")},
		{"kind": "coins", "amount": 200, "label": "+200", "color": Color("#ef4444")},
	]

	var wheel_center := Vector2(300, 390)
	var wheel := Control.new()
	wheel.position = wheel_center
	wheel.size = Vector2.ZERO
	box.add_child(wheel)

	var bg_ring := TextureRect.new()
	bg_ring.texture = Art.SUNBURST
	bg_ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_ring.size = Vector2(380, 380)
	bg_ring.position = Vector2(-190, -190)
	bg_ring.modulate = Color(1.0, 0.92, 0.65, 0.85)
	wheel.add_child(bg_ring)

	var n: int = prizes.size()
	for i in n:
		var ang: float = -PI / 2.0 + float(i) * (TAU / float(n))
		var pos: Vector2 = Vector2(cos(ang), sin(ang)) * 124.0
		var card := PanelContainer.new()
		var csb := StyleBoxFlat.new()
		csb.bg_color = prizes[i]["color"]
		csb.set_corner_radius_all(26)
		csb.border_color = Color.WHITE
		csb.set_border_width_all(4)
		csb.content_margin_left = 10
		csb.content_margin_right = 10
		csb.content_margin_top = 6
		csb.content_margin_bottom = 6
		card.add_theme_stylebox_override("panel", csb)
		card.size = Vector2(106, 54)
		card.position = pos - card.size / 2.0
		var pl := label(24, Color.WHITE, Color("#1b2f42"), 6)
		pl.text = str(prizes[i]["label"])
		card.add_child(pl)
		wheel.add_child(card)

	var hub := TextureRect.new()
	hub.texture = Art.STAR
	hub.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hub.size = Vector2(74, 74)
	hub.position = Vector2(-37, -37)
	wheel.add_child(hub)

	var ptr := label(44, Color("#ff3150"), Color.WHITE, 10)
	ptr.text = "▼"
	ptr.position = Vector2(260, 175)
	ptr.size = Vector2(80, 56)
	box.add_child(ptr)

	var result_lbl := label(30, Color("#1d873b"))
	result_lbl.position = Vector2(40, 588)
	result_lbl.size = Vector2(520, 48)
	box.add_child(result_lbl)

	var state := {"spinning": false}
	var btn_holder := Control.new()
	btn_holder.position = Vector2(0, 646)
	btn_holder.size = Vector2(600, 90)
	box.add_child(btn_holder)

	var do_spin: Callable
	var refresh_btn: Callable
	var h := {}

	do_spin = func(is_ad: bool):
		if bool(state["spinning"]):
			return
		state["spinning"] = true
		if is_ad:
			Sfx.mark_ad_spin_used()
		else:
			Sfx.mark_free_spin_used()
		h["refresh"].call()
		var win_idx: int = randi() % n
		var target_deg: float = 360.0 * 5.0 - float(win_idx) * (360.0 / float(n))
		result_lbl.text = "..."
		Sfx.play("whoosh")
		var tw := layer.create_tween()
		tw.tween_property(wheel, "rotation_degrees", wheel.rotation_degrees + target_deg, 2.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func():
			if not is_instance_valid(layer):
				return
			state["spinning"] = false
			var p: Dictionary = prizes[win_idx]
			if str(p["kind"]) == "coins":
				Shop.add_coins(int(p["amount"]))
				result_lbl.text = tr_("SPIN_WON_COINS") % int(p["amount"])
			else:
				Shop.add_hints(int(p["amount"]))
				result_lbl.text = tr_("SPIN_WON_HINTS") % int(p["amount"])
			Sfx.play("win")
			Sfx.vibrate(60)
			Firebase.log_event("lucky_spin_won", {"kind": str(p["kind"]), "amount": int(p["amount"]), "via_ad": is_ad})
			Backend.request_sync()
			if on_won.is_valid():
				on_won.call()
			h["refresh"].call())

	refresh_btn = func():
		for ch in btn_holder.get_children():
			ch.queue_free()
		if bool(state["spinning"]):
			return
		if Sfx.can_free_spin():
			var sb := _pill_button(tr_("SPIN_FREE"), Color("#22b84f"), 340, func():
				do_spin.call(false))
			sb.position = Vector2(130, 0)
			btn_holder.add_child(sb)
		elif Sfx.can_ad_spin():
			var ab := _pill_button(tr_("SPIN_AD"), Color("#f59e0b"), 340, func():
				Ads.show_rewarded(parent, func():
					if is_instance_valid(layer):
						do_spin.call(true)))
			ab.icon = Art.BTN_AD
			ab.expand_icon = true
			ab.add_theme_constant_override("icon_max_width", 42)
			ab.position = Vector2(130, 0)
			btn_holder.add_child(ab)
		else:
			var dl := label(26, Color("#6b8193"))
			dl.text = tr_("CLAIMED")
			dl.position = Vector2(40, 14)
			dl.size = Vector2(520, 44)
			btn_holder.add_child(dl)

	h["refresh"] = refresh_btn
	refresh_btn.call()

	var close := tex_button(Art.BTN_CLOSE, Vector2(92, 92), func(): layer.queue_free())
	close.position = Vector2(254, 748)
	box.add_child(close)

