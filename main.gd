extends Control

var score := 0
var hero_index := 0
var heroes := ["👧 Shoxruza", "👦 Shaxboz"]
var mode := "animals"

var animals := [
	{"name": "Ot", "emoji": "🐴"},
	{"name": "Sigir", "emoji": "🐮"},
	{"name": "Qo'y", "emoji": "🐑"},
	{"name": "It", "emoji": "🐶"},
	{"name": "Mushuk", "emoji": "🐱"},
	{"name": "Tovuq", "emoji": "🐔"},
	{"name": "Sher", "emoji": "🦁"},
	{"name": "Fil", "emoji": "🐘"},
	{"name": "Ayiq", "emoji": "🐻"},
	{"name": "Quyon", "emoji": "🐰"}
]

var poems := [
	"🐴 Toychoq:\nMening kichik toychoqcham,\nYuguradi chopqillab.\nSuv ichadi buloqdan,\nKishnab qo'yar quvonib!",
	"🐱 Mushukcham:\nOppoqina mushukcham,\nMiyov-miyov deydi u.\nSut ichishni yaxshi ko'rar,\nKoptok o'ynab chopar u.",
	"🐰 Quyoncha:\nUzun quloq quyoncha,\nSakrashadi bog'chada.\nSabzi yesa har kuni,\nKatta bo'lar tez orada!",
	"🌟 Barakalla:\nO'qiymiz biz a'loga,\nYordam berib boboga.\nHar bir to'g'ri javobga,\nEshitamiz: Barakalla!"
]

var target_animal := {}
var math_ans := 0
var top_label: Label
var ask_label: Label
var praise_label: Label
var hero_btn: Button
var content_box: Control

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#a8edea")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 16)
	add_child(vbox)

	var header := HBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_theme_constant_override("separation", 25)
	vbox.add_child(header)

	hero_btn = Button.new()
	hero_btn.text = heroes[hero_index] + " 🔄"
	hero_btn.add_theme_font_size_override("font_size", 28)
	hero_btn.pressed.connect(_switch_hero)
	header.add_child(hero_btn)

	for m in [["🐾 Hayvonlar", "animals"], ["🧮 1-sinf Misol", "math"], ["📖 She'rlar", "poems"]]:
		var tab := Button.new()
		tab.text = m[0]
		tab.add_theme_font_size_override("font_size", 26)
		tab.pressed.connect(_set_mode.bind(m[1]))
		header.add_child(tab)

	top_label = Label.new()
	top_label.text = "⭐ Ball: 0"
	top_label.add_theme_font_size_override("font_size", 30)
	top_label.add_theme_color_override("font_color", Color("#0984e3"))
	header.add_child(top_label)

	ask_label = Label.new()
	ask_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ask_label.add_theme_font_size_override("font_size", 42)
	ask_label.add_theme_color_override("font_color", Color("#2d3436"))
	vbox.add_child(ask_label)

	content_box = HBoxContainer.new()
	content_box.alignment = BoxContainer.ALIGNMENT_CENTER
	content_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_box.add_theme_constant_override("separation", 25)
	vbox.add_child(content_box)

	praise_label = Label.new()
	praise_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	praise_label.add_theme_font_size_override("font_size", 46)
	praise_label.add_theme_color_override("font_color", Color("#d63031"))
	vbox.add_child(praise_label)

	_refresh()

func _switch_hero() -> void:
	hero_index = (hero_index + 1) % heroes.size()
	hero_btn.text = heroes[hero_index] + " 🔄"

func _set_mode(new_mode: String) -> void:
	mode = new_mode
	_refresh()

func _refresh() -> void:
	praise_label.text = ""
	for c in content_box.get_children():
		c.queue_free()

	if mode == "animals":
		var pool := animals.duplicate()
		pool.shuffle()
		var choices := pool.slice(0, 3)
		target_animal = choices[randi() % choices.size()]
		ask_label.text = target_animal["name"] + "ni top!"
		for item in choices:
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(260, 240)
			btn.text = item["emoji"] + "\n" + item["name"]
			btn.add_theme_font_size_override("font_size", 40)
			btn.pressed.connect(_on_animal.bind(item))
			content_box.add_child(btn)
	elif mode == "math":
		var a := randi() % 6 + 1
		var b := randi() % 5 + 1
		math_ans = a + b
		ask_label.text = str(a) + " + " + str(b) + " = ?"
		var opts := [math_ans, math_ans + 1, max(1, math_ans - 1)]
		opts.shuffle()
		for n in opts:
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(200, 180)
			btn.text = str(n)
			btn.add_theme_font_size_override("font_size", 48)
			btn.pressed.connect(_on_math.bind(n))
			content_box.add_child(btn)
	else:
		ask_label.text = "Bolalar uchun she'rlar"
		var lbl := Label.new()
		lbl.text = poems[randi() % poems.size()]
		lbl.add_theme_font_size_override("font_size", 32)
		lbl.add_theme_color_override("font_color", Color("#2d3436"))
		content_box.add_child(lbl)
		var nxt := Button.new()
		nxt.text = "Keyingi she'r ➡"
		nxt.add_theme_font_size_override("font_size", 28)
		nxt.pressed.connect(_refresh)
		content_box.add_child(nxt)

func _on_animal(picked: Dictionary) -> void:
	if picked["name"] == target_animal["name"]:
		_win()
	else:
		praise_label.text = "❌ Yana urinib ko'r!"

func _on_math(val: int) -> void:
	if val == math_ans:
		_win()
	else:
		praise_label.text = "❌ Qayta sanab ko'r!"

func _win() -> void:
	score += 1
	top_label.text = "⭐ Ball: " + str(score)
	praise_label.text = "🎉 BARAKALLA! 🎉"
	await get_tree().create_timer(1.1).timeout
	_refresh()
