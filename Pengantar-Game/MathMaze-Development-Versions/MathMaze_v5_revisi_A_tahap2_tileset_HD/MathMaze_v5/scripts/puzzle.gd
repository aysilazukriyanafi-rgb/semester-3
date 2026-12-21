extends RefCounted
## Membuat dan memeriksa teka-teki gerbang.
## Pola ditulis seperti "_*_+_" dan setiap "_" diisi satu batu angka.


# Mengembalikan {"solution": [angka...], "target": hasil}
static func generate(pattern: String) -> Dictionary:
	var n: Array = []
	match pattern:
		"_+_":
			n = [randi_range(3, 15), randi_range(3, 15)]
		"_-_":
			var b := randi_range(3, 12)
			n = [b + randi_range(2, 15), b]
		"_+_-_":
			var a := randi_range(6, 18)
			var b := randi_range(5, 15)
			n = [a, b, randi_range(2, a + b - 3)]
		"_*_":
			n = [randi_range(3, 9), randi_range(3, 9)]
		"_/_":
			var d := randi_range(3, 9)
			n = [d * randi_range(3, 9), d]
		"_*_/_":
			var c := randi_range(2, 6)
			n = [c * randi_range(2, 4), randi_range(3, 9), c]
		"_*_+_":
			n = [randi_range(3, 9), randi_range(3, 9), randi_range(4, 20)]
		"_-_/_":
			var c := randi_range(2, 6)
			var q := randi_range(2, 8)
			n = [q + randi_range(5, 20), c * q, c]
		"(_+_)*_":
			n = [randi_range(2, 9), randi_range(2, 9), randi_range(3, 7)]
		_:
			return generate_generic(pattern)
	return {"solution": n, "target": int(evaluate(pattern, n))}


# Untuk pola 4-5 angka: coba angka acak sampai hasilnya bilangan bulat positif
# yang wajar, tanpa pembagian berbilang pecahan dan tanpa hasil antara negatif.
static func generate_generic(pattern: String) -> Dictionary:
	var slots := pattern.count("_")
	var high := 9 if slots <= 4 else 8
	for attempt in 20000:
		var n: Array = []
		for i in slots:
			n.append(randi_range(2, high))
		var v := evaluate_strict(pattern, n)
		if not is_nan(v) and v >= 4.0 and v <= 150.0:
			return {"solution": n, "target": int(v)}
	push_error("Tidak menemukan soal untuk pola: " + pattern)
	return {"solution": [], "target": 0}


static var _bad := false


# Seperti evaluate, tetapi NAN bila ada pembagian tidak habis, hasil antara negatif,
# atau hasil akhir bukan bilangan bulat positif.
static func evaluate_strict(pattern: String, numbers: Array) -> float:
	_bad = false
	var v := evaluate(pattern, numbers)
	if _bad or v != floorf(v) or v < 1.0:
		return NAN
	return v


# Menghitung hasil pola dengan urutan operasi yang benar.
static func evaluate(pattern: String, numbers: Array) -> float:
	var tokens: Array = []
	var i := 0
	for ch in pattern:
		if ch == "_":
			tokens.append(float(numbers[i]))
			i += 1
		else:
			tokens.append(ch)
	return _sum(tokens)


static func _sum(t: Array) -> float:
	var value := _product(t)
	while not t.is_empty() and (str(t[0]) == "+" or str(t[0]) == "-"):
		var op: String = t.pop_front()
		var right := _product(t)
		value = value + right if op == "+" else value - right
		if value < 0.0:
			_bad = true
	return value


static func _product(t: Array) -> float:
	var value := _atom(t)
	while not t.is_empty() and (str(t[0]) == "*" or str(t[0]) == "/"):
		var op: String = t.pop_front()
		var right := _atom(t)
		if op == "*":
			value = value * right
		elif right == 0.0 or fmod(value, right) != 0.0:
			_bad = true
			value = value / maxf(right, 1.0)
		else:
			value = value / right
	return value


static func _atom(t: Array) -> float:
	var first = t.pop_front()
	if str(first) == "(":
		var value := _sum(t)
		t.pop_front()  # buang ")"
		return value
	return first


# Teks untuk ditampilkan. Kotak kosong ditulis "?".
static func to_text(pattern: String, numbers: Array = []) -> String:
	var out := ""
	var i := 0
	for ch in pattern:
		match ch:
			"_":
				out += str(numbers[i]) if i < numbers.size() else "?"
				i += 1
			"+": out += " + "
			"-": out += " − "
			"*": out += " × "
			"/": out += " ÷ "
			_: out += ch
	return out


static func format_number(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(int(roundf(value)))
	return "%.2f" % value


# Pelajaran singkat yang ditampilkan saat jawaban salah.
static func tip(pattern: String) -> String:
	if pattern.begins_with("("):
		return "Ingat: yang di dalam kurung dikerjakan lebih dulu."
	if (pattern.contains("*") or pattern.contains("/")) and (pattern.contains("+") or pattern.contains("-")):
		return "Ingat: × dan ÷ dikerjakan lebih dulu daripada + dan −."
	if pattern.contains("*") and pattern.contains("/"):
		return "Ingat: × dan ÷ dikerjakan berurutan dari kiri."
	if pattern.contains("-") or pattern.contains("/"):
		return "Ingat: urutan angka berpengaruh pada pengurangan dan pembagian."
	return "Coba hitung lagi, atau cari pasangan angka yang lain."
