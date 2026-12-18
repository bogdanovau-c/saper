extends Node
#базовый узел в памяти

#фоновая музыка, короткие звуки, громкость в децибелах
var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var volume_db: float = 0.0  # -30..0

#предзагрузка звуков
const MENU_MUSIC: AudioStream = preload("res://assets/menu.mp3")
const PLAY_MUSIC: AudioStream = preload("res://assets/play.mp3")
const BUTTON_SFX: AudioStream = preload("res://assets/button.mp3")
const MINA_SFX: AudioStream = preload("res://assets/mina.mp3")

#при запуске
func _ready() -> void:
#плееры в памяти
 music_player = AudioStreamPlayer.new()
 sfx_player = AudioStreamPlayer.new()
#добавляем плееры в сцену
 add_child(music_player)
 add_child(sfx_player)
#звуки идут в общий канал который можно регулировать (+-громкость)
 music_player.bus = "Master"
 sfx_player.bus = "Master"

#для вкл музыки меню
func play_menu_music() -> void:
#если играет то ничего иначе вкл
 if music_player.stream == MENU_MUSIC and music_player.playing:
  return
 music_player.stream = MENU_MUSIC
 music_player.play()

#смена на музыку игры
func play_game_music() -> void:
 if music_player.stream == PLAY_MUSIC and music_player.playing:
  return
 music_player.stream = PLAY_MUSIC
 music_player.play()

#остановка при окончании игры
func stop_music() -> void:
 music_player.stop()

#звук нажатия кнопки
func play_button() -> void:
#звук в плеер эффектов, включаем его
 sfx_player.stream = BUTTON_SFX
 sfx_player.play()

#то же самое для звука мины
func play_mina() -> void:
 sfx_player.stream = MINA_SFX
 sfx_player.play()

#ф-я для изм громкости,на вход текущая позиция ползунка громкости
func set_volume(value: float) -> void:
 # value: 0.0 .. 1.0
#чтобы не было ошибки при 0.0, макс м/д 0 и 0,0001 выберет второе, перевод линейных зн-ий в децибелы
 volume_db = linear_to_db(max(value, 0.0001))
#глоб аудиосервер, применяем новую громкость ко всему звуку игры
 AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), volume_db)

#ф-я чтобы узнать текущую громкость,переводит децибелы в шкалу от 0 до 1
func get_volume() -> float:
 return db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")))
