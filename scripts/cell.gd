
class_name HiveCell
extends Node2D

const CAPACITY: = 4

var bees: Array = []
var lock_need: = 0
var seals_now: = 0
var key_color: = -1
var only_color: = -1
var ice_need: = 0
var cap: = CAPACITY
var no_in: = false
var moves_now: = 0
var unlocked: = true
var frozen: = false
var sealed: = false
var selected: = false
var target_glow: bool = false
var pending_in: = 0
var size: = Vector2(146, 377)
var blink_slot: = -1
var hint_mode: = 0
var land: = 0.0
var seal_pop: = 0.0
var base_x: = 0.0
var _shake_tween: Tween = null
var _t: = 0.0


func top_color() -> int:
	return -1 if bees.is_empty() else bees[-1]["c"]


func top_run() -> int:
	if bees.is_empty() or bees[-1]["h"]:
		return 0
	var c: int = bees[-1]["c"]
	var n: = 0
	for i in range(bees.size() - 1, -1, -1):
		if bees[i]["c"] == c and not bees[i]["h"]:
			n += 1
		else:
			break
	return n


func is_usable() -> bool:
	return unlocked and not sealed and not frozen


func accepts(color: int) -> bool:
	return not no_in and (only_color < 0 or only_color == color)


func is_complete() -> bool:
	if bees.size() != CAPACITY:
		return false
	for b in bees:
		if b["h"] or b["c"] != bees[0]["c"]:
			return false
	return true


func has_sleepy() -> bool:
	for b in bees:
		if b["h"]:
			return true
	return false


func item_size() -> float:
	return size.x * 0.96


func slot_pos(i: int) -> Vector2:
	var top: = - size.y / 2.0 + size.y * 0.12
	var bottom: = size.y / 2.0 - size.y * 0.1
	var slot_h: = (bottom - top) / CAPACITY
	return Vector2(0, bottom - slot_h * (i + 0.5) - 4.0)


func hit(p: Vector2) -> bool:
	return Rect2(position - size / 2.0, size).grow(8).has_point(p)


func _process(delta: float) -> void :
	_t += delta
	if selected or target_glow or sealed or hint_mode > 0 or land > 0.0 or seal_pop > 0.0 or frozen or no_in or ( not unlocked and key_color >= 0):
		queue_redraw()


func _draw() -> void :
	var r: = Rect2( - size / 2.0, size)
	if selected:
		var g: = r.grow_individual(size.x * 0.17, size.y * 0.06, size.x * 0.17, size.y * 0.06)
		var pulse: = 0.75 + 0.25 * sin(_t * 6.0)
		draw_texture_rect(Art.GLOW, g, false, Color(Art.SELECT_COLOR, pulse))
	elif target_glow:
		var gt: = r.grow_individual(size.x * 0.14, size.y * 0.05, size.x * 0.14, size.y * 0.05)
		var tp: = 0.35 + 0.2 * sin(_t * 5.0)
		draw_texture_rect(Art.GLOW, gt, false, Color(0.25, 0.92, 0.45, tp))
	if hint_mode > 0:
		var g2: = r.grow_individual(size.x * 0.17, size.y * 0.06, size.x * 0.17, size.y * 0.06)
		draw_texture_rect(Art.GLOW, g2, false, Color(1.0, 0.85, 0.1, 0.7 + 0.3 * sin(_t * 8.0)))
	if not unlocked:
		draw_texture_rect(Art.BOX_LOCKED, r, false)
		var ls: = size.x * 0.62
		draw_texture_rect(Art.LOCK, Rect2(Vector2( - ls / 2, - ls * 0.85), Vector2(ls, ls)), false)
		if key_color >= 0:

			var ks: = size.x * 0.78
			var kb: = sin(_t * 3.0) * 4.0
			draw_texture_rect(Art.TAG, Rect2(Vector2( - ks / 2, ls * 0.2 + kb), Vector2(ks, ks)), false)
			var fsz: = ks * 0.78
			draw_texture_rect(Art.ITEMS[key_color], Rect2(Vector2( - fsz / 2, ls * 0.2 + kb + (ks - fsz) / 2), Vector2(fsz, fsz)), false)
			return
		var txt: = str(max(lock_need - seals_now, 0))
		var fs: = int(size.x * 0.34)
		draw_string_outline(Art.FONT, Vector2( - size.x / 2, ls * 0.75), txt, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, 10, Color("#3a2340"))
		draw_string(Art.FONT, Vector2( - size.x / 2, ls * 0.75), txt, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, Color.WHITE)
		return
	draw_texture_rect(Shop.box_texture(), r, false)

	var isz: = item_size()
	if only_color >= 0 and not sealed and bees.size() - pending_in < CAPACITY:

		for i in range(bees.size() - pending_in, CAPACITY):
			var sp: = slot_pos(i)
			draw_texture_rect(Art.ITEMS[only_color], Rect2(Vector2(sp.x - isz * 0.4, sp.y - isz * 0.4), Vector2(isz * 0.8, isz * 0.8)), false, Color(1, 1, 1, 0.22))
	if sealed:
		var big: = isz * 1.3
		var bob: = sin(_t * 2.5) * 3.0
		draw_texture_rect(Art.ITEMS[bees[0]["c"]], Rect2(Vector2( - big / 2, - big / 2 - size.y * 0.05 + bob), Vector2(big, big)), false)
		var ms: = size.x * 0.66 * (1.0 + 0.4 * seal_pop)
		draw_texture_rect(Art.MEDAL, Rect2(Vector2( - ms / 2, size.y * 0.5 - ms * 1.25), Vector2(ms, ms)), false)
		for sp in [Vector3(-0.32, -0.3, 34), Vector3(0.36, -0.15, 24), Vector3(0.3, -0.4, 18), Vector3(-0.3, 0.2, 20)]:
			var a: = 0.6 + 0.4 * sin(_t * 4.0 + sp.x * 10.0)
			var s: float = sp.z * a
			draw_texture_rect(Art.SPARKLE, Rect2(Vector2(sp.x * size.x - s / 2, sp.y * size.y - s / 2), Vector2(s, s)), false)
		return

	if hint_mode == 2:
		_draw_arrow()
	var visible: = bees.size() - pending_in
	var lift: = top_run() if selected else 0
	for i in visible:
		var p: = slot_pos(i)
		var sx: = 1.0
		var sy: = 1.0
		if i >= bees.size() - lift:
			p.y -= 30.0 + sin(_t * 7.0 + i) * 4.0
		elif i >= visible - 2 and land > 0.0:
			sx = 1.0 + 0.14 * land
			sy = 1.0 - 0.14 * land
		var b: Dictionary = bees[i]
		var tex: Texture2D
		if b["h"]:
			tex = Art.SLEEPY
		elif i == blink_slot:
			tex = Art.BLINK[b["c"]]
		else:
			tex = Art.ITEMS[b["c"]]
		var w: = isz * sx
		var h: = isz * sy
		draw_texture_rect(tex, Rect2(Vector2(p.x - w / 2, p.y - h / 2 + (isz - h) * 0.4), Vector2(w, h)), false)
	if only_color >= 0:
		_draw_tag()
	if cap < CAPACITY:
		draw_texture_rect(Art.BOARD, Rect2(Vector2( - size.x / 2, - size.y / 2), Vector2(size.x, size.y * 0.5)), false)
	if no_in:
		var asz: = size.x * 0.62
		var ab: = - absf(sin(_t * 3.0)) * 8.0
		draw_texture_rect(Art.ARROW_OUT, Rect2(Vector2( - asz / 2, - size.y / 2.0 - asz * 0.55 + ab), Vector2(asz, asz)), false)
	if frozen:
		draw_texture_rect(Art.ICE, r, false)
		var ss: = size.x * 0.7
		var spin: = sin(_t * 1.5) * 0.15
		draw_set_transform(Vector2(0, - ss * 0.2), spin)
		draw_texture_rect(Art.SNOWFLAKE, Rect2(Vector2( - ss / 2, - ss / 2), Vector2(ss, ss)), false)
		draw_set_transform(Vector2.ZERO)
		var left: = str(max(ice_need - moves_now, 0))
		var fs2: = int(size.x * 0.34)
		var ty: = ss * 0.75
		draw_string_outline(Art.FONT, Vector2( - size.x / 2, ty), left, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs2, 10, Color("#1e6fb8"))
		draw_string(Art.FONT, Vector2( - size.x / 2, ty), left, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs2, Color.WHITE)


func _draw_tag() -> void :
	var ts: = size.x * 0.62
	var y: = - size.y / 2.0 - ts * 0.55
	draw_texture_rect(Art.TAG, Rect2(Vector2( - ts / 2, y), Vector2(ts, ts)), false)
	var f: = ts * 0.76
	draw_texture_rect(Art.ITEMS[only_color], Rect2(Vector2( - f / 2, y + (ts - f) / 2), Vector2(f, f)), false)


func _draw_arrow() -> void :
	var y: = - size.y / 2.0 - 40.0 + sin(_t * 8.0) * 10.0
	var pts: = PackedVector2Array([Vector2(-34, y - 30), Vector2(34, y - 30), Vector2(34, y), Vector2(56, y), Vector2(0, y + 44), Vector2(-56, y), Vector2(-34, y)])
	var outline: = pts.duplicate()
	outline.append(pts[0])
	draw_colored_polygon(pts, Color("#ffd21f"))
	draw_polyline(outline, Color("#7a4a00"), 6.0, true)
