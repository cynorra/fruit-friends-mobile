




class_name Solver
extends RefCounted

const CAP: = 4


static func _key(st: Array) -> String:
	var parts: = PackedStringArray()
	for c in st:
		parts.append(",".join(PackedStringArray(c.map( func(x): return str(x)))))
	return "|".join(parts)


static func _sealed(c: Array) -> bool:
	if c.size() != CAP or c[0] < 0:
		return false
	for x in c:
		if x != c[0]:
			return false
	return true


static func _moves(st: Array, rules: Array, depth: int) -> Array:
	var seals: = 0
	var sealed_cols: = {}
	for c in st:
		if _sealed(c):
			seals += 1
			sealed_cols[c[0]] = true
	var usable: = []
	for i in st.size():
		var r: Dictionary = rules[i]
		if _sealed(st[i]) or seals < r["lock"] or depth < r["ice"]:
			continue
		if r["key"] >= 0 and not sealed_cols.has(r["key"]):
			continue
		usable.append(i)
	var res: = []
	for a in usable:
		var A: Array = st[a]
		if A.is_empty() or A[-1] < 0:
			continue
		var top: int = A[-1]
		var run: = 1
		while run < A.size() and A[-1 - run] == top:
			run += 1
		for b in usable:
			if b == a:
				continue
			var rb: Dictionary = rules[b]
			var B: Array = st[b]
			if rb["noin"] or B.size() >= rb["cap"] or ( not B.is_empty() and B[-1] != top):
				continue
			if rb["only"] >= 0 and rb["only"] != top:
				continue
			if B.is_empty() and run == A.size() and rb["only"] < 0 and not rules[a]["noin"] and rules[a]["cap"] >= rb["cap"]:
				continue
			var k: int = min(run, rb["cap"] - B.size())

			var score: = 0
			if B.size() + k == CAP:
				score += 10
			if not B.is_empty():
				score += 5
			if run == A.size():
				score += 3
			res.append([score, a, b, k])
	res.sort_custom( func(x, y): return x[0] > y[0])
	return res


static func _apply(st: Array, a: int, b: int, k: int) -> Array:
	var ns: = st.duplicate(true)
	for i in k:
		ns[b].append(ns[a].pop_back())
	if not ns[a].is_empty() and ns[a][-1] < 0:
		ns[a][-1] = - ns[a][-1] - 1
	return ns


static func _solved(st: Array) -> bool:
	for c in st:
		if not c.is_empty() and not _sealed(c):
			return false
	return true


static func next_move(st: Array, rules: Array, budget: = 60000) -> Array:

	var max_ice: = 0
	for r in rules:
		max_ice = max(max_ice, r["ice"])
	var seen: = {}
	var stack: = [[st, -1, -1, 0]]
	var count: = 0
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var s: Array = item[0]
		if _solved(s):
			return [item[1], item[2]]
		var depth: int = item[3]
		var key: = _key(s) + "#" + str(min(depth, max_ice))
		if seen.has(key):
			continue
		seen[key] = true
		count += 1
		if count > budget:
			break
		var mv: = _moves(s, rules, depth)
		mv.reverse()
		for m in mv:
			var ns: = _apply(s, m[1], m[2], m[3])
			var fa: int = item[1] if item[1] != -1 else m[1]
			var fb: int = item[2] if item[2] != -1 else m[2]
			stack.append([ns, fa, fb, depth + 1])
	return []
