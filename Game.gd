extends Control

#переменная для хранения ссылки на игровое поле
var grid: GameGrid
#для текста мин 0/12
var mines_label: Label
#для текста время 10
var timer_label: Label
#сколько сек с нач партии
var elapsed: float = 0.0
#работает ли таймер? чтобы не тикал после окончания
var timer_running: bool = false
#размер поля с которого началась игра, для кнопки заново
var pending_size: int = 9

#при загрузке сцены игры
func _ready() -> void:
#вкл игровую музыку,строим интерфейс (панель сверху и поле в центре)
 AudioManager.play_game_music()
 _setup_ui()
#берем размер поля, если ничего нет - 9, новая игра с этим размером
 var n := int(Engine.get_meta("grid_size", 9))
 _start_new_game(n)

#встроенная ф-я на каждый кадр (1р в сек), delta - время с прошлого кадра
func _process(delta: float) -> void:
#таймер вкл,поле сущ-ет,игра не окончена - счетчик + прошедшее время
 if timer_running and grid != null and not grid.game_over:
  elapsed += delta
#обновляем текст на экране
  timer_label.text = "Время: %d" % int(elapsed)

func _setup_ui() -> void:
 # 1. Фоновая картинка (взрыв)
 var bg_img := TextureRect.new()
 bg_img.texture = load("res://assets/background1.jpg")
#игнор изнач размера/на весь фон с обрезкой/прикрепление к краям экрана/+ в сцену
 bg_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 bg_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 bg_img.set_anchors_preset(Control.PRESET_FULL_RECT)
 add_child(bg_img)

 # 2. Затемнение поверх картинки (чтобы поле было хорошо видно)
 var dim := ColorRect.new()
 dim.color = Color(0, 0, 0, 0.5) # Черный цвет с прозрачностью 50%
#к краям, в сцену
 dim.set_anchors_preset(Control.PRESET_FULL_RECT)
 add_child(dim)

#верхняя панель, позиция,размер,отступ м/д эл-тами
 var top := HBoxContainer.new()
 top.position = Vector2(20, 15)
 top.custom_minimum_size = Vector2(984, 50)
 top.add_theme_constant_override("separation", 30)
 add_child(top)

#счётчик мин, размер, цвет, в верх панель
 mines_label = Label.new()
 mines_label.add_theme_font_size_override("font_size", 24)
 mines_label.add_theme_color_override("font_color", Color.WHITE)
 top.add_child(mines_label)

#то же самое таймер
 timer_label = Label.new()
 timer_label.add_theme_font_size_override("font_size", 24)
 timer_label.add_theme_color_override("font_color", Color.WHITE)
 top.add_child(timer_label)

 var spacer := Control.new()
#на всё свободное место панели - самый правый угол для "выйти"
 spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 top.add_child(spacer)

 var exit_btn := GameButton.new()
 exit_btn.label_text = "Выйти"
 exit_btn.style = GameButton.Style.RED
#мин размер, размер, какую ф-ю вызывает, добавление в панель
 exit_btn.custom_minimum_size = Vector2(180, 50)
 exit_btn.size = Vector2(180, 50)
 exit_btn.pressed.connect(_on_exit)
 top.add_child(exit_btn)

#контейнер на весь экран, отступ сверху, добавл в сцену
 var center := CenterContainer.new()
 center.set_anchors_preset(Control.PRESET_FULL_RECT)
 center.offset_top = 80
 add_child(center)

#созд поле, в центр, подкл ф-ий (сигналов)
 grid = GameGrid.new()
 center.add_child(grid)
 grid.game_won.connect(_on_won)
 grid.game_lost.connect(_on_lost)
 grid.board_changed.connect(_update_counter)

#запуск партии
func _start_new_game(n: int) -> void:
#запоминаем размер/сброс таймера/вкл таймер/обнуляем надпись/команда создания поля
 pending_size = n
 elapsed = 0.0
 timer_running = true
 timer_label.text = "Время: 0"
 grid.start(n)
#обновляем счётчик мин
 _update_counter()

#обновляем счётчик мин
func _update_counter() -> void:
#подставляем текущее зн-ие флажков и общее кол-во мин
 mines_label.text = "Мины: %d / %d" % [grid.flags_total, grid.mines_total]

#при победе/выкл таймер/сообщение
func _on_won() -> void:
 timer_running = false
 _show_end_dialog("Победа!", "Вы открыли все безопасные клетки!", true)

#при взрыве/выкл таймера
func _on_lost() -> void:
 timer_running = false
#ждём 0,4 сек чтобы увидеть взрыв, услышать и сообщение "взрыв"
 await get_tree().create_timer(0.4).timeout
 _show_end_dialog("Взрыв!", "Вы наступили на мину.", false)

func _show_end_dialog(title: String, text: String, win: bool) -> void:
 # Создаем затемнение на весь экран
 var layer := CanvasLayer.new()
#приоритет,выше всего
 layer.layer = 50
 add_child(layer)
#сплошной прямоуг цветной
 var dim := ColorRect.new()
 dim.color = Color(0, 0, 0, 0.6)
#к краям экрана, добавл в layer
 dim.set_anchors_preset(Control.PRESET_FULL_RECT)
 layer.add_child(dim)

 # Создаем центрирующий контейнер на весь экран
 var center := CenterContainer.new()
 center.set_anchors_preset(Control.PRESET_FULL_RECT)
#в затемнение
 dim.add_child(center)

 # Панель с текстом
 var panel := PanelContainer.new()
#размер
 panel.custom_minimum_size = Vector2(500, 300)
 
 # Красивая темная панель
#стиль
 var style := StyleBoxFlat.new()
#темный цвет (.....,прозрачность)
 style.bg_color = Color(0.2, 0.2, 0.2, 0.95)
#закругление всех углов на 10 пкс/применяем стиль к панели
 style.corner_radius_top_left = 10
 style.corner_radius_top_right = 10
 style.corner_radius_bottom_left = 10
 style.corner_radius_bottom_right = 10
 panel.add_theme_stylebox_override("panel", style)
 #добавляем панель в центр
 center.add_child(panel)

#внутр контейнер/отступ м/д эл-тами/по центру добавл в панель
 var v := VBoxContainer.new()
 v.add_theme_constant_override("separation", 20)
 v.alignment = BoxContainer.ALIGNMENT_CENTER
 panel.add_child(v)

 # Заголовок ("Победа","Взрыв")
 var t := Label.new()
 t.text = title
#размер, цвет в зависимости от условий, по центру, добавл
 t.add_theme_font_size_override("font_size", 42)
 t.add_theme_color_override("font_color", Color(1, 0.4, 0.4) if not win else Color(0.4, 1, 0.4))
 t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 v.add_child(t)

 # Текст основной ("вы открыли все безопасные клетки")
 var d := Label.new()
 d.text = text
 d.add_theme_font_size_override("font_size", 20)
 d.add_theme_color_override("font_color", Color(1, 1, 1))
 d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 v.add_child(d)

 # Контейнер для кнопок/центр/отступ мд эл-тами
 var h := HBoxContainer.new()
 h.alignment = BoxContainer.ALIGNMENT_CENTER
 h.add_theme_constant_override("separation", 30)
 v.add_child(h)

 # Кнопка "Заново"
 var again := GameButton.new()
 again.label_text = "Заново"
 again.style = GameButton.Style.BLUE
#размер/удаляем окно и создаём новую игру с тем же размером n
 again.custom_minimum_size = Vector2(200, 60)
 again.size = Vector2(200, 60)
 again.pressed.connect(func(): layer.queue_free(); _start_new_game(pending_size))
 h.add_child(again)

 # Кнопка "В меню"
 var menu := GameButton.new()
 menu.label_text = "В меню"
 menu.style = GameButton.Style.RED
 menu.custom_minimum_size = Vector2(200, 60)
 menu.size = Vector2(200, 60)
#при нажатии удаляем окно и переходим плавно в meinmenu
 menu.pressed.connect(func(): 
  layer.queue_free() 
  Fader.change_scene("res://scenes/MainMenu.tscn")
 )
 h.add_child(menu)

#при выходе - стоп музыка,выход из игры
func _on_exit() -> void:
 AudioManager.stop_music()
 get_tree().quit()
