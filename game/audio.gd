extends Node
## Trilha e efeitos originais, com preferência local de áudio.
const MUSIC = preload("res://assets/audio/vale.ogg")
const C = preload("res://game/content.gd")
var muted := false
var _music: AudioStreamPlayer
const Cal=preload("res://game/world_calendar.gd")
var _sfx: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _steps: AudioStreamPlayer
var _ambiences: Dictionary={}
var _tracks: Dictionary={}
var _last_tile: Vector2i=Vector2i(-1,-1)
var _last_map: String=""
var _next_music_retry := 0
var _next_ambience_retry := 0
var _safe_audio := OS.has_feature("android") or bool(ProjectSettings.get_setting("brumavale/safe_mode",false))
var session_silent:=false
var _backgrounded:=false
var _last_sfx_msec:=0
var _last_weather: String=""
var _music_key:=""
var _ambience_key:=""
var _combat_until:=0
var _next_regional_cue:=0
var _last_signature:=0.0
var _last_form: float=0.0
var _last_charge: float=0.0
var _last_guard: float=0.0
var _last_dodge:float=0.0
var _last_warning:String=""
var _last_counter:bool=false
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
	_ambience=AudioStreamPlayer.new()
	_ambience.volume_db=-24
	add_child(_ambience)
	_steps=AudioStreamPlayer.new()
	_steps.volume_db=-23
	add_child(_steps)
	for branch in ["sword","axe","greatsword","dagger","spear","bow","crossbow","staff"]:
		var f:float={"sword":290,"axe":130,"greatsword":180,"dagger":520,"spear":385,"bow":610,"crossbow":420,"staff":730}[branch]
		_sounds[branch]=_tone(.18 if branch!="greatsword" else .3,f,f*.26,true)
	for surface in ["stone","grass","sand","wood"]:
		var f:float={"stone":180,"grass":470,"sand":310,"wood":240}[surface]
		_sounds[surface]=_tone(.1,f,f*.55,true)
	_sounds.form=_tone(.65,190,980,false)
	_sounds.charge=_tone(.38,560,105,true)
	_sounds.guard=_tone(.15,800,190,true)
	_sounds.dodge=_tone(.22,440,140,true)
	_sounds.warning=_tone(.26,180,510,false)
	_sounds.counter=_tone(.22,440,980,false)
	# Tiny prebuilt cues share the single existing SFX player on Android.
	for element in ["fire","ice","lightning","light","earth","poison","shadow"]:
		var pair:Array={"fire":[160,90],"ice":[1200,380],"lightning":[1080,210],"light":[480,920],"earth":[100,64],"poison":[435,160],"shadow":[280,88]}[element]
		_sounds["magic:"+element]=_tone(.29,float(pair[0]),float(pair[1]),element in ["fire","lightning","earth","poison"])
	for family in ["forest","marsh","ruins","caverns","ice","coast","desert","volcano","void","safe"]:
		var pair:Array={"forest":[980,1350],"marsh":[185,110],"ruins":[510,185],"caverns":[830,310],"ice":[1450,610],"coast":[160,300],"desert":[260,160],"volcano":[88,62],"void":[345,140],"safe":[750,930]}[family]
		_sounds["region:"+family]=_tone(.43,float(pair[0]),float(pair[1]),family in ["coast","desert","volcano","marsh"])
	_sounds.signature=_tone(.33,440,890,false)

func toggle() -> void:
	if session_silent:
		session_silent=false
		muted=false
	else: muted = not muted
	if muted:
		_music.stop()
		_sfx.stop()
		_ambience.stop()
		_steps.stop()
	var config := ConfigFile.new()
	config.set_value("audio","muted",muted)
	config.save("user://brumavale-options.cfg")

func suspend_audio(suspended:bool)->void:
	_backgrounded=suspended
	# Pause existing playback rather than reopen a decoder or swap tracks.
	for player in [_music,_sfx,_ambience,_steps]:
		if is_instance_valid(player):
			player.stream_paused=suspended


func tick(state: Dictionary) -> void:
	if muted or session_silent or _backgrounded: return
	var map_id:String=str(state.get("mapId",""))
	var map:Dictionary=C.MAPS.get(map_id,{})
	var p:Dictionary=state.get("player",{})
	var weather:String=Cal.weather(map,p) if not map.is_empty() else "clear"
	var family:String=str(map.get("biome","safe"))
	var now := Time.get_ticks_msec()
	var combat:bool=float(state.get("cooldowns",{}).get("combat",0))>0 or state.get("targetId")!=null
	if combat:_combat_until=now+4500
	combat=not map_id.is_empty() and now<_combat_until
	var music_key:String=("combat:" if combat else "explore:")+family
	if not _safe_audio and music_key!=_music_key:
		_music.stop()
		_music.stream=MUSIC.duplicate() if family=="safe" and not combat else _region_music(music_key)
		if _music.stream is AudioStreamOggVorbis:_music.stream.loop=true
		_music.pitch_scale=1.0
		_next_music_retry=0
		_music_key=music_key
	elif _safe_audio:
		# Mobile deliberately keeps one decoder and no extra looping streams.
		# Mood changes through small, smooth pitch/volume changes.
		var tint:float={"ice":1.015,"forest":1.018,"marsh":.975,"volcano":.97,"void":.98,"coast":1.02}.get(family,1.0)
		_music.pitch_scale=lerpf(_music.pitch_scale,tint*(1.035 if combat else 1.0),.075)
	_music.volume_db=lerpf(_music.volume_db,-13.0 if combat else -16.0,.075)
	if not _music.playing and now>=_next_music_retry:
		_music.play()
		_next_music_retry=now+1500
	if not _safe_audio:
		var ambience_key:=family+":"+weather
		if ambience_key!=_ambience_key:
			_ambience.stop()
			_ambience.stream=_weather_sound(weather,family)
			_ambience_key=ambience_key
			_next_ambience_retry=0
		if not _ambience.playing and _ambience.stream!=null and now>=_next_ambience_retry:
			_ambience.play()
			_next_ambience_retry=now+1500
	var tile:=Vector2i(int(p.get("x",-1)),int(p.get("y",-1)))
	if not _safe_audio and tile!=_last_tile and map_id==_last_map and tile.x>=0 and tile.y>=0 and not map.is_empty() and tile.y<map.height and tile.x<map.width:
		var token:String=map.tiles[tile.y][tile.x]
		var surface:String="wood" if token in ["=","p"] else ("sand" if weather=="sand" else ("stone" if map.get("theme","")=="cave" or token=="." else "grass"))
		_steps.stream=_sounds[surface];_steps.play()
	_last_tile=tile;_last_map=map_id;_last_weather=weather
	var cds: Dictionary = state.get("cooldowns",{})
	var attack: float = float(cds.get("attack",0))
	var skill: float = float(cds.get("skill",0))
	var advanced: float = float(cds.get("advanced",0))
	var rune: float = float(cds.get("rune",0))
	var form:float=float(cds.get("form",0))
	var charge:float=float(cds.get("chargeReady",0))
	var guard:float=float(cds.get("manualGuard",0))
	var signature:float=float(cds.get("weaponTrait",0))
	var dodge:float=float(cds.get("dodge",0))
	var warning:String=""
	var counter:bool=false
	for foe in state.get("enemies",[]):
		if not foe.get("alive",false):continue
		if float(foe.get("warning",0))>0 and foe.get("warningTiles",[]).any(func(t):return t.x==p.get("x") and t.y==p.get("y")):
			warning=str(foe.id)+":"+str(foe.get("warningKind",""))
			break
	for effect in state.get("effects",[]):
		if effect.get("text","")=="Brecha!" and float(effect.ttl)>.7:counter=true
	var magic_element:=""
	for i in range(state.get("effects",[]).size()-1,-1,-1):
		var effect:Dictionary=state.effects[i]
		if effect.get("motionActor","")=="hero" and effect.get("element","") in ["fire","ice","lightning","light","earth","poison","shadow"]:
			magic_element=str(effect.element);break
	var magic:String="magic:"+magic_element
	if dodge>_last_dodge+.1:_play("dodge")
	elif not warning.is_empty() and warning!=_last_warning:_play("warning")
	elif counter and not _last_counter:_play("counter")
	elif signature>_last_signature+.1:_play("signature")
	elif form>_last_form+.1:_play("form")
	elif charge>_last_charge+.1:_play("charge")
	elif guard>_last_guard+.1:_play("guard")
	elif rune > _last_rune+0.1:
		_play(magic if _sounds.has(magic) else "rune")
	elif skill > _last_skill+0.1 or advanced > _last_advanced+0.1:
		_play(magic if _sounds.has(magic) else "skill")
	elif attack > _last_attack+0.1:
		var branch:String=str(C.ITEMS.get(p.get("equipment",{}).get("weapon",""),{}).get("branch","attack"))
		_play(magic if branch=="staff" and _sounds.has(magic) else (branch if _sounds.has(branch) else "attack"))
	_last_form=form;_last_charge=charge;_last_guard=guard;_last_signature=signature
	_last_dodge=dodge;_last_warning=warning;_last_counter=counter
	_last_attack = attack
	_last_skill = skill
	_last_advanced = advanced
	_last_rune = rune
	var log: Array = state.get("log",[])
	if not log.is_empty() and log[0] != _last_log:
		_last_log = log[0].duplicate()
		if log[0].kind in ["reward","loot","quest"]:
			_play("loot" if log[0].kind=="loot" else "reward")
	if _safe_audio and not combat and not map_id.is_empty() and now>=_next_regional_cue and not _sfx.playing:
		_next_regional_cue=now+18000+posmod(hash(map_id),4000)
		var cue:="region:"+family
		_play(cue if _sounds.has(cue) else "region:safe")

func _play(id: String) -> void:
	if muted or session_silent or _backgrounded: return
	if _safe_audio:
		var now:=Time.get_ticks_msec()
		# Do not interrupt a playing synthesized clip on a mobile audio thread.
		if _sfx.playing or now-_last_sfx_msec<160: return
		_last_sfx_msec=now
	if _sfx.stream!=_sounds[id]:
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

# Original deterministic short regional motifs, generated once per biome. No asset downloads.
func _region_music(key:String)->AudioStreamWAV:
	if _tracks.has(key):return _tracks[key]
	var family:=key.get_slice(":",1) if ":" in key else key
	var battle:=key.begins_with("combat:")
	while _tracks.size()>=4:_tracks.erase(_tracks.keys()[0])
	var roots:Dictionary={"caverns":110.0,"forest":146.83,"marsh":98.0,"ruins":123.47,"desert":164.81,"ice":130.81,"coast":196.0,"volcano":82.41,"void":103.83}
	var root:float=roots.get(family,130.81)
	var mode:Array=[0,3,7,10,7,5,3,0] if family in ["caverns","ruins","void","volcano"] else [0,5,7,12,10,7,5,2]
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS;stream.mix_rate=11025
	var count:int=stream.mix_rate*8
	var bytes:=PackedByteArray();bytes.resize(count*2)
	for i in count:
		var t:float=float(i)/stream.mix_rate
		var tempo:float=2.0 if battle else 1.0
		var note:int=floori(t*tempo)%8
		var local:float=fposmod(t*tempo,1.0)/tempo
		var pitch:float=root*pow(2.0,float(mode[note])/12.0)
		var env:float=sin(PI*local*tempo)
		var value:float=(sin(TAU*root*t)*.17+sin(TAU*root*1.5*t)*.1)*sin(PI*t/8.0)+sin(TAU*pitch*local)*.28*env
		if battle:value+=sin(TAU*root*.5*local)*exp(-local*13.0)*.17
		bytes.encode_s16(i*2,roundi(value*21000))
	stream.data=bytes;stream.loop_mode=AudioStreamWAV.LOOP_FORWARD;stream.loop_end=count
	_tracks[key]=stream
	return stream

func _weather_sound(weather:String,family:String="safe")->AudioStreamWAV:
	var key:=family+":"+weather
	if _ambiences.has(key):return _ambiences[key]
	while _ambiences.size()>=4:_ambiences.erase(_ambiences.keys()[0])
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS;stream.mix_rate=11025
	var count:int=stream.mix_rate*3
	var bytes:=PackedByteArray();bytes.resize(count*2)
	var rng:=RandomNumberGenerator.new();rng.seed=hash(key)
	var smooth:float=0.0
	var intensity:float={"rain":.75,"storm":.95,"snow":.20,"coast":.65,"mist":.32,"cave":.25,"sand":.55,"ash":.4,"clear":.13}.get(weather,.25)
	for i in count:
		var t:float=float(i)/stream.mix_rate
		var noise:float=rng.randf_range(-1,1)
		smooth=lerpf(smooth,noise,.08)
		var wave:float=(.5+.5*cos(TAU*t/3.0))
		var sample:float=(smooth*.8+noise*(.24 if weather in ["rain","storm"] else .04))*intensity*wave
		match family:
			"forest":sample+=sin(TAU*(820.0+140.0*sin(t*6))*t)*maxf(0,sin(t*4.2))*.018
			"caverns":sample+=sin(TAU*290.0*t)*exp(-fposmod(t,1.0)*14.0)*.04
			"coast":sample+=smooth*sin(t*TAU/3.0)*.12
			"volcano":sample+=sin(TAU*61.0*t)*wave*.022
			"void":sample+=sin(TAU*81.0*t)*sin(t*2.1)*.02
			"marsh":sample+=sin(TAU*175.0*t)*maxf(0,sin(t*7))*.025
		bytes.encode_s16(i*2,roundi(sample*16000))
	stream.data=bytes;stream.loop_mode=AudioStreamWAV.LOOP_FORWARD;stream.loop_end=count
	_ambiences[key]=stream
	return stream
