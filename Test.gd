extends GdUnitTestSuite

func test_mine_generation() -> void:
 # Тест 1: Правильно ли расставляются мины: новый экземпляр игрового поля, добавление в сцену и старт
 var grid = GameGrid.new()
 add_child(grid)
 grid.start(9)
 
 # Имитируем первый клик, чтобы мины сгенерировались
 grid._on_cell_opened(0, 0)
 
 var actual_mines = 0
 for y in grid.grid_size:
  for x in grid.grid_size:
   if grid.cells[y][x].is_mine:
    actual_mines += 1
    
 # Проверяем, что количество совпадает (12 для поля 9x9), удаляем тестовое поле
 assert_int(actual_mines).is_equal(grid.mines_total)
 grid.queue_free()

# Тест 2: Открывается ли пустая область
func test_flood_fill() -> void:
 var grid = GameGrid.new()
 add_child(grid)
 grid.start(9)
 
 grid.first_click = false
 grid._place_mines(8, 8) # расставляем мины кроме пр ниж угла
 
 # Открываем пустую клетку
 grid._on_cell_opened(0, 0)
 
 # Проверяем, что открылось много клеток (цепная реакция) (>1)
 assert_int(grid.opened_count).is_greater(1)
 grid.queue_free()

# Тест 2: Проверяем победу
func test_win_condition() -> void:
 var grid = GameGrid.new()
 add_child(grid)
 grid.start(9)
 grid.first_click = false
 grid._place_mines(0, 0) # Ставим мины, кроме лев верхн угла
 
 # Вручную открываем все клетки, где нет мин
 for cy in grid.grid_size:
  for cx in grid.grid_size:
   if not grid.cells[cy][cx].is_mine:
    grid.cells[cy][cx].open_cell()
    
 # Проверяем, что все безопасные клетки теперь открыты
 var all_open = true
 for cy in grid.grid_size:
  for cx in grid.grid_size:
   if not grid.cells[cy][cx].is_mine and not grid.cells[cy][cx].is_opened:
    all_open = false
    
 assert_bool(all_open).is_true()
 grid.queue_free()
