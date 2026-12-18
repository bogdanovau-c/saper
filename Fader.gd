extends CanvasLayer
#поверх остального слой
#переменная для "занавеса"
var rect: ColorRect

#ф-я при запуске 1 раз
func _ready() -> void:
#приоритет слоя, создание прямоуг, цвет ч,на весь экран
 layer = 100
 rect = ColorRect.new()
 rect.color = Color(0, 0, 0, 0)
 rect.set_anchors_preset(Control.PRESET_FULL_RECT)
#пока занавес невидим пропускай клики
 rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
#в сцену
 add_child(rect)

#затмение
func fade_out(duration: float = 0.4) -> void:
#блокировка мыши
 rect.mouse_filter = Control.MOUSE_FILTER_STOP
#анимация, плавно
 var t := create_tween()
#прямоуг,цыет его,плавно изменить до, за * сек
 t.tween_property(rect, "color:a", 1.0, duration)
#пауза кода во время выполнения анимации
 await t.finished

#ф-я появления
func fade_in(duration: float = 0.4) -> void:
#блок мыши,новый аниматор,плавная смена,блок кода
 rect.mouse_filter = Control.MOUSE_FILTER_STOP
 var t := create_tween()
 t.tween_property(rect, "color:a", 0.0, duration)
 await t.finished
#откл блокировку мыши
 rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

#ф-я для перехода в другую сцену
func change_scene(path: String) -> void:
#экран темнеет, новая сцена по указанному пути, ждем пока экран станет прозрачным
 await fade_out()
 get_tree().change_scene_to_file(path)
 await get_tree().process_frame
 await fade_in()
