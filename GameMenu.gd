extends Control

#стартовая ф-я, включаем музыку, рисуем меню
func _ready() -> void:
 AudioManager.play_menu_music()
 _build_ui()
#плавное появление экрана
 await Fader.fade_in()

func _build_ui() -> void:
 # 1. ФОН (на весь экран)
 var bg := TextureRect.new()
 bg.texture = load("res://assets/background.jpg")
 bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 bg.set_anchors_preset(Control.PRESET_FULL_RECT)
 add_child(bg)

 # Затемнение фона
 var dim := ColorRect.new()
 dim.color = Color(0, 0, 0, 0.4)
 dim.set_anchors_preset(Control.PRESET_FULL_RECT)
 add_child(dim)

 # 2. КОНТЕЙНЕР НА ВЕСЬ ЭКРАН (чтобы центрировать всё внутри)
 var main_vbox := VBoxContainer.new()
 main_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
 main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER # Центрируем по вертикали
#отступ м/д эл-тами
 main_vbox.add_theme_constant_override("separation", 40)
 add_child(main_vbox)

 # 3. ЗАГОЛОВОК (теперь он внутри контейнера)
 var title := Label.new()
 title.text = "САПЁР"
 title.add_theme_font_size_override("font_size", 80)
 title.add_theme_color_override("font_color", Color(1, 1, 1))
 title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER # Центрируем по горизонтали
 title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 main_vbox.add_child(title)

 # 4. СПИСОК КНОПОК, контейнер
 var btn_vbox := VBoxContainer.new()
#отступ м/д кнопками
 btn_vbox.add_theme_constant_override("separation", 20)
 btn_vbox.alignment = BoxContainer.ALIGNMENT_CENTER # Центрируем кнопки внутри
 btn_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 main_vbox.add_child(btn_vbox)

 # 5. САМИ КНОПКИ
#контейнер/текст/цвет/ф-ю на нажатие
 _add_button(btn_vbox, "Новая игра", GameButton.Style.BLUE, _on_new_game)
 _add_button(btn_vbox, "Настройки", GameButton.Style.BLUE, _on_settings)
 _add_button(btn_vbox, "Правила", GameButton.Style.BLUE, _on_rules)
 _add_button(btn_vbox, "Выйти", GameButton.Style.RED, _on_exit)

#создание кнопок
func _add_button(parent: Node, text: String, style: GameButton.Style, cb: Callable) -> void:
 #сама кнопка
 var b := GameButton.new()
 b.label_text = text
 b.style = style
 b.custom_minimum_size = Vector2(300, 60) # Задаем размер 300x60
 b.size = Vector2(300, 60)                # Жестко фиксируем размер
 b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER # Запрещаем растягиваться
#сигнал нажатия привязываем к переданной ф-ии
 b.pressed.connect(cb)
#добавляем в контейнер
 parent.add_child(b)

#новая игра
func _on_new_game() -> void:
#всплывающее окно
 var dialog := AcceptDialog.new()
 dialog.title = "Размер поля"
# Даем окну больше места, чтобы всё поместилось
 dialog.min_size = Vector2(450, 140)
 dialog.unresizable = true # нельзя менять размер мышкой
 # Контейнер для аккуратной расстановки
 var vbox := VBoxContainer.new()
 vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
#отступы
 vbox.offset_left = 25
 vbox.offset_right = -25
 vbox.offset_top = 20
 vbox.offset_bottom = -70
#расст м/д эл-тами контейнера
 vbox.add_theme_constant_override("separation", 15)
 dialog.add_child(vbox)

 # Текст подсказки
 var label := Label.new()
 label.text = "Выберите сложность (сторона N от 9 до 16):"
 label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 vbox.add_child(label)
#выпадающий список
 var opt := OptionButton.new()
 opt.custom_minimum_size = Vector2(0, 40) # высота 40, ширина растянется
 for i in range(9, 17):
#что отобразится
  opt.add_item("%dx%d" % [i, i], i)
#выбор пункта по умолчанию (певого в списке)
 opt.selected = 0
 vbox.add_child(opt)
 add_child(dialog)

#при ОК индекс выбранного пункта, возвращать его зн-ие
 dialog.confirmed.connect(func():
  var n: int = int(opt.get_item_id(opt.selected))
  Engine.set_meta("grid_size", n)
  Fader.change_scene("res://scenes/Game.tscn")
 )
 dialog.popup_centered()

#настройки - другой файл
func _on_settings() -> void:
 Fader.change_scene("res://scenes/SettingsMenu.tscn")

#правила - другой файл
func _on_rules() -> void:
 Fader.change_scene("res://scenes/RulesMenu.tscn")

#выйти - стоп музыка, остановка игры
func _on_exit() -> void:
 AudioManager.stop_music()
 get_tree().quit()
