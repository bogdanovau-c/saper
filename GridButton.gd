extends Button
class_name GridButton

signal cell_opened(x: int, y: int)
signal cell_flagged(x: int, y: int)

var grid_x: int = 0
var grid_y: int = 0
var is_mine: bool = false
var is_opened: bool = false
var is_flagged: bool = false
var adjacent: int = 0

func setup(x: int, y: int) -> void:
 grid_x = x
 grid_y = y
 custom_minimum_size = Vector2(40, 40)
 #чтобы не ходить по кнопкам клавой
 focus_mode = Control.FOCUS_NONE
#Закрытая кнопка
 _style_closed()

#Стиль закрытой кнопки
func _style_closed() -> void:
#коробка стиля
 var sb := StyleBoxFlat.new()
#фон граница когда применяем
 sb.bg_color = Color(0.75, 0.75, 0.75)
 sb.border_color = Color(0.55, 0.55, 0.55)
 sb.set_border_width_all(2)
 add_theme_stylebox_override("normal", sb)
 add_theme_stylebox_override("hover", sb)
 add_theme_stylebox_override("pressed", sb)
 add_theme_stylebox_override("disabled", sb)
 text = ""
#убираем затемнение кнопки
 self_modulate = Color.WHITE

#стиль открытой кнопки
func _style_opened() -> void:
 var sb := StyleBoxFlat.new()
 sb.bg_color = Color(0.88, 0.88, 0.88)
 sb.border_color = Color(0.7, 0.7, 0.7)
 sb.set_border_width_all(1)
 add_theme_stylebox_override("normal", sb)
 add_theme_stylebox_override("hover", sb)
 add_theme_stylebox_override("pressed", sb)
 add_theme_stylebox_override("disabled", sb)
#выключаем кнопку, чтобы не тыкалась
 disabled = true

func open_cell() -> void:
 if is_opened or is_flagged:
  return
 is_opened = true
 _style_opened()
 
 if is_mine:
  text = "💣"
  return
  
 # Очищаем текст. Если рядом есть мины, пишем число.
 text = ""
 add_theme_font_size_override("font_size", 24)
 
# ЖЕСТКО ЗАДАЕМ ШРИФТ И ЦВЕТ
 add_theme_font_size_override("font_size", 24)
 
 # Делаем обводку (чтобы цифры были видны на любом фоне)
 add_theme_color_override("font_outline_color", Color.BLACK)
 add_theme_constant_override("outline_size", 2)
 

 # Красим сами цифры
 if adjacent == 1:
  add_theme_color_override("font_disabled_color", Color.SKY_BLUE) # Зеленый
 elif adjacent == 2:
  add_theme_color_override("font_disabled_color", Color.GREEN) # Зеленый
 elif adjacent == 3:
  add_theme_color_override("font_disabled_color", Color.RED) # Красный
 else:
  add_theme_color_override("font_disabled_color", Color.BLACK) # Черный для 4+

 if adjacent > 0:
  text = str(adjacent)
  

func flag_cell() -> void:
 if is_opened:
  return
#меняем наличие флажка
 is_flagged = not is_flagged
 text = "🚩" if is_flagged else ""

#изменение кнопки после нажатия
func _pressed() -> void:
 if is_opened:
  return
 cell_opened.emit(grid_x, grid_y)

#ф-я обработки кликов
func _gui_input(event: InputEvent) -> void:
#правая кнопка мыши?
 if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
  if not is_opened:
   cell_flagged.emit(grid_x, grid_y)
#больше не трогать клик
  accept_event()
