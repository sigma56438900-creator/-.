extends Control

const SAVE_PATH := "user://black_ink_save.cfg"
const BG := Color("#100d0d")
const PANEL := Color("#1b1515")
const PANEL_ALT := Color("#241b1b")
const INK := Color("#e8dfd0")
const MUTED := Color("#a99b8c")
const RED := Color("#8f3438")
const GOLD := Color("#c4a477")

const CHAPTERS := [
	{"title":"Первая страница","subtitle":"Библиотека после закрытия","summary":"Ты находишь тетрадь, которая помнит истории лучше людей.","beats":[
		{"speaker":"Мара Восс","role":"Помощница архивариуса","location":"СТАРАЯ БИБЛИОТЕКА","text":"Ты всё-таки пришёл. Я нашла эту тетрадь за шкафом, которого нет на плане здания. На обложке только два слова: BLACK INK. Страницы пустые, но иногда на них проступают буквы.","choices":[{"text":"Спросить, кто оставил тетрадь","trust":1,"clues":0,"result":"Мара решает тебе довериться."},{"text":"Осмотреть обложку внимательнее","trust":0,"clues":1,"result":"Под кожаной обложкой обнаруживается тонкий серебряный знак."}]},
		{"speaker":"Мара Восс","role":"Помощница архивариуса","location":"ЧИТАЛЬНЫЙ ЗАЛ","text":"На первой странице появилась фраза: «История начинается с имени». Я проверила старые каталоги. Такой книги нет ни в одном списке. Но почерк на странице похож на почерк моего дедушки.","choices":[{"text":"Попросить Мару показать каталог","trust":1,"clues":1,"result":"В каталоге находится запись о закрытом архиве."},{"text":"Записать имя вымышленного героя","trust":0,"clues":1,"result":"Тонкая чернильная линия складывается в новый знак."}]},
		{"speaker":"Неизвестный голос","role":"Из страниц тетради","location":"КОМНАТА С ЧАСАМИ","text":"«Не бойся пустых страниц. Бойся того, что уже написано». Часы на стене останавливаются. Мара смотрит на тебя: кажется, она тоже услышала голос.","choices":[{"text":"Пообещать Маре разобраться вместе","trust":1,"clues":0,"result":"Мара становится твоим союзником."},{"text":"Спрятать тетрадь и изучить её одному","trust":0,"clues":1,"result":"На внутренней стороне обложки проявляется карта."}]}
	]},
	{"title":"Чернила помнят","subtitle":"Коридор закрытого архива","summary":"Ночной смотритель знает больше, чем говорит.","beats":[
		{"speaker":"Элиас Рид","role":"Ночной смотритель","location":"АРХИВНЫЙ КОРИДОР","text":"Стой. После полуночи сюда не заходят. Хотя... если у тебя та самая тетрадь, правила уже ничего не значат. Я видел её однажды, много лет назад.","choices":[{"text":"Рассказать Элиасу о голосе","trust":1,"clues":0,"result":"Элиас узнаёт описание голоса."},{"text":"Спросить о закрытом архиве","trust":0,"clues":1,"result":"Элиас указывает на дверь без таблички."}]},
		{"speaker":"Элиас Рид","role":"Ночной смотритель","location":"ДВЕРЬ № 09","text":"За этой дверью хранятся записи о людях, которых никто не помнит. Не исчезнувших — забытых. Разница важна. Если найдёшь там фамилию Восс, не открывай папку без Мары.","choices":[{"text":"Спросить, почему он защищает Мару","trust":1,"clues":0,"result":"Элиас рассказывает о старом обещании."},{"text":"Осмотреть замок двери","trust":0,"clues":1,"result":"На замке выгравированы те же знаки, что на обложке."}]},
		{"speaker":"Элиас Рид","role":"Ночной смотритель","location":"ПОСТ ОХРАНЫ","text":"Я помогу открыть архив. Но сначала ответь: ты хочешь узнать правду или вернуть то, что было потеряно? Иногда это разные дороги.","choices":[{"text":"Узнать правду, какой бы она ни была","trust":1,"clues":1,"result":"Элиас отдаёт тебе старый ключ от архива."},{"text":"Сначала найти записи семьи Восс","trust":1,"clues":0,"result":"Элиас соглашается сопровождать тебя."}]}
	]},
	{"title":"Пустой портрет","subtitle":"Зал забытых имён","summary":"В архиве находится портрет, на котором не хватает одного лица.","beats":[
		{"speaker":"Мара Восс","role":"Помощница архивариуса","location":"ЗАЛ ПОРТРЕТОВ","text":"Вот он. Портрет моего дедушки. Но рядом всегда висел ещё один — семейный. На его месте остался только светлый прямоугольник. Почему я не могу вспомнить, кто там был?","choices":[{"text":"Показать Маре найденную карту","trust":1,"clues":1,"result":"Карта указывает на нижний этаж."},{"text":"Изучить раму портрета","trust":0,"clues":1,"result":"На раме вырезана дата основания библиотеки."}]},
		{"speaker":"Мара Восс","role":"Помощница архивариуса","location":"НИЖНИЙ ЭТАЖ","text":"Здесь пахнет дождём, хотя окон нет. На полке лежит альбом. Все фотографии целы, но подписи под ними стёрты. Только одна страница осталась нетронутой.","choices":[{"text":"Прочитать сохранившуюся подпись","trust":1,"clues":1,"result":"Подпись совпадает с именем из твоей тетради."},{"text":"Сверить альбом с архивным каталогом","trust":0,"clues":1,"result":"Находится дата, совпадающая с остановившимися часами."}]},
		{"speaker":"Голос из альбома","role":"Старая запись","location":"КОМНАТА ВОСПОМИНАНИЙ","text":"«Если ты читаешь это, значит, кто-то снова открыл книгу. Не ищи виноватого среди живых. Ищи того, кто решил, что истории можно хранить взаперти». Мара впервые произносит имя своего дедушки.","choices":[{"text":"Поддержать Мару и продолжить поиски","trust":1,"clues":0,"result":"Мара вспоминает ещё одну деталь о дедушке."},{"text":"Сохранить страницу в архиве","trust":0,"clues":1,"result":"На снимке страницы появляется дополнительная строка."}]}
	]},
	{"title":"Условия Хранителя","subtitle":"Комната без дверей","summary":"Хранитель тетради наконец появляется и предлагает сделку.","beats":[
		{"speaker":"Хранитель","role":"Голос тетради","location":"КОМНАТА БЕЗ ДВЕРЕЙ","text":"Ты собрал достаточно страниц, чтобы услышать меня. Я не создавал эту тетрадь. Я лишь следил, чтобы её истории не были забыты. Но однажды кто-то решил переписать прошлое.","choices":[{"text":"Спросить, кто переписал прошлое","trust":0,"clues":1,"result":"Хранитель называет имя основателя библиотеки."},{"text":"Спросить, как вернуть воспоминания","trust":1,"clues":0,"result":"Хранитель объясняет цену каждого решения."}]},
		{"speaker":"Хранитель","role":"Голос тетради","location":"СТОЛ С ЧЕРНИЛАМИ","text":"Каждая запись меняет порядок страниц, но не саму историю. Тебе придётся выбрать, какие воспоминания сохранить. Нельзя оставить всё в прежнем виде.","choices":[{"text":"Сохранить воспоминания всех героев","trust":1,"clues":0,"result":"На столе загорается мягкий свет."},{"text":"Найти первоначальную запись","trust":0,"clues":1,"result":"Под слоем чернил проступает первая страница."}]},
		{"speaker":"Элиас Рид","role":"Ночной смотритель","location":"КОМНАТА БЕЗ ДВЕРЕЙ","text":"Я знаю этот почерк. Это запись моего учителя. Он не хотел никому вреда — он пытался удержать одну историю, которую боялся потерять. Но книга стала больше его самого.","choices":[{"text":"Предложить исправить запись вместе","trust":1,"clues":1,"result":"Элиас и Мара готовы помочь в последней главе."},{"text":"Попросить Хранителя показать оригинал","trust":0,"clues":1,"result":"Оригинал оказывается на последней странице."}]}
	]},
	{"title":"Последняя страница","subtitle":"Выбор автора","summary":"Теперь ты знаешь, почему тетрадь ждала именно тебя.","beats":[
		{"speaker":"Мара Восс","role":"Твой союзник","location":"БОЛЬШОЙ ЧИТАЛЬНЫЙ ЗАЛ","text":"Вот последняя страница. Здесь можно закончить историю или дать ей новое начало. Я больше не хочу, чтобы кто-то решал за других, что им помнить.","choices":[{"text":"Дать каждому герою сохранить свою память","trust":1,"clues":0,"result":"Мара кладёт ладонь на раскрытую страницу."},{"text":"Вернуть книге её первоначальную историю","trust":0,"clues":1,"result":"На странице появляется забытая подпись основателя."}]},
		{"speaker":"Хранитель","role":"Голос тетради","location":"ПОСЛЕДНЯЯ СТРАНИЦА","text":"Остался один выбор. Тетрадь может стать обычной книгой воспоминаний. Или остаться тайной, которую будут искать следующие поколения. Решать тебе.","choices":[{"text":"Закрыть тетрадь и освободить истории","trust":1,"clues":0,"result":"Ты закрыл тетрадь. Истории вернулись своим героям. Это тихий, светлый финал."},{"text":"Оставить тетрадь в библиотеке как загадку","trust":0,"clues":1,"result":"Ты оставил тетрадь в библиотеке. Теперь она хранит истории, но больше никого не удерживает. Это открытый финал."}]}
	]}
]

var unlocked_chapter := 0
var completed_chapters: Array = []
var trust := 0
var clues := 0
var written_name := ""
var current_chapter := 0
var beat_index := 0
var last_result := ""
var notebook_message := ""
var layer: Control


func _ready() -> void:
	_load_save()
	var background := ColorRect.new()
	background.color = BG
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	layer = Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layer)
	_show_title()


func _clear_layer() -> void:
	for child in layer.get_children():
		child.queue_free()


func _page(eyebrow: String, heading: String) -> VBoxContainer:
	_clear_layer()
	_add_3d_view()

	# Darken the 3D scene so text and controls remain readable.
	var veil := ColorRect.new()
	veil.color = Color(0.035, 0.027, 0.026, 0.78)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(veil)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layer.add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	center.add_child(margin)

	var page := VBoxContainer.new()
	page.custom_minimum_size = Vector2(940, 0)
	page.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_theme_constant_override("separation", 16)
	margin.add_child(page)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	page.add_child(header)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override("separation", 4)
	header.add_child(titles)
	_label(titles, eyebrow.to_upper(), 12, GOLD)
	if not heading.is_empty():
		_label(titles, heading, 36, INK)
	_button(header, "← МЕНЮ", Callable(self, "_show_title"))

	var line := ColorRect.new()
	line.color = Color("#8f3438")
	line.custom_minimum_size = Vector2(0, 2)
	page.add_child(line)
	return page

func _label(parent: Node, value: String, font_size := 18, color := INK) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(label)
	return label


func _card(parent: Node) -> VBoxContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#171313", 0.94)
	style.border_color = Color("#62403a")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 9)
	panel.add_child(inner)
	return inner

func _button(parent: Node, caption: String, action: Callable, disabled := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.disabled = disabled
	button.custom_minimum_size = Vector2(0, 50)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_disabled_color", Color("#756b63"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#251a19", 0.96)
	normal.border_color = Color("#75413d")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	var hover := normal.duplicate()
	hover.bg_color = Color("#402321")
	hover.border_color = Color("#bd7968")
	var pressed := normal.duplicate()
	pressed.bg_color = Color("#6f292d")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", normal)
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func _menu_button(parent: Node, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 62)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color("#f0e9e5"))
	button.add_theme_color_override("font_hover_color", Color("#ffffff"))
	button.add_theme_color_override("font_pressed_color", Color("#ffb8b8"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.025, 0.008, 0.01, 0.84)
	normal.border_color = Color("#a51f29")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(3)
	normal.content_margin_left = 16
	normal.content_margin_right = 16
	var hover := normal.duplicate()
	hover.bg_color = Color(0.22, 0.015, 0.025, 0.94)
	hover.border_color = Color("#ff303b")
	var pressed := normal.duplicate()
	pressed.bg_color = Color("#650d18")
	pressed.border_color = Color("#ff5961")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _show_title() -> void:
	_clear_layer()

	var artwork := TextureRect.new()
	artwork.texture = load("res://assets/main_menu.png")
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(artwork)

	var veil := ColorRect.new()
	veil.color = Color(0.008, 0.003, 0.004, 0.12)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(veil)

	var logo := VBoxContainer.new()
	logo.position = Vector2(52, 72)
	logo.size = Vector2(390, 142)
	logo.add_theme_constant_override("separation", -9)
	layer.add_child(logo)
	_label(logo, "BLACK", 54, Color("#eee8e4"))
	_label(logo, "INK", 58, Color("#d51e2b"))
	_label(logo, "ИСТОРИЯ НАЧИНАЕТСЯ С ИМЕНИ", 12, Color("#d7b6ad"))

	var menu := VBoxContainer.new()
	menu.position = Vector2(48, 260)
	menu.size = Vector2(390, 360)
	menu.add_theme_constant_override("separation", 13)
	layer.add_child(menu)
	_menu_button(menu, "НОВАЯ ИГРА", Callable(self, "_new_story"))
	_menu_button(menu, "ПРОДОЛЖИТЬ", Callable(self, "_show_chapters"))
	_menu_button(menu, "НАСТРОЙКИ", Callable(self, "_show_settings"))
	_menu_button(menu, "ВЫХОД", Callable(get_tree(), "quit"))

	var settings := _menu_button(layer, "⚙", Callable(self, "_show_settings"))
	settings.position = Vector2(1180, 24)
	settings.size = Vector2(72, 72)
	settings.custom_minimum_size = Vector2(72, 72)
	settings.add_theme_font_size_override("font_size", 30)

	var version := Label.new()
	version.text = "BLACK INK  •  V1.0"
	version.position = Vector2(48, 674)
	version.size = Vector2(250, 28)
	version.add_theme_font_size_override("font_size", 14)
	version.add_theme_color_override("font_color", Color("#ef2935"))
	version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(version)


func _show_settings() -> void:
	var page := _page("BLACK INK", "Настройки")
	_label(page, "Звук и управление можно будет настроить здесь.", 17, MUTED)
	_button(page, "В ГЛАВНОЕ МЕНЮ", Callable(self, "_show_title"))


func _start_exploration() -> void:
	get_tree().change_scene_to_file("res://Exploration.tscn")


func _new_story() -> void:
	unlocked_chapter = 0
	completed_chapters.clear()
	trust = 0
	clues = 0
	written_name = ""
	current_chapter = 0
	beat_index = 0
	last_result = ""
	notebook_message = ""
	_save()
	_start_exploration()


func _show_chapters() -> void:
	var page := _page("АРХИВ ИСТОРИЙ", "Главы")
	_label(page, "Пять историй. Каждая оставляет след в архиве.", 15, MUTED)

	var progress_panel := _card(page)
	var completed_count := completed_chapters.size()
	_label(progress_panel, "ПРОГРЕСС АРХИВА     %d / %d ГЛАВ" % [completed_count, CHAPTERS.size()], 12, GOLD)
	var progress := ProgressBar.new()
	progress.custom_minimum_size = Vector2(0, 7)
	progress.max_value = CHAPTERS.size()
	progress.value = completed_count
	progress.show_percentage = false
	progress_panel.add_child(progress)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 14)
	page.add_child(grid)

	for i in range(CHAPTERS.size()):
		var chapter: Dictionary = CHAPTERS[i]
		var is_locked := i > unlocked_chapter
		var is_done := completed_chapters.has(i)
		var card := _card(grid)
		card.custom_minimum_size = Vector2(0, 176)
		var status := "ЗАВЕРШЕНО" if is_done else ("ЗАКРЫТО" if is_locked else "ДОСТУПНО")
		var status_color := GOLD if is_done else (MUTED if is_locked else Color("#d5a77d"))
		_label(card, "ГЛАВА %02d   /   %s" % [i + 1, status], 11, status_color)
		_label(card, str(chapter["title"]), 23, INK if not is_locked else MUTED)
		_label(card, str(chapter["subtitle"]), 14, MUTED)
		var spacer := Control.new()
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.add_child(spacer)
		_button(card, "ПРОСМОТРЕТЬ ГЛАВУ" if not is_locked else "СНАЧАЛА ПРОЙДИ ПРЕДЫДУЩУЮ", Callable(self, "_start_chapter").bind(i), is_locked)

	_button(page, "ВЕРНУТЬСЯ В ГЛАВНОЕ МЕНЮ", Callable(self, "_show_title"))

func _start_chapter(index: int) -> void:
	current_chapter = clampi(index, 0, CHAPTERS.size() - 1)
	beat_index = 0
	last_result = ""
	notebook_message = ""
	_show_story()


func _add_3d_view() -> void:
	# Render the real 3D world behind the existing story UI.
	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(viewport_container)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.transparent_bg = false
	viewport.handle_input_locally = false
	viewport_container.add_child(viewport)

	var world := Node3D.new()
	world.set_script(load("res://FirstPersonView.gd"))
	viewport.add_child(world)


func _show_story() -> void:
	var chapter: Dictionary = CHAPTERS[current_chapter]
	var beats: Array = chapter["beats"]
	var beat: Dictionary = beats[beat_index]
	_clear_layer()

	# First-person desk and open notebook.
	_add_3d_view()

	# Dialogue overlay at the top of the screen.
	var top := VBoxContainer.new()
	top.anchor_left = 0.0
	top.anchor_top = 0.0
	top.anchor_right = 1.0
	top.anchor_bottom = 0.0
	top.offset_left = 20
	top.offset_top = 22
	top.offset_right = -20
	top.offset_bottom = 405
	top.add_theme_constant_override("separation", 8)
	layer.add_child(top)
	_label(top, "BLACK INK  •  ГЛАВА %02d / СЦЕНА %02d" % [current_chapter + 1, beat_index + 1], 11, GOLD)
	_label(top, str(chapter["title"]), 27, INK)
	var dialogue := _card(top)
	_label(dialogue, str(beat["location"]), 10, GOLD)
	_label(dialogue, str(beat["speaker"]), 20, INK)
	_label(dialogue, str(beat["role"]), 12, MUTED)
	_label(dialogue, str(beat["text"]), 15, INK)
	if not last_result.is_empty():
		_label(dialogue, "ПОСЛЕДСТВИЕ: " + last_result, 13, GOLD)
		last_result = ""

	# Choice controls sit over the lower edge of the notebook.
	var bottom := VBoxContainer.new()
	bottom.anchor_left = 0.0
	bottom.anchor_top = 1.0
	bottom.anchor_right = 1.0
	bottom.anchor_bottom = 1.0
	bottom.offset_left = 20
	bottom.offset_top = -310
	bottom.offset_right = -20
	bottom.offset_bottom = -18
	bottom.add_theme_constant_override("separation", 7)
	layer.add_child(bottom)
	_label(bottom, "ТВОЁ РЕШЕНИЕ", 11, GOLD)
	var choices: Array = beat.get("choices", [])
	for choice in choices:
		_button(bottom, str(choice["text"]), Callable(self, "_choose").bind(choice))
	var utility_row := HBoxContainer.new()
	utility_row.add_theme_constant_override("separation", 8)
	bottom.add_child(utility_row)
	_button(utility_row, "ТЕТРАДЬ", Callable(self, "_show_notebook"))
	_button(utility_row, "ГЛАВЫ", Callable(self, "_show_chapters"))


func _choose(choice: Dictionary) -> void:
	trust += int(choice.get("trust", 0))
	clues += int(choice.get("clues", 0))
	last_result = str(choice.get("result", "Твой выбор изменил ход истории."))
	beat_index += 1
	var beats: Array = CHAPTERS[current_chapter]["beats"]
	if beat_index >= beats.size():
		_complete_chapter()
	else:
		_show_story()
	_save()


func _complete_chapter() -> void:
	if not completed_chapters.has(current_chapter):
		completed_chapters.append(current_chapter)
	unlocked_chapter = mini(maxi(unlocked_chapter, current_chapter + 1), CHAPTERS.size() - 1)
	_save()
	var final_chapter := current_chapter == CHAPTERS.size() - 1
	var page := _page("ГЛАВА ЗАВЕРШЕНА", "Последняя страница" if final_chapter else "История продолжается")
	var chapter: Dictionary = CHAPTERS[current_chapter]
	_label(page, str(chapter["summary"]), 17, MUTED)
	var card := _card(page)
	_label(card, "ТВОЙ АРХИВ", 11, GOLD)
	_label(card, "Найдено подсказок: %d" % clues, 15, INK)
	_label(card, "Доверие союзников: %d" % trust, 15, INK)
	if final_chapter:
		_label(page, last_result, 18, INK)
		_label(page, "Ты завершил BLACK INK. Но в архиве всегда найдётся ещё одна история.", 14, MUTED)
		_button(page, "ПЕРЕИГРАТЬ СНАЧАЛА", Callable(self, "_new_story"))
	else:
		_label(page, "Следующая глава уже открыта.", 15, GOLD)
		_button(page, "СЛЕДУЮЩАЯ ГЛАВА", Callable(self, "_start_chapter").bind(current_chapter + 1))
	_button(page, "К СПИСКУ ГЛАВ", Callable(self, "_show_chapters"))
	_button(page, "ГЛАВНОЕ МЕНЮ", Callable(self, "_show_title"))


func _show_notebook() -> void:
	_clear_layer()
	_add_3d_view()

	var heading := Label.new()
	heading.text = "BLACK INK  •  ЛИЧНАЯ ТЕТРАДЬ"
	heading.position = Vector2(24, 28)
	heading.size = Vector2(672, 34)
	heading.add_theme_font_size_override("font_size", 15)
	heading.add_theme_color_override("font_color", GOLD)
	layer.add_child(heading)

	var instruction := Label.new()
	instruction.text = "ВПИШИ ИМЯ ВЫМЫШЛЕННОГО ПЕРСОНАЖА"
	instruction.position = Vector2(392, 290)
	instruction.size = Vector2(496, 42)
	instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instruction.add_theme_font_size_override("font_size", 14)
	instruction.add_theme_color_override("font_color", Color("#5b4032"))
	instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layer.add_child(instruction)

	var name_input := LineEdit.new()
	name_input.placeholder_text = "Имя героя..."
	name_input.text = written_name
	name_input.max_length = 24
	name_input.clear_button_enabled = true
	name_input.position = Vector2(415, 345)
	name_input.size = Vector2(450, 58)
	name_input.add_theme_font_size_override("font_size", 20)
	name_input.add_theme_color_override("font_color", Color("#30211b"))
	name_input.add_theme_color_override("font_placeholder_color", Color("#927b63"))
	var paper_style := StyleBoxFlat.new()
	paper_style.bg_color = Color("#e8d9ba", 0.94)
	paper_style.border_color = Color("#9b8060")
	paper_style.set_border_width_all(1)
	paper_style.set_corner_radius_all(3)
	paper_style.content_margin_left = 12
	paper_style.content_margin_right = 12
	name_input.add_theme_stylebox_override("normal", paper_style)
	name_input.add_theme_stylebox_override("focus", paper_style)
	layer.add_child(name_input)

	if not notebook_message.is_empty():
		var note := Label.new()
		note.text = notebook_message
		note.position = Vector2(385, 425)
		note.size = Vector2(510, 100)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.add_theme_font_size_override("font_size", 14)
		note.add_theme_color_override("font_color", Color("#573b30"))
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		layer.add_child(note)
	elif not written_name.is_empty():
		var note := Label.new()
		note.text = "ПОСЛЕДНЯЯ ЗАПИСЬ: " + written_name
		note.position = Vector2(390, 425)
		note.size = Vector2(500, 48)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.add_theme_font_size_override("font_size", 15)
		note.add_theme_color_override("font_color", Color("#573b30"))
		layer.add_child(note)

	var save_button := _button(layer, "НАПИСАТЬ ЧЕРНИЛАМИ", Callable(self, "_record_name").bind(name_input))
	save_button.position = Vector2(370, 535)
	save_button.size = Vector2(540, 58)
	var back_button := _button(layer, "ВЕРНУТЬСЯ К ИСТОРИИ", Callable(self, "_show_story"))
	back_button.position = Vector2(370, 610)
	back_button.size = Vector2(540, 58)


func _record_name(input: LineEdit) -> void:
	var clean_name := input.text.strip_edges()
	if clean_name.is_empty():
		notebook_message = "Сначала впиши имя вымышленного персонажа."
	elif clean_name.length() < 2:
		notebook_message = "Имя должно содержать хотя бы две буквы."
	else:
		written_name = clean_name.substr(0, 24)
		notebook_message = "Чернила впитали запись «%s». На полях появилась новая заметка: «У каждой истории есть голос»." % written_name
		_save()
	_show_notebook()


func _load_save() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	unlocked_chapter = int(config.get_value("progress", "unlocked_chapter", 0))
	completed_chapters = config.get_value("progress", "completed_chapters", [])
	trust = int(config.get_value("progress", "trust", 0))
	clues = int(config.get_value("progress", "clues", 0))
	written_name = str(config.get_value("notebook", "written_name", ""))


func _save() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "unlocked_chapter", unlocked_chapter)
	config.set_value("progress", "completed_chapters", completed_chapters)
	config.set_value("progress", "trust", trust)
	config.set_value("progress", "clues", clues)
	config.set_value("notebook", "written_name", written_name)
	config.save(SAVE_PATH)
