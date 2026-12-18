extends Control

func _ready() -> void:
 AudioManager.play_menu_music()
#ф-я которая рисует интерфейс
 _build_ui()

func _build_ui() -> void:
 var bg := TextureRect.new()
 bg.texture = load("res://assets/background.jpg")
#сохранять пропорции, на всё пространство
 bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 bg.set_anchors_preset(Control.PRESET_FULL_RECT)
#добавляем фон в сцену
 add_child(bg)

#затемнение фона поверх фото
 var dim := ColorRect.new()
 dim.color = Color(0, 0, 0, 0.5)
 dim.set_anchors_preset(Control.PRESET_FULL_RECT)
 add_child(dim)

 var title := Label.new()
 title.text = "ПРАВИЛА"
 title.add_theme_font_size_override("font_size", 64)
#центр, на всю ширину,отступ
 title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 title.set_anchors_preset(Control.PRESET_TOP_WIDE)
 title.offset_top = 40
 add_child(title)

#прокручиваемый контейнейр (скролинг)
 var scroll := ScrollContainer.new()
#на весь экран, отступы
 scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
 scroll.offset_left = 120
 scroll.offset_right = -120
 scroll.offset_top = 150
 scroll.offset_bottom = -150
 add_child(scroll)

#текстовое поле с форматированием
 var text := RichTextLabel.new()
#для жирности, текст подстраивает высоту
 text.bbcode_enabled = true
 text.fit_content = true
#мин ширина
 text.custom_minimum_size = Vector2(784, 0)
 text.add_theme_font_size_override("normal_font_size", 22)
 text.add_theme_color_override("default_color", Color.WHITE)
 text.text = "[b]Цель игры[/b]
Открыть все клетки поля, не содержащие мин.

[b]Правила[/b]
• Клик левой кнопкой мыши по клетке — открыть её.
• Клик правой кнопкой — поставить/снять флажок.
• Если открыть клетку с миной — взрыв и поражение.
• Если открыть пустую клетку, автоматически открывается вся связанная с ней пустая область.
• В открытой клетке отображается число мин среди её соседей.
• Победа — когда открыты все безопасные клетки."
#добавление в скрол
 scroll.add_child(text)

 # Кнопка Назад
 var back := GameButton.new()
 back.label_text = "Назад"
 back.style = GameButton.Style.RED
 back.custom_minimum_size = Vector2(360, 68)
#внизу
 back.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
#отступы
 back.offset_top = -100
 back.offset_bottom = -32
 back.offset_left = -180
 back.offset_right = 180
#логика работы кнопки, вызов Fader и загрузка MainMenu
 back.pressed.connect(func(): Fader.change_scene("res://scenes/MainMenu.tscn"))
 add_child(back)
