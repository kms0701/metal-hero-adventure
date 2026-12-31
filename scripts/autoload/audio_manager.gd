extends Node

var _bgm_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}
var _current_bgm: String = ""
var muted: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -8.0
	add_child(_bgm_player)
	_bgm_player.finished.connect(_on_bgm_finished)

	for i in range(10):
		var p := AudioStreamPlayer.new()
		p.volume_db = -4.0
		add_child(p)
		_sfx_players.append(p)


func _load_stream(sound_name: String) -> AudioStream:
	if _cache.has(sound_name):
		return _cache[sound_name]
	var path := "res://assets/audio/%s.wav" % sound_name
	if ResourceLoader.exists(path):
		var stream := load(path) as AudioStream
		_cache[sound_name] = stream
		return stream
	return null


func play_sfx(sound_name: String, pitch_jitter: float = 0.06) -> void:
	if muted:
		return
	var stream := _load_stream(sound_name)
	if stream == null:
		return
	for p in _sfx_players:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
			p.play()
			return
	_sfx_players[0].stream = stream
	_sfx_players[0].pitch_scale = 1.0
	_sfx_players[0].play()


func play_bgm(bgm_name: String) -> void:
	if _current_bgm == bgm_name and _bgm_player.playing:
		return
	_current_bgm = bgm_name
	if muted:
		return
	var stream := _load_stream(bgm_name)
	if stream == null:
		return
	_bgm_player.stream = stream
	_bgm_player.play()


func stop_bgm() -> void:
	_current_bgm = ""
	_bgm_player.stop()


func _on_bgm_finished() -> void:
	if _current_bgm != "" and not muted:
		_bgm_player.play()


func _exit_tree() -> void:
	_cache.clear()

