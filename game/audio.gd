extends Node
## Trilha e efeitos originais, com preferência local de áudio.
const MUSIC = preload("res://assets/audio/vale.ogg")
const C = preload("res://game/content.gd")
var muted := false
var _music: AudioStreamPlayer
var _sfx: AudioStreamPlayer
var _sounds: Dictionary = {}
var _last_log: Dictionary = {}
var _last_attack := 0.0
var _last_skill := 0.0
var _last_advanced := 0.0
var _last_rune := 0.0

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load("user://brumavale-options.cfg")==OK:
		muted = bool(config.get_value("audio","muted",false))
	_music = AudioStreamPlayer.new()
	var track: AudioStreamOggVorbis = MUSIC.duplicate()
	track.loop = true
	_music.stream = track
	_music.volume_db = -15.0
	add_child(_music)
	_sfx = AudioStreamPlayer.new()
	_sfx.volume_db = -18.0
	add_child(_sfx)
	_sounds.attack = _tone(0.13,290,70,true)
	_sounds.skill = _tone(0.32,310,720,false)
	_sounds.rune = _tone(0.4,790,280,false)
	_sounds.reward = _tone(0.38,600,1100,false)
	_sounds.loot = _tone(0.18,900,625,false)

func toggle() -> void:
	muted = not muted
	if muted:
		_music.stop()
		_sfx.stop()
	var config := ConfigFile.new()
	config.set_value("audio","muted",muted)
	config.save("user://brumavale-options.cfg")

func tick(state: Dictionary) -> void:
	if muted: return
	var weather: String = C.MAPS.get(state.get("mapId","village"),{}).get("weather","clear")
	_music.pitch_scale = 0.83 if weather in ["cave","storm","ash"] else 1.0
	if not _music.playing: _music.play()
	var cds: Dictionary = state.get("cooldowns",{})
	var attack: float = float(cds.get("attack",0))
	var skill: float = float(cds.get("skill",0))
	var advanced: float = float(cds.get("advanced",0))
	var rune: float = float(cds.get("rune",0))
	if rune > _last_rune+0.1:
		_play("rune")
	elif skill > _last_skill+0.1 or advanced > _last_advanced+0.1:
		_play("skill")
	elif attack > _last_attack+0.1:
		_play("attack")
	_last_attack = attack
	_last_skill = skill
	_last_advanced = advanced
	_last_rune = rune
	var log: Array = state.get("log",[])
	if not log.is_empty() and log[0] != _last_log:
		_last_log = log[0].duplicate()
		if log[0].kind in ["reward","loot","quest"]:
			_play("loot" if log[0].kind=="loot" else "reward")

func _play(id: String) -> void:
	if muted: return
	_sfx.stream = _sounds[id]
	_sfx.play()

func _tone(duration: float,start: float,finish: float,noise: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var samples := PackedByteArray()
	var count: int = roundi(duration*stream.mix_rate)
	samples.resize(count*2)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for i in count:
		var t: float = float(i)/count
		phase += TAU*lerpf(start,finish,t)/stream.mix_rate
		var signal_value: float = sin(phase)*0.5+sin(phase*2)*0.13
		if noise: signal_value += rng.randf_range(-0.32,0.32)
		var env: float = minf(t*25.0,1.0)*pow(1.0-t,1.6)
		samples.encode_s16(i*2,int(clampf(signal_value*env,-1,1)*28000.0))
	stream.data = samples
	return stream
