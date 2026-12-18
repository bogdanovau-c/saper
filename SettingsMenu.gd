extends Control

func _ready() -> void:
 AudioManager.play_menu_music()
 _build_ui()

func _build_ui() -> void:
 var bg := TextureRect.new()
 bg.texture = load("res://assets/background.jpg")
 bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 bg.set_anchors_preset(Control.PRESET_FULL_RECT)
# добавляем фон в сцену
 add_child(bg)

 var dim := ColorRect.new()
 dim.color = Color(0, 0, 0, 0.5)
 dim.set_anchors_preset(Control.PRESET_FULL_RECT)
 add_child(dim)

 var title := Label.new()
 title.text = "НАСТРОЙКИ"
 title.add_theme_font_size_override("font_size", 64)
 title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# вверху на всю ширину
 title.set_anchors_preset(Control.PRESET_TOP_WIDE)
 title.offset_top = 80
 add_child(title)

# контейнер на весь экран
 var vbox := VBoxContainer.new()
 vbox.alignment = BoxContainer.ALIGNMENT_CENTER
 vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
# отступ м/ду эл-тами контейнера
 vbox.add_theme_constant_override("separation", 30)
 add_child(vbox)

 # Кнопка Аудио
 var audio_btn := GameButton.new()
 audio_btn.label_text = "Аудио"
 audio_btn.style = GameButton.Style.BLUE
 audio_btn.custom_minimum_size = Vector2(360, 68)
 audio_btn.size = Vector2(360, 68)
 audio_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
#переход в AudioMenu
 audio_btn.pressed.connect(func(): Fader.change_scene("res://scenes/AudioMenu.tscn"))
 vbox.add_child(audio_btn)

 # Кнопка Назад
 var back_btn := GameButton.new()
 back_btn.label_text = "Назад"
 back_btn.style = GameButton.Style.RED
 back_btn.custom_minimum_size = Vector2(360, 68)
 back_btn.size = Vector2(360, 68)
 back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
 back_btn.pressed.connect(func(): Fader.change_scene("res://scenes/MainMenu.tscn"))
 vbox.add_child(back_btn)
