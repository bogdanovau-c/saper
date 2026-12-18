extends Control

#при загрузке сцены/вкл музыку меню/сборка интерфейса
func _ready() -> void:
 AudioManager.play_menu_music()
 _build_ui()

func _build_ui() -> void:
 # 1. Фон
 var bg := TextureRect.new()
 bg.texture = load("res://assets/background.jpg")
 bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
#растягиваем на весь экран
 bg.set_anchors_preset(Control.PRESET_FULL_RECT)
 add_child(bg)

 # Затемнение
 var dim := ColorRect.new()
 dim.color = Color(0, 0, 0, 0.4)
 dim.set_anchors_preset(Control.PRESET_FULL_RECT)
 add_child(dim)

 # 2. Заголовок
 var title := Label.new()
 title.text = "ГРОМКОСТЬ"
 title.add_theme_font_size_override("font_size", 64)
 title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
#прикрепляем к верхнуму краю по центру
 title.set_anchors_preset(Control.PRESET_TOP_WIDE)
#отступ пкс от верха
 title.offset_top = 80
 add_child(title)

 # 3. Контейнер по центру экрана
 var center := CenterContainer.new()
 center.set_anchors_preset(Control.PRESET_FULL_RECT)
 add_child(center)

 # 4. Горизонтальный ряд
 var hbox := HBoxContainer.new()
#отступ м/д эл-тами
 hbox.add_theme_constant_override("separation", 30)
 hbox.alignment = BoxContainer.ALIGNMENT_CENTER
#внутрь центрирующего контейнера
 center.add_child(hbox)

 # 5. Кнопка МИНУС (красная)
 var minus := TextureButton.new()
 minus.texture_normal = load("res://assets/red_round.png")
#игнор оригин размера картинки
 minus.ignore_texture_size = true
#растягиваем сохраняя пропорции и центрирование
 minus.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
 minus.custom_minimum_size = Vector2(60, 60) # Жесткий размер
#кладём в ряд
 hbox.add_child(minus)

 # 6. Ползунок
 var slider := HSlider.new()
 slider.min_value = 0.0
 slider.max_value = 1.0
#шаг
 slider.step = 0.01
#устанавливаем текущую громкость
 slider.value = AudioManager.get_volume()
 slider.custom_minimum_size = Vector2(350, 40) # Жесткий размер ползунка
#в ряд
 hbox.add_child(slider)

 # 7. Кнопка ПЛЮС (синяя)
 var plus := TextureButton.new()
 plus.texture_normal = load("res://assets/blue_round.png")
 plus.ignore_texture_size = true
 plus.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
 plus.custom_minimum_size = Vector2(60, 60) # Жесткий размер
 hbox.add_child(plus)

 # 8. Кнопка Назад
 var back := GameButton.new()
 back.label_text = "Назад"
 back.style = GameButton.Style.RED
 back.custom_minimum_size = Vector2(360, 68)
 back.size = Vector2(360, 68)
#к центру ниж части экрана
 back.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
#отступы
 back.offset_top = -150
 back.offset_bottom = -82
 back.offset_left = -180
 back.offset_right = 180
#при нажатии переходим обратно в настройки с затуханием
 back.pressed.connect(func(): Fader.change_scene("res://scenes/SettingsMenu.tscn"))
#добавл кнопки на сцену
 add_child(back)

 # 9. ЛОГИКА КНОПОК И ПОЛЗУНКА
 minus.pressed.connect(func(): slider.value -= 0.1)
 plus.pressed.connect(func(): slider.value += 0.1)
#когда ползунок двигается  - вызывается сигнал передавая новое зн-ие
 slider.value_changed.connect(func(val): AudioManager.set_volume(val))
