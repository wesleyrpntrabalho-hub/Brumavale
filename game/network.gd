extends Node
## Cooperação direta ou sala privada por relay WSS. O anfitrião é a autoridade.
const PORT := 24520
const PROTOCOL := 163
# The deployed relay accepts named class actions. Reserved control tokens
# extend that existing envelope without changing the relay protocol.
const DODGE_WIRE={"@dodge:auto":null,"@dodge:up":Vector2i.UP,"@dodge:down":Vector2i.DOWN,"@dodge:left":Vector2i.LEFT,"@dodge:right":Vector2i.RIGHT}
const DEFAULT_RELAY := "" # The trusted public directory is updated only after a verified deployment.
const DIRECTORY_URL := "https://raw.githubusercontent.com/wesleyrpntrabalho-hub/Brumavale/main/docs/online-server.json"
const RELAY_PREFS := "user://brumavale-online.cfg"
const MAX_PACKET := 128*1024
const MAX_STATE := 4*1024*1024
const MAX_COMMAND := 4096
const CODE_CHARS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const CONNECT_TIMEOUT := 80.0
const C = preload("res://game/content.gd")
const M = preload("res://game/model.gd")
const Classes=preload("res://game/class_rules.gd")
const Evolution=preload("res://game/lineage_advancement.gd")
const B = preload("res://game/biomes.gd")
var mode := "offline"
var status := "Desconectado"
var snapshot: Dictionary = {}
var _model
var _guests: Dictionary = {}
var _avatar: Dictionary = {}
var _send_wait := 0.0
var _input_wait := 0.0
var _connect_time := 0.0
var _map := ""
var transport := "lan"
var room_code := ""
var relay_url := DEFAULT_RELAY
var _ws: WebSocketPeer
var _online_op := ""
var _online_sent := false
var _online_ready := false
var _online_peers: Dictionary = {}
var _online_id := 0
var _ping_wait := 0.0
var _retry_wait := 0.0
var _snapshot_cache: Dictionary = {}
var _players_count := 1
var _first_state_wait := 0.0
var _directory_request:HTTPRequest
var _directory_checked_at: int=-60000

func _ready() -> void:
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(func(): stop("Não foi possível conectar."))
	multiplayer.server_disconnected.connect(func(): stop("O anfitrião encerrou a aventura."))
	multiplayer.peer_disconnected.connect(_remove_guest)
	var config:=ConfigFile.new()
	if config.load(RELAY_PREFS)==OK:
		relay_url=str(config.get_value("online","relay",DEFAULT_RELAY))

func info() -> Dictionary:
	return {"mode":mode,"status":status,"transport":transport,"code":room_code,
		"count":_guests.size()+1 if mode=="host" else _players_count,
		"relay":relay_url,"ready":_online_ready if transport=="online" else mode!="joining"}

func refresh_directory()->void:
	# Fetch only when the group menu is opened; offline startup is unaffected.
	if mode!="offline" or not relay_url.is_empty() or is_instance_valid(_directory_request):return
	if Time.get_ticks_msec()-_directory_checked_at<30000:return
	_directory_checked_at=Time.get_ticks_msec()
	var req:=HTTPRequest.new()
	_directory_request=req
	req.timeout=8.0
	req.body_size_limit=2048
	add_child(req)
	req.request_completed.connect(func(result:int,code:int,_headers:PackedStringArray,body:PackedByteArray):
		if result==HTTPRequest.RESULT_SUCCESS and code==200 and relay_url.is_empty() and mode=="offline":
			var v=JSON.parse_string(body.get_string_from_utf8())
			if v is Dictionary and int(v.get("protocol",0))==PROTOCOL:
				var endpoint:=str(v.get("endpoint",""))
				if endpoint.begins_with("wss://") and valid_relay(endpoint):
					relay_url=endpoint
					status="Servidor online disponível. Crie ou entre em uma sala."
		req.queue_free()
		_directory_request=null
	)
	if req.request(DIRECTORY_URL)!=OK:
		req.queue_free()
		_directory_request=null

func host(model) -> bool:
	stop()
	transport="lan"
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT,3) != OK:
		status = "Porta UDP %d indisponível." % PORT
		return false
	_model = model
	multiplayer.multiplayer_peer = peer
	mode = "host"
	_map = model.state.mapId
	var addresses := PackedStringArray()
	for address in IP.get_local_addresses():
		if "." in address and not address.begins_with("127.") and not address.begins_with("169.254."):
			addresses.append(address)
	status = "Hospedando · %s:%d" % [", ".join(addresses) if not addresses.is_empty() else "IP local",PORT]
	return true

func join(ip: String, avatar: Dictionary) -> bool:
	stop()
	transport="lan"
	if ip.is_empty() or ip.length() > 128:
		status = "Informe o IP do anfitrião."
		return false
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(ip,PORT) != OK:
		status = "Não foi possível iniciar a conexão."
		return false
	_avatar = avatar.duplicate(true)
	multiplayer.multiplayer_peer = peer
	mode = "joining"
	status = "Conectando a "+ip+"…"
	_connect_time = 0
	return true

static func valid_relay(url:String)->bool:
	# Never send gameplay across cleartext internet sockets. Loopback alone
	# is allowed for automated tests and a locally hosted development relay.
	if url.length()>240 or " " in url or "\n" in url or "@" in url or "?" in url or "#" in url:return false
	return (url.begins_with("wss://") and url.length()>10 and url.ends_with("/ws")) or (url.begins_with("ws://127.0.0.1:") and url.ends_with("/ws"))

static func normalize_code(code:String)->String:
	var value:=code.strip_edges().to_upper().replace("-","").replace(" ","")
	if value.length()!=10:return ""
	for letter in value:
		if not CODE_CHARS.contains(letter):return ""
	return value

func host_online(model,url:String)->bool:
	return _begin_online("create",model,{},url,"")

func join_online(code:String,avatar:Dictionary,url:String)->bool:
	var value:=normalize_code(code)
	if value.is_empty():
		status="Código inválido. Informe os 10 caracteres da sala."
		return false
	return _begin_online("join",null,avatar,url,value)

func _begin_online(op:String,model,avatar:Dictionary,url:String,code:String)->bool:
	if mode!="offline":return false
	var address:=url.strip_edges()
	if not valid_relay(address):
		status="Informe o endereço seguro do servidor (wss://…/ws)."
		return false
	stop()
	transport="online"
	relay_url=address
	var config:=ConfigFile.new()
	config.set_value("online","relay",relay_url)
	config.save(RELAY_PREFS)
	room_code=code
	_model=model
	_avatar=avatar.duplicate(true)
	_online_op=op
	mode="host" if op=="create" else "joining"
	if model!=null:_map=model.state.mapId
	status="Conectando ao servidor online…"
	_connect_time=0.0
	_retry_wait=0.0
	_open_socket()
	return true

func _open_socket()->void:
	_ws=WebSocketPeer.new()
	_ws.inbound_buffer_size=MAX_PACKET*4
	_ws.outbound_buffer_size=MAX_PACKET*4
	_ws.max_queued_packets=64
	_online_sent=false
	if _ws.connect_to_url(relay_url)!=OK:
		_ws=null
		_retry_wait=3.0

func _online_poll(dt:float)->void:
	if not _online_ready:
		_connect_time+=dt
		if _connect_time>CONNECT_TIMEOUT:
			stop("Servidor online indisponível. Confira o endereço e tente novamente.")
			return
	if _ws==null:
		_retry_wait-=dt
		if _retry_wait<=0:_open_socket()
		return
	_ws.poll()
	var state:=_ws.get_ready_state()
	if state==WebSocketPeer.STATE_OPEN and not _online_sent:
		_online_sent=true
		_ws.send_text(JSON.stringify({"op":_online_op,"protocol":PROTOCOL,"code":room_code}))
	var frames:=0
	while _ws!=null and _ws.get_available_packet_count()>0 and frames<24:
		var packet:=_ws.get_packet()
		frames+=1
		if _ws.was_string_packet():_online_event(packet.get_string_from_utf8())
		else:_online_packet(packet)
	if _ws==null:return
	if state==WebSocketPeer.STATE_CLOSED:
		var close_code:=_ws.get_close_code()
		_ws=null
		if close_code==1008:
			stop("Sala recusada pelo servidor. Confira a versão, o código e o limite de jogadores.")
		elif _online_ready:
			stop("Conexão online encerrada. A aventura solo foi preservada.")
		else:
			_retry_wait=3.0
			status="Aguardando o servidor online…"
		return
	if _online_ready and state==WebSocketPeer.STATE_OPEN:
		_ping_wait-=dt
		if _ping_wait<=0:
			_ping_wait=12.0
			_ws.send_text("{\"op\":\"ping\"}")
		if mode=="client" and snapshot.is_empty():
			_first_state_wait+=dt
			if _first_state_wait>15.0:stop("O anfitrião não enviou o mundo. Tente entrar novamente.")

func _online_event(message:String)->void:
	if message.length()>1024:return
	var event=JSON.parse_string(message)
	if not event is Dictionary:return
	match str(event.get("op","")):
		"created","joined":
			if _online_ready:return
			var code:=normalize_code(str(event.get("code","")))
			if code.is_empty():
				stop("Resposta de sala inválida.")
				return
			var created:bool=event.op=="created"
			if created!=(_online_op=="create"):
				stop("Resposta de sala inválida.")
				return
			_online_id=int(event.get("id",0))
			if (created and _online_id!=1) or (not created and _online_id<2):
				stop("Identidade da sala inválida.")
				return
			room_code=code
			_online_ready=true
			_connect_time=0
			_first_state_wait=0.0
			_ping_wait=12.0
			if mode=="host":_host_status()
			else:
				mode="client"
				status="Conectado · aguardando mundo"
				# Relay protocol 163 requires avatar values to be strings. Keep the
				# new vocation flag compatible with existing deployed relays.
				_send_online(1,1,JSON.stringify(_wire_avatar(_avatar)).to_utf8_buffer())
		"peer_join":
			var id:=int(event.get("id",0))
			if mode=="host" and id>1 and _online_peers.size()<3:_online_peers[id]=true
		"peer_leave":
			_remove_guest(int(event.get("id",0)))
		"closed","error":
			stop(str(event.get("message","Sala online encerrada.")).left(180))
		"pong":pass

func _send_online(kind:int,id:int,body:PackedByteArray)->bool:
	if _ws==null or _ws.get_ready_state()!=WebSocketPeer.STATE_OPEN or body.is_empty() or body.size()+5>MAX_PACKET:return false
	var packet:=PackedByteArray()
	packet.resize(5)
	packet[0]=kind
	packet.encode_u32(1,id)
	packet.append_array(body)
	return _ws.send(packet,WebSocketPeer.WRITE_MODE_BINARY)==OK

static func _vocation_flag(value:Variant)->bool:
	if value is bool:return value
	if value is String:return value=="true"
	return false

static func _wire_avatar(avatar:Dictionary)->Dictionary:
	var clean:Dictionary={}
	for key in avatar:
		if avatar[key] is String:clean[key]=str(avatar[key]).left(64)
	clean["vocationMode"]="true" if _vocation_flag(avatar.get("vocationMode",false)) else "false"
	return clean

func _online_packet(packet:PackedByteArray)->void:
	if not _online_ready or packet.size()<=5 or packet.size()>MAX_PACKET:return
	var kind:int=packet[0]
	var id:=packet.decode_u32(1)
	var body:=packet.slice(5)
	if mode=="host" and _online_peers.has(id) and kind in [1,2] and packet.size()<=MAX_COMMAND:
		var value=JSON.parse_string(body.get_string_from_utf8())
		if kind==1 and value is Dictionary:_add_guest(id,value)
		elif kind==2 and value is Array and value.size()==2 and value[0] is String:
			var payload:Variant=value[1]
			if value[0]=="class_skill" and payload is String and DODGE_WIRE.has(payload):
				_apply_command(id,"dodge",DODGE_WIRE[payload])
				return
			if value[0] in ["move","touch"]:
				if not payload is Array or payload.size()!=2:return
				if not payload[0] is float or not payload[1] is float or absf(payload[0])>10000 or absf(payload[1])>10000:return
				if payload[0]!=floorf(payload[0]) or payload[1]!=floorf(payload[1]):return
				payload=Vector2i(int(payload[0]),int(payload[1]))
			_apply_command(id,value[0],payload)
	elif mode=="client" and id==_online_id and kind in [3,4]:
		var raw:=body.decompress_dynamic(MAX_STATE,FileAccess.COMPRESSION_GZIP)
		if raw.is_empty():return
		var data=bytes_to_var(raw)
		if not data is Dictionary:return
		if kind==4:
			if snapshot.is_empty() or not data.get("changes") is Dictionary or not data.get("removed") is Array:return
			var merged:=snapshot.duplicate(false)
			for key in data.removed:
				if key is String:merged.erase(key)
			merged.merge(data.changes,true)
			data=merged
		_accept_snapshot(data)

func _host_status()->void:
	if mode!="host":return
	if transport=="online" and _online_ready:
		status="Sala "+room_code.left(5)+"-"+room_code.right(5)+" · %d/4 jogadores"%(_guests.size()+1)

func _remove_guest(id:int)->void:
	_guests.erase(id)
	_online_peers.erase(id)
	_snapshot_cache.erase(id)
	if _model!=null and not _model.state.is_empty():
		_model.clear_vocation_owner(str(id))
		_model.state.party=_guests.values().map(func(g):return g.hero)
	_host_status()

func stop(message: String = "Desconectado") -> void:
	mode="offline"
	if _ws!=null:
		_ws.close()
		_ws=null
	if multiplayer.multiplayer_peer!=null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer=null
	for id in _guests.keys():_remove_guest(int(id))
	if _model!=null and not _model.state.is_empty():_model.state.erase("party")
	_model=null
	_guests.clear()
	_online_peers.clear()
	_snapshot_cache.clear()
	_online_ready=false
	_online_sent=false
	_online_id=0
	_online_op=""
	room_code=""
	_players_count=1
	_send_wait=0.0
	_input_wait=0.0
	snapshot={}
	status=message

func _connected() -> void:
	mode = "client"
	status = "Conectado · aguardando mundo"
	request_join.rpc_id(1,_avatar)

@rpc("any_peer","call_remote","reliable")
func request_join(avatar: Dictionary) -> void:
	if mode != "host" or _model == null:
		return
	_add_guest(multiplayer.get_remote_sender_id(),avatar)

func _add_guest(id:int,avatar:Dictionary)->void:
	if mode!="host" or _model==null or id<=1 or _guests.has(id) or _guests.size()>=3:return
	var clean:Dictionary={}
	for key in ["name","classId","race","heritage","bodyType","skin","hair","tunic","accent","eyes","hairStyle","detail","gender","silhouette","trimStyle"]:
		var value=avatar.get(key)
		if value is String:clean[key]=value.left(64)
	clean["vocationMode"]=_vocation_flag(avatar.get("vocationMode",false))
	var hero: Dictionary = _model.state.player.duplicate(true)
	hero.avatar = _model._normalize_avatar(clean)
	if hero.avatar.vocationMode:_prepare_guest_vocation(hero)
	# Visitors have independent temporary mastery; never inherit the host path.
	hero.erase("lineageMastery")
	Evolution.normalize(hero)
	# Equipped weapons, not visual ancestry profiles, govern basic attacks.
	hero.hp = hero.maxHp
	hero.mana = hero.maxMana
	hero.peer = id
	hero.x = _model.state.player.x
	hero.y = _model.state.player.y
	_guests[id] = {"hero":hero,"move":0.0,"attack":0.0,"skill":0.0,"classCooldowns":{},"path":[],"target":null,"hurt":0.0,"input":0.0,"guard":0.0,"evade":0.0,"dodge":0.0,"potions":{}}
	_model.state.party=_guests.values().map(func(g):return g.hero)
	_host_status()
	_send_snapshot(id)

# Guests are temporary participants, with server-calculated class attributes;
# their client cannot supply levels, equipment, damage or cooldown values.
func _prepare_guest_vocation(hero:Dictionary)->void:
	var class_id:String=str(hero.avatar.classId)
	var profile:Dictionary=C.CLASSES[class_id]
	var ratings:Dictionary=M.Vocations.attributes(str(hero.avatar.race))
	var growth:Vector2i={"guardian":Vector2i(16,5),"scout":Vector2i(12,7),"mystic":Vector2i(10,11)}[class_id]
	var levels:int=maxi(0,int(hero.level)-1)
	hero.maxHp=roundi((float(profile.hp)+levels*growth.x)*(1.0+(int(ratings.vida)-3)*.10))
	hero.maxMana=roundi((float(profile.mana)+levels*growth.y)*(1.0+(int(ratings.magia)-3)*.08))
	var weapon:String=str(hero.equipment.weapon)
	var equipped:Dictionary=C.ITEMS.get(weapon,{})
	if not M.Vocations.allows_weapon(class_id,str(equipped.get("branch",""))):
		weapon=str(profile.weapon)
		hero.inventory[weapon]=maxi(1,int(hero.inventory.get(weapon,0)))
		hero.equipment.weapon=weapon
		equipped=C.ITEMS[weapon]
	var branch:String=str(equipped.get("branch",""))
	var discipline:Dictionary=C.BRANCHES[branch]
	var mastery:int=int(hero.mastery.get(branch,0))
	hero.attack=maxi(1,roundi((float(discipline.get("damage",profile.damage))+floori(levels*.25)+roundi(float(equipped.attack)*(1.0+mastery*.025))+floori((mastery+1)*.5))*(1.0+(int(ratings.magia if class_id=="mystic" else ratings.forca)-3)*.045)))
	hero.defense=maxi(0,int(profile.armor)+floori(levels*.15)+int(C.ITEMS[hero.equipment.armor].defense)+int(ratings.resistencia)-3)
	if branch=="sword" and hero.equipment.has("shield"):hero.defense+=int(C.ITEMS[hero.equipment.shield].defense)
	var handling:Dictionary=M.GearIdentity.profile(weapon,equipped)
	hero.range=int(discipline.get("range",profile.range))+int(handling.reach)
	hero.attackDelay=float(discipline.get("attackDelay",profile.attackDelay))*float(handling.delay)*(1.0-(int(ratings.agilidade)-3)*.035)
	hero.element=equipped.get("element","")
	hero.combatClass=class_id

func tick(model, dt: float) -> void:
	_input_wait = maxf(0,_input_wait-dt)
	if transport=="online" and mode!="offline":_online_poll(dt)
	if transport=="lan" and mode == "joining":
		_connect_time += dt
		if _connect_time > 12.0:
			stop("Tempo de conexão esgotado. Confira Wi-Fi, IP e porta.")
	if mode != "host":
		return
	if _map != model.state.mapId:
		_map = model.state.mapId
		for guest in _guests.values():
			guest.hero.x = model.state.player.x
			guest.hero.y = model.state.player.y
			guest.path = []
			guest.target = null
	for id in _guests:
		var guest: Dictionary = _guests[id]
		guest.input=maxf(0,float(guest.get("input",0))-dt)
		var pcd:Dictionary=guest.potions
		for key in pcd:pcd[key]=maxf(0,float(pcd[key])-dt)
		if guest.hero.torchLit:
			guest.hero.torchTime=maxf(0,float(guest.hero.torchTime)-dt)
			if guest.hero.torchTime<=0:guest.hero.torchLit=false
		guest.move = maxf(0,guest.move-dt)
		guest.attack = maxf(0,guest.attack-dt)
		guest.skill = maxf(0,guest.skill-dt)
		for spell in guest.classCooldowns:guest.classCooldowns[spell]=maxf(0,float(guest.classCooldowns[spell])-dt)
		guest.hurt = maxf(0,guest.hurt-dt)
		guest.guard=maxf(0,float(guest.get("guard",0))-dt)
		guest.evade=maxf(0,float(guest.get("evade",0))-dt)
		guest.dodge=maxf(0,float(guest.get("dodge",0))-dt)
		for key in ["form","formReady","vocationRage","combat"]:guest[key]=maxf(0,float(guest.get(key,0))-dt)
		guest.hero.stamina=minf(100.0,float(guest.hero.get("stamina",100))+dt*4.0)
		if guest.move <= 0 and not guest.path.is_empty():
			var next: Vector2i = guest.path.pop_front()
			if not _guest_step(guest,next):
				guest.path.clear()
		if guest.target != null and guest.attack <= 0:
			var enemy: Dictionary = model._find_id(model.state.enemies,guest.target)
			if not enemy.is_empty() and enemy.alive and not model.state.possessions.has(enemy.id):
				_guest_attack(guest,enemy,false)
			else:
				guest.target = null
		if guest.hurt <= 0:
			for enemy in model.state.enemies:
				if enemy.alive and not B.neutral(enemy) and not model.state.possessions.has(enemy.id) and model._distance(model._point(enemy),model._point(guest.hero)) <= 1:
					var spec: Dictionary = C.ENEMY_TYPES[enemy.type]
					var damage: int=B.attack_damage(C.MAPS[model.state.mapId],spec,enemy,int(spec.damage))
					if enemy.get("aiSummoned",false):damage=maxi(1,roundi(damage*0.55))
					var form_factor:float=float(Evolution.form(guest.hero).get("incoming",1.0)) if float(guest.get("form",0))>0 else 1.0
					if guest.evade<=0:guest.hero.hp = maxi(0,guest.hero.hp-maxi(2,roundi((damage-guest.hero.defense)*(0.45 if guest.guard>0 else 1.0)*form_factor)))
					guest.hurt = 2.1 if enemy.get("rank","")=="minion" else 1.2
					if guest.hero.hp == 0:
						_model.clear_vocation_owner(str(guest.hero.peer))
						guest.form=0.0
						guest.vocationRage=0.0
						guest.hero.hp = guest.hero.maxHp
						guest.hero.mana = guest.hero.maxMana
						guest.hero.x = model.state.player.x
						guest.hero.y = model.state.player.y
						guest.path.clear()
						guest.target = null
					break
		guest.hero.racialTarget=guest.target
		guest.hero.mana = minf(guest.hero.maxMana,guest.hero.mana+dt*2)
	model.state.party = _guests.values().map(func(g): return g.hero)
	_send_wait -= dt
	if _send_wait <= 0:
		_send_wait = 0.20
		for id in _guests.keys():
			if mode=="host":_send_snapshot(id)

func _send_snapshot(id: int) -> void:
	if not _guests.has(id):
		return
	var guest: Dictionary = _guests[id]
	var data:Dictionary={}
	for key in _model.state:
		if key not in ["player","party","notice","path","classCooldowns","network","cooldowns"]:
			var value:Variant=_model.state[key]
			data[key]=value.duplicate(true) if value is Dictionary or value is Array else value
	for effect in data.effects:
		for key in ["motionActor","hurtActor"]:
			if effect.get(key,"")=="hero":effect[key]="party:1"
			elif effect.get(key,"")=="party:"+str(id):effect[key]="hero"
	data.player = guest.hero.duplicate(true)
	data.player.discovered = _model.state.player.discovered.duplicate(true)
	data.party = [_visible_hero(_model.state.player)]
	data.party[0].peer = 1
	for other in _guests:
		if other != id:
			data.party.append(_visible_hero(_guests[other].hero))
	data.notice = null
	data.targetId = guest.target
	data.path = guest.path.duplicate(true)
	data.cooldowns = {"attack":guest.attack,"skill":guest.skill,"guard":guest.guard,"evade":guest.evade,"dodge":guest.dodge}
	data.cooldowns.merge(guest.potions,true)
	for key in ["form","formReady","vocationRage","combat"]:data.cooldowns[key]=float(guest.get(key,0))
	data.classCooldowns=guest.classCooldowns.duplicate(true)
	data.network = {"mode":"client","status":"Conectado · %d/4 jogadores" % (_guests.size()+1),"count":_guests.size()+1}
	if transport=="online":
		var previous:Dictionary=_snapshot_cache.get(id,{})
		var kind:=3
		var payload:Dictionary=data
		if not previous.is_empty():
			var changes:Dictionary={}
			var removed:Array=[]
			for key in data:
				if not previous.has(key) or previous[key]!=data[key]:changes[key]=data[key]
			for key in previous:
				if not data.has(key):removed.append(key)
			payload={"changes":changes,"removed":removed}
			kind=4
		var raw:=var_to_bytes(payload)
		if raw.size()>MAX_STATE or not _send_online(kind,id,raw.compress(FileAccess.COMPRESSION_GZIP)):
			stop("O mundo excedeu o limite seguro da conexão. Progresso preservado.")
			return
		_snapshot_cache[id]=data
	else:receive_snapshot.rpc_id(id,data)

func _visible_hero(hero:Dictionary)->Dictionary:
	var result:Dictionary={}
	for key in ["x","y","facing","avatar","hp","maxHp","mana","maxMana","combatClass","equipment","peer","pet","mount","racialTarget","afflictions","level"]:
		if hero.has(key):result[key]=hero[key]
	return result.duplicate(true)

@rpc("authority","call_remote","reliable")
func receive_snapshot(data: Dictionary) -> void:
	_accept_snapshot(data)

func _accept_snapshot(data:Dictionary)->void:
	if mode!="client" or not data.get("player") is Dictionary or not C.MAPS.has(data.get("mapId")) or not data.get("network") is Dictionary:return
	if not data.get("enemies") is Array or not data.get("party") is Array or not data.get("effects") is Array:return
	var player:Dictionary=data.player
	if not player.get("avatar") is Dictionary or not player.get("equipment") is Dictionary or not player.has("x") or not player.has("y"):return
	snapshot=data
	_players_count=clampi(int(data.network.get("count",2)),1,4)
	status="Conectado · %d/4 jogadores"%_players_count
	snapshot.network=info()

func send(name: String, payload: Variant = null) -> void:
	if mode != "client" or snapshot.is_empty():
		return
	if name == "move":
		if _input_wait > 0:
			return
		_input_wait = 0.15
	if transport=="online":
		var value:Variant=[payload.x,payload.y] if payload is Vector2i else payload
		if name=="dodge":
			var token:Variant=DODGE_WIRE.find_key(payload)
			if token==null:return
			name="class_skill"
			value=token
		_send_online(2,1,JSON.stringify([name,value]).to_utf8_buffer())
	else:command.rpc_id(1,name,payload)

@rpc("any_peer","call_remote","reliable")
func command(name: String, payload: Variant) -> void:
	if mode != "host" or _model == null:
		return
	_apply_command(multiplayer.get_remote_sender_id(),name,payload)

func _apply_command(id:int,name:String,payload:Variant)->void:
	if mode!="host" or _model==null or not _guests.has(id):return
	var guest: Dictionary = _guests[id]
	if guest.input>0:return
	guest.input=.06
	var hero: Dictionary = guest.hero
	var pos: Vector2i = _model._point(hero)
	match name:
		"move":
			if payload is Vector2i and payload in M.DIRECTIONS and guest.move <= 0:
				guest.path.clear()
				_guest_step(guest,pos+payload)
		"touch":
			if not payload is Vector2i or guest.move > 0:
				return
			for enemy in _model.state.enemies:
				if enemy.alive and not _model.state.possessions.has(enemy.id) and _model._point(enemy) == payload:
					guest.target = enemy.id
					guest.path = _guest_path(pos,payload,hero.range)
					return
			guest.path = _guest_path(pos,payload,0)
		"class_skill":
			if payload is String and payload.length()<=64:_guest_class_skill(guest,payload)
		"quick_potion":
			if payload is bool:_guest_potion(guest,payload)
		"torch":
			_guest_torch(guest)
		"dodge":
			if payload!=null and (not payload is Vector2i or not payload in M.DIRECTIONS):return
			var cost:float=25.0-M.LootRules.artifact_value(hero,C.ITEMS,"dodge_cost")
			if guest.dodge>0 or float(hero.stamina)<cost:return
			var delta:Vector2i=_model.dodge_direction(hero,guest.target,payload)
			var first:=pos+delta
			if not _model._walkable(first) or _model._occupied(first) or C.MAPS[_model.state.mapId].exits.any(func(exit):return _model._point(exit)==first):return
			guest.path.clear()
			for i in 3:
				var next:Vector2i=_model._point(hero)+delta
				if C.MAPS[_model.state.mapId].exits.any(func(exit):return _model._point(exit)==next):break
				if not _guest_step(guest,next):break
			hero.stamina-=cost
			guest.dodge=3.0-M.LootRules.artifact_value(hero,C.ITEMS,"dodge_delay")
			guest.evade=.65
			_model._motion_effect("party:"+str(id),"dodge",{"x":pos.x,"y":pos.y},hero,.38)
			_model.state.effects[-1].endX=hero.x
			_model.state.effects[-1].endY=hero.y
		"guard":
			if guest.guard<=0 and hero.equipment.has("shield") and guest.skill<=0:
				guest.guard=1.2
				guest.skill=1.5
		"select_lineage":
			if payload is String and _model.can_select_lineage(hero,guest,guest.classCooldowns):Evolution.select_path(hero,payload)
		"attack", "skill":
			var selected: Dictionary = {}
			var min_distance := 100
			for enemy in _model.state.enemies:
				var distance: int = _model._distance(pos,_model._point(enemy))
				if _model._racial_target(enemy) and distance < min_distance:
					selected = enemy
					min_distance = distance
			if not selected.is_empty():
				guest.target = selected.id
				_guest_attack(guest,selected,name=="skill")
		"interact":
			for loot in _model.state.loot.duplicate():
				if _model._distance(pos,_model._point(loot)) <= 1:
					_model._pickup(loot)
					break

func _guest_path(start: Vector2i, goal: Vector2i, reach: int) -> Array:
	if not _model._walkable(goal) or _model._distance(start,goal)>48:
		return []
	var queue: Array[Vector2i] = [start]
	var prev: Dictionary = {start:start}
	var head := 0
	while head < queue.size() and head<1200:
		var current: Vector2i = queue[head]
		head += 1
		if _model._within_range(current,goal,reach):
			var path: Array = []
			while current != start:
				path.push_front(current)
				current = prev[current]
			return path
		for delta in M.DIRECTIONS:
			var next: Vector2i = current+delta
			if not prev.has(next) and _model._walkable(next) and not _model._occupied(next):
				prev[next] = current
				queue.append(next)
	return []

func _guest_step(guest: Dictionary, next: Vector2i) -> bool:
	if not _model._walkable(next) or _model._occupied(next):
		return false
	_model._face(guest.hero,next)
	guest.hero.x = next.x
	guest.hero.y = next.y
	guest.move = 0.15
	for loot in _model.state.loot.duplicate():
		if _model._point(loot) == next:
			_model._pickup(loot)
	return true

func _guest_attack(guest: Dictionary, enemy: Dictionary, skill: bool) -> void:
	var hero: Dictionary = guest.hero
	var ability: Dictionary = hero.ability
	if _model.state.possessions.has(enemy.id) or guest.attack > 0 or (skill and (guest.skill > 0 or hero.mana < ability.cost)):
		return
	if not _model._within_range(_model._point(hero),_model._point(enemy),ability.reach if skill else hero.range):
		return
	_model._face(hero,_model._point(enemy))
	guest.attack = hero.attackDelay
	var damage: int = hero.attack
	if float(guest.get("vocationRage",0))>0:damage=roundi(damage*1.12)
	if skill:
		guest.skill = ability.delay
		hero.mana -= ability.cost
		damage = damage*2+4+ability.rank*6
	_model.state.effects.append({"kind":"ability" if skill else "strike","x":enemy.x,"y":enemy.y,"originX":hero.x,"originY":hero.y,"classId":hero.combatClass,"weaponId":hero.equipment.weapon,"ttl":0.25,"text":""})
	_model._tag_motion(_model.state.effects[-1],"party:"+str(hero.peer),"shot" if hero.combatClass=="scout" else ("cast" if hero.combatClass=="mystic" else "strike"),hero,enemy)
	if not skill and float(enemy.get("counterWindow",0))>0:
		damage=roundi(damage*1.15)
		enemy.erase("counterWindow")
		_model._effect("skill",enemy,"Contra-ataque!")
	_model._element_hit(enemy,damage,"skill" if skill else "damage",Classes.attack_element(hero),false,true,false)

func _guest_class_skill(guest:Dictionary,id:String)->void:
	var hero:Dictionary=guest.hero
	if id.begins_with("vocation_"):
		if not hero.avatar.get("vocationMode",false):return
		var origin:Vector2i=_model._point(hero)
		for key in ["form","formReady","vocationRage","combat"]:
			if not guest.has(key):guest[key]=0.0
		if _model.cast_vocation_for(hero,guest,guest.classCooldowns,guest.target,str(hero.peer),id):
			if _model._point(hero)!=origin:guest.path=[]
			if _model.state.possessions.has(guest.target):guest.target=null
		return
	if hero.avatar.get("vocationMode",false) and id!=Evolution.HEAL_ID:return
	var spec:Dictionary=Evolution.ability(hero,id)
	if spec.is_empty() or hero.level<spec.level or guest.skill>0 or guest.classCooldowns.get(id,0)>0 or hero.mana<spec.cost or hero.get("afflictions",{}).has("shock"):return
	var foe:Dictionary={}
	if spec.has("summon"):
		if not _model._can_summon(hero,str(hero.peer)):return
	elif spec.has("heal"):
		if hero.hp>=hero.maxHp and not (spec.get("cleanse",false) and (hero.afflictions.has("burn") or hero.afflictions.has("venom"))):return
	elif spec.has("manaGain"):
		if hero.mana>=hero.maxMana:return
	elif not spec.has("guard") and not spec.has("evade"):
		foe=_model._find_id(_model.state.enemies,guest.target)
		if foe.is_empty() or not foe.alive or _model.state.possessions.has(foe.id) or not _model._within_range(_model._point(hero),_model._point(foe),spec.reach):return
	if spec.has("possess") and not _model._can_possess(foe,str(hero.peer)):return
	_model._practice_lineage(hero,foe,spec)
	hero.mana-=spec.cost
	guest.skill=1.0
	guest.classCooldowns[id]=spec.delay
	if spec.has("summon"):
		_model._summon(hero,str(hero.peer),spec.summon)
		_model.state.effects[-1].visualSpellId=id
		return
	if spec.has("possess"):
		_model._possess(foe,str(hero.peer),spec.possess,hero.attack)
		_model.state.effects[-1].visualSpellId=id
		guest.target=null
		guest.path=[]
		return
	if spec.has("manaGain"):
		hero.mana=mini(hero.maxMana,hero.mana+roundi(hero.maxMana*float(spec.manaGain)))
		_model._effect("skill",hero,"")
		_model.state.effects[-1].visualSpell=str(spec.get("element","lightning"))
		_model.state.effects[-1].visualSpellId=id
		return
	if spec.has("evade"):
		guest.evade=maxf(guest.evade,spec.evade)
		_model._effect("skill",hero,"")
		_model.state.effects[-1].visualSpell=str(spec.get("element","shadow"))
		_model.state.effects[-1].visualSpellId=id
		return
	if spec.has("heal"):
		if spec.get("cleanse",false):
			hero.afflictions.erase("burn")
			hero.afflictions.erase("venom")
		var restored:int=mini(hero.maxHp-hero.hp,roundi(hero.maxHp*float(spec.heal)))
		hero.hp+=restored
		_model._effect("heal",hero,"+%d"%restored)
		_model.state.effects[-1].visualSpell="heal"
		_model.state.effects[-1].visualSpellId=id
		return
	if spec.has("guard"):
		guest.guard=maxf(guest.guard,spec.guard)
		_model._effect("skill",hero,"")
		_model.state.effects[-1].visualSpell=str(spec.get("element","earth"))
		_model.state.effects[-1].visualSpellId=id
		return
	_model._face(hero,_model._point(foe))
	var center:Vector2i=_model._point(hero) if spec.get("self_area",false) else _model._point(foe)
	_model.state.effects.append({"kind":"rune_burst","visualSpellId":id,"element":spec.element,"x":center.x,"y":center.y,"originX":hero.x,"originY":hero.y,"area":spec.get("area",0),"ttl":0.5,"text":""})
	var raw:int=roundi(hero.attack*float(spec.factor)+4)
	if spec.has("stun"):_model._stun_enemy(foe,float(spec.stun))
	if spec.has("slow"):foe.slow=maxf(foe.slow,float(spec.slow))
	var dealt:int=_model._element_hit(foe,raw,"skill",spec.element,true,true,false)
	if spec.has("leech"):hero.hp=mini(hero.maxHp,hero.hp+roundi(dealt*float(spec.leech)))
	_model._spell_splash(foe,center,spec,raw)

func _guest_consume(hero:Dictionary,id:String)->bool:
	if int(hero.inventory.get(id,0))<=0:return false
	hero.inventory[id]-=1
	if hero.inventory[id]<=0:hero.inventory.erase(id)
	return true

func _guest_potion(guest:Dictionary,heals:bool)->void:
	var hero:Dictionary=guest.hero
	var attribute:="hp" if heals else "mana"
	var limit:int=hero.maxHp if heals else hero.maxMana
	var key:="healthPotion" if heals else "manaPotion"
	if hero[attribute]>=limit or float(guest.potions.get(key,0))>0:return
	var small:="health" if heals else "mana"
	var large:="greater_"+small
	var stat:="heal" if heals else "mana"
	var id:=large if hero.inventory.has(large) and (limit-hero[attribute]>=int(C.ITEMS[large].get(stat,0)) or not hero.inventory.has(small)) else small
	if not _guest_consume(hero,id):return
	var amount:=mini(limit-int(hero[attribute]),int(C.ITEMS[id].get(stat,0)))
	hero[attribute]+=amount
	guest.potions[key]=8.0 if heals else 6.0
	_model._effect("heal",hero,"+%d"%amount)

func _guest_torch(guest:Dictionary)->void:
	var hero:Dictionary=guest.hero
	if hero.torchLit:
		hero.torchLit=false
		return
	if hero.torchTime<=0:
		if not _guest_consume(hero,"torch"):return
		hero.torchTime=M.TORCH_SECONDS
	hero.torchLit=true
