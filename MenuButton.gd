#кнопка умеет отображать картинки, имя
extends TextureButton
class_name GameButton

#список констант стиля
enum Style { BLUE, RED }
#создаём переменную но её можно менять в инспекторе и задаём стиль по умолч b
@export var style: Style = Style.BLUE:
#сеттер - ф-я, срабатывает при изменении style
 set(v):
#смена стиля на заданный
  style = v
#перезагрузка картинки кнопки
  _apply()
#текст на кнопке
@export var label_text: String = "Button":
 set(v):
#меняем зн-ие
  label_text = v
#если кнопка на сцене то отображаем текст
  if is_inside_tree():
   _apply()

#внутр переменная для текста
var _label: Label

#ф-я встроенная, срабатывает когда кнопка на сцене
func _ready() -> void:
#применяем картинку и текст
 _apply()
#сигнал нажатия, наведение на кнопку, когда уйдет с кнопки
 pressed.connect(_on_pressed)
 mouse_entered.connect(_on_hover.bind(true))
 mouse_exited.connect(_on_hover.bind(false))

#
func _apply() -> void:
#нет ли текста?
 if _label == null:
#новый текстовый эл-т
  _label = Label.new()
#текст на всю кнопку, посередине, размер, цвет
  _label.set_anchors_preset(Control.PRESET_FULL_RECT)
  _label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  _label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
  _label.add_theme_font_size_override("font_size", 28)
  _label.add_theme_color_override("font_color", Color.WHITE)
#добавляем текст внутрь кнопки
  add_child(_label)
#записываем в текст то что передали ф-ей
 _label.text = label_text
 
 # Загрузка картинок кнопок
 texture_normal = load("res://assets/blue_button.png") if style == Style.BLUE else load("res://assets/red_button.png")
 ignore_texture_size = true
#картинка под размер кнопки
 stretch_mode = TextureButton.STRETCH_SCALE

#ф-я срабатывающая при наведении мыши
func _on_hover(hovered: bool) -> void:
#кнопка светлее при наведении
 modulate = Color(1.15, 1.15, 1.15) if hovered else Color.WHITE

func _on_pressed() -> void:
 if AudioManager:
#звук нажатия
  AudioManager.play_button()
