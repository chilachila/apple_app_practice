extends Node
## Global audio manager (autoload singleton).
## Handles SFX playback, music looping, and mute toggle.

var _sfx_players: Dictionary = {}  # sound_name -> AudioStreamPlayer
var _music_player: AudioStreamPlayer
var _mute: bool = false


func _ready() -> void:
	_load_audio_assets()
	_load_settings()


func _load_audio_assets() -> void:
	var sfx_files := {
		"block_slide": "res://assets/audio/block_slide.ogg",
		"block_invalid": "res://assets/audio/block_invalid.ogg",
		"level_complete": "res://assets/audio/level_complete.ogg",
		"button_tap": "res://assets/audio/button_tap.ogg",
	}

	for sound_name in sfx_files:
		var path: String = sfx_files[sound_name]
		if not FileAccess.file_exists(path):
			push_warning("Audio file not found: %s" % path)
			continue

		var stream = load(path)
		if stream == null:
			push_warning("Failed to load audio stream: %s" % path)
			continue

		var player := AudioStreamPlayer.new()
		player.stream = stream
		player.bus = "Master"
		add_child(player)
		_sfx_players[sound_name] = player


func _load_settings() -> void:
	var config := ConfigFile.new()
	var err := config.load("user://settings.cfg")
	if err == OK:
		_mute = config.get_value("audio", "mute", false)


func play_sfx(sound_name: String) -> void:
	print("AudioManager: play_sfx called for '", sound_name, "', mute=", _mute)
	if _mute:
		return

	if not _sfx_players.has(sound_name):
		push_warning("Sound not loaded: %s" % sound_name)
		return

	var player: AudioStreamPlayer = _sfx_players[sound_name]
	print("AudioManager: Playing sound '", sound_name, "', player=", player, ", stream=", player.stream)
	if player.playing:
		player.stop()
	player.play()


func set_mute(muted: bool) -> void:
	_mute = muted
	_save_settings()


func is_muted() -> bool:
	return _mute


func _save_settings() -> void:
	var config := ConfigFile.new()
	var err := config.load("user://settings.cfg")
	# Don't check err - OK if file doesn't exist yet
	config.set_value("audio", "mute", _mute)
	err = config.save("user://settings.cfg")
	if err != OK:
		push_error("Failed to save audio settings: %d" % err)
