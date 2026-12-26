extends Node
## Reprodutor global: uma única trilha para todos os menus externos.
const MENU_TRACK = preload("res://assets/audio/menu_music_vale.ogg")
const FRONTEND_DIR := "res://scenes/menus/"
var music: AudioStreamPlayer
var click: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music = AudioStreamPlayer.new()
	music.name = "FrontendMusic"
	music.bus = &"Music"
	music.volume_db = -5.5
	# Loop nativo, sem reiniciar o player a cada troca de tela.
	var track := MENU_TRACK.duplicate() as AudioStreamOggVorbis
	track.loop = true
	track.loop_offset = 0.0
	music.stream = track
	add_child(music)
	click = AudioStreamPlayer.new()
	click.name = "MenuClick"
	click.bus = &"UI"
	click.stream = preload("res://assets/audio/click.wav")
	add_child(click)
	_sync_music()

func _is_frontend() -> bool:
	var scene := get_tree().current_scene
	if not is_instance_valid(scene):
		return false
	var path: String = scene.scene_file_path
	return path.begins_with(FRONTEND_DIR) and path.get_file() != "PauseMenu.tscn"

func _process(_delta: float) -> void:
	_sync_music()

func _sync_music() -> void:
	# change_scene_to_file remove a cena antiga antes de instalar a nova.
	# Nesse intervalo, conservar a posição e o estado do player global.
	if not is_instance_valid(get_tree().current_scene):
		return
	if _is_frontend():
		if not music.playing:
			music.play()
	elif music.playing:
		music.stop()

func play_click() -> void:
	click.play()
