

extends Node2D

const FlyItem: = preload("res://scripts/fly_item.gd")
const SAVE_PATH: = "user://save.cfg"

var level_index: = 0
var cells: Array[HiveCell] = []
var selected_cell: HiveCell = null
var history: Array = []
var moves: = 0
var seals: = 0
var busy: = false
var extra_count: = 0
var stuck_shown: = false
var tip_key: = ""
var _level_gen: = 0
var _advancing: = false
var _combo: = 0
var _last_seal_move: = -10
var _last_win_stars: = 3
var _last_win_reward: = 0
var _last_win_streak_bonus: = 0
var _double_claimed: = false
var _idle_time: = 0.0
var is_daily_challenge: bool = false
var hud_stars: Array[TextureRect] = []
var double_btn: Button
var share_win_btn: Button

var board: Node2D
var ui: CanvasLayer
var title_label: Label
var moves_label: Label
var tip_label: Label
var tip_panel: PanelContainer
var undo_btn: TextureButton
var extra_btn: TextureButton
var ad_badge: TextureRect
var hint_btn: TextureButton
var hint_badge: Label
var ui_root: Control
var hints: = 3
var coins: = 100
var coin_label: Label
var win_coin_label: Label
var sunburst: TextureRect
var win_layer: Control
var win_box: Control
var win_title: Label
var win_label: Label
var win_stars: Array[TextureRect] = []
var next_btn: TextureButton
var confetti: CPUParticles2D
var blink_timer: Timer
var bg_rect: TextureRect


func _ready() -> void :
	var bg_layer: = CanvasLayer.new()
	bg_layer.layer = -1
	add_child(bg_layer)
	var bg: = TextureRect.new()
	bg.texture = Shop.bg_texture()
	bg_rect = bg
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_layer.add_child(bg)
	board = Node2D.new()
	add_child(board)
	_build_ui()
	blink_timer = Timer.new()
	blink_timer.wait_time = 0.35
	blink_timer.timeout.connect(_on_blink)
	add_child(blink_timer)
	blink_timer.start()
	get_viewport().size_changed.connect(_layout)
	if Sfx.pending_daily_challenge:
		Sfx.pending_daily_challenge = false
		is_daily_challenge = true
		level_index = Sfx.get_daily_challenge_level_index(LevelData.LEVELS.size())
	else:
		is_daily_challenge = false
		level_index = int(Sfx.get_save("progress", "level", 0))
	hints = Shop.hints()
	coins = Shop.coins()
	Shop.changed.connect(_on_shop_changed)
	tree_exiting.connect(func():
		if Shop.changed.is_connected(_on_shop_changed):
			Shop.changed.disconnect(_on_shop_changed))
	Ads.hide_banner()
	start_level(level_index)


func _notification(what: int) -> void :
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _close_top_popup():
			return
		if not busy:
			get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _close_top_popup() -> bool:
	if not ui_root:
		return false
	for i in range(ui_root.get_child_count() - 1, -1, -1):
		var ch := ui_root.get_child(i)
		if ch.has_meta("box"):
			ch.queue_free()
			return true
	return false


func _on_shop_changed() -> void :
	if not is_instance_valid(bg_rect):
		return
	bg_rect.texture = Shop.bg_texture()
	hints = Shop.hints()
	coins = Shop.coins()
	_refresh()




func start_level(idx: int) -> void :
	_level_gen += 1
	_advancing = false
	_combo = 0
	_last_seal_move = -10
	_double_claimed = false
	_idle_time = 0.0
	if hint_btn:
		hint_btn.scale = Vector2.ONE
	level_index = clampi(idx, 0, LevelData.LEVELS.size() - 1)
	for ch in board.get_children():
		ch.queue_free()
	cells.clear()
	history.clear()
	selected_cell = null
	moves = 0
	seals = 0
	busy = false
	extra_count = 0
	stuck_shown = false
	win_layer.visible = false
	confetti.emitting = false
	confetti.visible = false
	var data: Dictionary = LevelData.LEVELS[level_index]
	for cd in data["cells"]:
		var cell: = HiveCell.new()
		for b in cd["b"]:
			cell.bees.append({"c": int(b[0]), "h": bool(b[1])})
		cell.lock_need = int(cd.get("lock", 0))
		cell.key_color = int(cd.get("key", -1))
		cell.only_color = int(cd.get("only", -1))
		cell.ice_need = int(cd.get("ice", 0))
		cell.cap = int(cd.get("cap", HiveCell.CAPACITY))
		cell.no_in = bool(cd.get("out", 0))
		board.add_child(cell)
		cells.append(cell)
	_set_tip(data["tip"])
	_refresh()
	_layout()
	Firebase.log_level_start(level_index + 1)


func _layout() -> void :
	var vs: = get_viewport_rect().size
	var n: = cells.size()
	if n == 0:
		return
	var max_row: = 4 if n <= 8 else 5
	var rows: = ceili(float(n) / max_row)
	var per_row: = ceili(float(n) / rows)
	var gap: = 20.0
	var top: = 330.0
	var bottom: = vs.y - 230.0
	var cw: float = min(150.0, (vs.x - 40.0) / per_row - gap)
	var ch: float = cw * 2.58
	var max_h: = (bottom - top) / rows - 30.0
	if ch > max_h:
		ch = max_h
		cw = ch / 2.58
	var row_h: = (bottom - top) / rows
	var i: = 0
	for r in rows:
		var count: int = min(per_row, n - i)
		var row_w: = count * cw + (count - 1) * gap
		var x0: = (vs.x - row_w) / 2.0 + cw / 2.0
		var y: = top + row_h * (r + 0.5)
		for k in count:
			var c: = cells[i]
			c.size = Vector2(cw, ch)
			c.position = Vector2(x0 + k * (cw + gap), y)
			c.base_x = c.position.x
			c.queue_redraw()
			i += 1
	if sunburst:
		sunburst.position = vs / 2.0 - sunburst.size / 2.0




func _unhandled_input(event: InputEvent) -> void :
	if busy or win_layer.visible:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = board.make_input_local(event).position
		var tapped: HiveCell = null
		for c in cells:
			if c.hit(p):
				tapped = c
				break
		_on_tap(tapped)


func _clear_hint() -> void :
	for c in cells:
		c.hint_mode = 0


func _on_tap(cell: HiveCell) -> void :
	_idle_time = 0.0
	if hint_btn:
		hint_btn.scale = Vector2.ONE
	_clear_hint()
	if selected_cell == null:
		if cell and cell.is_usable() and cell.top_run() > 0:
			_select(cell)
			Sfx.play("pop")
		elif cell:
			_shake(cell)
		return
	if cell == null or cell == selected_cell:
		_select(null)
		return
	if can_move(selected_cell, cell):
		do_move(selected_cell, cell)
	elif cell.is_usable() and cell.top_run() > 0:
		_select(cell)
		Sfx.play("pop")
	else:
		_shake(cell)
		_select(null)


func _select(cell: HiveCell) -> void :
	if selected_cell:
		selected_cell.selected = false
		selected_cell.queue_redraw()
	selected_cell = cell
	if cell:
		cell.selected = true
		cell.queue_redraw()
	for c in cells:
		var glow: bool = cell != null and can_move(cell, c)
		if c.target_glow != glow:
			c.target_glow = glow
			c.queue_redraw()


func can_move(a: HiveCell, b: HiveCell) -> bool:
	if a == b or not a.is_usable() or not b.is_usable():
		return false
	if a.top_run() == 0 or b.bees.size() >= b.cap:
		return false
	if not b.accepts(a.top_color()):
		return false
	return b.bees.is_empty() or (b.top_color() == a.top_color() and not b.bees[-1]["h"])


func do_move(a: HiveCell, b: HiveCell) -> void :
	history.append(_snapshot())
	var color: = a.top_color()
	var k: int = min(a.top_run(), b.cap - b.bees.size())
	var starts: Array[Vector2] = []
	for i in k:
		starts.append(a.position + a.slot_pos(a.bees.size() - 1 - i) + Vector2(0, -30))
	var first_dest: = b.bees.size()
	for i in k:
		b.bees.append(a.bees.pop_back())
	if not a.bees.is_empty() and a.bees[-1]["h"]:
		a.bees[-1]["h"] = false
		Sfx.play("wake")
		_burst(a.position + a.slot_pos(a.bees.size() - 1), Color("#b9bfe0"), 10)
	moves += 1
	for c in cells:
		if c.ice_need > 0 and c.ice_need == moves:
			_burst(c.position, Color("#bdf0ff"), 36)
			Sfx.play("unlock", 0.1)
	_select(null)
	b.pending_in = k
	a.queue_redraw()
	b.queue_redraw()
	busy = true
	Sfx.play("whoosh")
	var tw: = create_tween().set_parallel(true)
	for i in k:
		var fb: = FlyItem.new()
		fb.setup(color, a.item_size())
		fb.position = starts[i]
		board.add_child(fb)
		var dest: = b.position + b.slot_pos(first_dest + i)
		var mid: = (fb.position + dest) / 2.0 + Vector2(0, -110)
		var d: = i * 0.06
		tw.tween_property(fb, "position", mid, 0.16).set_delay(d).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(fb, "position", dest, 0.16).set_delay(d + 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.tween_property(fb, "rotation", TAU * (1 if dest.x > fb.position.x else -1), 0.32).set_delay(d)
		tw.tween_callback(fb.queue_free).set_delay(d + 0.32)
	tw.chain().tween_callback( func():
		b.pending_in = 0
		Sfx.play("land")
		Sfx.vibrate(15)
		b.land = 1.0
		create_tween().tween_property(b, "land", 0.0, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		busy = false
		_after_move(b))
	_refresh()


func _after_move(b: HiveCell) -> void :
	if b.is_complete():
		b.sealed = true
		seals += 1
		Sfx.add_stat("seals", 1)
		if moves - _last_seal_move <= 2:
			_combo += 1
		else:
			_combo = 1
		_last_seal_move = moves
		if _combo >= 2:
			Sfx.add_stat("combos", 1)
			var bonus: int = 5 * (_combo - 1)
			Shop.add_coins(bonus)
			_float_text(b.position + Vector2(0, -140), (tr("COMBO") % _combo) + " +%d" % bonus, Color("#ffd21f"))
		Sfx.vibrate(40)
		Sfx.play("seal", 0.0, 0.0, 1.0 + minf(float(seals - 1) * 0.06, 0.36))
		get_tree().create_timer(0.25).timeout.connect( func(): Sfx.play("chime", 0.15))
		b.scale = Vector2(1.12, 1.12)
		create_tween().tween_property(b, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK)
		b.seal_pop = 1.0
		create_tween().tween_property(b, "seal_pop", 0.0, 0.5).set_trans(Tween.TRANS_BACK)
		_burst(b.position, Art.JUICE[b.bees[0]["c"]], 40)
	var before: = []
	for c in cells:
		before.append(c.unlocked)
	_refresh()
	var opened: = false
	for i in cells.size():
		if cells[i].unlocked and not before[i]:
			opened = true
			_burst(cells[i].position, Color("#ffd166"), 30)
	if opened:
		Sfx.play("unlock")
	if _is_won():
		busy = true
		var gen := _level_gen
		await get_tree().create_timer(0.5).timeout
		if not is_inside_tree() or gen != _level_gen:
			return
		busy = false
		_show_win()
	elif not _has_any_move():
		_set_tip("NO_MOVES")
		Firebase.log_level_stuck(level_index + 1)
		_on_stuck()


func _is_won() -> bool:
	for c in cells:
		if not c.sealed and not c.bees.is_empty():
			return false
	return true


func _has_any_move() -> bool:
	for a in cells:
		for b in cells:
			if can_move(a, b):
				return true
	return false


func _refresh() -> void :
	var sealed_colors: = {}
	for c in cells:
		if c.sealed:
			sealed_colors[c.bees[0]["c"]] = true
	for c in cells:
		c.unlocked = seals >= c.lock_need and (c.key_color < 0 or sealed_colors.has(c.key_color))
		c.frozen = moves < c.ice_need
		c.seals_now = seals
		c.moves_now = moves
		c.queue_redraw()
	title_label.text = tr("DAILY_CHAL") if is_daily_challenge else (tr("LEVEL") % (level_index + 1))
	moves_label.text = tr("MOVES") % moves
	var par: int = int(LevelData.LEVELS[level_index]["par"])
	var live_stars: int = 3 if moves <= par + 2 else (2 if moves <= par + 8 else 1)
	var mv_col: Color = Color("#2f7fb5") if live_stars == 3 else (Color("#e08a00") if live_stars == 2 else Color("#d94848"))
	moves_label.add_theme_color_override("font_color", mv_col)
	for i in hud_stars.size():
		hud_stars[i].texture = Art.STAR if i < live_stars else Art.STAR_EMPTY
	tip_label.text = tr(tip_key)
	hint_badge.text = str(hints) if hints > 0 else "+"
	hint_badge.add_theme_stylebox_override("normal", _badge_style(Color("#ff3150") if hints > 0 else Color("#22c55e")))
	coin_label.text = str(coins)
	undo_btn.disabled = history.is_empty()
	undo_btn.modulate = Color(1, 1, 1, 0.5 if history.is_empty() else 1.0)
	extra_btn.modulate = Color(1, 1, 1, 0.5 if extra_count >= Shop.MAX_EXTRA_BOXES else 1.0)
	if ad_badge:
		ad_badge.visible = (extra_count == 0)


func _shake(c: HiveCell) -> void :
	Sfx.play("error")
	Sfx.vibrate(25)
	if c._shake_tween and c._shake_tween.is_valid():
		c._shake_tween.kill()
	c.position.x = c.base_x
	var tw: = create_tween()
	c._shake_tween = tw
	for o in [10.0, -10.0, 6.0, 0.0]:
		tw.tween_property(c, "position:x", c.base_x + o, 0.04)


func _float_text(pos: Vector2, txt: String, color: Color) -> void :
	var lbl := _label(34, color, Color("#3a2340"), 10)
	lbl.text = txt
	lbl.size = Vector2(360, 54)
	lbl.position = pos - Vector2(180, 27)
	lbl.z_index = 20
	board.add_child(lbl)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 95.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.45).set_delay(0.45)
	tw.chain().tween_callback(lbl.queue_free)


func _burst(pos: Vector2, color: Color, amount: int) -> void :
	var p: = CPUParticles2D.new()
	p.texture = Art.SPARKLE
	p.one_shot = true
	p.amount = amount
	p.lifetime = 0.8
	p.explosiveness = 0.95
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 180.0
	p.initial_velocity_max = 420.0
	p.gravity = Vector2(0, 600)
	p.scale_amount_min = 0.35
	p.scale_amount_max = 0.9
	var ramp: = Gradient.new()
	ramp.set_color(0, Color.WHITE)
	ramp.set_color(1, Color(color, 0.0))
	p.color_ramp = ramp
	p.position = pos
	board.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _on_blink() -> void :
	for c in cells:
		if c.blink_slot != -1:
			c.blink_slot = -1
			c.queue_redraw()
	if cells.is_empty() or randf() < 0.3:
		return
	var c: HiveCell = cells.pick_random()
	if c.bees.is_empty() or c.sealed:
		return
	var i: = randi() % c.bees.size()
	if not c.bees[i]["h"]:
		c.blink_slot = i
		c.queue_redraw()




func _snapshot() -> Dictionary:
	var s: = []
	for c in cells:
		s.append({"bees": c.bees.duplicate(true), "sealed": c.sealed})
	return {"cells": s, "moves": moves, "seals": seals}


func _on_undo() -> void :
	if busy or history.is_empty():
		return
	var snap: Dictionary = history.pop_back()
	for i in cells.size():
		cells[i].bees = snap["cells"][i]["bees"]
		cells[i].sealed = snap["cells"][i]["sealed"]
	moves = snap["moves"]
	seals = snap["seals"]
	_combo = 0
	_last_seal_move = -10
	stuck_shown = false
	_idle_time = 0.0
	_clear_hint()
	_select(null)
	Sfx.play("pop")
	_set_tip(LevelData.LEVELS[level_index]["tip"])
	_refresh()


func _on_extra() -> void :
	if busy or extra_count >= Shop.MAX_EXTRA_BOXES or win_layer.visible:
		return
	_offer_extra("")


func _offer_extra(message: String, with_restart: = false) -> void :

	var on_ad: = Callable()
	if extra_count == 0:
		on_ad = func():
			busy = true
			Ads.show_rewarded(ui_root, func():
				busy = false
				_give_extra(), func():
				busy = false)
	var restart: = Callable()
	if with_restart:
		restart = func(): start_level(level_index)
	UiKit.open_offer(ui_root, tr("EXTRA_BOX"), Art.BTN_EXTRA, message, Shop.EXTRA_BOX_COST, func():
		if Shop.spend(Shop.EXTRA_BOX_COST):
			Sfx.play("seal")
			_give_extra()
		else:
			Sfx.play("error")
			UiKit.open_shop(ui_root), on_ad, restart)


func _give_extra() -> void :
	extra_count += 1
	stuck_shown = false
	Firebase.log_booster_used("extra_box", level_index + 1)
	var cell: = HiveCell.new()
	board.add_child(cell)
	cells.append(cell)
	for h in history:
		h["cells"].append({"bees": [], "sealed": false})
	_set_tip("EXTRA_GIVEN")
	_refresh()
	_layout()
	_burst(cell.position, Color("#ff4fa3"), 24)


func _on_stuck() -> void :
	if stuck_shown:
		return
	stuck_shown = true
	var gen := _level_gen
	await get_tree().create_timer(0.6).timeout
	if not is_inside_tree() or gen != _level_gen or win_layer.visible or _has_any_move():
		return
	if extra_count < Shop.MAX_EXTRA_BOXES:
		_offer_extra(tr("STUCK_MSG"), true)


func _solver_input() -> Array:
	var st: = []
	var rules: = []
	for c in cells:
		var arr: = []
		for b in c.bees:
			arr.append( - (int(b["c"]) + 1) if b["h"] else int(b["c"]))
		st.append(arr)
		rules.append({
			"lock": 0 if c.unlocked else c.lock_need, 
			"key": -1 if c.unlocked else c.key_color, 
			"only": c.only_color, 
			"ice": max(0, c.ice_need - moves), 
			"cap": c.cap, 
			"noin": c.no_in, 
		})
	return [st, rules]




func _on_shuffle() -> void :
	if busy or win_layer.visible:
		return
	UiKit.open_offer(ui_root, tr("SHUFFLE"), Art.BTN_SHUFFLE, tr("SHUFFLE_DESC"), Shop.SHUFFLE_COST, func():
		if Shop.coins() < Shop.SHUFFLE_COST:
			Sfx.play("error")
			UiKit.open_shop(ui_root)
			return
		if shuffle_board():
			Shop.spend(Shop.SHUFFLE_COST)
			Firebase.log_booster_used("shuffle", level_index + 1)
		else:
			Sfx.play("error")
			_set_tip("NO_MOVES"))


func shuffle_board() -> bool:

	var slots: = []
	var items: = []
	for c in cells:
		if not c.is_usable() or c.cap < HiveCell.CAPACITY or c.no_in or c.only_color >= 0:
			continue
		for i in c.bees.size():
			if not c.bees[i]["h"]:
				slots.append([c, i])
				items.append(c.bees[i].duplicate())
	if items.size() < 2:
		return false
	var original: = []
	for it in items:
		original.append(it)
	for attempt in 40:
		items.shuffle()
		for k in slots.size():
			slots[k][0].bees[slots[k][1]] = items[k]
		var bad: = false
		for c in cells:
			if not c.sealed and c.is_complete():
				bad = true
		if bad:
			continue
		var sr: = _solver_input()
		if not Solver.next_move(sr[0], sr[1], 20000).is_empty():
			history.clear()
			_select(null)
			_clear_hint()
			Sfx.play("whoosh")
			for c in cells:
				c.land = 1.0
				create_tween().tween_property(c, "land", 0.0, 0.35).set_trans(Tween.TRANS_ELASTIC)
			_set_tip("SHUFFLED")
			_refresh()
			return true
	for k in slots.size():
		slots[k][0].bees[slots[k][1]] = original[k]
	_refresh()
	return false




func _on_hint() -> void :
	if busy or win_layer.visible:
		return
	if hints <= 0:
		UiKit.open_hint_offer(ui_root, func():
			busy = true
			Ads.show_rewarded(ui_root, func():
				busy = false
				Shop.add_hints(1)
				_on_hint(), func():
				busy = false), func():
			if Shop.buy_hints_with_coins():
				Sfx.play("seal")
				_on_hint()
			else:
				Sfx.play("error")
				UiKit.open_shop(ui_root))
		return
	var sr: = _solver_input()
	var mv: = Solver.next_move(sr[0], sr[1])
	if mv.is_empty():
		_set_tip("NO_MOVES")
		Sfx.play("error")
		return
	hints -= 1
	Shop.add_hints(-1)
	Firebase.log_booster_used("hint", level_index + 1)
	_select(null)
	_clear_hint()
	cells[mv[0]].hint_mode = 1
	cells[mv[1]].hint_mode = 2
	Sfx.play("hint", 0.0)
	_refresh()




func _update_win_texts() -> void :
	var last: bool = level_index >= LevelData.LEVELS.size() - 1
	win_title.text = tr("DAILY_CHAL_WIN") if is_daily_challenge else tr("WIN_TITLE")
	var lvl_txt: String = (tr("DAILY_CHAL") + " • " + Time.get_date_string_from_system()) if is_daily_challenge else (tr("WIN_ALL") if last else tr("WIN_LEVEL") % (level_index + 1))
	var sub: String = lvl_txt + "\n" + tr("MOVES") % moves
	if _last_win_streak_bonus > 0:
		sub += "  •  " + (tr("STREAK_BONUS") % _last_win_streak_bonus)
	win_label.text = sub
	win_coin_label.text = "+%d" % _last_win_reward
	if double_btn:
		double_btn.text = tr("DOUBLE_REWARD")
	if share_win_btn:
		share_win_btn.text = tr("SHARE_SCORE")


func _show_win() -> void :
	var last: bool = level_index >= LevelData.LEVELS.size() - 1
	var par: int = LevelData.LEVELS[level_index]["par"]
	var stars: = 3 if moves <= par + 2 else (2 if moves <= par + 8 else 1)
	_last_win_stars = stars
	Sfx.add_stat("wins", 1)
	var reward: int = 10 + stars * 5
	if is_daily_challenge:
		_last_win_streak_bonus = 0
		if Sfx.complete_daily_challenge():
			reward = 150
		Firebase.log_event("daily_challenge_completed", {"date": Time.get_date_string_from_system(), "moves": moves, "stars": stars})
	else:
		var streak: int = Sfx.get_win_streak() + 1
		Sfx.set_win_streak(streak)
		var streak_bonus: int = mini((streak - 1) * 5, 25)
		_last_win_streak_bonus = streak_bonus
		Sfx.set_level_stars(level_index, stars)
		_save_progress(0 if last else level_index + 1)
		reward += streak_bonus
		Firebase.log_level_complete(level_index + 1, moves, stars)
	_last_win_reward = reward
	_double_claimed = false
	if double_btn:
		double_btn.visible = true
		double_btn.disabled = false
	Shop.add_coins(reward)
	Backend.request_sync()
	_update_win_texts()
	if Social.should_prompt_rate(level_index + 1):
		Social.mark_rate_prompted(level_index + 1)
		get_tree().create_timer(1.4).timeout.connect(func():
			if is_inside_tree() and win_layer and win_layer.visible:
				UiKit.open_rate_us(ui_root))
	Sfx.vibrate(65)
	Sfx.play("win", 0.0)
	get_tree().create_timer(0.9).timeout.connect( func(): Sfx.play("chime", 0.2))
	win_layer.visible = true
	win_layer.modulate = Color(1, 1, 1, 0)
	create_tween().tween_property(win_layer, "modulate:a", 1.0, 0.2)
	win_box.scale = Vector2(0.6, 0.6)
	create_tween().tween_property(win_box, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in 3:
		var s: = win_stars[i]
		s.texture = Art.STAR if i < stars else Art.STAR_EMPTY
		s.scale = Vector2.ZERO
		var tw: = create_tween()
		tw.tween_interval(0.3 + i * 0.2)
		tw.tween_property(s, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	confetti.position = Vector2(get_viewport_rect().size.x / 2, -20)
	confetti.emission_rect_extents = Vector2(get_viewport_rect().size.x / 2, 10)
	confetti.visible = true
	confetti.restart()
	confetti.emitting = true


func _on_next() -> void :
	if _advancing:
		return
	_advancing = true
	if is_daily_challenge:
		Ads.on_level_completed(level_index + 1, func():
			if is_inside_tree():
				get_tree().change_scene_to_file("res://scenes/menu.tscn"))
		return
	var last: bool = level_index >= LevelData.LEVELS.size() - 1
	var next_idx: int = 0 if last else level_index + 1
	Ads.on_level_completed(level_index + 1, func():
		if is_inside_tree():
			start_level(next_idx))


func _save_progress(idx: int) -> void :
	Sfx.set_progress(idx)


func refresh_texts() -> void :
	_refresh()
	if win_layer.visible:
		_update_win_texts()


func _set_tip(key: String) -> void :
	tip_key = key
	tip_label.text = tr(key) if key != "" else ""
	tip_panel.visible = key != ""




func _label(size: int, color: Color, outline: Color, outline_size: int) -> Label:
	return UiKit.label(size, color, outline, outline_size)


func _tex_button(tex: Texture2D, size: float, cb: Callable) -> TextureButton:
	return UiKit.tex_button(tex, Vector2(size, size), cb)


func _badge_style(color: Color) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(18)
	sb.border_color = Color.WHITE
	sb.set_border_width_all(3)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	return sb


func _pill(color: Color) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(30)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 6
	sb.content_margin_bottom = 8
	return sb


func _build_ui() -> void :
	ui = CanvasLayer.new()
	add_child(ui)
	var root: = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	ui_root = root


	var rib: = TextureRect.new()
	rib.texture = Art.RIBBON
	rib.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rib.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rib.set_anchors_preset(Control.PRESET_CENTER_TOP)
	rib.offset_left = -240
	rib.offset_right = 240
	rib.offset_top = 40
	rib.offset_bottom = 165
	rib.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(rib)
	title_label = _label(46, Color.WHITE, Color("#173a5c"), 12)
	title_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_label.offset_bottom = -22
	rib.add_child(title_label)

	var info: = VBoxContainer.new()
	info.set_anchors_preset(Control.PRESET_TOP_WIDE)
	info.offset_top = 168
	info.offset_left = 40
	info.offset_right = -40
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 8)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(info)
	var row: = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(row)
	var cp: = PanelContainer.new()
	cp.add_theme_stylebox_override("panel", _pill(Color(1, 1, 1, 0.92)))
	cp.mouse_filter = Control.MOUSE_FILTER_STOP
	cp.gui_input.connect( func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and not busy and not win_layer.visible:
			Sfx.play("click")
			UiKit.open_shop(ui_root))
	row.add_child(cp)
	var ch: = HBoxContainer.new()
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cp.add_child(ch)
	var ci: = TextureRect.new()
	ci.texture = Art.COIN
	ci.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ci.custom_minimum_size = Vector2(40, 40)
	ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch.add_child(ci)
	coin_label = _label(30, Color("#e08a00"), Color.WHITE, 0)
	coin_label.custom_minimum_size = Vector2(70, 0)
	ch.add_child(coin_label)
	var plus: = _label(30, Color.WHITE, Color("#137a34"), 0)
	plus.text = "+"
	plus.custom_minimum_size = Vector2(40, 40)
	var psb: = StyleBoxFlat.new()
	psb.bg_color = Color("#22b84f")
	psb.set_corner_radius_all(20)
	plus.add_theme_stylebox_override("normal", psb)
	ch.add_child(plus)
	var mp: = PanelContainer.new()
	mp.add_theme_stylebox_override("panel", _pill(Color(1, 1, 1, 0.92)))
	mp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(mp)
	var mh: = HBoxContainer.new()
	mh.alignment = BoxContainer.ALIGNMENT_CENTER
	mh.add_theme_constant_override("separation", 8)
	mh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mp.add_child(mh)
	moves_label = _label(28, Color("#2f7fb5"), Color.WHITE, 0)
	mh.add_child(moves_label)
	var sh: = HBoxContainer.new()
	sh.alignment = BoxContainer.ALIGNMENT_CENTER
	sh.add_theme_constant_override("separation", 2)
	sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mh.add_child(sh)
	hud_stars.clear()
	for i in 3:
		var hs: = TextureRect.new()
		hs.texture = Art.STAR
		hs.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hs.custom_minimum_size = Vector2(26, 26)
		hs.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sh.add_child(hs)
		hud_stars.append(hs)
	tip_panel = PanelContainer.new()
	tip_panel.add_theme_stylebox_override("panel", _pill(Color(1, 1, 1, 0.88)))
	tip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(tip_panel)
	tip_label = _label(22, Color("#2f4858"), Color.BLACK, 0)
	tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip_panel.add_child(tip_label)

	var home: = _tex_button(Art.BTN_HOME, 86, func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	home.set_anchors_preset(Control.PRESET_TOP_LEFT)
	home.position = Vector2(22, 52)
	root.add_child(home)
	var gear: = _tex_button(Art.BTN_SETTINGS, 86, func(): UiKit.open_settings(root, refresh_texts))
	gear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gear.offset_left = -108
	gear.offset_right = -22
	gear.offset_top = 52
	gear.offset_bottom = 138
	root.add_child(gear)

	var bar_bg: = TextureRect.new()
	bar_bg.texture = Art.BAR
	bar_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bar_bg.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar_bg.offset_left = -345
	bar_bg.offset_right = 345
	bar_bg.offset_top = -205
	bar_bg.offset_bottom = -15
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar_bg)
	var bar: = HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.offset_left = -330
	bar.offset_right = 330
	bar.offset_top = -182
	bar.offset_bottom = -52
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 18)
	root.add_child(bar)
	undo_btn = _tex_button(Art.BTN_UNDO, 112, _on_undo)
	bar.add_child(undo_btn)
	bar.add_child(_tex_button(Art.BTN_RESTART, 112, func():
		if not busy and not win_layer.visible:
			if moves > 0:
				Sfx.set_win_streak(0)
			Firebase.log_level_restart(level_index + 1, moves)
			start_level(level_index)))
	hint_btn = _tex_button(Art.BTN_HINT, 112, _on_hint)
	bar.add_child(hint_btn)
	hint_badge = UiKit.badge(hint_btn, "3")
	bar.add_child(_tex_button(Art.BTN_SHUFFLE, 112, _on_shuffle))
	extra_btn = _tex_button(Art.BTN_EXTRA, 112, _on_extra)
	bar.add_child(extra_btn)
	ad_badge = TextureRect.new()
	ad_badge.texture = Art.BTN_AD
	ad_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ad_badge.size = Vector2(48, 48)
	ad_badge.position = Vector2(72, -6)
	ad_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	extra_btn.add_child(ad_badge)


	win_layer = Control.new()
	win_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(win_layer)
	var dim: = ColorRect.new()
	dim.color = Color(0.1, 0.03, 0.12, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	win_layer.add_child(dim)
	var center: = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	win_layer.add_child(center)
	sunburst = TextureRect.new()
	sunburst.texture = Art.SUNBURST
	sunburst.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sunburst.size = Vector2(1100, 1100)
	sunburst.pivot_offset = Vector2(550, 550)
	sunburst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sunburst.modulate = Color(1, 1, 1, 0.6)
	win_layer.add_child(sunburst)
	win_box = Control.new()
	win_box.custom_minimum_size = Vector2(560, 620)
	win_box.pivot_offset = Vector2(280, 300)
	center.add_child(win_box)
	var panel: = NinePatchRect.new()
	panel.texture = Art.PANEL
	panel.patch_margin_left = 60
	panel.patch_margin_right = 60
	panel.patch_margin_top = 60
	panel.patch_margin_bottom = 60
	panel.position = Vector2(0, 70)
	panel.size = Vector2(560, 550)
	win_box.add_child(panel)
	var wrib: = TextureRect.new()
	wrib.texture = Art.RIBBON
	wrib.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wrib.position = Vector2(-10, 20)
	wrib.size = Vector2(580, 151)
	win_box.add_child(wrib)
	win_title = _label(54, Color.WHITE, Color("#173a5c"), 14)
	win_title.position = Vector2(-10, 20)
	win_title.size = Vector2(580, 125)
	win_box.add_child(win_title)
	var sx: = [120.0, 280.0, 440.0]
	var sy: = [230.0, 205.0, 230.0]
	var ss: = [120.0, 150.0, 120.0]
	for i in 3:
		var s: = TextureRect.new()
		s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s.size = Vector2(ss[i], ss[i])
		s.position = Vector2(sx[i] - ss[i] / 2, sy[i] - ss[i] / 2)
		s.pivot_offset = s.size / 2
		win_box.add_child(s)
		win_stars.append(s)
	win_label = _label(32, Color("#2f4858"), Color.WHITE, 0)
	win_label.position = Vector2(30, 290)
	win_label.size = Vector2(500, 100)
	win_box.add_child(win_label)
	var rw: = HBoxContainer.new()
	rw.alignment = BoxContainer.ALIGNMENT_CENTER
	rw.position = Vector2(30, 388)
	rw.size = Vector2(500, 56)
	rw.add_theme_constant_override("separation", 14)
	win_box.add_child(rw)
	var wci: = TextureRect.new()
	wci.texture = Art.COIN
	wci.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wci.custom_minimum_size = Vector2(52, 52)
	rw.add_child(wci)
	win_coin_label = _label(44, Color("#ffb800"), Color("#7a4a00"), 10)
	rw.add_child(win_coin_label)
	double_btn = UiKit._pill_button(tr("DOUBLE_REWARD"), Color("#22b84f"), 210, func():
		if _double_claimed or _advancing:
			return
		_double_claimed = true
		double_btn.disabled = true
		Ads.show_rewarded(ui_root, func():
			Shop.add_coins(_last_win_reward)
			_last_win_reward *= 2
			win_coin_label.text = "+%d" % _last_win_reward
			double_btn.visible = false
			Sfx.play("win")
			Firebase.log_event("ad_rewarded_double_coins", {"level": level_index + 1, "coins": _last_win_reward})
			Backend.request_sync(), func():
			_double_claimed = false
			if is_instance_valid(double_btn):
				double_btn.disabled = false))
	double_btn.icon = Art.BTN_AD
	double_btn.expand_icon = true
	double_btn.add_theme_constant_override("icon_max_width", 38)
	double_btn.custom_minimum_size = Vector2(210, 62)
	rw.add_child(double_btn)
	var replay_btn: = _tex_button(Art.BTN_RESTART, 108, func():
		if not _advancing:
			start_level(level_index))
	replay_btn.position = Vector2(56, 468)
	replay_btn.size = Vector2(108, 108)
	win_box.add_child(replay_btn)
	next_btn = _tex_button(Art.BTN_NEXT, 136, _on_next)
	next_btn.position = Vector2(212, 454)
	next_btn.size = Vector2(136, 136)
	win_box.add_child(next_btn)
	share_win_btn = UiKit._pill_button(tr("SHARE_SCORE"), Color("#ec4899"), 154, func():
		var msg: String = Social.build_win_share_message(level_index + 1, _last_win_stars, moves, Sfx.get_win_streak(), is_daily_challenge)
		var bonus: int = Social.share_to_whatsapp(msg)
		if bonus > 0:
			_float_text(get_viewport_rect().size / 2.0, "+%d" % bonus, Color("#ffd21f"))
			Sfx.play("win"))
	share_win_btn.position = Vector2(368, 484)
	share_win_btn.custom_minimum_size = Vector2(154, 72)
	win_box.add_child(share_win_btn)
	win_layer.visible = false

	confetti = CPUParticles2D.new()
	confetti.amount = 90
	confetti.lifetime = 3.5
	confetti.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	confetti.direction = Vector2(0, 1)
	confetti.spread = 25.0
	confetti.initial_velocity_min = 150.0
	confetti.initial_velocity_max = 320.0
	confetti.gravity = Vector2(0, 180)
	confetti.angular_velocity_min = -360.0
	confetti.angular_velocity_max = 360.0
	confetti.scale_amount_min = 8.0
	confetti.scale_amount_max = 14.0
	var cg: = Gradient.new()
	cg.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
	cg.colors = PackedColorArray([Color("#ff3150"), Color("#ffe03b"), Color("#4d6bff"), Color("#7fdc4a"), Color("#ff9a1f"), Color("#ff86a8")])
	confetti.color_initial_ramp = cg
	confetti.emitting = false
	var cl: = CanvasLayer.new()
	cl.layer = 2
	add_child(cl)
	cl.add_child(confetti)


func _process(delta: float) -> void :
	if win_layer and win_layer.visible:
		var vs: = get_viewport_rect().size
		sunburst.position = vs / 2.0 - sunburst.size / 2.0 + Vector2(0, -60)
		sunburst.rotation += delta * 0.3
	elif not busy and hint_btn:
		_idle_time += delta
		if _idle_time > 12.0:
			hint_btn.scale = Vector2.ONE * (1.0 + absf(sin((_idle_time - 12.0) * 4.0)) * 0.1)
