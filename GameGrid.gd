extends Control
class_name GameGrid

#выйграл,проиграл,поле изменилось
signal game_won
signal game_lost
signal board_changed

#размер 1ой клетки,плотность мин относительно поля
const CELL := 40
const MINE_DENSITY := 0.15

#размер, мины,флажки,массив с кнопками,игра окончена,первый клик,сколько открыто,сколько безопасных клеток
var grid_size: int = 9
var mines_total: int = 0
var flags_total: int = 0
var cells: Array = []          
var game_over: bool = false
var first_click: bool = true
var opened_count: int = 0
var safe_total: int = 0

#запуск
func start(new_size: int) -> void:
#огр размера поля
 grid_size = clamp(new_size, 9, 16)
#если поле пересоздаётся - новые кнопки
 for c in get_children():
  c.queue_free()
#сброс переменных
 cells.clear()
 game_over = false
 first_click = true
 opened_count = 0
#вычисляет кол-во мин до ближайшего целого
 mines_total = int(round(grid_size * grid_size * MINE_DENSITY))
#кол-во безопасных клеток
 safe_total = grid_size * grid_size - mines_total
 flags_total = 0
#размер поля в пикселях
 custom_minimum_size = Vector2(grid_size * CELL, grid_size * CELL)
 
#невидимая сетка, кол-во колонок, отступы м/д кнопками
 var grid := GridContainer.new()
 grid.columns = grid_size
 grid.add_theme_constant_override("h_separation", 2)
 grid.add_theme_constant_override("v_separation", 2)
#добавляем на сцену
 add_child(grid)

 for y in grid_size:
#пустой список,столбцы
  var row := []
  for x in grid_size:
   var b := GridButton.new()
#передаём координаты
   b.setup(x, y)
#если кнопка будет открыта, то ф-я
   b.cell_opened.connect(_on_cell_opened)
   b.cell_flagged.connect(_on_cell_flagged)
#кнопка на экран
   grid.add_child(b)
#добавляем в конец списка b
   row.append(b)
#добавляем список в главный массив,
  cells.append(row)
#поле готово
 board_changed.emit()

func _on_cell_opened(x: int, y: int) -> void:
 if game_over:
  return
 var b: GridButton = cells[y][x]
 if b.is_flagged or b.is_opened:
  return
  
 if first_click:
  first_click = false
#расставляем мины избегая первую клетку
  _place_mines(x, y)
  for cy in grid_size:
   for cx in grid_size:
#считаем цифры вокруг каждой клетки
    cells[cy][cx].adjacent = _count_adjacent_mines(cx, cy)
    
    #взрыв если мина
 if b.is_mine:
  _explode(b)
  return
  
#открываем пустую
 _flood_fill(x, y)
 board_changed.emit()
 
# Проверка победы: считаем безопасные клетки
 if not game_over:
  var unopened_safe_cells = 0
  for cy in grid_size:
   for cx in grid_size:
    var cell: GridButton = cells[cy][cx]
    if not cell.is_mine and not cell.is_opened:
     unopened_safe_cells += 1
  
  # Если все безопасные клетки открыты - победа!
  if unopened_safe_cells == 0:
   game_over = true
   game_won.emit()

#расставляем мины
func _place_mines(first_x: int, first_y: int) -> void:
 var forbidden := {}
#-1/0/1
 for dy in range(-1, 2):
  for dx in range(-1, 2):
#массив запретных клеток для мин квадратом 3*3 чтобы в нажатой клетке не было цифры на первом клике
   forbidden[Vector2i(first_x + dx, first_y + dy)] = true
#сколько поставили, сколько попыток
 var placed := 0
 var attempts := 0
# пока не все мины поставлены и не более 5000 попыток чтобы не зависнуть
 while placed < mines_total and attempts < 5000:
#опытка+1
  attempts += 1
#рандом координаты
  var x := randi() % grid_size
  var y := randi() % grid_size
  var b: GridButton = cells[y][x]
#если мина или запретная кнопка 
  if b.is_mine or forbidden.has(Vector2i(x, y)):
   continue
#ставим мину, ув счётчик
  b.is_mine = true
  placed += 1

#считаем мины вокруг клетки
func _count_adjacent_mines(x: int, y: int) -> int:
 var n := 0
 for dy in range(-1, 2):
  for dx in range(-1, 2):
   if dx == 0 and dy == 0:
    continue
   var nx := x + dx
   var ny := y + dy
#если не сама клетка и не выходит за пределы поля
   if nx >= 0 and nx < grid_size and ny >= 0 and ny < grid_size:
    if cells[ny][nx].is_mine:
     n += 1
 return n

#открывает пустую область
func _flood_fill(sx: int, sy: int) -> void:
#стек с начальной сеткой
 var stack := [Vector2i(sx, sy)]
#пока в стеке есть клетки
 while stack.size() > 0:
#берем последнюю клетку из стека, в кнопку
  var p: Vector2i = stack.pop_back()
  var b: GridButton = cells[p.y][p.x]
  if b.is_opened or b.is_flagged:
   continue
  b.open_cell()
  opened_count += 1
#если рядом с клеткой нет мин
  if b.adjacent == 0:
   for dy in range(-1, 2):
    for dx in range(-1, 2):
     if dx == 0 and dy == 0:
      continue
     var nx := p.x + dx
     var ny := p.y + dy
     if nx >= 0 and nx < grid_size and ny >= 0 and ny < grid_size:
    #если не открыта и нет мин
      if not cells[ny][nx].is_opened and not cells[ny][nx].is_mine:
    #создание обьекта-координата с 2мя числами соседней клетки,добавить в конец списка
       stack.append(Vector2i(nx, ny))

#звук взрыва при мине
func _explode(hit: GridButton) -> void:
 game_over = true
 AudioManager.play_mina()
#по всем клеткам
 for y in grid_size:
  for x in grid_size:
   var b: GridButton = cells[y][x]
   if b.is_mine:
    b.open_cell()
    #если флаг и нет мины
   elif b.is_flagged and not b.is_opened:
    b.text = "❌"
    #игра проиграна
 game_lost.emit()

#клик правой кнопкой
func _on_cell_flagged(x: int, y: int) -> void:
 if game_over:
  return
 var b: GridButton = cells[y][x]
 if b.is_opened:
  return
 b.flag_cell()
#обновление счетчика/ поставили - убрали
 flags_total += 1 if b.is_flagged else -1
 board_changed.emit()
