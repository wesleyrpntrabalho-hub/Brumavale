extends Node
## Cooperação direta. A simulação e a campanha pertencem ao anfitrião.
const PORT := 24520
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

func _ready() -> void:
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(func(): stop("Não foi possível conectar."))
	multiplayer.server_disconnected.connect(func(): stop("O anfitrião encerrou a aventura."))
	multiplayer.peer_disconnected.connect(func(id): _guests.erase(id))

func info() -> Dictionary:
	return {"mode":mode,"status":status}

func host(model) -> bool:
	stop()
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

func stop(message: String = "Desconectado") -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	if _model != null and not _model.state.is_empty():
		_model.state.erase("party")
	_model = null
	_guests.clear()
	snapshot = {}
	mode = "offline"
	status = message

func _connected() -> void:
	mode = "client"
	status = "Conectado · aguardando mundo"
	request_join.rpc_id(1,_avatar)

@rpc("any_peer","call_remote","reliable")
func request_join(avatar: Dictionary) -> void:
	if mode != "host" or _model == null:
		return
	var id := multiplayer.get_remote_sender_id()
	if _guests.has(id) or _guests.size() >= 3:
		return
	var hero: Dictionary = _model.state.player.duplicate(true)
	hero.avatar = _model._normalize_avatar(avatar)
	# Visitors have independent temporary mastery; never inherit the host path.
	hero.erase("lineageMastery")
	Evolution.normalize(hero)
	# Equipped weapons, not visual ancestry profiles, govern basic attacks.
	hero.hp = hero.maxHp
	hero.mana = hero.maxMana
	hero.peer = id
	hero.x = _model.state.player.x
	hero.y = _model.state.player.y
	_guests[id] = {"hero":hero,"move":0.0,"attack":0.0,"skill":0.0,"classCooldowns":{},"path":[],"target":null,"hurt":0.0}
	_send_snapshot(id)

func tick(model, dt: float) -> void:
	_input_wait = maxf(0,_input_wait-dt)
	if mode == "joining":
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
		guest.move = maxf(0,guest.move-dt)
		guest.attack = maxf(0,guest.attack-dt)
		guest.skill = maxf(0,guest.skill-dt)
		for spell in guest.classCooldowns:guest.classCooldowns[spell]=maxf(0,float(guest.classCooldowns[spell])-dt)
		guest.hurt = maxf(0,guest.hurt-dt)
		guest.guard=maxf(0,float(guest.get("guard",0))-dt)
		guest.evade=maxf(0,float(guest.get("evade",0))-dt)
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
					var damage: int=roundi(B.regional_damage(C.MAPS[model.state.mapId],spec,spec.damage)*B.rank_damage(enemy))
					if guest.evade<=0:guest.hero.hp = maxi(0,guest.hero.hp-maxi(2,roundi((damage-guest.hero.defense)*(0.45 if guest.guard>0 else 1.0))))
					guest.hurt = 1.2
					if guest.hero.hp == 0:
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
		for id in _guests:
			_send_snapshot(id)

func _send_snapshot(id: int) -> void:
	if not _guests.has(id):
		return
	var guest: Dictionary = _guests[id]
	var data: Dictionary = _model.state.duplicate(true)
	data.player = guest.hero.duplicate(true)
	data.player.discovered = _model.state.player.discovered.duplicate(true)
	data.party = [_model.state.player.duplicate(true)]
	data.party[0].peer = 1
	for other in _guests:
		if other != id:
			data.party.append(_guests[other].hero.duplicate(true))
	data.notice = null
	data.targetId = guest.target
	data.path = guest.path
	data.cooldowns = {"attack":guest.attack,"skill":guest.skill}
	data.classCooldowns=guest.classCooldowns
	data.network = {"mode":"client","status":"Conectado · %d jogadores" % (_guests.size()+1)}
	receive_snapshot.rpc_id(id,data)

@rpc("authority","call_remote","reliable")
func receive_snapshot(data: Dictionary) -> void:
	if mode != "client" or not data.has("player") or not C.MAPS.has(data.get("mapId")):
		return
	snapshot = data
	status = data.network.status

func send(name: String, payload: Variant = null) -> void:
	if mode != "client" or snapshot.is_empty():
		return
	if name == "move":
		if _input_wait > 0:
			return
		_input_wait = 0.15
	command.rpc_id(1,name,payload)

@rpc("any_peer","call_remote","reliable")
func command(name: String, payload: Variant) -> void:
	if mode != "host" or _model == null:
		return
	var id := multiplayer.get_remote_sender_id()
	if not _guests.has(id):
		return
	var guest: Dictionary = _guests[id]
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
			if payload is String:_guest_class_skill(guest,payload)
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
	if not _model._walkable(goal):
		return []
	var queue: Array[Vector2i] = [start]
	var prev: Dictionary = {start:start}
	var head := 0
	while head < queue.size():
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
	if skill:
		guest.skill = ability.delay
		hero.mana -= ability.cost
		damage = damage*2+4+ability.rank*6
	_model.state.effects.append({"kind":"ability" if skill else "strike","x":enemy.x,"y":enemy.y,"originX":hero.x,"originY":hero.y,"classId":hero.combatClass,"ttl":0.25,"text":""})
	_model._element_hit(enemy,damage,"skill" if skill else "damage",Classes.attack_element(hero),false)

func _guest_class_skill(guest:Dictionary,id:String)->void:
	var hero:Dictionary=guest.hero
	var spec:Dictionary=Evolution.ability(hero,id)
	if spec.is_empty() or hero.level<spec.level or guest.skill>0 or guest.classCooldowns.get(id,0)>0 or hero.mana<spec.cost:return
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
		return
	if spec.has("possess"):
		_model._possess(foe,str(hero.peer),spec.possess,hero.attack)
		guest.target=null
		guest.path=[]
		return
	if spec.has("manaGain"):
		hero.mana=mini(hero.maxMana,hero.mana+roundi(hero.maxMana*float(spec.manaGain)))
		return
	if spec.has("evade"):
		guest.evade=spec.evade
		return
	if spec.has("heal"):
		if spec.get("cleanse",false):
			hero.afflictions.erase("burn")
			hero.afflictions.erase("venom")
		hero.hp=mini(hero.maxHp,hero.hp+roundi(hero.maxHp*float(spec.heal)))
		return
	if spec.has("guard"):
		guest.guard=spec.guard
		return
	_model._face(hero,_model._point(foe))
	_model.state.effects.append({"kind":"rune_burst","element":spec.element,"x":foe.x,"y":foe.y,"originX":hero.x,"originY":hero.y,"area":spec.get("area",0),"ttl":0.5,"text":""})
	var raw:int=roundi(hero.attack*float(spec.factor)+4)
	if spec.has("stun"):_model._stun_enemy(foe,float(spec.stun))
	if spec.has("slow"):foe.slow=maxf(foe.slow,float(spec.slow))
	var center:Vector2i=_model._point(hero) if spec.get("self_area",false) else _model._point(foe)
	var dealt:int=_model._element_hit(foe,raw,"skill",spec.element,true)
	if spec.has("leech"):hero.hp=mini(hero.maxHp,hero.hp+roundi(dealt*float(spec.leech)))
	if int(spec.get("area",0))>0 and _model.state.notice==null:
		for enemy in _model.state.enemies.duplicate():
			if enemy.id!=foe.id and _model._racial_target(enemy) and _model._within_range(center,_model._point(enemy),int(spec.area)):
				_model._element_hit(enemy,maxi(1,roundi(raw*0.65)),"skill",spec.element,false)
