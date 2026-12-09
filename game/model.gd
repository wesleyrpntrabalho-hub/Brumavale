extends RefCounted
## Simulação do RPG em quadrículas. A interface cuida dos controles e dos arquivos de save.

const GearIdentity=preload("res://game/equipment_identity.gd")
const Residents=preload("res://game/resident_life.gd")
const Population=preload("res://game/population_identity.gd")
const Age=preload("res://game/age_rules.gd")
const Politics=preload("res://game/frontier_sim.gd")
const Chronicle=preload("res://game/world_chronicle.gd")
const Content = preload("res://game/content.gd")
const Classes = preload("res://game/class_rules.gd")
const Vocations=preload("res://game/vocation_rules.gd")
const VocationCombat=preload("res://game/vocation_combat.gd")
const Lineages = preload("res://game/lineage_rules.gd")
const Evolution = preload("res://game/lineage_advancement.gd")
const Ancestry=preload("res://game/ancestry_rules.gd")
const Trials = preload("res://game/trial_rules.gd")
const Legends = preload("res://game/legendary_rules.gd")
const Allies = preload("res://game/ally_rules.gd")
const Discipline = preload("res://game/mastery_rules.gd")
const Rules = preload("res://game/combat_rules.gd")
const Mysteries = preload("res://game/mystery_rules.gd")
const Factions = preload("res://game/faction_rules.gd")
const Calendar = preload("res://game/world_calendar.gd")
const Trade = preload("res://game/trade_rules.gd")
const AI = preload("res://game/enemy_ai.gd")
const LootRules = preload("res://game/loot_rules.gd")
const Lore = preload("res://game/living_rules.gd")
const Living = preload("res://game/living_world.gd")
const Adventure = preload("res://game/adventure_director.gd")
const Tracker = preload("res://game/quest_tracker.gd")
const Rescue = preload("res://game/rescue_rules.gd")
const DIRECTIONS = [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT]
const NO_TILE = Vector2i(-1, -1)
const Biomes = preload("res://game/biomes.gd")
const SAVE_VERSION = 14
const MASTERY_CAP = 60
const TECHNIQUE_CAP = 10
const ADVANCED_CAP = 5
const GRID_STEP = 0.15
const TORCH_SECONDS = 300.0
const QUEST_TITLE = "O selo da bruma"

var state: Dictionary = {}
var terrain_override: Callable
var _worlds: Dictionary = {}
var _terrain: Dictionary = {}
var _player: Dictionary = {}
var _quest: Dictionary = {}
var _action: Dictionary = {}
var _movement_wait: float
var _route_wait: float
var _ambient_time: float
var _remote_respawn_wait:float=0.0
var _next_loot_id: int
var _blood_sequence: int = 0
var _trap_times: Dictionary = {}
var _ally_move:float=0.0
var _ally_action:float=0.0
var _ally_participation:Dictionary={}
var legendary_clock:Callable
var _legendary_enemy:Dictionary={}
var _legendary_window:String=""
var _trial:Dictionary={}
var _trial_enemy:Dictionary={}
var _civilian_wait:float=0.0
var _civilian_cursor:int=0
var _civilian_terrain:Dictionary={}
var _civilian_reserved:Dictionary={}
var _siege_units:Array=[]
var _siege_key:String=""
var _charge_target:String=""
var _charge_weapon:String=""
var _charged_for:float=0.0
var _politics_slot:int=-1


func start(avatar: Dictionary) -> void:
	var hero: Dictionary = _normalize_avatar(avatar)
	var spec: Dictionary = Content.CLASSES[hero.classId]
	var birthplace: String = Content.HOMELANDS.city_for(hero.race) if avatar.has("race") else "village"
	var spawn: Dictionary = Content.MAPS[birthplace].start
	var hp:int=spec.hp
	var mana:int=spec.mana
	if hero.get("vocationMode",false):
		var ratings:Dictionary=Vocations.attributes(hero.race)
		hp=roundi(hp*(1.0+(int(ratings.vida)-3)*.10))
		mana=roundi(mana*(1.0+(int(ratings.magia)-3)*.08))
	var starter_weapon:String=str(spec.weapon)
	if hero.classId=="mystic" and hero.get("vocationMode",false) and str(avatar.get("starterWeapon",""))=="wand_starter":starter_weapon="wand_starter"
	var player: Dictionary = {
		"avatar": hero, "raceChosen": true, "birthplace":birthplace, "x": spawn.x, "y": spawn.y, "facing": "down",
		"hp": hp, "maxHp": hp, "mana": mana, "maxMana": mana, "baseArmor":spec.armor,
		"level": 1, "xp": 0, "nextXp": _level_threshold(1), "gold": 14,
		"inventory": {starter_weapon: 1, "vest": 1, "health": 3, "mana": 1},
		"equipment": {"weapon": starter_weapon, "armor": "vest"},
		"mastery": {"sword": 0, "bow": 0, "staff": 0, "shield": 0}, "skills": {}, "selectedSkill": "basic",
	}
	if hero.classId=="guardian":
		player.inventory["woodshield"]=1
		player.equipment["shield"]="woodshield"
	var worlds: Dictionary = {}
	for id in Content.MAPS:
		worlds[id] = {"enemies": _map_spawns(Content.MAPS[id]), "loot": []}
	_load_state({
		"mapId": birthplace, "player": player, "worlds": worlds, "nextLootId": 1,
		"quest": {"title": QUEST_TITLE, "stage": "available", "kills": 0, "bossDefeated": false, "expeditions": {}, "huntHistory": {}},
		"log": [{"text": "Você iniciou sua jornada em "+Content.MAPS[birthplace].name+".", "kind": "info"}],
	})


func tick(seconds: float) -> void:
	if state.is_empty():
		return
	var dt: float = clampf(seconds, 0, 0.12)
	_refresh_legendary()
	state.time += dt
	if _player.huntReport.active and state.notice==null:
		_player.huntReport.seconds+=dt
	if _player.torchLit:
		_player.torchTime = maxf(0,float(_player.torchTime)-dt)
		if _player.torchTime<=0:
			_player.torchLit = false
			_record("Sua tocha apagou. Acenda outra para iluminar o caminho.")
	for key in ["healthPotion","manaPotion","combat","rune","antidote","manualGuard","weaponTrait"]:
		state.cooldowns[key] = maxf(0,float(state.cooldowns.get(key,0))-dt)
	var previous_slot:int=Calendar.slot(_player)
	Calendar.advance(_player,dt*2.4)
	if Chronicle.expire(_player):_record("O prazo do alerta regional terminou.","quest")
	if not _player.residentRequests.active.is_empty() and int(_player.residentRequests.active.day)<int(_player.worldDay)-2:
		_player.residentRequests.active={}
		if _player.trackedQuest=="resident":_player.trackedQuest=""
		_record("O prazo do pedido de morador terminou.","quest")
	if Calendar.slot(_player)!=previous_slot and posmod(Calendar.slot(_player),4)==0:
		_player.residentRequests.done.clear()
	if Calendar.slot(_player)!=_politics_slot:
		_update_politics()
		_sync_caravan()
	if Calendar.slot(_player)!=previous_slot:
		var current_weather:String=Calendar.weather(_terrain,_player)
		if current_weather!=Calendar.weather(_terrain,_player,-1):
			_record("O tempo mudou: "+Calendar.NAMES[current_weather]+". Consulte Mundo Vivo no menu.")
	_player.stamina = minf(100.0,float(_player.stamina)+dt*(8.0 if _nearest_enemy(4).is_empty() else 4.0))
	for id in state.get("classCooldowns",{}):
		state.classCooldowns[id]=maxf(0,float(state.classCooldowns[id])-dt)
	state.cooldowns.advanced = maxf(0,float(state.cooldowns.advanced)-dt)
	state.cooldowns.dodge = maxf(0,float(state.cooldowns.dodge)-dt)
	state.cooldowns.guard = maxf(0,float(state.cooldowns.guard)-dt)
	state.cooldowns.evade = maxf(0,float(state.cooldowns.evade)-dt)
	for key in ["form","formReady","chargeReady","vocationRage"]:
		state.cooldowns[key]=maxf(0,float(state.cooldowns.get(key,0))-dt)
	_player.formLock=maxf(0,float(_player.formLock)-dt)
	_player.injury.left=maxf(0,float(_player.injury.left)-dt)
	if _player.injury.left<=0:_player.injury.kind=""
	if not state.effects.is_empty():
		for visual in state.effects:
			visual.ttl -= dt
		state.effects = state.effects.filter(func(visual): return visual.ttl > 0)
	if state.notice != null:
		cancel_charge()
		return
	_remote_respawn_wait+=dt
	if _remote_respawn_wait>=1.0:
		var elapsed:=_remote_respawn_wait
		_remote_respawn_wait=0.0
		for map_id in _worlds:
			if map_id==state.mapId:continue
			for enemy in _worlds[map_id].enemies:
				if not enemy.alive and Rescue.can_respawn(enemy,Content.ENEMY_TYPES[enemy.type]):enemy.respawn=maxf(0.0,float(enemy.respawn)-elapsed)
	_tick_civilians(dt)
	_tick_charge(dt)
	_tick_trial(dt)
	var map_before: String = state.mapId
	_tick_player_afflictions(dt)
	if map_before!=state.mapId or state.notice!=null: return
	_movement_wait = maxf(0, _movement_wait - dt)
	_route_wait = maxf(0, _route_wait - dt)
	state.cooldowns.attack = maxf(0, state.cooldowns.attack - dt)
	state.cooldowns.skill = maxf(0, state.cooldowns.skill - dt)
	_follow_action()
	if not state.path.is_empty() and _movement_wait <= 0:
		var next: Vector2i = state.path.pop_front()
		_movement_wait = _step_delay()
		if not _take_step(next):
			state.path.clear()
			_route_wait = 0
		_follow_action()
	if state.notice != null:
		return
	_ambient_time += dt
	if _ambient_time >= 1:
		_ambient_time -= 1
		var danger: bool = not _nearest_enemy(5).is_empty() or state.cooldowns.combat>0 or not _trial.is_empty()
		var safe: bool = _town()
		var regen: int = 1 if danger else (4 if safe else 2)
		_player.mana = mini(_player.maxMana,_player.mana+regen+(int(Lore.race(_player.avatar).get("regen",0)) if not danger else 0)+(int(_player.passives.get("arcane",0))/2 if not danger else 0)+(2 if _player.faction=="ancients" and _player.reputation>=100 and not danger else 0))
		if not danger:
			_player.hp = mini(_player.maxHp,_player.hp+(maxi(3,int(_player.maxHp*0.025)) if safe else 1))
	_auto_attack()
	if state.notice!=null:return
	var active_map: String = state.mapId
	_prune_enemy_minions(dt)
	for enemy in state.enemies.duplicate():
		if not enemy.get("aiSummoned",false) or _enemy_minion_valid(enemy):_update_enemy(enemy, dt)
		if state.mapId != active_map or state.notice != null:
			break
	if state.mapId==active_map and state.notice==null:
		_prune_enemy_minions(0.0)
		_tick_racial_companions(dt)
		if state.mapId==active_map and state.notice==null:_tick_vocation_zones(dt)
		if state.mapId==active_map and state.notice==null:_tick_vocation_objects(dt)
		if state.mapId==active_map and state.notice==null: _tick_ally(dt)


func move(dx: int, dy: int) -> bool:
	cancel_charge()
	var delta = Vector2i(dx, dy)
	if state.is_empty() or state.notice != null or not delta in DIRECTIONS:
		return false
	_clear_motion()
	if _movement_wait > 0:
		return false
	_movement_wait = _step_delay()
	return _take_step(_point(_player) + delta)


func go_to(point: Vector2i) -> bool:
	cancel_charge()
	if state.is_empty() or state.notice != null or not _walkable(point):
		return false
	_clear_motion()
	_action = {"kind": "walk", "point": point}
	_follow_action()
	return not _action.is_empty()


func track_quest(id: String) -> bool:
	if state.is_empty(): return false
	if id.is_empty():
		_player.trackedQuest=""
		return true
	var entry:Dictionary=Tracker.entry(state,id)
	if entry.is_empty() or entry.status in ["complete","locked"]: return false
	_player.trackedQuest=id
	return true


func follow_tracked_quest() -> bool:
	if state.is_empty() or state.notice!=null: return false
	var plan:Dictionary=Tracker.plan(state,Tracker.current(state))
	var next:Dictionary=plan.next
	if next.is_empty() or not str(next.block).is_empty():
		_record("Nenhum caminho orientado disponível neste momento.")
		return false
	var point:Vector2i=next.point
	if next.kind=="gate": return go_to(point)
	if next.kind=="death":
		if _point(_player)==point:
			_check_rescue_return()
			return true
		return go_to(point)
	# Walking to a marker never attacks, opens a conversation, consumes a
	# resource or activates a passage. Those are explicit player actions.
	if _distance(_point(_player),point)<=1:
		_record("Você já está perto do objetivo. Interaja quando estiver pronto.")
		return true
	_clear_action()
	_action={"kind":"track_walk","point":point}
	if _player.trackedQuest=="resident" and next.kind=="npc":
		var request:=Residents.active(_player,Content.MAPS)
		if not request.is_empty() and request.map==state.mapId:
			_action.npc_id=request.target if request.kind=="talk" and not Residents.ready(request,_player) else request.npc
	_follow_action()
	return not _action.is_empty()


func talk(npc_id: String) -> bool:
	if state.is_empty() or state.notice != null or _find_id(_active_npcs(), npc_id).is_empty():
		return false
	_clear_action()
	_action = {"kind": "talk", "id": npc_id}
	_follow_action()
	return true


func interact(point: Vector2i = NO_TILE) -> bool:
	if state.is_empty() or state.notice != null:
		return false
	var on_tile: bool = point != NO_TILE
	var candidate: Vector2i = point if on_tile else _point(_player)
	var reach: int = 0 if on_tile else 1
	for npc in _active_npcs():
		if _distance(candidate, _point(npc)) <= reach:
			return talk(npc.id)
	if on_tile:
		for enemy in state.enemies:
			if enemy.alive and not state.possessions.has(enemy.id) and _distance(candidate, _point(enemy)) <= reach:
				return _target_enemy(enemy)
	for loot in state.loot:
		if _distance(candidate, _point(loot)) <= reach:
			_clear_action()
			_action = {"kind": "loot", "id": loot.id}
			_follow_action()
			return true
	for feature in _terrain.get("features", []) + state.get("adventureSites",[]) + state.get("legendarySites",[]) + state.get("trialSites",[]):
		if _distance(candidate, _point(feature)) <= reach:
			_clear_action()
			_action = {"kind":"feature","id":feature.id}
			_follow_action()
			return true
	for resource in _terrain.get("resources", []):
		if _distance(candidate, _point(resource)) <= reach:
			_clear_action()
			_action = {"kind":"gather", "id":resource.id}
			_follow_action()
			return true
	# A neighboring free square is a deliberate step, not a special
	# dodge skill. Move immediately when ready and retain the combat target.
	if on_tile and _distance(_point(_player),point)==1 and _walkable(point) and not _occupied(point):
		cancel_charge()
		_clear_motion()
		if _movement_wait<=0:
			_movement_wait=_step_delay()
			return _take_step(point)
		_action={"kind":"walk","point":point}
		state.path=[point]
		return true
	return on_tile and go_to(point)


func attack() -> bool:
	if state.is_empty() or state.notice != null:
		return false
	var enemy: Dictionary = _target_or_nearest()
	return not enemy.is_empty() and _target_enemy(enemy)


func cast_class_skill(id:String)->bool:
	if id.begins_with("vocation_"):return cast_vocation_skill(id)
	if not state.is_empty() and _player.avatar.get("vocationMode",false) and id!=Evolution.HEAL_ID:return false
	cancel_charge()
	if state.is_empty() or state.notice!=null or state.cooldowns.skill>0 or _has_status(_player,"shock"):return false
	var spec:Dictionary=Evolution.ability(_player,id)
	if spec.is_empty() or _player.level<spec.level or float(state.classCooldowns.get(id,0))>0:return false
	var data:Dictionary=spec.duplicate() if spec.get("racial",false) or id==Evolution.HEAL_ID else _discipline_skill(spec.duplicate())
	if _player.mana<data.cost:return false
	var enemy:Dictionary={}
	if data.has("summon"):
		if not _can_summon(_player,"host"):
			_record("Invocação indisponível: saia da cidade, libere espaço ou espere seu lacaio desaparecer.","combat")
			return false
	elif data.has("heal"):
		if _player.hp>=_player.maxHp and not (data.get("cleanse",false) and (_player.afflictions.has("burn") or _player.afflictions.has("venom"))):return false
	elif data.has("manaGain"):
		if _player.mana>=_player.maxMana:return false
	elif not data.has("guard") and not data.has("evade"):
		enemy=_find_id(state.enemies,state.targetId)
		if enemy.is_empty() or not enemy.alive or state.possessions.has(enemy.id) or not _within_range(_point(_player),_point(enemy),data.reach):
			_record("Selecione um inimigo dentro do alcance.","combat")
			return false
	if data.has("possess") and not _can_possess(enemy,"host"):
		_record("Possessão só domina criaturas comuns; aguarde o fim da possessão anterior.","combat")
		return false
	_practice_lineage(_player,enemy,data)
	_player.mana-=data.cost
	state.classCooldowns[id]=data.delay
	state.cooldowns.skill=1.0
	if data.has("summon"):
		_summon(_player,"host",data.summon)
		state.effects[-1].visualSpellId=id
		return true
	if data.has("possess"):
		_possess(enemy,"host",data.possess,_player.attack)
		state.effects[-1].visualSpellId=id
		_clear_combat_target()
		return true
	if data.has("manaGain"):
		var restored:int=mini(_player.maxMana-_player.mana,maxi(1,roundi(_player.maxMana*float(data.manaGain))))
		_player.mana+=restored
		_effect("heal",_player,"+%d mana"%restored)
		state.effects[-1].visualSpell=str(data.get("element","lightning"))
		state.effects[-1].visualSpellId=id
		return true
	if data.has("evade"):
		state.cooldowns.evade=maxf(state.cooldowns.evade,data.evade)
		_effect("heal",_player,data.short)
		state.effects[-1].visualSpell=str(data.get("element","shadow"))
		state.effects[-1].visualSpellId=id
		return true
	if data.has("heal"):
		if data.get("cleanse",false):
			_player.afflictions.erase("burn")
			_player.afflictions.erase("venom")
		var healed:int=mini(_player.maxHp-_player.hp,maxi(1,roundi(_player.maxHp*float(data.heal))))
		_player.hp+=healed
		_effect("heal",_player,"+%d"%healed)
		state.effects[-1].visualSpell="heal"
		state.effects[-1].visualSpellId=id
		_tag_motion(state.effects[-1],"hero","heal",_player,_player)
		if healed>0 and (id!=Evolution.HEAL_ID or _lineage_threat(_player)):
			_practice_passive("arcane")
			if Evolution.staff_equipped(_player):_practice_mastery("staff")
		_record("Cura recuperou %d pontos de vida."%healed,"combat")
		return true
	if data.has("guard"):
		state.cooldowns.guard=maxf(state.cooldowns.guard,data.guard)
		_effect("heal",_player,"Guarda")
		state.effects[-1].visualSpell=str(data.get("element","earth"))
		state.effects[-1].visualSpellId=id
		return true
	_face(_player,_point(enemy))
	var center:Vector2i=_point(_player) if data.get("self_area",false) else _point(enemy)
	if data.get("racial",false) or _player.avatar.classId=="mystic" or data.element=="earth":
		state.effects.append({"kind":"rune_burst","element":data.element,"x":center.x,"y":center.y,"originX":_player.x,"originY":_player.y,"ttl":0.5,"area":int(data.get("area",0)),"text":""})
		state.effects[-1].visualSpellId=id
		_tag_motion(state.effects[-1],"hero","cast",_player,{"x":center.x,"y":center.y})
	else:
		_strike_effect(enemy,"ability")
		state.effects[-1].visualSpellId=id
		if data.id=="whirl":_effect("blast",_player)
	var raw:int=roundi((_player.attack*float(data.factor)+4)*float(Discipline.modifiers(_player).skill))
	if data.has("slow"):enemy.slow=maxf(enemy.slow,float(data.slow))
	if data.has("stun"):_stun_enemy(enemy,float(data.stun))
	var dealt:int=_element_hit(enemy,raw,"skill",data.element,true)
	if data.has("leech") and dealt>0 and state.notice==null:
		var healed:int=mini(_player.maxHp-_player.hp,roundi(dealt*float(data.leech)))
		_player.hp+=healed
		_effect("heal",_player,"+%d"%healed)
	_spell_splash(enemy,center,data,raw)
	if data.get("racial",false):
		if dealt>0 and data.element!="physical" and Evolution.staff_equipped(_player):_practice_weapon_hit("staff")
		return true
	var branch:String=_weapon_branch()
	_practice_weapon_hit(branch,2)
	if dealt>0:
		_practice_technique(branch)
		if data.level>=20: _practice_technique(branch,true)
		_practice_discipline(branch,"technique")
	return true

# Development adapter: vocation IDs have a separate, class-checked combat path.
# Not exposed in the released UI until all special behaviors and migration pass.
func cast_vocation_skill(id:String)->bool:
	if state.is_empty():return false
	return cast_vocation_for(_player,state.cooldowns,state.classCooldowns,state.targetId,"host",id)

# Both solo and guest casts use the same authoritative validation and execution.
func cast_vocation_for(hero:Dictionary,cds:Dictionary,spell_cds:Dictionary,target:Variant,owner:String,id:String)->bool:
	if state.is_empty() or state.notice!=null or float(cds.get("skill",0))>0 or _has_status(hero,"shock"):return false
	var host:bool=owner=="host"
	if not host and not hero.get("avatar",{}).get("vocationMode",false):return false
	var race:String=str(hero.avatar.get("race","human"))
	var class_id:String=str(hero.avatar.get("classId","guardian"))
	var spec:Dictionary=Vocations.ability(race,class_id,id)
	if spec.is_empty() or hero.level<int(spec.level) or hero.mana<int(spec.cost):return false
	if not Vocations.allows_weapon(class_id,str(Content.ITEMS[hero.equipment.weapon].get("branch",""))) or float(spell_cds.get(id,0))>0:return false
	var behavior:String=str(spec.behavior)
	# Do not silently replace a signature special move with generic damage.
	if not VocationCombat.supports(spec):return false
	var mods:Dictionary=VocationCombat.modifiers(spec)
	var origin:Vector2i=_point(hero)
	var aim:Vector2i=origin
	var hits:Array=[]
	var shape:String=str(spec.shape)
	var summon_spec:Dictionary=_vocation_summon_spec(behavior)
	var dash_cell:Vector2i=NO_TILE
	var special_cell:Vector2i=NO_TILE
	if shape=="self":
		if mods.has("heal") and hero.hp>=hero.maxHp:return false
		if not summon_spec.is_empty():
			if not _can_summon(hero,owner) or _vocation_summon_cells(hero).size()<int(summon_spec.get("count",1)):return false
		elif behavior in ["wall","teleport"]:
			if _town():return false
			var forward:Vector2i={"up":Vector2i.UP,"down":Vector2i.DOWN,"left":Vector2i.LEFT,"right":Vector2i.RIGHT}.get(hero.facing,Vector2i.DOWN)
			for distance in range(1,2 if behavior=="wall" else 4):
				var next:Vector2i=origin+forward*distance
				if not _vocation_safe_cell(next):break
				special_cell=next
			if special_cell==NO_TILE:return false
		elif behavior=="form":
			if _town() or float(cds.get("formReady",0))>0:return false
		elif behavior=="sacrifice":
			if _town() or hero.hp<=ceili(hero.maxHp*.12):return false
		elif behavior in ["rage","elixir"]:
			if _town():return false
		elif not (mods.has("guard") or mods.has("evade") or mods.has("heal")):return false
	else:
		if _town():return false
		var selected:Dictionary=_find_id(state.enemies,target)
		var primary:String=""
		if shape!="self_circle":
			if not _racial_target(selected):return false
			aim=_point(selected)
			primary=str(selected.id)
		hits=VocationCombat.targets(spec,origin,aim,state.enemies,Callable(self,"_racial_target"),Callable(self,"_line_of_sight"),primary)
		if hits.is_empty():return false
		if behavior=="possess" and not _can_possess(hits[0],owner):return false
		if behavior=="spectral_volley":
			if not _can_summon(hero,owner) or _vocation_summon_cells(hero).size()<2:return false
		if behavior in ["dash","root_dash","dash_push"]:
			dash_cell=_vocation_dash_cell(origin,aim)
			if dash_cell==NO_TILE:return false
	if host:cancel_charge()
	hero.mana-=int(spec.cost)
	spell_cds[id]=float(spec.delay)
	cds.skill=1.0
	if shape=="self":
		if not summon_spec.is_empty():
			_summon(hero,owner,summon_spec)
			if int(summon_spec.get("count",1))>1:_summon(hero,owner,summon_spec,owner+":2")
			state.effects[-1].visualSpellId=id
			return true
		if behavior=="wall":
			state.vocationWalls=state.vocationWalls.filter(func(w):return w.get("owner","host")!=owner)
			state.vocationWalls.append({"x":special_cell.x,"y":special_cell.y,"left":4.0,"owner":owner})
			_effect("skill",{"x":special_cell.x,"y":special_cell.y},"Muralha")
			return true
		if behavior=="teleport":
			if host:_clear_motion()
			hero.x=special_cell.x
			hero.y=special_cell.y
			if host:
				_discover()
				_check_rescue_return()
			_effect("heal",hero,"Teletransporte")
			state.effects[-1].visualSpell="light"
			return true
		if behavior=="form":
			cds.form=8.0
			cds.formReady=65.0
			hero.formLock=65.0
		if behavior=="rage":cds.vocationRage=6.0
		if behavior=="sacrifice":
			hero.hp-=ceili(hero.maxHp*.12)
			cds.vocationRage=8.0
		if behavior=="elixir":
			cds.vocationRage=4.0
			hero.hp=mini(hero.maxHp,hero.hp+roundi(hero.maxHp*.10))
		if mods.has("guard"):cds.guard=maxf(cds.guard,float(mods.guard))
		if mods.has("evade"):cds.evade=maxf(cds.evade,float(mods.evade))
		if mods.has("heal"):hero.hp=mini(hero.maxHp,hero.hp+maxi(1,roundi(hero.maxHp*float(mods.heal))))
		_effect("heal",hero,spec.name)
		state.effects[-1].visualSpell=str(spec.element)
		state.effects[-1].visualSpellId=id
		return true
	cds.combat=maxf(cds.combat,4.0)
	if behavior=="trap":
		state.vocationTraps=state.vocationTraps.filter(func(t):return t.get("owner","host")!=owner)
		state.vocationTraps.append({"x":aim.x,"y":aim.y,"left":6.0,"arm":.35,"damage":maxi(1,roundi(hero.attack*float(spec.factor))),"id":id,"owner":owner})
		_effect("skill",{"x":aim.x,"y":aim.y},"Armadilha")
		return true
	if behavior=="spectral_volley":
		var archer:Dictionary={"name":"Arqueiro espectral","duration":5.0,"factor":.22,"race":"undead","element":"shadow","range":4,"classId":"scout"}
		_summon(hero,owner,archer)
		_summon(hero,owner,archer,owner+":2")
	if behavior=="possess":
		_possess(hits[0],owner,6.0,hero.attack)
		state.effects[-1].visualSpellId=id
		if host:_clear_combat_target()
		return true
	if dash_cell!=NO_TILE and dash_cell!=origin:
		if host:_clear_motion()
		hero.x=dash_cell.x
		hero.y=dash_cell.y
		if host:
			_discover()
			_check_rescue_return()
	if aim!=origin:_face(hero,aim)
	var center:Vector2i=origin if shape=="self_circle" else aim
	var cells:Array=[]
	if shape in ["self_circle","target_circle","line","cone"]:
		for cell in Vocations.footprint(spec,origin,aim,Rect2i(0,0,int(_terrain.width),int(_terrain.height))):
			if _line_of_sight(origin,cell) and (shape!="target_circle" or _line_of_sight(center,cell)):
				cells.append({"x":cell.x,"y":cell.y})
	state.effects.append({"kind":"rune_burst","element":spec.element,"x":center.x,"y":center.y,"originX":origin.x,"originY":origin.y,"ttl":0.5,"area":int(spec.radius),"text":"","visualSpellId":id,"vocationCells":cells})
	_tag_motion(state.effects[-1],"hero" if host else "party:"+owner,"shot" if class_id=="scout" else ("cast" if class_id=="mystic" else "strike"),hero,{"x":center.x,"y":center.y})
	var map_id:String=state.mapId
	for i in hits.size():
		if state.mapId!=map_id or state.notice!=null:break
		var foe:Dictionary=hits[i]
		if not _racial_target(foe):continue
		var fraction:float=float(foe.hp)/maxf(1.0,float(foe.maxHp))
		var factor:float=VocationCombat.boss_factor(VocationCombat.damage_factor(spec,i,fraction),Biomes.control_factor(foe))
		var raw:int=maxi(1,roundi((hero.attack*factor+4.0)*(1.12 if float(cds.get("vocationRage",0))>0 else 1.0)))
		if not host and float(cds.get("form",0))>0 and str(spec.element) in Evolution.form(hero).get("elements",[]):raw=roundi(raw*float(Evolution.form(hero).get("power",1.0)))
		if behavior=="charged" and _distance(origin,_point(foe))>=4:raw=roundi(raw*1.12)
		if behavior in ["zone","gravity_zone","storm","spectral_volley"]:raw=roundi(raw*.70)
		if behavior=="pierce" and Biomes.control_factor(foe)<1.0:raw=roundi(raw*1.08)
		if float(_vocation_marks.get(str(foe.id),0))>float(state.time):
			raw=roundi(raw*1.10)
			_vocation_marks.erase(str(foe.id))
		if mods.has("slow"):foe.slow=maxf(float(foe.slow),float(mods.slow)*Biomes.control_factor(foe))
		if mods.has("stun"):_stun_enemy(foe,float(mods.stun))
		var dealt:int=_element_hit(foe,raw,"skill",str(spec.element),true,i==0 and host,host)
		if state.mapId==map_id and state.notice==null and _racial_target(foe):
			if behavior=="mark":_vocation_marks[str(foe.id)]=float(state.time)+6.0
			if behavior=="bleed":_apply_enemy_affliction(foe,"bleed",3.0,maxi(1,roundi(raw*.08)))
			if behavior=="root_dash":foe.slow=maxf(float(foe.slow),3.0*Biomes.control_factor(foe))
			if behavior in ["knockback","wave","dash_push","pull"]:_vocation_displace(foe,behavior=="pull",_point(hero))
		if i==0 and mods.has("leech") and dealt>0 and state.mapId==map_id and state.notice==null:
			hero.hp=mini(hero.maxHp,hero.hp+mini(roundi(dealt*float(mods.leech)),ceili(hero.maxHp*.10)))
	if state.mapId==map_id and state.notice==null and behavior in ["zone","gravity_zone","storm"]:
		_vocation_zones=_vocation_zones.filter(func(z):return z.get("owner","host")!=owner)
		_vocation_zones.append({"owner":owner,"map":map_id,"x":center.x,"y":center.y,"radius":int(spec.radius),"element":str(spec.element),"behavior":behavior,"damage":maxi(1,roundi(hero.attack*float(spec.factor)*.16)),"pulses":3,"wait":1.0,"id":id})
	return true


# Transient encounter markers never enter the save payload.
var _vocation_marks:Dictionary={}
var _vocation_zones:Array=[]
func _tick_vocation_zones(dt:float)->void:
	for id in _vocation_marks.keys():
		if float(_vocation_marks[id])<=float(state.time):_vocation_marks.erase(id)
	for zone in _vocation_zones.duplicate():
		if zone.map!=state.mapId or int(zone.pulses)<=0:
			_vocation_zones.erase(zone)
			continue
		zone.wait=float(zone.wait)-dt
		if float(zone.wait)>0:continue
		zone.wait=1.0
		zone.pulses=int(zone.pulses)-1
		var center:=Vector2i(int(zone.x),int(zone.y))
		state.effects.append({"kind":"rune_burst","element":zone.element,"x":center.x,"y":center.y,"originX":center.x,"originY":center.y,"ttl":.5,"area":int(zone.radius),"text":"","visualSpellId":zone.id})
		var count:int=0
		for foe in state.enemies.duplicate():
			if not _racial_target(foe) or not _within_range(center,_point(foe),int(zone.radius)) or not _line_of_sight(center,_point(foe)):continue
			if zone.behavior=="gravity_zone":foe.slow=maxf(float(foe.slow),1.5*Biomes.control_factor(foe))
			_element_hit(foe,maxi(1,roundi(VocationCombat.boss_factor(float(zone.damage),Biomes.control_factor(foe)))),"skill",str(zone.element),false,false,zone.get("owner","host")=="host")
			if state.mapId!=zone.map or state.notice!=null:return
			count+=1
			if count>=VocationCombat.MAX_HITS:break

func clear_vocation_owner(owner:String)->void:
	for slot in state.get("summons",{}).keys():
		if state.summons[slot].owner==owner:state.summons.erase(slot)
	for id in state.get("possessions",{}).keys():
		if state.possessions[id].owner==owner:state.possessions.erase(id)
	state.vocationWalls=state.get("vocationWalls",[]).filter(func(w):return w.get("owner","host")!=owner)
	state.vocationTraps=state.get("vocationTraps",[]).filter(func(t):return t.get("owner","host")!=owner)
	_vocation_zones=_vocation_zones.filter(func(z):return z.get("owner","host")!=owner)

func _vocation_summon_spec(behavior:String)->Dictionary:
	match behavior:
		"summon_skeleton":return {"name":"Esqueleto invocado","duration":12.0,"factor":.45,"race":"undead","element":"shadow"}
		"summon_army":return {"name":"Soldado dos mortos","duration":15.0,"factor":.38,"race":"undead","element":"shadow","count":2}
		"summon_wood":return {"name":"Guardião da floresta","duration":12.0,"factor":.48,"race":"sylvan","element":"earth"}
		"summon_golem":return {"name":"Golem de granito","duration":14.0,"factor":.52,"race":"forgekin","element":"earth"}
		"summon_clone":return {"name":"Clone da penumbra","duration":8.0,"factor":.38,"race":"veiled","element":"shadow"}
		"summon_machine":return {"name":"Autômato","duration":12.0,"factor":.45,"race":"goblin","element":"physical"}
		"summon_infernal":return {"name":"Lacaio infernal","duration":12.0,"factor":.48,"race":"demon","element":"fire"}
		_:return {}

func _tick_vocation_objects(dt:float)->void:
	var map_id:String=state.mapId
	for wall in state.get("vocationWalls",[]).duplicate():
		wall.left=float(wall.left)-dt
		if wall.left<=0:state.vocationWalls.erase(wall)
	for trap in state.get("vocationTraps",[]).duplicate():
		trap.left=float(trap.left)-dt
		trap.arm=maxf(0.0,float(trap.arm)-dt)
		if trap.left<=0:
			state.vocationTraps.erase(trap)
			continue
		if trap.arm>0:continue
		for foe in state.enemies.duplicate():
			if not _racial_target(foe) or _point(foe)!=_point(trap):continue
			state.vocationTraps.erase(trap)
			_stun_enemy(foe,.8)
			_effect("skill",foe,"Armadilha ativada")
			_element_hit(foe,int(trap.damage),"skill","physical",false,false,trap.get("owner","host")=="host")
			if state.mapId!=map_id or state.notice!=null:return
			break

func _vocation_summon_cells(hero:Dictionary)->Array[Vector2i]:
	var cells:Array[Vector2i]=[]
	for d in DIRECTIONS:
		var cell:Vector2i=_point(hero)+d
		if _vocation_safe_cell(cell):cells.append(cell)
	return cells

func _vocation_safe_cell(cell:Vector2i,ignore:String="")->bool:
	if not _walkable(cell) or _occupied(cell,ignore) or cell==_point(_player):return false
	for exit in _terrain.exits:
		if _point(exit)==cell:return false
	for feature in _terrain.get("features",[]):
		if _point(feature)==cell:return false
	for summon in state.summons.values():
		if _point(summon)==cell:return false
	for guest in state.get("party",[]):
		if _point(guest)==cell:return false
	return true

func _vocation_dash_cell(origin:Vector2i,aim:Vector2i)->Vector2i:
	if _distance(origin,aim)==1:return origin
	var current:Vector2i=origin
	for step in 2:
		var best:Vector2i=current
		for d in DIRECTIONS:
			var cell:Vector2i=current+d
			if _vocation_safe_cell(cell) and _distance(cell,aim)<_distance(best,aim):best=cell
		if best==current:break
		current=best
		if _distance(current,aim)==1:return current
	return NO_TILE

func _vocation_displace(foe:Dictionary,pull:bool,player_pos:Vector2i)->void:
	if Biomes.control_factor(foe)<.99 or foe.get("elite",false) or foe.get("rare",false) or foe.get("rank","") not in ["pawn","minion"]:return
	var origin:Vector2i=_point(foe)
	var direction:Vector2i=Vocations.direction(player_pos,origin)
	var cell:Vector2i=origin-direction if pull else origin+direction
	if cell==player_pos or not _vocation_safe_cell(cell,str(foe.id)):return
	foe.x=cell.x
	foe.y=cell.y

func skill() -> bool:
	return cast_skill(_player.get("selectedSkill","basic")) if not state.is_empty() else false


func skill_data(branch: String) -> Dictionary:
	if branch=="basic":
		var weapon: String = _weapon_branch()
		var branch_spec: Dictionary = Content.BRANCHES[weapon]
		var combat: Dictionary = Content.CLASSES[_player.combatClass]
		return _discipline_skill({"name":combat.skillName,"short":{"sword":"Escudo","bow":"Tiro","staff":"Pulso"}.get(weapon,branch_spec.short),"description":combat.skillDescription,"branch":weapon,"cost":combat.skillCost,"delay":combat.skillDelay,"reach":1 if _player.range==1 else 5,"rank":0})
	if not _skill_compatible(branch) or int(_player.skills.get(branch,0))<1:
		return {}
	var spec: Dictionary = Content.BRANCHES[branch]
	return _discipline_skill({"name":spec.skill,"short":spec.short,"description":spec.description,"branch":branch,"cost":spec.cost,"delay":spec.delay,"reach":spec.reach,"rank":int(_player.skills[branch])})


func cast_skill(branch: String) -> bool:
	if state.is_empty() or state.notice != null or state.cooldowns.skill > 0:
		return false
	if _has_status(_player,"shock"):
		_record("Choque: aguarde o efeito passar para usar técnicas.")
		return false
	var ability: Dictionary = skill_data(branch)
	if ability.is_empty():
		return false
	if _player.mana < ability.cost:
		_record("Mana insuficiente.")
		return false
	var enemy: Dictionary = _target_or_nearest()
	if enemy.is_empty() or not _within_range(_point(_player), _point(enemy), ability.reach):
		_record("Aproxime-se de um alvo para usar a habilidade.")
		return false
	_face(_player, _point(enemy))
	_player.mana -= ability.cost
	state.cooldowns.skill = ability.delay
	state.cooldowns.attack = maxf(state.cooldowns.attack, 0.25)
	var rank: int = ability.rank
	var damage: int = roundi(_player.attack * 1.7) + 4 + rank * 3
	if _player.element == "heal":
		_player.hp = mini(_player.maxHp, _player.hp + _player.attack)
		_effect("heal", _player, "+%d" % _player.attack)
	elif _player.element == "ice":
		enemy.slow = 6.0
	elif _player.element in ["fire", "lightning", "shadow"]:
		damage += _player.attack / 2
	var skill_factor:float=Discipline.modifiers(_player).skill
	damage=roundi(damage*skill_factor)
	match ability.branch:
		"sword", "shield", "axe", "greatsword":
			_stun_enemy(enemy,2.0 + rank * 0.12)
		"bow", "crossbow", "spear", "dagger":
			enemy.slow = 3.0
		"staff":
			pass
	if ability.branch in ["staff", "greatsword", "axe"] or (ability.branch in ["bow", "crossbow", "dagger"] and rank > 0):
		for other in state.enemies:
			if other.id != enemy.id and other.alive and not Biomes.neutral(other) and _within_range(_point(enemy), _point(other), 2):
				_element_hit(other, roundi((_player.attack + 4 + rank * 2)*skill_factor), "skill", Rules.weapon_element(_player.element), false)
	_strike_effect(enemy, "ability")
	var dealt:int=_element_hit(enemy, damage, "skill", Rules.weapon_element(_player.element), true)
	_practice_weapon_hit(str(ability.branch),3)
	if ability.branch!="staff": _practice_passive("arcane")
	if branch!="basic":
		_practice_technique(branch)
		if dealt>0: _practice_discipline(branch,"technique")
	if enemy.alive:
		_target_enemy(enemy)
	return true


# Practice is separate from character XP. Only successful combat actions train.
static func mastery_required(rank: int) -> int:
	return ceili(20.0*pow(1.10,clampi(rank,0,MASTERY_CAP)))

static func technique_required(rank: int) -> int:
	return 5+3*rank

static func advanced_required(rank: int) -> int:
	return 4+4*rank

static func passive_required(rank: int) -> int:
	return 20+12*rank

func _sync_unlocks(silent: bool = false) -> void:
	for id in Content.BRANCHES:
		if int(_player.skills.get(id,0))==0 and _player.level>=10 and int(_player.mastery.get(id,0))>=5:
			_player.skills[id]=1
			if not silent: _record("Técnica aprendida: "+Content.BRANCHES[id].skill,"reward")
		if int(_player.advancedRanks.get(id,0))==0 and _player.level>=20 and int(_player.mastery.get(id,0))>=10 and int(_player.skills.get(id,0))>=3:
			_player.advancedRanks[id]=1
			if not silent: _record("Técnica avançada aprendida: "+Content.ADVANCED[id].name,"reward")

func _practice_mastery(branch: String, amount: int = 1) -> void:
	if not Content.BRANCHES.has(branch) or amount<=0 or _player.mastery[branch]>=MASTERY_CAP:
		return
	_player.masteryPractice[branch]+=amount
	var advanced := false
	while _player.mastery[branch]<MASTERY_CAP and _player.masteryPractice[branch]>=mastery_required(_player.mastery[branch]):
		_player.masteryPractice[branch]-=mastery_required(_player.mastery[branch])
		_player.mastery[branch]+=1
		advanced=true
		_record("Maestria em %s: %d." % [Content.BRANCHES[branch].name,_player.mastery[branch]],"reward")
	if _player.mastery[branch]>=MASTERY_CAP: _player.masteryPractice[branch]=0
	if advanced:
		_sync_unlocks()
		_update_stats()

func _practice_technique(branch: String, advanced: bool = false) -> void:
	var ranks: Dictionary = _player.advancedRanks if advanced else _player.skills
	var practice: Dictionary = _player.advancedPractice if advanced else _player.techniquePractice
	var cap: int = ADVANCED_CAP if advanced else TECHNIQUE_CAP
	var rank: int = int(ranks.get(branch,0))
	if rank<1 or rank>=cap: return
	practice[branch]+=1
	var required: int = advanced_required(rank) if advanced else technique_required(rank)
	if practice[branch]>=required:
		practice[branch]-=required
		ranks[branch]=rank+1
		if ranks[branch]>=cap: practice[branch]=0
		_record("%s · grau %d." % [Content.ADVANCED[branch].name if advanced else Content.BRANCHES[branch].skill,rank+1],"reward")
		_sync_unlocks()
		_update_stats()

func _practice_passive(id: String, amount: int = 1) -> void:
	var rank: int = int(_player.passives.get(id,0))
	if not Content.PASSIVES.has(id) or amount<=0 or rank>=Content.PASSIVES[id].max: return
	_player.passivePractice[id]+=amount
	if _player.passivePractice[id]>=passive_required(rank):
		_player.passivePractice[id]-=passive_required(rank)
		_player.passives[id]=rank+1
		if _player.passives[id]>=Content.PASSIVES[id].max: _player.passivePractice[id]=0
		_record("%s · grau %d." % [Content.PASSIVES[id].name,rank+1],"reward")
		_update_stats()

func _practice_weapon_hit(branch: String, amount: int = 1) -> void:
	_practice_mastery(branch,amount)
	if branch=="staff":
		_practice_passive("arcane")
	elif branch in ["bow","crossbow","spear"]:
		_practice_passive("precision")
	elif branch!="shield":
		_practice_passive("ferocity")


# A single active discipline across the entire character. Switching is a
# preparation decision, never a way to alternate advantages during combat.
func _discipline_skill(data:Dictionary)->Dictionary:
	var mods:Dictionary=Discipline.modifiers(_player)
	data.cost=ceili(float(data.cost)*float(mods.cost))
	data.delay=float(data.delay)*float(mods.delay)
	return data

func can_select_discipline()->bool:
	if state.is_empty(): return false
	if state.get("classCooldowns",{}).values().any(func(cd):return float(cd)>0):return false
	return _nearest_enemy(5).is_empty() and state.cooldowns.combat<=0 and state.cooldowns.attack<=0 and state.cooldowns.skill<=0 and state.cooldowns.advanced<=0

func select_discipline(branch:String,path:String)->bool:
	if not can_select_discipline():
		_record("Mude sua especialização longe dos inimigos, após a recarga.","info")
		return false
	if branch.is_empty() and path.is_empty():
		_player.discipline={}
	elif not _skill_compatible(branch) or Discipline.rank(_player,branch,path)<=0:
		return false
	else:
		_player.discipline={"branch":branch,"path":path}
	_update_stats()
	return true

func _practice_discipline(branch:String,path:String)->void:
	if not Discipline.eligible(_player,branch): return
	var before:int=Discipline.rank(_player,branch,path)
	var data:Dictionary=_player.disciplines[branch]
	if int(data[path])>=Discipline.limit(path): return
	data[path]+=1
	var after:int=Discipline.rank(_player,branch,path)
	if after>before:
		_record("Especialização: %s · grau %d." % [Discipline.name_of(branch,path),after],"reward")
		_update_stats()


func select_skill(branch: String) -> bool:
	if state.is_empty() or (branch != "basic" and (int(_player.skills.get(branch, 0)) == 0 or not _skill_compatible(branch))):
		return false
	_player.selectedSkill = branch
	_update_stats()
	return true


func _weapon_branch() -> String:
	return Content.ITEMS[_player.equipment.weapon].get("branch", "sword")


func _skill_compatible(branch: String) -> bool:
	return branch == _weapon_branch() or (branch == "shield" and _weapon_branch() == "sword" and _player.equipment.has("shield"))


func _can_equip(item: Dictionary) -> bool:
	if _player.avatar.get("vocationMode",false) and item.get("slot","")=="weapon" and not Vocations.allows_weapon(str(_player.avatar.classId),str(item.get("branch",""))):return false
	return _player.level >= item.get("level", 1) and int(_player.mastery.get(item.get("branch", ""), 0)) >= item.get("mastery", 0)


# One-way explicit conversion at a safe town. Preserve all historical items,
# mastery, quest progress and level; recompute only racial resource multipliers.
func can_adopt_vocation()->bool:
	if state.is_empty() or state.notice!=null or not _town() or bool(_player.avatar.get("vocationMode",false)):return false
	if float(state.cooldowns.get("combat",0))>0 or float(state.cooldowns.get("form",0))>0 or _player.injury.left>0:return false
	if not state.summons.is_empty() or not state.possessions.is_empty():return false
	if state.get("party",[]).size()>0:return false
	return not state.classCooldowns.values().any(func(cd):return float(cd)>0)

func adopt_vocation()->bool:
	if not can_adopt_vocation():return false
	var class_id:String=str(_player.avatar.classId)
	var ratings:Dictionary=Vocations.attributes(str(_player.avatar.race))
	var old_hp:int=maxi(1,int(_player.maxHp))
	var old_mana:int=maxi(1,int(_player.maxMana))
	var new_hp:int=maxi(1,roundi(old_hp*(1.0+(int(ratings.vida)-3)*.10)))
	var new_mana:int=maxi(1,roundi(old_mana*(1.0+(int(ratings.magia)-3)*.08)))
	var current_weapon:String=str(_player.equipment.weapon)
	if not Vocations.allows_weapon(class_id,str(Content.ITEMS[current_weapon].get("branch",""))):
		# Re-equip an owned compatible weapon, or provide a starter. Never sell
		# or delete a legacy item, including shields and other excluded weapons.
		var replacement:String=""
		for item_id in _player.inventory:
			var item:Dictionary=Content.ITEMS.get(item_id,{})
			if item.get("slot","")=="weapon" and Vocations.allows_weapon(class_id,str(item.get("branch",""))) and _can_equip(item):
				replacement=str(item_id)
				break
		if replacement.is_empty():
			replacement=str(Content.CLASSES[class_id].weapon)
			if not _player.inventory.has(replacement):_add_item(replacement,1)
		_player.equipment.weapon=replacement
	_player.hp=clampi(roundi(float(_player.hp)/old_hp*new_hp),1,new_hp)
	_player.mana=clampi(roundi(float(_player.mana)/old_mana*new_mana),0,new_mana)
	_player.maxHp=new_hp
	_player.maxMana=new_mana
	_player.avatar.vocationMode=true
	_clear_action()
	_update_stats()
	_record("Sua vocação foi adotada. Inventário, nível e maestrias preservados.","reward")
	return true


func use_item(id: String) -> bool:
	if state.is_empty():
		return false
	if id=="torch":
		return toggle_torch()
	if not _player.inventory.has(id):
		return false
	var item: Dictionary = Content.ITEMS[id]
	if item.kind == "equipment":
		if not _can_equip(item):
			_record("É preciso atingir o nível e a maestria exigidos.")
			return false
		if _player.equipment.get(item.slot) == id:
			return false
		_player.equipment[item.slot] = id
		_update_stats()
		_record("%s equipado." % item.name, "loot")
		return true
	if item.kind == "rune":
		return select_rune(id)
	if item.kind != "consumable":
		return false
	if item.get("cleanse",false):
		return _use_antidote(id)
	var heals: bool = item.has("heal")
	var cooldown: String = "healthPotion" if heals else "manaPotion"
	if float(state.cooldowns.get(cooldown,0))>0:
		_record("A poção ainda está recarregando.")
		return false
	var attribute: String = "hp" if heals else "mana"
	var limit: int = _player.maxHp if heals else _player.maxMana
	if _player[attribute] == limit:
		_record("Sua vida já está cheia." if heals else "Sua mana já está cheia.")
		return false
	_remove_item(id)
	_hunt_supply(id)
	state.cooldowns[cooldown] = 8.0 if heals else 6.0
	var recovered: int = mini(limit - _player[attribute], roundi(float(item.heal if heals else item.mana)*(1.0+_artifact("heal_bonus" if heals else "mana_bonus"))))
	_player[attribute] += recovered
	if heals and _player.injury.left>0:
		_player.injury.left=maxf(0,float(_player.injury.left)-12.0)
		if _player.injury.left<=0:_player.injury.kind=""
	_effect("heal", _player, "+%d" % recovered)
	_record("%s usada." % item.name, "loot")
	return true


func unequip(slot: String) -> bool:
	if slot in ["weapon","armor"] or not _player.equipment.has(slot): return false
	_player.equipment.erase(slot)
	_update_stats()
	_record("Equipamento removido: "+str(Content.GEAR_SLOTS[slot]))
	return true


func buy(id: String) -> bool:
	if state.is_empty() or state.notice == null or state.notice.kind != "shop":
		return false
	var merchant: String=str(state.notice.get("merchant",""))
	if id not in Lore.shop_items(merchant,Content.SHOP_ITEMS) or not Content.ITEMS.has(id): return false
	var item: Dictionary=Content.ITEMS[id]
	var price: int=Lore.buy_price(merchant,id,item,_player)
	if price<=0 or _player.gold<price:
		_record("Você precisa de mais moedas.")
		return false
	_player.gold-=price
	_add_item(id,1)
	_record("Você comprou %s por %d moedas." % [item.name.to_lower(),price],"loot")
	return true


func sell(id: String) -> bool:
	if state.is_empty() or state.notice == null or state.notice.kind != "shop" or not _player.inventory.has(id):
		return false
	var item: Dictionary = Content.ITEMS[id]
	if not Content.CITY.matches(str(state.notice.get("merchant","")),id,item): return false
	if not item.has("sell") or (id in _player.equipment.values() and _player.inventory[id] <= 1) or _quest_item_reserved(id):
		return false
	var price: int=Lore.sell_price(str(state.notice.get("merchant","")),id,item)
	_remove_item(id)
	_player.gold+=price
	_record("Você vendeu %s por %d moedas." % [item.name.to_lower(),price],"loot")
	return true


func dismiss_notice() -> void:
	if not state.is_empty():
		state.notice = null


func save() -> Dictionary:
	if state.is_empty():
		return {}
	var snapshot:Dictionary={
		"version": SAVE_VERSION, "cityLayoutRevision": 2, "mapId": state.mapId, "player": _player, "quest": _quest,
		"worlds": _worlds, "log": state.log, "nextLootId": _next_loot_id,
	}.duplicate(true)
	for map in snapshot.worlds.values():
		for enemy in map.enemies: AI.reset(enemy)
	var active:Dictionary=snapshot.player.get("adventure",{}).get("active",{})
	if active.has("enemy"): AI.reset(active.enemy)
	return snapshot


func restore(value: Variant) -> bool:
	var saved = value
	if value is String:
		var json = JSON.new()
		if json.parse(value) != OK:
			return false
		saved = json.data
	if not saved is Dictionary or not (saved.get("version") == 1 or saved.get("version") == 2 or saved.get("version") == 3 or saved.get("version") == 4 or saved.get("version") == 5 or saved.get("version") == 6 or saved.get("version") == 7 or saved.get("version") == 8 or saved.get("version") == 9 or saved.get("version") == 10 or saved.get("version") == 11 or saved.get("version") == 12 or saved.get("version") == 13 or saved.get("version") == SAVE_VERSION):
		return false
	saved = saved.duplicate(true)
	var old_version: int = int(saved.version)
	# Old saves keep their invested ranks. The retired pool is archived, never spent.
	if saved.get("version") == 1 and saved.get("player") is Dictionary and saved.get("worlds") is Dictionary and saved.get("quest") is Dictionary:
		var old_player: Dictionary = saved.player
		old_player.points = maxi(0, (int(old_player.get("level", 1)) - 1) * 3)
		old_player.mastery = {"sword": 0, "bow": 0, "staff": 0, "shield": 0}
		old_player.skills = {}
		old_player.selectedSkill = "basic"
		saved.quest.expeditions = {}
		for id in Content.MAPS:
			if not saved.worlds.has(id):
				saved.worlds[id] = {"enemies": _map_spawns(Content.MAPS[id]), "loot": []}
		saved.version = SAVE_VERSION
	if saved.get("player") is Dictionary and saved.get("worlds") is Dictionary:
		if old_version<13: _migrate_city_positions(saved)
		var player: Dictionary = saved.player
		# Preserve the achieved levels and the fraction of progress, not the old costs.
		if old_version < 14:
			if _nonnegative_integer(player.get("level")) and player.level>=1 and _nonnegative_integer(player.get("xp")) and _nonnegative_integer(player.get("nextXp")):
				var n: int = int(player.level)-1
				var old_threshold: int = int(player.nextXp)
				if old_threshold in [44+22*n,44+24*n+floori(0.42*n*n),_level_threshold(int(player.level))] and player.xp<old_threshold:
					player.nextXp = _level_threshold(int(player.level))
					player.xp = mini(player.nextXp-1,floori(float(player.xp)/old_threshold*player.nextXp))
			if player.get("mastery") is Dictionary and player.get("masteryPractice") is Dictionary:
				for branch in player.mastery:
					if not _nonnegative_integer(player.mastery[branch]): continue
					var rank: int = int(player.mastery[branch])
					if rank>=MASTERY_CAP: continue
					var previous: int = 8+2*rank+floori(0.08*rank*rank)
					var practice: int = clampi(int(player.masteryPractice.get(branch,0)),0,previous-1)
					player.masteryPractice[branch]=floori(float(practice)/previous*mastery_required(rank))
		_prepare_player(player)
		for id in Content.MAPS:
			var map: Dictionary = Content.MAPS[id]
			if not saved.worlds.has(id):
				saved.worlds[id] = {"enemies": _map_spawns(map), "loot": []}
			elif old_version < 8 and saved.worlds[id] is Dictionary and saved.worlds[id].get("enemies") is Array and saved.worlds[id].enemies.size() == int(map.base_enemy_count):
				# Append stable spawns; never reset/reorder the originals.
				saved.worlds[id].enemies.append_array(_map_spawns(map).slice(int(map.base_enemy_count)))
			if old_version < 12 and not _migrate_biomes(map,saved.worlds[id],old_version):
				return false
			var extra_count:int=int(map.get("race_spawn_count",0))
			var civ_count:int=int(map.get("civilization_spawn_count",0))
			var territory_count:int=int(map.get("territory_spawn_count",0))
			if extra_count>0 and saved.worlds[id] is Dictionary and saved.worlds[id].get("enemies") is Array:
				var count:int=saved.worlds[id].enemies.size()
				if count in [map.enemies.size()-extra_count,map.enemies.size()-civ_count,map.enemies.size()-territory_count,map.enemies.size()-civ_count-territory_count] and count<map.enemies.size():
					saved.worlds[id].enemies.append_array(_map_spawns(map).slice(count))
			# Rank balance changed without changing the save schema or spawn order.
			if not _migrate_minions(map,saved.worlds[id]):return false
		saved.version = SAVE_VERSION
	var map_id = saved.get("mapId")
	if int(saved.get("cityLayoutRevision",0))<2 and Content.MAPS.has(map_id) and saved.get("player") is Dictionary:
		_migrate_city_layout(saved)
	if not Content.MAPS.has(map_id) or not _valid_player(Content.MAPS[map_id], saved.get("player")):
		return false
	var quest = saved.get("quest")
	if not quest is Dictionary or not quest.get("stage") in ["available", "hunt", "warden", "complete"]:
		return false
	if not _nonnegative_integer(quest.get("kills")) or quest.kills > 3 or not quest.get("bossDefeated") is bool:
		return false
	if not quest.get("expeditions") is Dictionary:
		return false
	for id in quest.expeditions:
		var progress = quest.expeditions[id]
		if not Content.QUESTS.has(id) or not progress is Dictionary or not progress.get("stage") in ["hunt", "complete"] or not _nonnegative_integer(progress.get("kills")):
			return false
		# v3 crypt demanded six kills despite five spawns. Preserve finished quests.
		progress.kills = mini(int(progress.kills),int(Content.QUESTS[id].count))
		if progress.stage=="complete":
			progress.kills = Content.QUESTS[id].count
	var log = saved.get("log")
	if not log is Array or log.size() > 10 or not _nonnegative_integer(saved.get("nextLootId")) or saved.nextLootId < 1:
		return false
	for entry in log:
		if not entry is Dictionary or not entry.get("text") is String or not entry.get("kind") is String:
			return false
	if not saved.get("worlds") is Dictionary:
		return false
	for id in Content.MAPS:
		if not _valid_world(Content.MAPS[id], saved.worlds.get(id)):
			return false
	# The input was deep-copied before migration and validation; no second
	# full-world copy is needed when ownership moves to this model.
	saved.player.avatar = _normalize_avatar(saved.player.avatar)
	saved.player.facing = _valid_facing(saved.player.get("facing"))
	saved.quest.title = QUEST_TITLE
	_load_state(saved)
	return true


func _migrate_city_layout(saved:Dictionary)->void:
	for id in Content.MAPS:
		var map:Dictionary=Content.MAPS[id]
		if not map.get("redesigned_city",false):continue
		var occupied:Dictionary=Content.CITY_IDENTITY.reserve(map)
		var cells:=Content.CITY_IDENTITY.reachable(map)
		var entities:Array=[]
		if saved.mapId==id:entities.append(saved.player)
		if saved.worlds.get(id) is Dictionary and saved.worlds[id].get("loot") is Array:entities.append_array(saved.worlds[id].loot)
		for e in entities:
			if not e is Dictionary or not _nonnegative_integer(e.get("x")) or not _nonnegative_integer(e.get("y")):continue
			var origin:=_point(e)
			if origin.x>=60 or origin.y>=42:continue
			if cells.has(origin) and not occupied.has(origin):continue
			var best:=_point(map.start)
			var distance:=2147483647
			for p:Vector2i in cells:
				if occupied.has(p):continue
				var score:int=(origin-p).length_squared()
				if score<distance:best=p;distance=score
			e.x=best.x;e.y=best.y


func _load_state(saved: Dictionary) -> void:
	_vocation_marks.clear()
	_vocation_zones.clear()
	_trap_times.clear()
	_siege_units=[]
	_siege_key=""
	_charge_target=""
	_charge_weapon=""
	_charged_for=0.0
	_worlds = saved.worlds
	_terrain = Content.MAPS[saved.mapId]
	_player = saved.player
	_prepare_player(_player)
	Discipline.normalize(_player)
	Allies.normalize(_player)
	Legends.normalize(_player)
	Trials.normalize(_player)
	_trial={}
	_trial_enemy={}
	_legendary_enemy={}
	_legendary_window=""
	for map_id in _worlds:
		for enemy in _worlds[map_id].enemies:
			_prepare_enemy_combat(enemy)
	_quest = saved.quest
	_next_loot_id = saved.nextLootId
	state = {
		"mapId": saved.mapId, "player": _player, "quest": _quest,
		"time": 0.0, "effects": [], "notice": null, "path": [], "targetId": null, "classCooldowns":{}, "summons":{}, "possessions":{}, "vocationWalls":[], "vocationTraps":[],
		"log": saved.log, "cooldowns": {"attack": 0.0, "skill": 0.0,"advanced":0.0,"dodge":0.0,"guard":0.0,"evade":0.0,"healthPotion":0.0,"manaPotion":0.0,"combat":0.0,"rune":0.0,"antidote":0.0,"weaponTrait":0.0},
		"enemies": _worlds[saved.mapId].enemies, "loot": _worlds[saved.mapId].loot,
	}
	state.cooldowns.formReady=float(_player.formLock)
	_reset_civilians()
	_update_politics()
	_sync_adventure()
	_place_ally()
	_recover_earned_artifacts()
	_movement_wait = 0
	_ambient_time = 0
	_remote_respawn_wait=0.0
	_clear_action()
	_repair_quests()
	_sync_unlocks(true)
	_update_stats()
	_grant_rune_starter()
	_discover()
	_update_quest()


func _normalize_avatar(avatar: Dictionary) -> Dictionary:
	var class_id = avatar.get("classId")
	var starter:String=str(avatar.get("starterWeapon",""))
	if starter in Lineages.STARTER_WEAPONS.values():class_id=Lineages.STARTER_WEAPONS.find_key(starter)
	var hero_name: String = str(avatar.get("name", "")).strip_edges().left(20)
	return {
		"name": "Andarilho" if hero_name.is_empty() else hero_name,
		"classId": class_id if Content.CLASSES.has(class_id) else "guardian",
		"race": Lore.race_id(avatar),
		"vocationMode":avatar.get("vocationMode",false)==true,
		"gender":str(avatar.get("gender","legacy")) if str(avatar.get("gender","legacy")) in ["male","female","legacy"] else "legacy",
		"heritage":Ancestry.variant(avatar.get("heritage","0")),
		"silhouette":str(avatar.get("silhouette","rugged")) if str(avatar.get("silhouette","rugged")) in ["rugged","graceful"] else "rugged",
		"trimStyle":str(avatar.get("trimStyle","plain")) if str(avatar.get("trimStyle","plain")) in ["plain","embroidered","contrast"] else "plain",
		"bodyType":str(avatar.get("bodyType","1")) if str(avatar.get("bodyType","1")) in ["0","1","2"] else "1",
		"skin": _color(avatar.get("skin"), "#c78662"),
		"hair": _color(avatar.get("hair"), "#3b2630"),
		"tunic": _color(avatar.get("tunic"), "#527d73"),
		"accent": _color(avatar.get("accent"), "#c69a62"),
		"eyes": _color(avatar.get("eyes"), "#b5c9b5"),
		"hairStyle": str(avatar.get("hairStyle","classic")) if avatar.get("hairStyle","classic") in ["classic","cropped","long","braid","bald","tied","crest","shaved"] else "classic",
		"detail": str(avatar.get("detail","none")) if avatar.get("detail","none") in ["none","beard","scar","circlet","cloak","earring","mark","brooch"] else "none",
	}


func _color(value: Variant, fallback: String) -> String:
	if value is Color:
		return "#" + value.to_html(false)
	if value is String and value.begins_with("#") and value.length() == 7 and Color.html_is_valid(value):
		return value
	return fallback


func _map_spawns(map: Dictionary) -> Array:
	var enemies: Array = []
	for spawn in map.enemies:
		var spec: Dictionary = Content.ENEMY_TYPES[spawn.type]
		var elite: bool = spawn.get("elite",false)
		var rank: String = Biomes.spawn_rank(spawn,spec)
		var hp: int = Biomes.spawn_hp(map,spawn,spec)
		var enemy := {
			"id": spawn.id, "type": spawn.type, "x": spawn.x, "y": spawn.y, "homeX": spawn.x, "homeY": spawn.y,
			"hp": hp, "maxHp": hp, "alive": true, "facing": "down","rank":rank,
			"moveWait": 0.25 + (enemies.size() % 3) * 0.13, "attackWait": 0.8, "stun": 0.0, "slow": 0.0, "respawn": 0.0, "afflictions":{},"shotTimer":0.0,"elementHits":0,
		}
		for key in ["optional_encounter","encounter_name","encounter_lore","trophy","art_type"]:
			if spawn.has(key): enemy[key]=spawn[key]
		if elite:
			enemy["elite"] = true
			enemy["elite_name"] = spawn.elite_name
			enemy["rare_loot"] = spawn.rare_loot
		enemies.append(enemy)
	return enemies


# v11 and earlier retain their original ordered records. Scale the old health
# fraction rather than healing wounded creatures or reviving quest guardians.
func _migrate_biomes(map: Dictionary, world: Variant, old_version: int) -> bool:
	if not world is Dictionary or not world.get("enemies") is Array: return false
	var canonical: Array = _map_spawns(map)
	var old: Array = world.enemies
	if map.get("race_spawn_count",0)>0 and old.size()<canonical.size(): canonical=canonical.slice(0,canonical.size()-int(map.race_spawn_count))
	if old.size()!=canonical.size() and (old_version==11 or old.size()!=int(map.legacy_enemy_count)): return false
	for i in old.size():
		var e = old[i]
		var spawn: Dictionary = canonical[i]
		if not e is Dictionary: return false
		for key in ["id","type","homeX","homeY","elite","elite_name","rare_loot"]:
			if e.get(key)!=spawn.get(key): return false
		var spec: Dictionary=Content.ENEMY_TYPES[spawn.type]
		var former_hp: int=roundi(float(spec.hp)*1.65) if spawn.get("elite",false) else int(spec.hp)
		var v11_hp: int=Biomes.v11_spawn_hp(map,map.enemies[i],spec)
		if not _nonnegative_integer(e.get("hp")) or not _nonnegative_integer(e.get("maxHp")) or e.maxHp<=0 or e.hp>e.maxHp or e.get("alive")!=(e.hp>0): return false
		if old_version==11:
			if e.maxHp!=v11_hp: return false
			for key in ["rank","optional_encounter","encounter_name","encounter_lore","trophy","art_type"]:
				var expected= "pawn" if key=="rank" and spawn.rank=="minion" else spawn.get(key)
				if e.get(key)!=expected: return false
		elif e.maxHp!=former_hp and e.maxHp!=v11_hp and e.maxHp!=spawn.maxHp: return false
		if e.maxHp!=spawn.maxHp:
			e.hp=clampi(roundi(float(e.hp)/float(e.maxHp)*spawn.maxHp),1,spawn.maxHp) if e.alive else 0
			e.maxHp=spawn.maxHp
		for key in ["rank","optional_encounter","encounter_name","encounter_lore","trophy","art_type"]:
			if spawn.has(key): e[key]=spawn[key]
			else: e.erase(key)
	old.append_array(canonical.slice(old.size()))
	return true


func _migrate_minions(map:Dictionary,world:Variant)->bool:
	if not Biomes.MINION_SPAWNS.has(map.id):return true
	if not world is Dictionary or not world.get("enemies") is Array:return false
	if world.enemies.size()!=map.enemies.size():return false
	for i in map.enemies.size():
		var spawn:Dictionary=map.enemies[i]
		if Biomes.minion_hp(map,spawn)<=0:continue
		var e=world.enemies[i]
		if not e is Dictionary:return false
		var spec:Dictionary=Content.ENEMY_TYPES[spawn.type]
		if e.get("rank")=="minion":continue # Validated normally below.
		if e.get("rank")!="pawn" or e.get("id")!=spawn.id or e.get("type")!=spawn.type or e.get("homeX")!=spawn.x or e.get("homeY")!=spawn.y:return false
		var prior:int=Biomes.previous_spawn_hp(map,spawn,spec)
		if not _nonnegative_integer(e.get("hp")) or e.get("maxHp")!=prior or e.hp>prior or e.get("alive")!=(e.hp>0):return false
		var hp:=Biomes.minion_hp(map,spawn)
		e.hp=clampi(roundi(float(e.hp)/prior*hp),1,hp) if e.alive else 0
		e.maxHp=hp
		e.rank="minion"
	return true


func _walkable(point: Vector2i) -> bool:
	for wall in state.get("vocationWalls",[]):
		if float(wall.left)>0 and _point(wall)==point:return false
	return _walkable_on(_terrain, point)


func _walkable_on(map: Dictionary, point: Vector2i) -> bool:
	if point.x < 0 or point.y < 0 or point.x >= map.width or point.y >= map.height:
		return false
	if terrain_override.is_valid():
		return terrain_override.call(map.id, point.x, point.y)
	return not Content.BLOCKED_TILES.contains(map.tiles[point.y][point.x])


func _occupied(point: Vector2i, ignored_id: String = "") -> bool:
	for npc in _active_npcs():
		if _point(npc) == point:
			return true
	for enemy in state.enemies:
		if enemy.alive and enemy.id != ignored_id and _point(enemy) == point:
			return true
	return false


func _point(entity: Dictionary) -> Vector2i:
	return Vector2i(int(entity.x), int(entity.y))


func _distance(first: Vector2i, second: Vector2i) -> int:
	var difference: Vector2i = (first - second).abs()
	return difference.x + difference.y


func _find_id(entries: Array, id: Variant) -> Dictionary:
	for entry in entries:
		if entry.id == id:
			return entry
	return {}


func _record(message: String, kind: String = "info") -> void:
	state.log.push_front({"text": message, "kind": kind})
	if state.log.size() > 10:
		state.log.pop_back()


func _effect(kind: String, position: Dictionary, value: Variant = "") -> void:
	state.effects.append({"kind": kind, "x": position.x, "y": position.y, "text": str(value), "ttl": 0.84})


# Transient visual cues: represented only in state.effects, never in v14 saves.
func _tag_motion(effect:Dictionary,key:String,action:String,source:Dictionary,target:Dictionary)->void:
	var direction:=Vector2(float(target.get("x",source.x))-float(source.x),float(target.get("y",source.y))-float(source.y)).normalized()
	effect.motionActor=key
	effect.motionAction=action
	effect.motionDuration=effect.ttl
	effect.motionDX=direction.x
	effect.motionDY=direction.y
	if key=="hero" or key.begins_with("party:"):
		effect.motionWeapon=str(Content.ITEMS.get(source.get("equipment",{}).get("weapon",""),{}).get("branch","sword"))


func _motion_effect(key:String,action:String,source:Dictionary,target:Dictionary,duration:float)->void:
	var cue:Dictionary={"kind":"motion","x":source.x,"y":source.y,"ttl":duration,"text":""}
	_tag_motion(cue,key,action,source,target)
	state.effects.append(cue)


func _strike_effect(enemy: Dictionary, kind: String) -> void:
	state.effects.append({
		"kind": kind, "x": enemy.x, "y": enemy.y, "text": "", "ttl": 0.25,
		"originX": _player.x, "originY": _player.y, "classId": _player.combatClass,"weaponId":_player.equipment.weapon,
	})
	_tag_motion(state.effects[-1],"hero","shot" if _player.combatClass=="scout" else ("cast" if _player.combatClass=="mystic" else "strike"),_player,enemy)


func _update_stats() -> void:
	var spec: Dictionary = Content.CLASSES[_player.avatar.classId]
	var branch: String = _weapon_branch()
	if not _player.discipline.is_empty() and not _skill_compatible(_player.discipline.branch): _player.discipline={}
	var mastery: int = int(_player.mastery[branch])
	var weapon: Dictionary = Content.ITEMS[_player.equipment.weapon]
	var branch_spec: Dictionary = Content.BRANCHES[branch]
	var combat_class: String = branch_spec.get("combatClass", {"sword": "guardian", "bow": "scout", "staff": "mystic"}.get(branch, "guardian"))
	var combat: Dictionary = Content.CLASSES[combat_class]
	_player.attack = int(branch_spec.get("damage", combat.damage)) + floori((int(_player.level)-1)*0.25) + roundi(float(weapon.attack)*(1.0+mastery*0.025)) + floori((mastery+1)*0.5)
	_player.defense = int(_player.get("baseArmor",spec.armor)) + floori((int(_player.level) - 1) * 0.15) + Content.ITEMS[_player.equipment.armor].defense
	if branch == "sword" and _player.equipment.has("shield"):
		_player.defense += Content.ITEMS[_player.equipment.shield].defense + floori(int(_player.mastery.shield)*0.35)
	_player.attack += ceili(int(_player.passives.get("ferocity", 0))*0.6)
	for slot in _player.equipment:
		if slot == "shield" and branch != "sword":
			continue
		var item_id: String = _player.equipment[slot]
		var item: Dictionary = Content.ITEMS[item_id]
		if slot in ["head","legs","boots","ring"]:
			_player.attack += int(item.get("attack",0))
			_player.defense += int(item.get("defense",0))
		var rank: int = int(_player.refinements.get(item_id,0))
		var quality: int = int(_player.quality.get(item_id,0))
		if slot == "weapon":
			_player.attack += rank*2+quality*2
		else:
			_player.defense += rank*2+quality*2
	if _player.pet == "lynx":
		_player.attack += 6
	_player.defense += ceili(int(_player.passives.get("vigor", 0))*0.6)
	if _player.faction == "wardens" and _player.reputation >= 100:
		_player.defense += 3
	if _player.equipment.has("accessory"):
		var accessory: Dictionary = Content.ITEMS[_player.equipment.accessory]
		_player.attack += accessory.get("attack", 0)
		_player.defense += accessory.get("defense", 0)
	var gear: Dictionary=Lore.gear_stats(_player,Content.ITEMS,Content.SETS,branch)
	_player.attack+=int(gear.attack)
	_player.defense=maxi(0,int(_player.defense)+int(gear.defense)+int(Lore.race(_player.avatar).get("defense",0)))
	_player.critBonus=gear.crit
	_player.leech=gear.leech
	_player.bonusResists=gear.resists
	_player.setCounts=gear.sets
	var handling:=GearIdentity.profile(str(_player.equipment.weapon),weapon)
	_player.range = int(branch_spec.get("range",combat.range))+int(handling.reach)
	_player.attackDelay = float(branch_spec.get("attackDelay", combat.attackDelay))*float(handling.delay)
	if _player.avatar.get("vocationMode",false):
		var ratings:Dictionary=Vocations.attributes(str(_player.avatar.race))
		_player.attackDelay*=1.0-(int(ratings.agilidade)-3)*.035
		_player.attack=maxi(1,roundi(_player.attack*(1.0+(int(ratings.magia if combat_class=="mystic" else ratings.forca)-3)*.045)))
		_player.defense=maxi(0,_player.defense+int(ratings.resistencia)-3)
	_player.element = weapon.get("element", "")
	_player.combatClass = combat_class
	var advanced_branch: String = _player.advancedBranch
	if not _skill_compatible(advanced_branch) or int(_player.advancedRanks.get(advanced_branch,0)) <= 0:
		advanced_branch = branch
		_player.advancedBranch = branch
	_player.advancedAbility = advanced_data(advanced_branch)
	var selected: String = _player.selectedSkill
	if selected != "basic" and (not _skill_compatible(selected) or int(_player.skills.get(selected, 0)) < 1):
		selected = "basic"
		_player.selectedSkill = selected
	_player.ability = skill_data(selected)
	_player.hotbar = {"basic":skill_data("basic"),"weapon":skill_data(branch),"advanced":advanced_data(branch),"branch":branch,"shield":skill_data("shield"),"shieldAdvanced":advanced_data("shield")}


func _update_quest() -> void:
	match _quest.stage:
		"available":
			_quest.objective = "Fale com a anciã em Brumavale."
		"hunt":
			if _quest.kills >= 3:
				_quest.objective = "Volte à anciã para receber sua recompensa."
			elif state.mapId == "village":
				_quest.objective = "Derrote 3 criaturas na mina a nordeste (%d/3)." % _quest.kills
			else:
				_quest.objective = "Derrote criaturas da bruma (%d/3)." % _quest.kills
		"warden":
			if _player.inventory.has("relic"):
				_quest.objective = "Leve o selo à anciã em Brumavale."
			elif _quest.bossDefeated:
				_quest.objective = "Recolha o selo no espólio do guardião."
			else:
				_quest.objective = "Encontre o Guardião da Bruma na Mina do Breu."
		"complete":
			_quest.objective = "O selo está a salvo. Explore o Bosque da Névoa ao sul da vila."
	if state.mapId=="home":
		_quest.objective = "Seu refúgio · Abra Propriedade para cuidar da horta."
	if Content.QUESTS.has(state.mapId):
		var task: Dictionary = Content.QUESTS[state.mapId]
		var progress: Dictionary = _quest.expeditions.get(state.mapId, {})
		if progress.is_empty():
			var guide: Dictionary = _find_id(_active_npcs(),task.npc)
			_quest.objective = "Fale com %s · nível %d." % [guide.get("name","o guia"),task.level]
			if _player.level<task.level:
				_quest.objective += " Volte ao atingir esse nível."
		elif progress.stage == "complete":
			_quest.objective = "Missão concluída: %s." % task.title
		elif progress.kills>=task.count and _player.inventory.has(task.token):
			_quest.objective = "Missão pronta: volte ao guia de %s." % _terrain.name
		else:
			_quest.objective = "%s · %d/%d %s · Troféu %s" % [task.title,progress.kills,task.count,Content.ENEMY_TYPES[task.kill_type].name,"obtido" if _player.inventory.has(task.token) else "pendente"]

	if _terrain.has("explore_hint"):
		_quest.objective = str(_terrain.explore_hint)
	if _quest.stage=="available" and (state.mapId==_player.get("birthplace") and state.mapId!="village" or _terrain.get("public_city",false)):
		_quest.objective="Explore sua origem ou trace a rota pelas estradas até o Vale para falar com Amara."


func _add_item(id: String, amount: int) -> void:
	var item:Dictionary=Content.ITEMS.get(id,{})
	_player.inventory[id] = 1 if item.get("unique",false) else int(_player.inventory.get(id, 0)) + amount
	if item.has("spoils"): _player.lootDiscoveries[id]=true


func _artifact_pending(id:String)->bool:
	if _player.inventory.has(id): return true
	for map in _worlds.values():
		for loot in map.loot:
			if loot.items.has(id): return true
	return false


func _recover_earned_artifacts()->void:
	# Players who already beat an elite before 1.15 deserve the new unique
	# reward without repeating a 400x-HP encounter. Pending loot stays put.
	for family in Biomes.FAMILIES:
		var host:String=Biomes.FAMILIES[family].host
		var id:String=LootRules.id_for(family,"elite")
		if _player.exploration.flags.get("defeat:biome-"+host+"-elite",false) and not _artifact_pending(id):
			_add_item(id,1)
			_record("Artefato de uma vitória anterior recuperado: "+Content.ITEMS[id].name+".","reward")


func _artifact(perk:String)->float:
	return LootRules.artifact_value(_player,Content.ITEMS,perk)


func _remove_item(id: String) -> void:
	_player.inventory[id] -= 1
	if _player.inventory[id] <= 0:
		_player.inventory.erase(id)
		_player.quality.erase(id)
		_player.refinements.erase(id)
		_player.affixes.erase(id)


func _level_threshold(level: int) -> int:
	var l: int = maxi(1,level)
	return 15*l*l-45*l+130


func _award_xp(amount: int) -> void:
	var previous_degree:int=Evolution.rank(_player)
	_player.xp += amount
	while _player.xp >= _player.nextXp:
		_player.xp -= _player.nextXp
		_player.level += 1
		_player.nextXp = _level_threshold(_player.level)
		var growth:Dictionary={"guardian":Vector2i(16,5),"scout":Vector2i(12,7),"mystic":Vector2i(10,11)}
		var gain:Vector2i=growth.get(_player.avatar.classId,Vector2i(13,7))
		if _player.avatar.get("vocationMode",false):
			var ratings:Dictionary=Vocations.attributes(str(_player.avatar.race))
			gain.x=maxi(1,roundi(gain.x*(1.0+(int(ratings.vida)-3)*.10)))
			gain.y=maxi(1,roundi(gain.y*(1.0+(int(ratings.magia)-3)*.08)))
		_player.maxHp += gain.x
		_player.maxMana += gain.y
		_player.hp = mini(_player.maxHp,_player.hp+maxi(13,ceili(_player.maxHp*0.12)))
		_player.mana = mini(_player.maxMana,_player.mana+maxi(7,ceili(_player.maxMana*0.12)))
		_sync_unlocks()
		_update_stats()
		_effect("level", _player, "Nível %d" % _player.level)
		_record("Você alcançou o nível %d." % _player.level, "reward")
		_grant_rune_starter()
		_update_quest()
	if Evolution.rank(_player)>previous_degree:_lineage_rank_notice(_player)


func _clear_motion() -> void:
	_action = {}
	state.path = []
	_route_wait = 0

func _clear_action() -> void:
	_clear_motion()
	state.targetId = null

func _clear_combat_target() -> void:
	state.targetId = null
	if _action.get("kind")=="attack": _clear_motion()

func _auto_attack() -> void:
	if state.targetId==null:return
	var foe:Dictionary=_find_id(state.enemies,state.targetId)
	if foe.is_empty() or not foe.alive or state.possessions.has(foe.id):
		_clear_combat_target()
		return
	_basic_attack(foe)



func _destination(id: String, spawn: Dictionary) -> void:
	# Never carry an attack aimed at a coordinate into a different encounter.
	for enemy in state.get("enemies",[]): AI.reset(enemy)
	if not _trial.is_empty():
		_record("Provação abandonada: você deixou a região.","quest")
		_trial={}
		_trial_enemy={}
	state.summons.clear()
	state.possessions.clear()
	state.vocationWalls=[]
	state.vocationTraps=[]
	_vocation_marks.clear()
	_vocation_zones.clear()
	state.cooldowns.vocationRage=0.0
	state.mapId = id
	_legendary_enemy={}
	if _player.get("trackedQuest","")=="travel:"+id: _player.trackedQuest=""
	_terrain = Content.MAPS[id]
	state.enemies = _worlds[id].enemies
	state.loot = _worlds[id].loot
	_player.x = spawn.x
	_player.y = spawn.y
	cancel_charge()
	_reset_civilians()
	_update_politics()
	_sync_adventure()
	_place_ally()
	_discover()
	state.effects = []
	_clear_action()
	_update_quest()
	_record("Você chegou a %s." % _terrain.name)
	_check_rescue_return()


func _open_notice(kind: String, title: String, message: String) -> void:
	state.notice = {"kind": kind, "title": title, "text": message}


func _open_npc(npc:Dictionary)->void:
	# Only a reached resident can progress a personal request.
	if _distance(_point(npc),_point(_player))<=1:
		_progress_resident_request("talk",str(npc.id))
	var previous:int=Chronicle.visit(_player,state.mapId,str(npc.id))
	_open_npc_content(npc,previous)
	if state.notice!=null:
		state.notice.npc_id=npc.id
		if npc.get("ambient_resident",false):
			state.notice.text+="\nAtividade: "+str(npc.get("routine","Passeio"))+"."
		elif npc.has("life") and state.notice.kind in ["dialog","shop","quest","story","localquest"]:
			var bond:Dictionary=Age.bond(_player,state.mapId,str(npc.id))
			var voice:String=Population.voice(npc,int(bond.trust),previous,Calendar.slot(_player),Calendar.NAMES.get(Calendar.weather(_terrain,_player),""),0)
			if not voice.is_empty():state.notice.text+="\n\n"+voice
		if state.notice.kind in ["dialog","shop"]:
			var region:String=_terrain.get("root_region",_terrain.id)
			var memory:Dictionary=_player.adventure.regions.get(region,{})
			var reputation:int=int(_player.localReputation.get(state.mapId,0))
			if reputation>=3 or int(memory.get("trust",0))>=2:state.notice.text+="\nSua ajuda nesta região não foi esquecida."
			elif int(memory.get("peril",0))>=4:state.notice.text+="\nOs moradores estão preocupados com o perigo nas redondezas."
			for front in Politics.Fronts:
				if state.mapId in Politics.Fronts[front].cities:
					var report:String=str(_player.politics[front].last)
					if Politics.active(_player,front):state.notice.text+="\nA fronteira está sob ataque!"
					elif not report.is_empty():state.notice.text+="\n"+report
					break
		if previous>0 and state.notice.kind in ["dialog","shop"]:
			state.notice.text+="\n\n"+("Já nos conhecemos, viajante." if previous==1 else "É bom rever um rosto conhecido.")

		if npc.get("ambient_resident",false) and not npc.get("caravan",false) and state.notice.kind=="dialog":
			var personality:int=Age.temperament(str(npc.id))
			var bond:Dictionary=Age.bond(_player,state.mapId,str(npc.id))
			var life:Dictionary=npc.get("life",{})
			state.notice.text+="\n\n"+Age.PERSONALITIES[personality]+" · valoriza "+Age.VALUES[personality]+". "+Age.VOICES[personality]+"\nConfiança: "+str(bond.trust)
			if not life.is_empty():
				state.notice.text+="\nOfício: "+life.role+" · Lugar habitual: "+life.site+"."
			for other in _active_npcs():
				if other.id==npc.id or not other.get("ambient_resident",false) or other.get("caravan",false):continue
				var relation:String=Age.relation(str(npc.id),str(other.id))
				if relation!="conhecido":
					state.notice.text+="\n"+("Confia em " if relation=="aliado" else "Tem rivalidade com ")+str(other.name)+"."
					break
			if int(bond.day)!=int(_player.worldDay):
				state.notice.kind="era_social"
				state.notice.choices=[{"id":"listen","text":"Perguntar sobre "+str(life.get("site","o passado"))},{"id":"aid","text":"Oferecer uma poção de vida (+confiança)","disabled":not _player.inventory.has("health")},{"id":"dismiss","text":"Encerrar a conversa com frieza"}]

		if Residents.resident(npc) and state.notice.kind in ["dialog","era_social"]:
			state.notice.text+="\n\n"+Residents.news(_terrain,_player)
			var active:=Residents.active(_player,Content.MAPS)
			var is_giver:bool=not active.is_empty() and active.map==state.mapId and active.npc==npc.id
			var can_offer:bool=_resident_can_offer(npc)
			if is_giver or can_offer:
				if state.notice.kind=="era_social":
					state.notice.choices.append({"id":"request_view","text":"Falar sobre o pedido de ajuda"})
				else:
					_open_resident_request(npc)


func _resident_can_offer(npc:Dictionary)->bool:
	return Residents.eligible(_terrain,npc) and _player.residentRequests.active.is_empty() and int(_player.residentRequests.done.get(state.mapId,0))!=int(_player.worldDay) and str(npc.id) in Residents.offer_ids(_terrain,int(_player.worldDay))


func _open_resident_request(npc:Dictionary)->void:
	var task:=Residents.active(_player,Content.MAPS)
	if not task.is_empty() and task.npc==npc.id and task.map==state.mapId:
		_open_notice("resident_request",task.title,Residents.hint(task,_player,Content.ITEMS)+"\nRecompensa: %d moedas, %d XP e confiança."%[task.gold,task.xp])
		state.notice.choices=[{"id":"request_finish","text":"Entregar e concluir","disabled":not Residents.ready(task,_player)},{"id":"request_leave","text":"Continuar mais tarde"},{"id":"request_abandon","text":"Abandonar pedido (sem recompensa)"}]
	elif _resident_can_offer(npc):
		task=Residents.task(_terrain,Residents.find_npc(_terrain,str(npc.id)),int(_player.worldDay))
		_open_notice("resident_request",task.title,task.text+"\n"+Residents.hint(task,_player,Content.ITEMS)+"\nRecompensa: %d moedas · %d XP. Prazo: até o fim de dois dias seguintes."%[task.gold,task.xp])
		state.notice.choices=[{"id":"request_accept","text":"Aceitar pedido"},{"id":"request_leave","text":"Talvez depois"}]
	else:return
	state.notice.npc_id=npc.id


func _progress_resident_request(kind:String,id:String)->void:
	var task:=Residents.active(_player,Content.MAPS)
	if task.is_empty() or task.map!=state.mapId or task.kind!=kind or task.get("target","")!=id or task.progress:return
	_player.residentRequests.active.progress=true
	_record("Pedido de "+str(task.giver)+" · objetivo cumprido. Retorne ao morador.","quest")


func _refresh_resident_markers()->void:
	var ids:=Residents.offer_ids(_terrain,int(_player.worldDay))
	var active:Dictionary=_player.residentRequests.active
	var free:bool=active.is_empty() and int(_player.residentRequests.done.get(state.mapId,0))!=int(_player.worldDay)
	for npc in state.npcs:
		npc.requestMark=""
		if free and npc.id in ids:npc.requestMark="!"
		elif active.get("map","")==state.mapId and active.get("npc","")==npc.id:npc.requestMark="?"


func _resident_choice(option:String)->bool:
	var npc:=_find_id(_active_npcs(),str(state.notice.get("npc_id","")))
	if npc.is_empty() or not Residents.resident(npc) or _distance(_point(npc),_point(_player))>1:return false
	if option=="request_leave":
		dismiss_notice()
		return true
	if option=="request_view":
		if not _resident_can_offer(npc):
			var active:=Residents.active(_player,Content.MAPS)
			if active.get("map","")!=state.mapId or active.get("npc","")!=npc.id:return false
		_open_resident_request(npc)
		return true
	if option=="request_accept":
		if not _resident_can_offer(npc):return false
		_player.residentRequests.active={"map":state.mapId,"npc":npc.id,"day":int(_player.worldDay),"progress":false}
		if str(_player.trackedQuest).is_empty():_player.trackedQuest="resident"
		_record("Pedido aceito · "+npc.name,"quest")
		_refresh_resident_markers()
		_open_resident_request(npc)
		return true
	if option=="request_abandon":
		var active:=Residents.active(_player,Content.MAPS)
		if active.get("map","")!=state.mapId or active.get("npc","")!=npc.id:return false
		_player.residentRequests.active={}
		if _player.trackedQuest=="resident":_player.trackedQuest=""
		_refresh_resident_markers()
		_record("Pedido abandonado · "+npc.name,"quest")
		dismiss_notice()
		return true
	if option!="request_finish":return false
	var task:=Residents.active(_player,Content.MAPS)
	if task.is_empty() or task.map!=state.mapId or task.npc!=npc.id or not Residents.ready(task,_player) or int(_player.residentRequests.done.get(state.mapId,0))==int(_player.worldDay):return false
	if task.kind=="deliver":
		if _quest_item_reserved(task.item):return false
		for i in int(task.count):_remove_item(task.item)
	_player.residentRequests.done[state.mapId]=int(_player.worldDay)
	_player.residentRequests.active={}
	if _player.trackedQuest=="resident":_player.trackedQuest=""
	var key:String=state.mapId+":"+str(npc.id)
	if _player.era.bonds.has(key) or _player.era.bonds.size()<256:
		var bond:=Age.bond(_player,state.mapId,str(npc.id)).duplicate()
		bond.trust=mini(10,int(bond.trust)+2)
		_player.era.bonds[key]=bond
	_player.gold+=int(task.gold)
	_award_xp(int(task.xp))
	_record("Pedido concluído · "+npc.name,"reward")
	_refresh_resident_markers()
	_open_notice("dialog",npc.name,"Obrigado. Sua ajuda fez diferença hoje. Receba %d moedas e %d XP."%[task.gold,task.xp])
	state.notice.npc_id=npc.id
	return true

func _open_npc_content(npc: Dictionary,previous:int=0) -> void:
	if npc.get("caravan",false):
		_open_notice("dialog",npc.name,"A caravana traz suprimentos e notícias das fronteiras. O abastecimento reduz preços no mercado local.")
		return
	_progress_city_task("talk",npc.id)
	if npc.get("ambient_resident",false) and npc.has("life") and not npc.has("localquest") and not Living.QUESTS.has(npc.id):
		var memory:Dictionary=_player.adventure.regions.get(_terrain.get("root_region",_terrain.id),{})
		var bond:Dictionary=Age.bond(_player,state.mapId,str(npc.id))
		_open_notice("dialog",npc.name,Population.voice(npc,int(bond.trust),previous,Calendar.slot(_player),Calendar.NAMES.get(Calendar.weather(_terrain,_player),""),int(memory.get("peril",0))))
		return
	if npc.has("localquest"):
		_open_city_quest(npc.localquest)
		return
	if Living.QUESTS.has(npc.id):
		_open_story(npc.id)
		return
	if npc.id == "merchant" or npc.get("kind") == "merchant":
		if not Residents.shop_open(npc,_player):
			_open_notice("dialog",npc.name,"O comércio está fechado agora. Volte durante o horário de atendimento: "+Residents.shop_hours(npc)+".")
			return
		var shop: Dictionary=Lore.shop_profile(npc.id)
		_open_notice("shop",npc.name,str(shop.get("title","Comércio"))+" · "+str(shop.get("description","Estoque regional e preços informados. A confiança na região pode conceder desconto.")))
		state.notice["merchant"]=npc.id
		if npc.has("bio"):state.notice.text+="\n"+npc.bio
		var memory: Dictionary=Adventure.region(_player.adventure,_terrain.get("root_region",state.mapId))
		if memory.trust>=4: state.notice.text+="\nReconheço suas boas ações. Posso oferecer preços melhores."
		elif memory.trust<0: state.notice.text+="\nOuvi histórias sobre você. Prefiro manter nossas negociações estritamente comerciais."
		if not memory.pending.is_empty(): state.notice.text+="\nHá rumores ligados ao que aconteceu na região. Preste atenção aos viajantes."
		return
	if npc.get("kind") in ["smith", "alchemist", "faction"]:
		_open_notice("dialog", npc.name, "Abra Menu → Facções para se alistar." if npc.kind == "faction" else "Abra Menu → Profissões para fabricar equipamentos e poções.")
		return
	if npc.id != "elder":
		if Content.QUESTS.has(state.mapId) and Content.QUESTS[state.mapId].npc == npc.id:
			_open_expedition(npc)
			return
		_open_notice("dialog", npc.name, npc.get("dialogue", "Tome cuidado com as criaturas, viajante.") + ("\n\n"+npc.bio if npc.has("bio") else ""))
		return
	var dialogue: String
	match _quest.stage:
		"available":
			_quest.stage = "hunt"
			_quest.kills = mini(3,int(_quest.huntHistory.get("cave",0)))
			dialogue = "A névoa trouxe criaturas à Mina do Breu. Atravesse a ponte a leste e siga para o norte. Derrote três delas e volte para conversar comigo. Leve esta tocha para iluminar a mina."
			_add_item("torch",1)
			_record("Missão aceita · %s" % QUEST_TITLE, "quest")
		"hunt":
			if _quest.kills >= 3:
				_quest.stage = "warden"
				_player.gold += 24
				_add_item("health", 2)
				_award_xp(30)
				dialogue = "A trilha está mais segura. A Mina do Breu guarda o selo da vila. Enfrente o Guardião da Bruma e traga o selo de volta."
				_record("Recompensa da missão · 24 moedas, 2 poções e 30 XP.", "reward")
			else:
				dialogue = "Você derrotou %d de 3 criaturas. Procure na mina, a nordeste da vila." % _quest.kills
		"warden":
			if _player.inventory.has("relic"):
				_quest.stage = "complete"
				_remove_item("relic")
				_player.gold += 75
				_award_xp(80)
				dialogue = "O selo voltou para casa. As trilhas de Brumavale estão livres da bruma, graças a você."
				_record("Missão concluída · 75 moedas e 80 XP.", "reward")
			else:
				dialogue = "Siga pela trilha até a Mina do Breu. O selo está com o Guardião da Bruma."
		"complete":
			dialogue = "Brumavale se lembra de quem trouxe o selo de volta."
	_update_quest()
	_open_notice("quest", npc.name, dialogue)


func _open_expedition(npc: Dictionary) -> void:
	var task: Dictionary = Content.QUESTS[state.mapId]
	var progress: Dictionary = _quest.expeditions.get(state.mapId, {})
	var dialogue: String
	if progress.is_empty():
		if _player.level < task.level:
			dialogue = "Volte ao atingir o nível %d. Explore com cautela." % task.level
		else:
			var prior: int = mini(task.count,int(_quest.huntHistory.get(state.mapId,0)))
			_quest.expeditions[state.mapId] = {"stage":"hunt","kills":prior}
			dialogue = "%s (%d/%d já registrados)." % [task.description,prior,task.count]
			_record("Missão aceita · " + task.title, "quest")
	elif progress.stage == "complete":
		dialogue = "Sua bravura será lembrada nesta região."
	elif progress.kills >= task.count and _player.inventory.has(task.token):
		progress.stage = "complete"
		_remove_item(task.token)
		_player.gold += task.gold
		_award_xp(task.xp)
		_reputation("wardens", 15)
		dialogue = "Você cumpriu a missão! Recompensa: %d XP e %d moedas." % [task.xp, task.gold]
		_record("Missão concluída · " + task.title, "reward")
	else:
		dialogue = "%s (%d/%d). %s" % [task.description, progress.kills, task.count, "Troféu obtido." if _player.inventory.has(task.token) else "Derrote o chefe e recolha o troféu."]
	_update_quest()
	_open_notice("quest", npc.name, dialogue)


func set_auto_loot(enabled: bool) -> void:
	if state.is_empty(): return
	_player.autoLoot = enabled


func _pickup(loot: Dictionary, automatic: bool = false) -> void:
	if not loot in state.loot:
		return
	state.loot.erase(loot)
	_player.gold += loot.gold
	if _player.huntReport.active and Content.ENEMY_TYPES.has(loot.get("corpseType")):
		_player.huntReport.gold+=int(loot.gold)
		for id in loot.items:
			if Content.ITEMS[id].kind!="quest": _player.huntReport.value+=int(Content.ITEMS[id].get("sell",0))*int(loot.items[id])
			_player.huntReport.items[id]=int(_player.huntReport.items.get(id,0))+int(loot.items[id])
	if loot.gold>0: _practice_passive("fortune")
	for item_id in loot.get("rolls",{}):
		if Content.ITEMS.has(item_id) and loot.items.has(item_id) and not Content.ITEMS[item_id].get("unique",false):
			_player.quality[item_id] = maxi(int(_player.quality.get(item_id,0)),clampi(int(loot.rolls[item_id]),0,3))
	var loot_affixes: Dictionary=loot.get("affixes",{}) if loot.get("affixes") is Dictionary else {}
	for id in loot_affixes:
		if Content.ITEMS.has(id) and loot.items.has(id):
			var roll: Array=Lore.normalize_affixes(loot_affixes[id],Content.ITEMS[id])
			if Lore.affix_score(roll)>Lore.affix_score(_player.affixes.get(id,[])):
				_player.affixes[id]=roll
	_update_stats()
	var names: PackedStringArray = []
	if loot.gold:
		names.append("%d moedas" % loot.gold)
	for id in loot.items:
		var amount: int = loot.items[id]
		var item:Dictionary=Content.ITEMS[id]
		if item.get("unique",false) and _player.inventory.has(id): continue
		var item_name: String = item.name.to_lower()
		_add_item(id, amount)
		names.append("%d× %s" % [amount, item_name] if amount > 1 else item_name)
		if item.has("spoils"):
			_record("%s · %s!" % [item.rarity,item.name],"reward")
			_effect("reward",loot,item.rarity.to_upper())
	_effect("loot", loot, "+%d moedas" % loot.gold)
	_record(("Saque automático: %s." if automatic else "Você recolheu %s.") % ", ".join(names), "loot")
	_update_quest()


func _take_step(point: Vector2i) -> bool:
	if not _walkable(point) or _occupied(point):
		return false
	_face(_player, point)
	_player.x = point.x
	_player.y = point.y
	_discover()
	_check_rescue_return()
	var original_map: String = state.mapId
	for feature in _terrain.get("features", []):
		if feature.kind == "trap" and _point(feature)==point:
			_trigger_trap(feature)
			if state.mapId!=original_map: return true
	for exit in _terrain.exits:
		if _point(exit) == point:
			if exit.to == "home" and not _player.house:
				_record("Adquira sua propriedade em Menu → Propriedade.")
				return true
			_destination(exit.to, exit.spawn)
			return true
	for loot in state.loot.duplicate():
		if _point(loot) == point:
			_pickup(loot)
	_adventure_step()
	return true


func _find_path(goal: Callable, road_only:bool=false) -> Variant:
	var first: Vector2i = _point(_player)
	var previous: Dictionary = {first: first}
	var queue: Array[Vector2i] = [first]
	var exits: Dictionary = {}
	var obstacles: Dictionary = {}
	for exit in _terrain.exits:
		exits[_point(exit)] = true
	for npc in _active_npcs():
		obstacles[_point(npc)] = true
	for enemy in state.enemies:
		if enemy.alive:
			obstacles[_point(enemy)] = true
	var head: int = 0
	while head < queue.size():
		var point: Vector2i = queue[head]
		head += 1
		if goal.call(point):
			var path: Array[Vector2i] = []
			while point != first:
				path.append(point)
				point = previous[point]
			path.reverse()
			return path
		if point != first and exits.has(point):
			continue
		for delta in DIRECTIONS:
			var next: Vector2i = point + delta
			if _walkable(next) and not previous.has(next) and not obstacles.has(next) and (not road_only or _terrain.get("road_tiles",{}).has(next)):
				previous[next] = point
				queue.append(next)
	return null


func _line_of_sight(first: Vector2i, second: Vector2i) -> bool:
	var point: Vector2i = first
	var dx: int = absi(second.x - point.x)
	var dy: int = -absi(second.y - point.y)
	var sx: int = 1 if point.x < second.x else -1
	var sy: int = 1 if point.y < second.y else -1
	var error: int = dx + dy
	while point != second:
		var twice: int = 2 * error
		if twice >= dy:
			error += dy
			point.x += sx
		if twice <= dx:
			error += dx
			point.y += sy
		if not _walkable(point):
			return false
	return true


func _within_range(first: Vector2i, second: Vector2i, reach: int) -> bool:
	return _distance(first, second) <= reach and _line_of_sight(first, second)


func _face(actor: Dictionary, to: Vector2i) -> void:
	var delta: Vector2i = to - _point(actor)
	if absi(delta.x) > absi(delta.y):
		actor.facing = "right" if delta.x > 0 else "left"
	elif delta.y != 0:
		actor.facing = "down" if delta.y > 0 else "up"


# Event enemies have their own completion payouts. Give each actual defeat
# one ordinary torch through the same corpse/auto-loot flow; never reroll
# rare gear, grant extra XP or create loot when summons merely expire.
func _basic_enemy_spoil(enemy:Dictionary)->void:
	var loot:Dictionary={"id":"loot-%d"%_next_loot_id,"x":enemy.x,"y":enemy.y,"items":{"torch":1},"rolls":{},"affixes":{},"corpseType":enemy.type,"gold":0}
	_next_loot_id+=1
	state.loot.append(loot)
	if _player.autoLoot:_pickup(loot,true)


func _defeat_enemy(enemy: Dictionary) -> void:
	if not enemy.get("alive",false): return
	AI.clear_warning(enemy)
	if enemy.has("siegeFront"):
		_siege_defeat(enemy)
		return
	if enemy.get("aiSummoned",false):
		enemy.alive=false
		if state.targetId==enemy.id:_clear_combat_target()
		_effect("skill",enemy,"Desfeito")
		_basic_enemy_spoil(enemy)
		return
	if enemy.has("trialEvent"):
		_trial_defeat(enemy)
		return
	if enemy.has("legendaryEvent"):
		_legendary_defeat(enemy)
		return
	_ally_victory(enemy)
	if enemy.get("eventEnemy",false):
		_adventure_defeat(enemy)
		return
	var spec: Dictionary = Content.ENEMY_TYPES[enemy.type]
	if not Biomes.opt_in(enemy):Chronicle.defeat(_player,Chronicle.region(_terrain))
	var challenge: bool = Biomes.challenge(enemy)
	var rank: String = str(enemy.get("rank","pawn"))
	var minion:bool=rank=="minion"
	var first: bool = challenge and not _explored_flag("defeat:"+str(enemy.id))
	enemy.alive = false
	if challenge:
		_player.exploration.flags["defeat:"+str(enemy.id)] = true
	if enemy.get("elite",false) or (_terrain.has("root_region") and spec.get("boss",false)):
		_player.exploration.flags["defeat:"+str(enemy.id)] = true
	var rare: bool=bool(enemy.get("rare",false)) and Living.RARE.has(enemy.id)
	enemy.respawn=Rescue.respawn_seconds(enemy,spec,_terrain)
	var items: Dictionary = {}
	var base_drop:String=str(spec.get("drop",""))
	if Content.ITEMS.has(base_drop):items[base_drop]=1
	if enemy.type == "sentinel" or randf() < 0.18:
		items.health = 1
	if enemy.type == "warden":
		items.shard = 2
	var tier: int = _terrain.get("loot_tier", 1)
	var boss: bool = challenge or rare or Biomes.legacy_boss(enemy.type,spec)
	if not minion and (boss or randf() < 0.17 + int(_player.passives.get("fortune",0))*0.015):
		if boss and state.mapId == "crypt" and randf() < 0.25:
			tier = 4
		var branches: Array = Content.BRANCHES.keys()
		if challenge: branches.erase("shield")
		var branch: String = branches.pick_random()
		var item_id: String = "%s_%d" % [branch, tier]
		if Content.ITEMS.has(item_id):
			items[item_id] = 1
		if boss and tier >= 2:
			var extra: String = ["warden_armor","warden_amulet","staff_fire","staff_ice","staff_lightning","staff_heal","staff_shadow"].pick_random()
			if tier >= 4:
				extra = ["frost_armor","frost_amulet","staff_shadow","staff_lightning"].pick_random()
			if tier >= 7:
				extra = ["eclipse_armor","eclipse_amulet"].pick_random()
			if Content.ITEMS.has(extra):
				items[extra] = 1
	# Regional armor pieces and rings complement the original weapon loot.
	if not minion and randf() < (0.55 if boss else 0.10):
		var armor_tier: int = clampi(1+floori(float(tier-1)/2.0),1,4)
		items[["helm","legs","boots","ring"].pick_random()+"_%d" % armor_tier]=1
	var exclusive: Dictionary = Content.HUNT_DROPS.get(enemy.type,{})
	if not minion and not exclusive.is_empty() and randf()<float(exclusive.chance):
		items[exclusive.item]=1
	if enemy.get("elite",false) and randf()<0.12:
		items[enemy.rare_loot] = 1
	if rare:
		if randf()<0.25: items[Living.RARE[enemy.id].loot]=1
		_player.rareDefeats[enemy.id]=int(_player.rareDefeats.get(enemy.id,0))+1
	if first and enemy.has("trophy"):
		if str(enemy.id).begins_with("civ-"):_add_item(enemy.trophy,1)
		else:items[enemy.trophy]=1
	var family:String=_terrain.get("biome","")
	var artifact_id:String=LootRules.id_for(family,"elite")
	var extra_id:String=LootRules.roll_id(family,rank,first,randf(),rank=="elite" and _artifact_pending(artifact_id))
	if Content.ITEMS.has(extra_id):
		items[extra_id]=1
	var rolls: Dictionary = {}
	var affixes: Dictionary={}
	for id in items.keys():
		if not Content.ITEMS.has(id) or int(items[id])<=0:
			items.erase(id)
			continue
		if Content.ITEMS[id].kind == "equipment" and not Content.ITEMS[id].get("unique",false):
			var roll := randf()
			rolls[id] = 3 if (challenge and rank=="elite") or roll < 0.07 else (2 if (challenge and rank in ["commander","boss"]) or roll < 0.25 else (1 if roll < 0.65 or boss else 0))
			var extras: Array=Lore.roll_affixes(Content.ITEMS[id],boss,rare or (challenge and rank in ["boss","elite"]))
			if not extras.is_empty(): affixes[id]=extras
	if _terrain.get("weather") in ["cave","storm","ash"] and (boss or randf()<0.27):
		items.torch = 1
	if not minion and (boss or randf() < 0.10):
		items.rune_fragment = 2 if boss else 1
	# Loot supplies for future hunts, with a greater chance from bosses.
	if not minion and (boss or randf()<0.08):
		var rune_id: String = ["rune_fire","rune_ice","rune_poison","rune_lightning"].pick_random()
		if tier>=3: rune_id=["rune_light","rune_shadow","rune_ward","rune_lightning"].pick_random()
		items[rune_id] = 2 if boss else 1
	if Rules.attack_element(enemy.type)=="poison" and randf()<0.12: items.antidote=1
	var jewel: String = Rules.RESIST_LOOT.get(enemy.type,"")
	if not minion and not jewel.is_empty() and randf()<(0.12 if boss else 0.04): items[jewel]=1
	if not challenge: _player.bestiary[enemy.type] = int(_player.bestiary.get(enemy.type,0))+1
	_reputation("wardens", 8 if boss else 1)
	_faction_hunt(enemy,challenge)
	var loot: Dictionary = {"id": "loot-%d" % _next_loot_id, "x": enemy.x, "y": enemy.y, "items": items, "rolls":rolls, "affixes":affixes,"rareCorpse":rare, "corpseType":enemy.type,"gold": roundi(float(spec.gold)*(float(Biomes.RANKS[rank].xp) if challenge else 1.0)*(1.15 if _player.faction=="traders" and _player.reputation>=100 else 1.0))}
	if minion:loot.gold=Biomes.minion_reward(enemy,int(spec.gold),true)
	LootRules.ensure_nonempty(loot,Content.ITEMS)
	state.loot.append(loot)
	_next_loot_id += 1
	var overlevel: int = maxi(0,int(_player.level)-int(_terrain.get("max_level",_player.level))-3)
	var xp_earned: int = maxi(1,roundi(float(spec.xp)*(float(Biomes.RANKS[rank].xp) if challenge else (1.7 if rare else (3.0 if enemy.get("elite",false) else (1.6 if rank=="pawn" and spec.hp<400 else (1.3 if rank=="story" else 1.15)))))*maxf(0.2,1.0-overlevel*0.055)*(1.1 if _player.pet=="owl" else 1.0)))
	if minion:
		xp_earned=maxi(1,roundi(Biomes.minion_reward(enemy,int(spec.xp))*maxf(0.2,1.0-overlevel*0.055)*(1.1 if _player.pet=="owl" else 1.0)))
	if _player.huntReport.active:
		_player.huntReport.kills+=1
		_player.huntReport.xp+=xp_earned
		_player.huntReport.species[enemy.type]=int(_player.huntReport.species.get(enemy.type,0))+1
	_record("%s derrotado · +%d XP." % [Lore.enemy_name(enemy,spec.name),xp_earned],"combat")
	_award_xp(xp_earned)
	if challenge:
		if _player.autoLoot: _pickup(loot,true)
		if first: _record(("Líder territorial: " if str(enemy.id).begins_with("civ-") else "Crônicas dos Nove Selos: ")+str(enemy.encounter_name)+" derrotado.","reward")
		if state.targetId==enemy.id: _clear_combat_target()
		return
	_progress_story_hunt(enemy.type)
	if state.mapId=="cave" and enemy.type!="warden":
		_quest.huntHistory.cave = mini(3,int(_quest.huntHistory.get("cave",0))+1)
	if state.mapId=="cave" and _quest.stage=="hunt" and _quest.kills<3 and enemy.type!="warden":
		_quest.kills = mini(3,int(_quest.huntHistory.get("cave",0)))
		if _quest.kills == 3:
			_record("Caçada concluída. Fale com a anciã.", "quest")
	if Content.QUESTS.has(state.mapId):
		var task: Dictionary = Content.QUESTS[state.mapId]
		if enemy.type==task.kill_type:
			_quest.huntHistory[state.mapId] = mini(task.count,int(_quest.huntHistory.get(state.mapId,0))+1)
			var progress: Dictionary = _quest.expeditions.get(state.mapId,{})
			if progress.get("stage")=="hunt" and progress.kills<task.count:
				progress.kills = int(_quest.huntHistory[state.mapId])
				if progress.kills>=task.count:
					_record("Caçada concluída. Reúna o troféu e volte ao guia.","quest")
	if enemy.type == "warden":
		_quest.bossDefeated = true
		_record("O selo do guardião foi conquistado. Volte à vila." if _player.autoLoot else "Recolha o selo no espólio do guardião e volte à vila.", "quest")
	if _player.autoLoot: _pickup(loot,true)
	else: _update_quest()
	if state.targetId == enemy.id:
		_clear_combat_target()


func _mark_blood(intensity: float) -> void:
	_blood_sequence += 1
	state.effects[-1]["blood"] = intensity
	state.effects[-1]["bloodId"] = _blood_sequence


func _damage_enemy(enemy: Dictionary, amount: int, kind: String, element: String = "", multiplier: float = 1.0) -> void:
	if not enemy.alive:
		return
	enemy.hp = maxi(0, enemy.hp - amount)
	if amount>0 and _terrain.get("road_tiles",{}).has(_point(_player)) and _player.level<int(_terrain.get("min_level",1)):
		state.cooldowns.combat=maxf(state.cooldowns.combat,5.0)
	if _within_range(_point(enemy),_point(_player),int(Content.ENEMY_TYPES[enemy.type].radius)+2):
		AI.remember(enemy,_point(_player),AI.memory(enemy.type))
	if element.is_empty() or element=="physical" and is_equal_approx(multiplier,1.0):
		_effect(kind, enemy, amount)
	else:
		var label: String = "%d" % amount
		if multiplier>1.05: label += " ↑"
		elif multiplier<0.95: label += " ↓"
		state.effects.append({"kind":kind,"element":element,"x":enemy.x,"y":enemy.y,"text":label,"ttl":0.84})
	if amount>0:
		state.effects[-1].hurtActor="enemy:"+str(enemy.id)
		if enemy.hp==0:
			state.effects[-1].fallenType=str(enemy.get("art_type",enemy.type))
			state.effects[-1].fallenFacing=str(enemy.get("facing","down"))
	# Visual-only blood metadata. Stone, constructs and spectral enemies shed no blood.
	if amount > 0 and not enemy.type in ["sentinel","warden","runeguard","colossus","shade","eclipse_guard","crystal_crawler","magma_colossus","ice_golem","echo_sprite","echo_guard","echo_keeper","ember_golem","archive_wisp","star_sentry","bone_sentinel","glacial_colossus","wandering_skeleton","chained_wraith","undead_lich"]:
		_mark_blood(1.0 if enemy.hp == 0 else 0.65)
	enemy.attackWait = minf(enemy.attackWait, 0.8)
	if enemy.hp == 0:
		_defeat_enemy(enemy)


func _basic_attack(enemy: Dictionary) -> void:
	if not _charge_target.is_empty():return
	if state.cooldowns.attack > 0 or not enemy.alive or state.possessions.has(enemy.id) or not _within_range(_point(_player),_point(enemy),_player.range):
		return
	_face(_player, _point(enemy))
	state.cooldowns.attack = _player.attackDelay
	if _player.combatClass=="mystic":
		state.effects.append({"kind":"enemy_bolt","element":Classes.attack_element(_player),"x":enemy.x,"y":enemy.y,"originX":_player.x,"originY":_player.y,"ttl":0.3,"area":0,"text":""})
		_tag_motion(state.effects[-1],"hero","cast",_player,enemy)
	else:_strike_effect(enemy,"strike")
	var damage: int = _player.attack + randi_range(0, 3)
	if float(state.cooldowns.get("vocationRage",0))>0:damage=roundi(damage*1.12)
	if randf() < minf(0.50,0.05 + int(_player.passives.get("precision",0)) * 0.03 + float(_player.get("critBonus",0.0))):
		damage *= 2
		_effect("skill",enemy,"Crítico")
	var handling:=GearIdentity.profile(str(_player.equipment.weapon),Content.ITEMS[_player.equipment.weapon])
	var ready:=float(state.cooldowns.get("weaponTrait",0))<=0 and not str(handling["trait"]).is_empty()
	var bonus:=GearIdentity.bonus(handling,float(enemy.hp)/maxf(1,float(enemy.maxHp)),_distance(_point(enemy),_point(_player))) if ready else 1.0
	damage=roundi(damage*float(Discipline.modifiers(_player).basic)*float(handling.power)*bonus)
	if float(enemy.get("counterWindow",0))>0:
		damage=roundi(damage*1.15)
		enemy.erase("counterWindow")
		_effect("skill",enemy,"Contra-ataque!")
	var dealt: int = _element_hit(enemy,damage,"damage",Classes.attack_element(_player),true)
	if ready and dealt>0 and state.notice==null:_weapon_signature(handling,enemy,dealt,damage,bonus)
	_practice_weapon_hit(_weapon_branch())
	if dealt>0: _practice_discipline(_weapon_branch(),"strike")
	if dealt>0 and _player.element=="shadow":
		_player.hp = mini(_player.maxHp,_player.hp+maxi(1,int(dealt*0.08)))
	elif dealt>0 and _player.element=="heal":
		_player.hp = mini(_player.maxHp,_player.hp+maxi(1,int(dealt*0.05)))
	if dealt>0 and float(_player.get("leech",0.0))>0.0:
		var restored: int = mini(_player.maxHp-_player.hp,maxi(1,roundi(dealt*float(_player.leech))))
		if restored>0:
			_player.hp+=restored
			_effect("heal",_player,"+%d" % restored)


func _weapon_signature(profile:Dictionary,enemy:Dictionary,dealt:int,raw:int,bonus:float)->void:
	var triggered:=false
	var code:String=profile["trait"]
	match code:
		"execute","pierce","duel": triggered=bonus>1.0
		"renew","drain":
			var amount:=maxi(1,roundi(_player.maxHp*.03)) if code=="renew" else maxi(1,mini(roundi(dealt*.12),ceili(_player.maxHp*.05)))
			amount=mini(amount,_player.maxHp-_player.hp)
			if amount>0:
				_player.hp+=amount;_effect("heal",_player,"+%d"%amount);triggered=true
		"focus":
			var amount:=mini(_player.maxMana-_player.mana,maxi(1,roundi(_player.maxMana*.07)))
			if amount>0:_player.mana+=amount;_effect("heal",_player,"+%d mana"%amount);triggered=true
		"tempo":
			var before:float=_player.stamina
			_player.stamina=minf(100.0,before+14.0)
			triggered=_player.stamina>before
		"guard":state.cooldowns.guard=maxf(float(state.cooldowns.guard),1.2);triggered=true
		"cleave","ricochet":
			for other in state.enemies:
				if other.id==enemy.id or not _racial_target(other) or not _within_range(_point(enemy),_point(other),2 if code=="ricochet" else 1):continue
				_element_hit(other,maxi(1,roundi(raw*(.27 if code=="ricochet" else .35))),"damage",Classes.attack_element(_player),false,false)
				triggered=true
				break
		"frost","crystal","burn","shock","weaken":
			if enemy.alive:
				match code:
					"frost","crystal":
						var chill:=5.6 if code=="frost" else 2.6
						enemy.slow=maxf(chill,float(enemy.slow));_set_status(enemy,"chill",chill)
						if code=="crystal":_player.mana=mini(_player.maxMana,_player.mana+maxi(1,roundi(_player.maxMana*.04)))
					"burn":_apply_enemy_affliction(enemy,"burn",4.0,maxi(1,roundi(raw*.22)))
					"shock":_stun_enemy(enemy,.65)
					"weaken":enemy.injuryTime=maxf(3.0,float(enemy.get("injuryTime",0)))
				triggered=true
	if not triggered:return
	state.cooldowns.weaponTrait=float(profile.cd)
	state.effects.append({"kind":"weapon_trait","x":enemy.x,"y":enemy.y,"ttl":.64,"element":profile.traitElement,"text":str(profile.name).get_slice(" · ",0)})



func _nearest_enemy(radius: int = 8) -> Dictionary:
	var best: Dictionary = {}
	var smallest: int = radius + 1
	var origin: Vector2i = _point(_player)
	for enemy in state.enemies:
		var distance: int = _distance(origin, _point(enemy))
		if _racial_target(enemy) and distance < smallest:
			best = enemy
			smallest = distance
	return best


func _target_or_nearest() -> Dictionary:
	var target: Dictionary = _find_id(state.enemies, state.targetId)
	return target if not target.is_empty() and target.alive and not state.possessions.has(target.id) else _nearest_enemy()


func _target_enemy(enemy: Dictionary) -> bool:
	if not enemy.alive or state.possessions.has(enemy.id):
		return false
	state.targetId = enemy.id
	_action = {"kind": "attack", "id": enemy.id}
	state.path = []
	_route_wait = 0
	_follow_action()
	return true


func _follow_action() -> void:
	if _action.is_empty() or state.notice != null:
		return
	var kind: String = _action.kind
	var origin: Vector2i = _point(_player)
	var goal: Callable
	match kind:
		"attack":
			var enemy: Dictionary = _find_id(state.enemies, _action.id)
			if enemy.is_empty() or not enemy.alive or state.possessions.has(enemy.id):
				_clear_action()
				return
			var point: Vector2i = _point(enemy)
			if _within_range(origin, point, _player.range):
				state.path = []
				_basic_attack(enemy)
				return
			goal = func(next: Vector2i): return _within_range(next, point, _player.range)
		"talk", "loot", "gather", "feature":
			var entity: Dictionary = _find_id(_active_npcs() if kind == "talk" else (_terrain.get("resources", []) if kind == "gather" else (_terrain.get("features", [])+state.get("adventureSites",[])+state.get("legendarySites",[])+state.get("trialSites",[]) if kind == "feature" else state.loot)), _action.id)
			if entity.is_empty():
				_clear_action()
				return
			var point: Vector2i = _point(entity)
			if _distance(origin, point) <= 1:
				_clear_action()
				_face(_player, point)
				if kind == "talk":
					_open_npc(entity)
				elif kind == "gather":
					gather(entity.id)
				elif kind == "feature":
					_activate_feature(entity)
				else:
					_pickup(entity)
				return
			goal = func(next: Vector2i): return _distance(next, point) <= 1
		"track_walk":
			var point:Vector2i=_action.point
			if _action.has("npc_id"):
				var resident:=_find_id(_active_npcs(),str(_action.npc_id))
				if resident.is_empty():_clear_action();return
				point=_point(resident)
			if _distance(origin,point)<=1:
				_clear_action()
				return
			var gate_points:Dictionary={}
			for gate in _terrain.exits: gate_points[_point(gate)]=true
			goal=func(next:Vector2i): return _distance(next,point)<=1 and not gate_points.has(next)
		_:
			var point: Vector2i = _action.point
			if origin == point:
				_clear_motion()
				return
			goal = func(next: Vector2i): return next == point
	if _route_wait > 0:
		return
	_route_wait = 0.26 if kind == "attack" else 0.45
	var path = null
	# Use the physical road network whenever a walking destination can be
	# reached along it. Combat, gathering and exploration keep normal paths.
	if (kind in ["walk","track_walk"] or (kind=="feature" and str(_action.get("id","")).contains("-to-"))) and _terrain.get("road_tiles",{}).has(origin):
		path=_find_path(goal,true)
	if path==null: path=_find_path(goal)
	if path == null and kind != "attack":
		_record("Não há caminho até ali.")
		if kind=="walk": _clear_motion()
		else: _clear_action()
		return
	state.path = [] if path == null else path


func _check_rescue_return()->void:
	var recovery:Dictionary=_player.get("rescueReturn",{})
	if recovery.is_empty() or recovery.get("complete",false):return
	if str(recovery.get("map",""))!=state.mapId:return
	if _point(_player)!=_point(recovery):return
	recovery.complete=true
	if _player.trackedQuest=="rescue_return":_player.trackedQuest=""
	_record("Jornada concluída: você retornou ao local da queda.","quest")

func _lose_fight() -> void:
	var death_map:String=state.mapId
	var death_point:=_point(_player)
	var city:=Rescue.rescue_city(death_map,death_point,_player)
	var loss: int = mini(_player.gold, ceili(_player.gold * 0.15))
	_player.gold -= loss
	if _player.huntReport.active: _player.huntReport.loss+=loss
	_player.hp = _player.maxHp
	_player.mana = _player.maxMana
	_player.facing = "down"
	state.cooldowns.attack = 0.0
	state.cooldowns.skill = 0.0
	state.cooldowns.advanced = 0.0
	state.cooldowns.dodge = 0.0
	state.cooldowns.guard = 0.0
	state.cooldowns.evade = 0.0
	state.cooldowns.form=0.0
	_player.injury={"kind":"","left":0.0}
	_player.stamina = 100.0
	_player.afflictions.clear()
	_player.wardTime = 0.0
	# A new defeat replaces the previous unfinished return marker, not inventory.
	_player.rescueReturn={}
	_destination(city, Content.MAPS[city].start)
	_player.rescueReturn={"map":death_map,"x":death_point.x,"y":death_point.y,"city":city,"complete":false}
	_player.trackedQuest="rescue_return"
	_record("Você foi resgatado e levado aos curandeiros de "+Content.MAPS[city].name+".","quest")
	var message: String = "Você foi resgatado e levado aos curandeiros da cidade mais próxima: " + str(Content.MAPS[city].name) + "."
	if loss>0:message+=" Você perdeu %d moedas."%loss
	_open_notice("rescue","Resgatado",message)
	state.notice.city=Content.MAPS[city].name
	state.notice.loss=loss


func _enemy_cell_free(point:Vector2i,enemy:Dictionary,home:Vector2i,leash:int)->bool:
	if enemy.has("siegeFront") and _terrain.get("road_tiles",{}).has(point):return false
	return _distance(point,home)<=maxi(leash,_distance(_point(enemy),home)-1) and point!=_point(_player) and _walkable(point) and not _occupied(point,enemy.id) and not _terrain.exits.any(func(g):return _point(g)==point)


func _enemy_step(enemy:Dictionary,goal:Vector2i,home:Vector2i,leash:int,retreat:bool=false)->bool:
	var origin:Vector2i=_point(enemy)
	var best:Vector2i=origin
	var score:int=_distance(origin,goal)
	# Prefer a cheap direct step. Change axis preference per enemy for less
	# conga-line movement; occupancy prevents stacking on the hero or NPCs.
	var offset:int=absi(str(enemy.id).hash())%DIRECTIONS.size()
	for i in DIRECTIONS.size():
		var next:Vector2i=origin+DIRECTIONS[(i+offset)%DIRECTIONS.size()]
		if not _enemy_cell_free(next,enemy,home,leash): continue
		var d:int=_distance(next,goal)
		if (retreat and d>score and _line_of_sight(next,goal)) or (not retreat and d<score):
			best=next
			score=d
	# Local detour only when blocked. Bounded searches never flood-fill the
	# huge map, and only a strictly closer destination can win.
	if best==origin and not retreat and score>1:
		var queue:Array[Vector2i]=[origin]
		var depth:Dictionary={origin:0}
		var first:Dictionary={origin:origin}
		var cursor:=0
		while cursor<queue.size() and queue.size()<80:
			var at:Vector2i=queue[cursor]
			cursor+=1
			if int(depth[at])>=5: continue
			for delta in DIRECTIONS:
				var next:Vector2i=at+delta
				if depth.has(next) or not _enemy_cell_free(next,enemy,home,leash): continue
				depth[next]=int(depth[at])+1
				first[next]=next if at==origin else first[at]
				queue.append(next)
				var d:int=_distance(next,goal)
				if d<score:
					best=first[next]
					score=d
			if score<=1: break
	if best==origin: return false
	_face(enemy,best)
	enemy.x=best.x
	enemy.y=best.y
	return true


func _alert_pack(enemy:Dictionary,player_pos:Vector2i)->void:
	var family:String=AI.PACKS.get(enemy.type,"")
	if family.is_empty() or enemy.get("rank","")=="minion" or Biomes.opt_in(enemy) or enemy.get("eventEnemy",false) or enemy.get("aiSummoned",false) or state.possessions.has(enemy.id) or enemy.get("aiAlert",false): return
	enemy.aiAlert=true
	var origin:Vector2i=_point(enemy)
	for ally in state.enemies:
		if ally.id==enemy.id or not ally.alive or ally.get("rank","")=="minion" or Biomes.opt_in(ally) or ally.get("eventEnemy",false) or ally.get("aiSummoned",false) or state.possessions.has(ally.id) or AI.PACKS.get(ally.type,"")!=family or float(ally.get("aiMemory",0))>0: continue
		if _distance(origin,_point(ally))>3 or not _line_of_sight(origin,_point(ally)): continue
		var home:=Vector2i(int(ally.homeX),int(ally.homeY))
		if _distance(home,player_pos)>int(Content.ENEMY_TYPES[ally.type].radius)+3: continue
		AI.remember(ally,player_pos,1.8)
		# A received alert cannot relay through a chain of unseen allies.
		ally.aiAlert=true
		_effect("skill",ally,"!")
		break


# Tactical cooperation is local, observable, and never activates neutral
# optional bosses, controlled creatures, or unrelated encounter scripts.
func _tactical_ally(actor:Dictionary,other:Dictionary,family:String)->bool:
	return actor.id!=other.id and _racial_target(other) and not Biomes.opt_in(other) and not other.get("eventEnemy",false) and not other.get("aiSummoned",false) and AI.PACKS.get(other.type,"")==family and _distance(_point(actor),_point(other))<=4 and _line_of_sight(_point(actor),_point(other))


func _orc_heal_target(caster:Dictionary)->Dictionary:
	var chosen:Dictionary={}
	var fraction:=0.70
	for other in state.enemies:
		if not _tactical_ally(caster,other,"orcs") or float(other.get("aiMemory",0))<=0:continue
		var ratio:float=float(other.hp)/float(other.maxHp)
		if ratio<fraction:
			chosen=other
			fraction=ratio
	return chosen


func _start_enemy_cast(enemy:Dictionary,kind:String,target:Dictionary,duration:float)->void:
	AI.clear_warning(enemy)
	enemy.aiCastKind=kind
	enemy.aiCastTarget=target.id if not target.is_empty() else ""
	enemy.aiCastTime=duration
	enemy.aiCastTotal=duration
	enemy.aiTacticWait=14.0 if kind=="mend" else 18.0
	enemy.attackWait=maxf(enemy.attackWait,duration+0.9)
	if not target.is_empty():_face(enemy,_point(target))
	_record(Content.ENEMY_TYPES[enemy.type].name+": "+AI.MOVES[kind].name+"! "+AI.MOVES[kind].hint+".","combat")


func _enemy_minion_valid(minion:Dictionary)->bool:
	if not minion.alive or float(minion.get("aiLife",0))<=0:return false
	var owner:Dictionary=_find_id(state.enemies,minion.get("aiOwner",""))
	return _racial_target(owner) and not owner.get("aiReturning",false) and _distance(_point(owner),_point(minion))<=7


func _prune_enemy_minions(dt:float)->void:
	var removing:=false
	for minion in state.enemies:
		if not minion.get("aiSummoned",false):continue
		minion.aiLife=maxf(0,float(minion.aiLife)-dt)
		if not _enemy_minion_valid(minion):
			minion.alive=false
			if state.targetId==minion.id:_clear_combat_target()
			removing=true
	if removing:state.enemies=state.enemies.filter(func(e):return not e.get("aiSummoned",false) or e.alive)


func _can_raise_enemy(caster:Dictionary)->bool:
	if int(caster.get("aiTacticUses",0))>=2 or not _trial.is_empty():return false
	var active:=0
	for e in state.enemies:
		if e.get("aiSummoned",false) and e.alive:
			if e.aiOwner==caster.id:return false
			active+=1
	return active<3


func _raise_enemy(caster:Dictionary)->bool:
	if not _can_raise_enemy(caster):return false
	var origin:=_point(caster)
	var forbidden:=_adventure_forbidden()
	var home:=Vector2i(int(caster.homeX),int(caster.homeY))
	for d in DIRECTIONS:
		var spot:Vector2i=origin+d
		if forbidden.has(spot) or not _enemy_cell_free(spot,caster,home,int(Content.ENEMY_TYPES[caster.type].radius)+3):continue
		var hp:int=clampi(roundi(caster.maxHp*0.18),40,600)
		var minion:Dictionary={"id":"raised:"+str(caster.id),"type":"wandering_skeleton","x":spot.x,"y":spot.y,"homeX":spot.x,"homeY":spot.y,"rank":"pawn","hp":hp,"maxHp":hp,"alive":true,"facing":"down","moveWait":0.3,"attackWait":1.2,"stun":0.0,"slow":0.0,"respawn":0.0,"afflictions":{},"elementHits":0,"aiSummoned":true,"aiOwner":caster.id,"aiLife":12.0,"encounter_name":"Esqueleto conjurado"}
		AI.reset(minion)
		AI.remember(minion,_point(_player),2.0)
		# Never append to the canonical world array used by v14 saves.
		state.enemies=state.enemies.duplicate()
		state.enemies.append(minion)
		_effect("heal",minion,"Erguido")
		state.effects[-1].visualSpell="necromancy"
		return true
	return false


func _finish_enemy_cast(enemy:Dictionary)->void:
	var kind:String=enemy.get("aiCastKind","")
	var target:Dictionary=_find_id(state.enemies,enemy.get("aiCastTarget",""))
	AI.clear_warning(enemy)
	if kind=="mend":
		if not target.is_empty() and _tactical_ally(enemy,target,"orcs") and float(target.get("aiMemory",0))>0:
			var restored:int=mini(target.maxHp-target.hp,maxi(1,roundi(target.maxHp*0.10)))
			if restored>0:
				target.hp+=restored
				enemy.aiTacticUses=int(enemy.get("aiTacticUses",0))+1
				_effect("heal",target,"+%d"%restored)
				_motion_effect("enemy:"+str(enemy.id),"cast",enemy,target,.40)
	elif kind=="raise" and _within_range(_point(enemy),_point(_player),5) and _raise_enemy(enemy):
		enemy.aiTacticUses=int(enemy.get("aiTacticUses",0))+1
		_motion_effect("enemy:"+str(enemy.id),"cast",enemy,enemy,.40)


# A vanguard moves between the adventurer and the shaman; paired scouts
# approach opposite sides. All chosen cells pass the normal collision/leash.
func _formation_goal(enemy:Dictionary,role:String,hero_pos:Vector2i,home:Vector2i,leash:int)->Vector2i:
	var origin:=_point(enemy)
	var family:String="goblins" if role=="ambusher" else "orcs"
	var other:Dictionary={}
	for ally in state.enemies:
		if not _tactical_ally(enemy,ally,family) or float(ally.get("aiMemory",0))<=0:continue
		if role=="vanguard" and AI.role(ally.type)=="healer" and _distance(_point(ally),hero_pos)<=4:
			other=ally
			break
		if other.is_empty():other=ally
	if other.is_empty():return hero_pos
	var anchor:=_point(other)
	var protecting:bool=role=="vanguard" and AI.role(other.type)=="healer" and _distance(anchor,hero_pos)<=4
	var best:=hero_pos
	var score:=-999
	for d in DIRECTIONS:
		var pos:Vector2i=(anchor if protecting else hero_pos)+d
		if protecting and _distance(pos,hero_pos)>=_distance(anchor,hero_pos):continue
		if not _enemy_cell_free(pos,enemy,home,leash) or not _line_of_sight(pos,hero_pos):continue
		var value:int=-_distance(pos,origin)*2
		if protecting:value+=10-_distance(pos,hero_pos)
		else:value+=_distance(pos,anchor)*4
		if value>score:
			best=pos
			score=value
	enemy.aiGuarding=protecting and best!=hero_pos
	return best


func _begin_enemy_warning(enemy:Dictionary,kind:String,target:Vector2i,radius:int,duration:float)->bool:
	var origin:Vector2i=_point(enemy)
	if not _line_of_sight(origin,target): return false
	var tiles:Array=[]
	for point in AI.shape(kind,origin,target,radius):
		if point!=origin and _walkable(point) and _line_of_sight(origin,point):
			tiles.append({"x":point.x,"y":point.y})
	if not tiles.any(func(tile):return _point(tile)==target): return false
	AI.clear_warning(enemy)
	enemy.warning=duration
	enemy.warningTotal=duration
	enemy.warningKind=kind
	enemy.warningX=target.x
	enemy.warningY=target.y
	enemy.warningRadius=radius
	enemy.warningTiles=tiles
	_face(enemy,target)
	if kind!="heavy":
		_record("%s: %s! %s." % [Biomes.rank_name(enemy),AI.MOVES[kind].name,AI.MOVES[kind].hint],"combat")
	return true


func _resolve_enemy_warning(enemy:Dictionary,spec:Dictionary,player_pos:Vector2i)->void:
	var kind:String=enemy.get("warningKind","burst")
	var tiles:Array=enemy.get("warningTiles",[])
	var heavy:bool=kind=="heavy"
	var ranked:bool=enemy.get("elite",false) or enemy.get("rare",false) or Biomes.legacy_boss(enemy.type,spec) or Biomes.challenge(enemy)
	var power:float=float(AI.MOVES[kind].mult)*(1.20 if enemy.get("enraged",false) and not heavy else 1.0)
	var special_element:String=AI.tactic_element(kind,enemy.type)
	if kind=="acid":special_element="poison"
	elif kind=="breath":special_element=Rules.attack_element(enemy.type)
	if ranked and AI.BOSS_FAMILIES.has(enemy.type) and kind in ["pounce","charge","venom","frost_spikes","flame","quake","gale","siphon"]:power*=1.28
	if kind=="breath" and not ranked:power*=0.70
	var hit:bool=tiles.any(func(tile):return _point(tile)==player_pos)
	state.effects.append({"kind":"enemy_impact","tiles":tiles,"x":enemy.warningX,"y":enemy.warningY,"ttl":0.34,"text":"","element":special_element,"warningKind":kind})
	_tag_motion(state.effects[-1],"enemy:"+str(enemy.id),"cast" if kind in ["breath","acid","line","venom","frost_spikes","flame","siphon"] else ("pounce" if kind in ["pounce","charge"] else "strike"),enemy,{"x":enemy.warningX,"y":enemy.warningY})
	var escaped:bool=enemy.get("dodgeEscape",false) and not hit
	AI.clear_warning(enemy)
	if escaped and enemy.get("rank","")!="minion":
		enemy.counterWindow=2.5
		_effect("skill",enemy,"Brecha!")
	if heavy: enemy.attackWait=1.5
	if not heavy and ranked:
		var cadence:float=float({"general":7.0,"commander":6.0,"watch":6.0,"boss":5.2,"elite":4.6}.get(enemy.get("rank",""),6.0))
		enemy.specialWait=cadence*(0.55 if int(enemy.get("aiPhaseStage",1))>=3 else 0.6) if enemy.get("enraged",false) else cadence
	if not ranked and not heavy:enemy.attackWait=maxf(enemy.attackWait,1.3)
	if hit:
		var before_hp:int=_player.hp
		var before_map:String=state.mapId
		_enemy_hit(enemy,roundi(float(spec.damage)*power),ranked and not heavy,special_element,kind in ["acid","venom","frost_spikes","flame"])
		if kind=="siphon" and state.mapId==before_map and state.notice==null and _player.hp<before_hp:
			enemy.hp=mini(enemy.maxHp,enemy.hp+maxi(1,roundi((before_hp-_player.hp)*.5)))


func _guarded_traveler()->bool:
	return not _terrain.get("town",false) and _player.level<int(_terrain.get("min_level",1)) and _terrain.get("road_tiles",{}).has(_point(_player)) and state.targetId==null and state.cooldowns.combat<=0 and _trial.is_empty()


func _update_enemy(enemy: Dictionary, dt: float) -> void:
	var spec: Dictionary = Content.ENEMY_TYPES[enemy.type]
	var home:=Vector2i(int(enemy.homeX),int(enemy.homeY))
	var origin:Vector2i=_point(enemy)
	var player_pos:Vector2i=_point(_player)
	var distance:int=_distance(origin,player_pos)
	var home_distance:int=_distance(origin,home)
	if enemy.alive and distance>maxi(12,int(spec.radius)+4) and home_distance<2 and enemy.hp==enemy.maxHp and enemy.get("afflictions",{}).is_empty() and float(enemy.get("warning",0))<=0 and float(enemy.get("shotTimer",0))<=0 and float(enemy.get("dot",0))<=0 and float(enemy.get("aiMemory",0))<=0 and float(enemy.get("counterWindow",0))<=0:
		return
	if not enemy.alive:
		if not Rescue.can_respawn(enemy,spec):return
		enemy.respawn-=dt
		if enemy.respawn<=0 and _distance(player_pos,home)>2 and home!=player_pos and not _occupied(home,enemy.id):
			enemy.x=home.x
			enemy.y=home.y
			enemy.hp=enemy.maxHp
			enemy.alive=true
			if Living.RARE.has(enemy.id):
				enemy["rare"]=randf()<minf(0.25,float(Living.RARE[enemy.id].chance)*Chronicle.rare_factor(Calendar.weather(_terrain,_player)))
				if enemy.rare: _record("Uma presença rara surgiu em "+_terrain.name+".","quest")
			enemy.stun=0.0
			enemy.slow=0.0
			enemy.dot=0.0
			enemy.afflictions={}
			enemy.elementHits=0
			AI.reset(enemy)
		return
	if Biomes.opt_in(enemy):
		if Biomes.neutral(enemy): return
		if distance>maxi(12,int(spec.radius)+5) and home!=player_pos and not _occupied(home,enemy.id):
			enemy.x=home.x
			enemy.y=home.y
			enemy.hp=enemy.maxHp
			enemy.afflictions={}
			enemy.dot=0.0
			enemy.stun=0.0
			enemy.slow=0.0
			AI.reset(enemy)
			return
	_tick_enemy_afflictions(enemy,dt)
	if not enemy.alive: return
	if float(enemy.get("dot",0))>0:
		enemy.dot=maxf(0,float(enemy.dot)-dt)
		enemy.dotWait=float(enemy.get("dotWait",1))-dt
		if enemy.dotWait<=0:
			enemy.dotWait=1.0
			_damage_enemy(enemy,int(enemy.dotDamage),"skill")
			if not enemy.alive: return
	if state.possessions.has(enemy.id):
		AI.clear_warning(enemy)
		return
	if _guarded_traveler():
		AI.clear_warning(enemy)
		enemy.aiMemory=0.0
		enemy.attackWait=maxf(enemy.attackWait,0.6)
		return
	enemy.stun=maxf(0,enemy.stun-dt)
	enemy.slow=maxf(0,enemy.slow-dt)
	enemy.injuryTime=maxf(0,float(enemy.get("injuryTime",0))-dt)
	if enemy.has("counterWindow"):
		enemy.counterWindow=maxf(0,float(enemy.counterWindow)-dt)
		if enemy.counterWindow<=0:enemy.erase("counterWindow")
	enemy.moveWait-=dt
	enemy.attackWait-=dt
	enemy.aiMemory=maxf(0,float(enemy.get("aiMemory",0))-dt)
	enemy.aiRetreat=maxf(0,float(enemy.get("aiRetreat",0))-dt)
	enemy.aiTacticWait=maxf(0,float(enemy.get("aiTacticWait",2.5))-dt)
	enemy.aiPatrolWait=maxf(0,float(enemy.get("aiPatrolWait",4.0))-dt)
	# Stun interrupts ordinary charges/shots; ranked attacks keep their
	# visible warning and resume after their existing control reduction.
	if enemy.stun>0:
		if float(enemy.get("aiCastTime",0))>0 or (float(enemy.get("warning",0))>0 and (enemy.get("warningKind","") in ["heavy","acid"] or (not Biomes.opt_in(enemy) and not Biomes.legacy_boss(enemy.type,spec) and enemy.get("warningKind","") in ["pounce","charge","venom","frost_spikes","flame","quake","gale","siphon"]))) or (float(enemy.get("warning",0))>0 and enemy.get("warningKind","")=="breath" and not Biomes.opt_in(enemy) and not Biomes.legacy_boss(enemy.type,spec)) or (float(enemy.get("shotTimer",0))>0 and not Biomes.opt_in(enemy) and not Biomes.legacy_boss(enemy.type,spec)):
			AI.clear_warning(enemy)
			enemy.attackWait=maxf(enemy.attackWait,0.9)
		return
	var minion:bool=enemy.get("rank","")=="minion"
	var reach:int=1 if minion else Rules.reach(enemy.type)
	var style:String="melee" if minion else AI.style(enemy.type)
	var role:String="" if minion else AI.role(enemy.type)
	var scripted:bool=enemy.get("eventEnemy",false) or enemy.has("legendaryEvent") or enemy.has("trialEvent")
	var leash:int=4 if minion else int(spec.radius)+3
	var visible:bool=distance<=(2 if minion else maxi(int(spec.radius),reach)) and _line_of_sight(origin,player_pos)
	var special:bool=enemy.get("elite",false) or enemy.get("rare",false) or Biomes.legacy_boss(enemy.type,spec) or Biomes.challenge(enemy)
	if special:
		var phase_stage:int=3 if not scripted and enemy.hp<=enemy.maxHp*0.25 and (enemy.get("rank","") in ["boss","story"] or Biomes.legacy_boss(enemy.type,spec) or enemy.id=="era-conclave-general") else (2 if enemy.hp<=enemy.maxHp*0.5 else 1)
		if phase_stage>int(enemy.get("aiPhaseStage",1)):
			enemy.aiPhaseStage=phase_stage
			enemy.aiPhase=0
			enemy.specialWait=0.0
			if phase_stage==3:_record(Biomes.rank_name(enemy)+" entrou na fase final! Novos padrões de ataque.","combat")
		if enemy.hp<=enemy.maxHp*0.5 and not enemy.get("enraged",false):
			enemy.enraged=true
			enemy.specialWait=0.0
			_record(Biomes.rank_name(enemy)+" entrou em fúria! Ataques mais frequentes.","combat")
		enemy.specialWait=float(enemy.get("specialWait",5.0))-dt
	if float(enemy.get("aiCastTime",0))>0:
		if home_distance>=leash or distance>6 or not _line_of_sight(origin,player_pos):
			AI.clear_warning(enemy)
			return
		enemy.aiCastTime=maxf(0,float(enemy.aiCastTime)-dt)
		if enemy.aiCastTime<=0:_finish_enemy_cast(enemy)
		return
	if float(enemy.get("warning",0))>0:
		enemy.warning=maxf(0,float(enemy.warning)-dt)
		if enemy.warning<=0: _resolve_enemy_warning(enemy,spec,player_pos)
		return
	if float(enemy.get("shotTimer",0))>0:
		enemy.shotTimer=maxf(0,float(enemy.shotTimer)-dt)
		if enemy.shotTimer<=0:
			var hit_tile:=Vector2i(int(enemy.shotX),int(enemy.shotY))
			state.effects.append({"kind":"enemy_bolt","element":Rules.attack_element(enemy.type),"x":hit_tile.x,"y":hit_tile.y,"originX":enemy.x,"originY":enemy.y,"ttl":0.30,"text":""})
			_tag_motion(state.effects[-1],"enemy:"+str(enemy.id),"shot",enemy,{"x":hit_tile.x,"y":hit_tile.y})
			if player_pos==hit_tile and _distance(origin,player_pos)<=reach+1 and _line_of_sight(origin,player_pos):
				_enemy_hit(enemy,int(spec.damage),false)
			enemy.attackWait=2.2
		return
	# A creature that reached its leash must return before acquiring another
	# target. It never chases across an entire zone or through a passage.
	if home_distance>=leash: enemy.aiReturning=true
	if enemy.get("aiReturning",false) and home_distance<=1: enemy.aiReturning=false
	var returning:bool=enemy.get("aiReturning",false)
	if returning or not visible:enemy.aiGuarding=false
	enemy.aiHunt=not returning and role=="predator" and _player.hp<=_player.maxHp*0.35 and (visible or float(enemy.get("aiMemory",0))>0)
	if visible and not returning:
		AI.remember(enemy,player_pos,AI.memory(enemy.type)+(2.0 if enemy.aiHunt else 0.0))
		if distance<=3: _alert_pack(enemy,player_pos)
	elif float(enemy.aiMemory)<=0:
		enemy.aiAlert=false
	if not returning:
		if not minion and not scripted and _trial.is_empty() and not enemy.get("aiSummoned",false) and visible and enemy.aiTacticWait<=0:
			if role=="healer" and int(enemy.get("aiTacticUses",0))<2:
				var wounded:Dictionary=_orc_heal_target(enemy)
				if not wounded.is_empty():
					_start_enemy_cast(enemy,"mend",wounded,1.2)
					return
			elif role=="necromancer" and _can_raise_enemy(enemy):
				_start_enemy_cast(enemy,"raise",{},1.5)
				return
			elif role=="alchemist" and distance<=4 and _begin_enemy_warning(enemy,"acid",player_pos,1,1.15):
				enemy.aiTacticWait=9.0
				return
			elif role=="dragon" and not special and distance<=4 and _begin_enemy_warning(enemy,"breath",player_pos,2,1.5):
				enemy.aiTacticWait=10.0
				return
		if not minion and not special and not scripted and _trial.is_empty() and not enemy.get("aiSummoned",false) and visible and enemy.aiTacticWait<=0:
			var tactic:=AI.tactic(str(enemy.type))
			if not tactic.is_empty() and distance<=int(tactic.reach) and _begin_enemy_warning(enemy,tactic.kind,player_pos,int(tactic.radius),float(tactic.windup)):
				enemy.aiTacticWait=float(tactic.recovery)
				return
		if special and distance<=5 and visible and enemy.specialWait<=0:
			var sequence:Array=AI.sequence(str(enemy.get("rank","story"))) if scripted and not AI.BOSS_FAMILIES.has(enemy.type) else AI.boss_pattern(enemy.type,str(enemy.get("rank","story")),int(enemy.get("aiPhaseStage",1)))
			var phase:int=int(enemy.get("aiPhase",0))
			var kind:String=sequence[phase%sequence.size()]
			var radius:int=3 if enemy.get("enraged",false) or enemy.get("rank","")=="elite" else 2
			var windup:float=1.4
			if not scripted and AI.BOSS_FAMILIES.has(enemy.type):
				windup=1.55 if kind in ["breath","wing","quake","flame"] else 1.25
			if _begin_enemy_warning(enemy,kind,player_pos,radius,windup):
				enemy.aiPhase=phase+1
				return
		if reach>1 and distance>1 and distance<=reach and visible and enemy.attackWait<=0:
			enemy.shotTimer=0.85
			enemy.shotX=player_pos.x
			enemy.shotY=player_pos.y
			_face(enemy,player_pos)
			return
		if distance==1 and enemy.attackWait<=0:
			if not special and style=="brute" and _begin_enemy_warning(enemy,"heavy",player_pos,0,0.82): return
			enemy.attackWait=2.1 if minion else (1.50 if int(_terrain.min_level)<=4 and enemy.get("rank","pawn")=="pawn" else 1.12)
			_face(enemy,player_pos)
			_motion_effect("enemy:"+str(enemy.id),"strike",enemy,_player,.27)
			_enemy_hit(enemy,spec.damage+randi_range(0,2),false)
			return
		# Ranged foes reposition at most once per 3.8 seconds; melee heroes
		# can still close the gap. Strong enemies keep their rank script.
		if not special and style=="ranged" and distance==1 and enemy.moveWait<=0 and enemy.aiRetreat<=0:
			enemy.aiRetreat=3.8
			enemy.moveWait=spec.speed
			if _enemy_step(enemy,player_pos,home,leash,true): return
		if distance==1 or (reach>1 and distance<=reach and visible): return
	if enemy.moveWait>0: return
	enemy.moveWait=spec.speed*(1.8 if enemy.slow>0 else 1.0)*(0.78 if enemy.aiHunt else 1.0)
	var remembered:bool=float(enemy.aiMemory)>0 and not returning
	var goal:Vector2i=Vector2i(int(enemy.get("aiX",home.x)),int(enemy.get("aiY",home.y))) if remembered else home
	if not remembered and home_distance<2:
		if not minion and not special and not scripted and not returning and enemy.type in AI.PATROL and enemy.aiPatrolWait<=0 and distance<=int(spec.radius)+4:
			enemy.aiPatrolWait=4.0+float(posmod(str(enemy.id).hash(),3))
			var offset:=posmod(hash(str(enemy.id))+int(state.time/4.0),4)
			for i in 4:
				var cell:Vector2i=origin+DIRECTIONS[(offset+i)%4]
				if _distance(cell,home)<=2 and _enemy_cell_free(cell,enemy,home,leash):
					_face(enemy,cell);enemy.x=cell.x;enemy.y=cell.y;break
		if role in ["healer","necromancer"]:
			enemy.aiTacticUses=0
		return
	enemy.aiGuarding=false
	if visible and not returning and not scripted and role in ["vanguard","ambusher"] and distance<=5:
		goal=_formation_goal(enemy,role,player_pos,home,leash)
	if origin==goal:
		enemy.aiMemory=0.0
		return
	_enemy_step(enemy,goal,home,leash)


func _nonnegative_integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= 1000000000 and value == floor(value)


func _valid_position(map: Dictionary, value: Variant) -> bool:
	return value is Dictionary and _nonnegative_integer(value.get("x")) and _nonnegative_integer(value.get("y")) and _walkable_on(map, _point(value))


func _valid_inventory(inventory: Variant) -> bool:
	if not inventory is Dictionary:
		return false
	for id in inventory:
		if not Content.ITEMS.has(id) or not _nonnegative_integer(inventory[id]) or inventory[id] <= 0:
			return false
	return true


func _valid_facing(facing: Variant) -> String:
	return str(facing) if facing in ["up", "down", "left", "right"] else "down"


func _valid_player(map: Dictionary, player: Variant) -> bool:
	if not _valid_position(map, player) or not player.get("avatar") is Dictionary or not _valid_inventory(player.get("inventory")):
		return false
	for key in ["hp", "maxHp", "mana", "maxMana", "level", "xp", "nextXp", "gold"]:
		if not _nonnegative_integer(player.get(key)):
			return false
	if player.hp < 1 or player.hp > player.maxHp or player.mana > player.maxMana or player.level < 1 or player.xp >= player.nextXp or player.nextXp != _level_threshold(player.level):
		return false
	if not player.get("equipment") is Dictionary:
		return false
	for slot in ["weapon", "armor"]:
		var id = player.equipment.get(slot)
		if not player.inventory.has(id) or Content.ITEMS[id].get("slot") != slot:
			return false
	for slot in player.equipment:
		var equipped = player.equipment[slot]
		if not Content.GEAR_SLOTS.has(slot) or not player.inventory.has(equipped) or Content.ITEMS[equipped].get("slot")!=slot:
			return false
	if not player.get("mastery") is Dictionary or not player.get("skills") is Dictionary:
		return false
	for branch in Content.BRANCHES:
		if not _nonnegative_integer(player.mastery.get(branch)) or not _nonnegative_integer(player.skills.get(branch, 0)) or player.skills.get(branch, 0) > 10:
			return false
	return player.get("selectedSkill") == "basic" or Content.BRANCHES.has(player.get("selectedSkill"))


func _valid_world(map: Dictionary, world: Variant) -> bool:
	if not world is Dictionary or not world.get("enemies") is Array or not world.get("loot") is Array:
		return false
	var spawns: Array = _map_spawns(map)
	if world.enemies.size() != spawns.size():
		return false
	for i in spawns.size():
		var spawn: Dictionary = spawns[i]
		var enemy = world.enemies[i]
		if not _valid_position(map, enemy) or not _nonnegative_integer(enemy.get("hp")) or enemy.hp > spawn.maxHp or enemy.get("alive") != (enemy.hp > 0):
			return false
		for key in ["id", "type", "homeX", "homeY", "maxHp","elite","elite_name","rare_loot","rank","optional_encounter","encounter_name","encounter_lore","trophy","art_type"]:
			if enemy.get(key) != spawn.get(key):
				return false
		for key in ["moveWait", "attackWait", "stun", "slow", "respawn"]:
			var value = enemy.get(key)
			if not (value is int or value is float) or not is_finite(float(value)):
				return false
	for loot in world.loot:
		if not _valid_position(map, loot) or not loot.get("id") is String or not _nonnegative_integer(loot.get("gold")) or not _valid_inventory(loot.get("items")):
			return false
	return true


func _new_hunt_report() -> Dictionary:
	return {"active":false,"seconds":0.0,"kills":0,"xp":0,"gold":0,"value":0,"supplies":0,"loss":0,"species":{},"items":{}}


func begin_hunt() -> bool:
	if state.is_empty() or _player.huntReport.active: return false
	_player.huntReport=_new_hunt_report()
	_player.huntReport.active=true
	_record("Caçada iniciada. O registro contará XP, espólios e suprimentos.")
	return true


func end_hunt() -> bool:
	if state.is_empty() or not _player.huntReport.active: return false
	_player.huntReport.active=false
	_record("Caçada encerrada. Confira seu relatório no menu.")
	return true


func _hunt_supply(id: String) -> void:
	if _player.huntReport.active:
		_player.huntReport.supplies+=int(Content.ITEMS[id].get("buy",Content.ITEMS[id].get("sell",0)))


func _prepare_player(player: Dictionary) -> void:
	player.autoLoot = player.get("autoLoot",true) if player.get("autoLoot",true) is bool else true
	Calendar.prepare(player)
	Chronicle.normalize(player)
	Politics.normalize(player)
	Age.normalize(player)
	Residents.normalize(player,Content.MAPS)
	_normalize_injury(player)
	player.formLock=_finite_bounded(player.get("formLock",0),0,65)
	Evolution.normalize(player)
	player.baseArmor=int(_finite_bounded(player.get("baseArmor",Content.CLASSES[player.avatar.classId].armor),0,10))
	var origin: String=str(player.get("birthplace","village"))
	player.birthplace=origin if origin=="village" or origin in Content.HOMELANDS.BIRTHPLACES.values() else "village"
	var old_rescue:Variant=player.get("rescueReturn",{})
	player.rescueReturn={}
	if old_rescue is Dictionary and Content.MAPS.has(old_rescue.get("map","")) and Rescue.town(str(old_rescue.get("city",""))) and _valid_position(Content.MAPS[old_rescue.map],old_rescue):
		player.rescueReturn={"map":str(old_rescue.map),"x":int(old_rescue.x),"y":int(old_rescue.y),"city":str(old_rescue.city),"complete":bool(old_rescue.get("complete",false))}
	var tracked:Variant=player.get("trackedQuest","")
	player.trackedQuest=tracked if tracked is String and Tracker.valid_id(tracked) else ""
	if player.trackedQuest=="resident" and player.residentRequests.active.is_empty():player.trackedQuest=""
	if player.trackedQuest=="rescue_return" and (player.rescueReturn.is_empty() or player.rescueReturn.get("complete",false)):player.trackedQuest=""
	_prepare_living_player(player)
	_prepare_city_quests(player)
	var raw_trade:Variant=player.get("regionalTrade",{})
	player.regionalTrade={}
	if raw_trade is Dictionary:
		for id in Trade.MARKETS:
			player.regionalTrade[id]=int(_finite_bounded(raw_trade.get(id,0),0,25))
	_rebuild_local_reputation(player)
	_prepare_adventure(player)
	player.afflictions = _normalized_status(player.get("afflictions",{}))
	player.wardTime = _finite_bounded(player.get("wardTime",0),0,12)
	player.runeStarterClaimed = bool(player.get("runeStarterClaimed",false))
	var selected: String = str(player.get("selectedRune","rune_fire"))
	player.selectedRune = selected if Content.ITEMS.get(selected,{}).get("kind","")=="rune" else "rune_fire"
	if not player.get("exploration") is Dictionary: player.exploration = {}
	var exploration: Dictionary = player.exploration
	if not exploration.get("flags") is Dictionary: exploration.flags = {}
	if not exploration.get("sequence") is Dictionary: exploration.sequence = {}
	for id in exploration.flags.keys():
		if exploration.flags[id] != true: exploration.flags.erase(id)
	for id in exploration.sequence.keys():
		if not Content.PUZZLES.has(id) or not _nonnegative_integer(exploration.sequence[id]):
			exploration.sequence.erase(id)
		else:
			exploration.sequence[id] = clampi(int(exploration.sequence[id]), 0, Content.PUZZLES[id].order.size())
	if not player.get("huntReport") is Dictionary: player.huntReport=_new_hunt_report()
	var report: Dictionary=player.huntReport
	report.active=bool(report.get("active",false))
	report.seconds=clampf(float(report.get("seconds",0)),0.0,1000000000.0)
	for field in ["kills","xp","gold","value","supplies","loss"]:
		report[field]=clampi(int(report.get(field,0)),0,1000000000)
	for field in ["species","items"]:
		if not report.get(field) is Dictionary: report[field]={}
		for id in report[field].keys():
			if (field=="species" and not Content.ENEMY_TYPES.has(id)) or (field=="items" and not Content.ITEMS.has(id)) or not _nonnegative_integer(report[field][id]):
				report[field].erase(id)
	if player.has("points"):
		player.retiredPoints = maxi(int(player.get("retiredPoints",0)),maxi(0,int(player.points)))
		player.erase("points")
	for key in ["masteryPractice","techniquePractice","advancedPractice","passivePractice"]:
		if not player.get(key) is Dictionary: player[key]={}
	if player.get("mastery") is Dictionary:
		for id in Content.BRANCHES:
			if not player.mastery.has(id):
				player.mastery[id] = 0
			elif _nonnegative_integer(player.mastery[id]):
				player.mastery[id]=int(player.mastery[id])
	if player.get("skills") is Dictionary:
		for id in Content.BRANCHES:
			if player.skills.has(id) and _nonnegative_integer(player.skills[id]):
				player.skills[id]=int(player.skills[id])
	for key in ["professions", "passives", "discovered", "resourceCooldowns", "advancedRanks", "quality", "refinements", "bestiary", "pets", "mounts", "farm", "contracts", "achievements"]:
		if not player.get(key) is Dictionary:
			player[key] = {}
	for id in Content.PROFESSIONS:
		if not player.professions.get(id) is Dictionary:
			player.professions[id] = {"level":1,"xp":0}
		var prof: Dictionary = player.professions[id]
		prof.level = clampi(int(prof.get("level",1)),1,100)
		prof.xp = maxi(0,int(prof.get("xp",0)))
	for id in Content.PASSIVES:
		# Rank remains unchanged; only the new progress counter is initialized.
		player.passives[id] = clampi(int(player.passives.get(id,0)),0,10)
		player.passivePractice[id]=clampi(int(player.passivePractice.get(id,0)),0,passive_required(player.passives[id])-1) if player.passives[id]<Content.PASSIVES[id].max else 0
	if not Content.FACTIONS.has(player.get("faction")):
		player.faction = ""
	player.reputation = maxi(0,int(player.get("reputation",0)))
	player.factionReward = bool(player.get("factionReward",false))
	Factions.normalize(player)
	Calendar.prepare(player)
	Mysteries.normalize(player)
	player.stamina = clampf(float(player.get("stamina",100.0)),0,100)
	player.torchTime = clampf(float(player.get("torchTime",0.0)),0,TORCH_SECONDS)
	player.torchLit = bool(player.get("torchLit",false)) and player.torchTime>0
	player.bank = maxi(0,int(player.get("bank",0)))
	player.house = bool(player.get("house",false))
	player.advancedBranch = str(player.get("advancedBranch",""))
	player.pet = str(player.get("pet","")) if Content.PETS.has(player.get("pet")) and player.pets.has(player.get("pet")) else ""
	player.mount = str(player.get("mount","")) if Content.MOUNTS.has(player.get("mount")) and player.mounts.has(player.get("mount")) else ""
	for branch in Content.ADVANCED:
		player.advancedRanks[branch] = clampi(int(player.advancedRanks.get(branch,0)),0,5)
		var m: int = int(player.mastery.get(branch,0)) if player.get("mastery") is Dictionary else 0
		var rank: int = int(player.skills.get(branch,0)) if player.get("skills") is Dictionary else 0
		var adv: int = int(player.advancedRanks[branch])
		player.masteryPractice[branch]=clampi(int(player.masteryPractice.get(branch,0)),0,mastery_required(m)-1) if m>=0 and m<MASTERY_CAP else 0
		player.techniquePractice[branch]=clampi(int(player.techniquePractice.get(branch,0)),0,technique_required(rank)-1) if rank>0 and rank<TECHNIQUE_CAP else 0
		player.advancedPractice[branch]=clampi(int(player.advancedPractice.get(branch,0)),0,advanced_required(adv)-1) if adv>0 and adv<ADVANCED_CAP else 0
	for item_id in player.quality.keys():
		if not player.get("inventory",{}).has(item_id) or Content.ITEMS.get(item_id,{}).get("unique",false): player.quality.erase(item_id)
		else: player.quality[item_id] = clampi(int(player.quality[item_id]),0,3)
	for item_id in player.refinements.keys():
		if not player.get("inventory",{}).has(item_id) or Content.ITEMS.get(item_id,{}).get("unique",false): player.refinements.erase(item_id)
		else: player.refinements[item_id] = clampi(int(player.refinements[item_id]),0,10)


func _discover() -> void:
	if not _player.discovered.get(state.mapId) is Dictionary:
		_player.discovered[state.mapId] = {}
	var cx: int = floori(float(_player.x)/6)
	var cy: int = floori(float(_player.y)/6)
	for y in range(maxi(0,cy-1),mini(ceili(float(_terrain.height)/6),cy+2)):
		for x in range(maxi(0,cx-1),mini(ceili(float(_terrain.width)/6),cx+2)):
			_player.discovered[state.mapId]["%d,%d" % [x,y]] = true


func _profession_xp(id: String, amount: int) -> void:
	var prof: Dictionary = _player.professions[id]
	prof.xp += amount
	while prof.level < 100 and prof.xp >= prof.level * 24:
		prof.xp -= prof.level * 24
		prof.level += 1
		_record("%s · nível %d" % [Content.PROFESSIONS[id].name,prof.level], "reward")


func gather(id: String) -> bool:
	var node: Dictionary = _find_id(_terrain.get("resources",[]),id)
	if node.is_empty() or _distance(_point(node),_point(_player)) > 1:
		return false
	if float(_player.resourceCooldowns.get(id,0)) > Time.get_unix_time_from_system():
		_record("O recurso está se regenerando.")
		return false
	var tier: int = node.tier
	if _player.professions[node.kind].level < 1 + (tier-1)*3:
		_record("Treine %s até o nível %d." % [Content.PROFESSIONS[node.kind].name,1+(tier-1)*3])
		return false
	var material: String = node.get("material",Content.PROFESSIONS[node.kind].materials[tier-1])
	var climate_bonus:int=Calendar.yield_bonus(_terrain,_player,node.kind)
	var amount: int = node.amount + climate_bonus + Trade.yield_bonus(_player.professions[node.kind].level) + (1 if _player.pet == "fox" else 0) + (int(Lore.race(_player.avatar).get("fish",0)) if node.kind=="fishing" else 0)
	_add_item(material,amount)
	_player.resourceCooldowns[id] = Time.get_unix_time_from_system() + node.cooldown
	_profession_xp(node.kind, 9*tier)
	_award_xp(3*tier)
	_reputation("ancients",tier)
	if node.kind == "fishing":
		_reputation("traders",tier)
	_effect("loot",node,"+"+str(amount))
	_record("Coletado: %d× %s%s" % [amount,Content.ITEMS[material].name," (+1 clima favorável)" if climate_bonus else ""],"loot")
	return true


func craft(id: String) -> bool:
	if not Content.RECIPES.has(id) or not _terrain.get("town",state.mapId=="village"):
		_record("Fabrique em uma cidade segura.")
		return false
	var merchant: String = _specialist()
	if not merchant.is_empty() and id not in Content.CITY.recipe_ids(merchant,Content.RECIPES,Content.ITEMS): return false
	var recipe: Dictionary = Content.RECIPES[id]
	if recipe.has("region") and recipe.region!=state.mapId:
		_record("Fabricado exclusivamente em "+Content.MAPS[recipe.region].name+".")
		return false
	if _player.professions[recipe.profession].level < recipe.level or _player.gold < recipe.gold:
		return false
	for material in recipe.materials:
		if _quest_item_reserved(material) or int(_player.inventory.get(material,0)) < recipe.materials[material]:
			return false
	for material in recipe.materials:
		for amount in recipe.materials[material]:
			_remove_item(material)
	_player.gold -= recipe.gold
	_add_item(recipe.item,recipe.quantity)
	_profession_xp(recipe.profession,recipe.level*12)
	_reputation("traders",recipe.level*2)
	if recipe.profession == "alchemy":
		_reputation("ancients",recipe.level*2)
	_record("Fabricado: "+Content.ITEMS[recipe.item].name,"reward")
	return true


func join_faction(id: String) -> bool:
	if state.mapId != "capital" or not Content.FACTIONS.has(id) or not _player.faction.is_empty():
		_record("Escolha uma facção na Vigília de Aurora. A adesão é permanente.")
		return false
	_player.faction = id
	Factions.normalize(_player)
	_record("Você se juntou a "+Content.FACTIONS[id].name,"reward")
	return true


func _reputation(id: String, amount: int) -> void:
	if _player.faction == id:
		var old_rank:int=Factions.rank(_player.reputation)
		_player.reputation += amount
		var new_rank:int=Factions.rank(_player.reputation)
		if new_rank>old_rank: _record("Nova patente: "+Factions.TITLES[id][new_rank]+".","reward")
		_update_stats()


func claim_faction() -> bool:
	if _player.faction.is_empty() or _player.reputation < 50 or _player.factionReward or state.mapId != "capital":
		return false
	_player.factionReward = true
	_add_item(Content.FACTIONS[_player.faction].reward,1)
	_record("Você recebeu a recompensa da facção.","reward")
	return true


func accept_faction_service() -> bool:
	if state.is_empty() or state.mapId!="capital" or _player.faction.is_empty(): return false
	var service:Dictionary=_player.factionService
	var index:int=service.completed
	var spec:Dictionary=Factions.mission(_player.faction,index)
	if spec.is_empty() or service.active or _player.reputation<Factions.REQUIREMENTS[index]: return false
	service.active=true
	service.kills=0
	_record("Serviço da facção: "+spec.title,"quest")
	return true


func _faction_hunt(enemy:Dictionary,challenge:bool)->void:
	var service:Dictionary=_player.factionService
	if not service.active: return
	var spec:Dictionary=Factions.mission(_player.faction,service.completed)
	if Factions.matches(spec,state.mapId,enemy,challenge) and service.kills<int(spec.count):
		service.kills+=1
		if service.kills==spec.count: _record("Serviço pronto para entrega em Aurora: "+spec.title,"quest")


func claim_faction_service() -> bool:
	if state.is_empty() or state.mapId!="capital" or _player.faction.is_empty(): return false
	var service:Dictionary=_player.factionService
	var spec:Dictionary=Factions.mission(_player.faction,service.completed)
	if not service.active or spec.is_empty() or Factions.progress(spec,_player)<int(spec.count): return false
	if spec.kind=="deliver":
		for id in spec.materials:
			if _quest_item_reserved(id): return false
		for id in spec.materials:
			for i in spec.materials[id]: _remove_item(id)
	service.completed+=1
	service.active=false
	service.kills=0
	_add_item(spec.gift,spec.quantity)
	_reputation(_player.faction,spec.rep)
	_record("Serviço concluído: "+spec.title+" · +%d reputação."%spec.rep,"reward")
	return true


func _step_delay() -> float:
	var delay: float = Content.MOUNTS[_player.mount].speed if Content.MOUNTS.has(_player.mount) and _nearest_enemy(5).is_empty() else GRID_STEP
	return delay * (0.88 if _player.avatar.classId=="scout" else 1.0) * float(Lore.race(_player.avatar).get("move",1.0)) * (1.5 if _has_status(_player,"chill") else 1.0) * (1.25 if _player.injury.kind=="fracture" else 1.0) * (float(Evolution.form(_player).get("move",1.0)) if float(state.cooldowns.get("form",0))>0 else 1.0)


func _hurt(damage: int, periodic: bool = false, element: String = "") -> void:
	state.cooldowns.combat = 5.0
	if state.cooldowns.evade > 0 and not periodic:
		_effect("heal",_player,"Esquivou")
		return
	if state.cooldowns.guard > 0 and not periodic:
		damage = maxi(1,int(damage*0.45))
	if not periodic and float(state.cooldowns.get("form",0))>0:
		damage=maxi(1,roundi(damage*float(Evolution.form(_player).get("incoming",1.0))))
	if damage>0 and not periodic:
		_practice_passive("vigor")
		if _weapon_branch()=="sword" and _player.equipment.has("shield"): _practice_mastery("shield")
	_player.hp = maxi(0,_player.hp-damage)
	if element.is_empty(): _effect("hurt",_player,-damage)
	else: state.effects.append({"kind":"hurt","element":element,"x":_player.x,"y":_player.y,"text":"-%d" % damage,"ttl":0.84})
	if damage>0:
		state.effects[-1].hurtActor="hero"
	if damage > 0 and not periodic:
		_mark_blood(0.5)
	if damage>=maxi(8,ceili(_player.maxHp*0.20)) and not periodic and state.cooldowns.guard<=0 and _player.hp>0:
		_player.injury={"kind":"fracture" if element=="physical" or element.is_empty() else "trauma","left":45.0}
		_record("Ferimento crítico: "+_injury_text(_player.injury.kind)+".","combat")
		cancel_charge()
	if _player.hp == 0:
		_lose_fight()


func _apply_dot(enemy: Dictionary, duration: float, damage: int) -> void:
	enemy.dot = duration
	enemy.dotWait = 1.0
	enemy.dotDamage = damage


func guard()->bool:
	cancel_charge()
	if state.is_empty() or state.notice!=null or float(state.cooldowns.get("manualGuard",0))>0 or float(state.cooldowns.guard)>0 or _player.stamina<30.0:return false
	_player.stamina-=30.0
	state.cooldowns.guard=1.25
	state.cooldowns.manualGuard=5.0
	_effect("heal",_player,"Bloqueio")
	return true

# Choose a safe cardinal escape when no direction was explicitly supplied.
func dodge_direction(hero:Dictionary,target:Variant,requested:Variant=null)->Vector2i:
	if requested is Vector2i and requested in DIRECTIONS:return requested
	var pos:=_point(hero)
	var preferred:Vector2i={"up":Vector2i.UP,"down":Vector2i.DOWN,"left":Vector2i.LEFT,"right":Vector2i.RIGHT}.get(hero.facing,Vector2i.DOWN)
	if target!=null:
		var foe:=_find_id(state.enemies,target)
		if not foe.is_empty():preferred=AI.direction(_point(foe),pos)
	var threats:Array=[]
	for foe in state.enemies:
		if foe.alive and float(foe.get("warning",0))>0 and foe.get("warningTiles",[]).any(func(tile):return _point(tile)==pos):
			threats.append(foe)
	if threats.is_empty():
		var first:=pos+preferred
		if _walkable(first) and not _occupied(first) and not _terrain.exits.any(func(exit):return _point(exit)==first):return preferred
	var best:=preferred
	var best_score:=-1000
	for delta in DIRECTIONS:
		var end:=pos
		for i in 3:
			var next:Vector2i=end+delta
			if not _walkable(next) or _occupied(next):break
			if _terrain.exits.any(func(exit):return _point(exit)==next):break
			end=next
		var score:int=_distance(pos,end)*2+(1 if delta==preferred else 0)
		for foe in threats:
			if foe.warningTiles.any(func(tile):return _point(tile)==end):score-=20
		if score>best_score:best_score=score;best=delta
	return best

func dodge(direction:Variant=null) -> bool:
	if state.is_empty() or state.notice!=null or state.cooldowns.dodge>0:return false
	var cost:float=25.0-_artifact("dodge_cost")
	if _player.stamina<cost:return false
	var start:=_point(_player)
	var delta:=dodge_direction(_player,state.targetId,direction)
	var first:=start+delta
	if not _walkable(first) or _occupied(first) or _terrain.exits.any(func(exit):return _point(exit)==first):return false
	cancel_charge()
	_clear_action()
	var origin:String=state.mapId
	state.cooldowns.evade=0.65
	for i in 3:
		var next:=_point(_player)+delta
		if _terrain.exits.any(func(exit):return _point(exit)==next):break
		if not _take_step(next) or state.mapId!=origin or state.notice!=null:break
	_player.stamina-=cost
	state.cooldowns.dodge=3.0-_artifact("dodge_delay")
	state.cooldowns.evade=0.65
	if state.mapId==origin and state.notice==null:
		for foe in state.enemies:
			if not foe.alive or float(foe.get("warning",0))<=0:continue
			var tiles:Array=foe.get("warningTiles",[])
			if tiles.any(func(tile):return _point(tile)==start) and not tiles.any(func(tile):return _point(tile)==_point(_player)):
				foe.dodgeEscape=true
		_motion_effect("hero","dodge",{"x":start.x,"y":start.y},_player,.38)
		state.effects[-1].endX=_player.x
		state.effects[-1].endY=_player.y
		_effect("heal",_player,"Esquiva")
	return true


func select_advanced(branch: String) -> bool:
	if not _skill_compatible(branch) or int(_player.advancedRanks.get(branch,0)) <= 0:
		return false
	_player.advancedBranch = branch
	_update_stats()
	return true


func advanced_data(branch: String) -> Dictionary:
	if not _skill_compatible(branch) or int(_player.advancedRanks.get(branch,0))<=0:
		return {}
	var data: Dictionary = Content.ADVANCED[branch].duplicate()
	data.rank = int(_player.advancedRanks[branch])
	data.branch = branch
	return _discipline_skill(data)


func advanced() -> bool:
	return cast_advanced(_player.advancedBranch)


func cast_advanced(branch: String) -> bool:
	var skill_data: Dictionary = advanced_data(branch)
	if state.notice != null or skill_data.is_empty() or state.cooldowns.advanced > 0 or _player.mana < skill_data.cost:
		return false
	if _has_status(_player,"shock"):
		_record("Choque: aguarde para usar técnicas.")
		return false
	var enemy: Dictionary = _target_or_nearest()
	var defensive: bool = skill_data.style == "barrier"
	if not defensive and (enemy.is_empty() or not _within_range(_point(_player),_point(enemy),skill_data.reach)):
		_record("Aproxime-se do alvo para a técnica avançada.")
		return false
	_player.mana -= skill_data.cost
	state.cooldowns.advanced = skill_data.delay
	var rank: int = skill_data.rank
	if defensive:
		state.cooldowns.guard = 7.0
		var recovered: int = mini(_player.maxHp-_player.hp,_player.maxHp/5+rank*10)
		_player.hp += recovered
		_effect("heal",_player,"Muralha +%d" % recovered)
		if not _nearest_enemy(5).is_empty():
			_practice_mastery(branch,3)
			_practice_passive("arcane")
			_practice_technique(branch,true)
			_practice_discipline(branch,"technique")
		return true
	_face(_player,_point(enemy))
	_strike_effect(enemy,"ability")
	var damage: int = roundi((roundi(_player.attack*2.5) + 12 + rank*7)*float(Discipline.modifiers(_player).skill))
	if skill_data.style in ["guard","burn","stun"] or skill_data.branch == "crossbow":
		for other in state.enemies:
			if other.id != enemy.id and other.alive and not Biomes.neutral(other) and _within_range(_point(enemy),_point(other),2):
				_element_hit(other,int(damage*0.5),"skill",Rules.weapon_element(_player.element),false)
				if other.alive and skill_data.style == "stun":
					_stun_enemy(other,1.4)
	if skill_data.style == "guard":
		state.cooldowns.guard = 5.0
	if skill_data.branch == "dagger":
		state.cooldowns.evade = 0.8
	match skill_data.style:
		"bleed": _apply_dot(enemy,4.0,8+rank*4+int(damage*0.12))
		"burn": _apply_enemy_affliction(enemy,"burn",4.0,8+rank*4+int(damage*0.12))
		"stun": _stun_enemy(enemy,2.0)
		"slow": enemy.slow = 5.0
	var dealt:int=_element_hit(enemy,damage,"skill",Rules.weapon_element(_player.element),true)
	if dealt>0: _practice_discipline(branch,"technique")
	_practice_weapon_hit(branch,3)
	if branch!="staff": _practice_passive("arcane")
	_practice_technique(branch,true)
	return true


func _specialist() -> String:
	if state.is_empty() or state.notice==null or state.notice.kind!="shop": return ""
	var id: String=str(state.notice.get("merchant",""))
	return id if Content.CITY.SHOPS.has(id) else ""


func rest_at_inn() -> bool:
	if state.is_empty() or state.mapId!="village" or _specialist()!="vale_inn": return false
	var inn: Dictionary=Content.CITY.SHOPS.vale_inn
	if _distance(_point(_player),_point(inn))>1 or _player.gold<Content.CITY.REST_PRICE: return false
	if _player.hp==_player.maxHp and _player.mana==_player.maxMana and _player.stamina>=100.0 and _player.injury.left<=0: return false
	_player.gold-=Content.CITY.REST_PRICE
	_player.hp=_player.maxHp
	_player.mana=_player.maxMana
	_player.stamina=100.0
	_player.injury={"kind":"","left":0.0}
	Calendar.advance(_player,120.0)
	_update_politics()
	_record("Você descansou na Estalagem da Lanterna. Vida, mana e vigor restaurados.","reward")
	return true


func _migrate_city_positions(saved: Dictionary) -> void:
	var city: Dictionary=Content.MAPS.village
	var old: Dictionary=Content.FRONTIER.REGIONS.village
	if saved.get("mapId")=="village":
		Content.CITY.relocate(city,old,saved.player)
	var data: Variant=saved.player.get("adventure")
	if data is Dictionary and data.get("active") is Dictionary:
		var a: Dictionary=data.active
		if a.get("map")=="village":
			var used: Array=[]
			for key in ["origin","site","detour"]:
				Content.CITY.relocate(city,old,a.get(key),used)
				if a.get(key) is Dictionary and a[key].has("x") and a[key].has("y"):
					if _nonnegative_integer(a[key].x) and _nonnegative_integer(a[key].y): used.append(_point(a[key]))
			# A wandering foe can also be standing in a future building.
			if a.get("enemy") is Dictionary:
				Content.CITY.relocate(city,old,a.enemy,used)
				var home: Dictionary={"x":a.enemy.get("homeX"),"y":a.enemy.get("homeY")}
				Content.CITY.relocate(city,old,home,used)
				a.enemy.homeX=home.x
				a.enemy.homeY=home.y
	var world: Variant=saved.worlds.get("village")
	if world is Dictionary and world.get("loot") is Array:
		for loot in world.loot: Content.CITY.relocate(city,old,loot)


func _town() -> bool:
	return _terrain.get("town",state.mapId=="village")


func refine(id: String) -> bool:
	if not _town() or not _player.inventory.has(id) or Content.ITEMS[id].kind != "equipment" or Content.ITEMS[id].get("unique",false):
		return false
	if not Content.CITY.can_refine(_specialist(),id,Content.ITEMS[id]): return false
	var rank: int = int(_player.refinements.get(id,0))
	var cost: int = 25*(rank+1)
	var required: int = rank/3+1
	if rank >= 10 or _player.gold < cost or int(_player.inventory.get("rune_fragment",0)) < required:
		return false
	_player.gold -= cost
	for i in required: _remove_item("rune_fragment")
	_player.refinements[id] = rank+1
	_update_stats()
	_record("%s +%d refinado!" % [Content.ITEMS[id].name,rank+1],"reward")
	return true


func bank_move(amount: int) -> bool:
	if not _town() or amount == 0:
		return false
	if amount > 0 and amount <= _player.gold:
		_player.gold -= amount
		_player.bank += amount
	elif amount < 0 and -amount <= _player.bank:
		_player.bank += amount
		_player.gold -= amount
	else:
		return false
	_record("Banco: %d moedas guardadas." % _player.bank)
	return true


func regional_order(region: String) -> bool:
	if state.is_empty() or state.mapId!=region or not _town(): return false
	var date:int=Trade.day()
	var order:Dictionary=Trade.order(region,date,Content.ITEMS)
	if order.is_empty() or int(_player.contracts.get(order.key,-1))==date: return false
	if _quest_item_reserved(order.id) or int(_player.inventory.get(order.id,0))<order.count: return false
	for i in order.count: _remove_item(order.id)
	_player.gold+=order.gold
	_player.contracts[order.key]=date
	_player.regionalTrade[region]=mini(25,int(_player.regionalTrade.get(region,0))+2)
	_rebuild_local_reputation(_player)
	for profession in Content.PROFESSIONS:
		if order.id in Content.PROFESSIONS[profession].materials or (not Content.REGIONAL.material_city(order.id).is_empty() and Content.REGIONAL.CULTURES[Content.REGIONAL.material_city(order.id)].kind==profession):
			_profession_xp(profession,18)
			break
	_reputation("traders",3)
	_record("Encomenda regional entregue: +%d moedas." % order.gold,"reward")
	return true


func contract(id: String) -> bool:
	if not _town() or not Content.CONTRACTS.has(id):
		return false
	var day: int = floori(Time.get_unix_time_from_system()/86400.0)
	if int(_player.contracts.get(id,-1)) == day:
		return false
	var order: Dictionary = Content.CONTRACTS[id]
	for material in order.materials:
		if int(_player.inventory.get(material,0)) < int(order.materials[material]):
			return false
	for material in order.materials:
		for i in order.materials[material]: _remove_item(material)
	_player.contracts[id] = day
	_player.gold += order.gold
	_award_xp(order.xp)
	_reputation("traders",5)
	_record("Contrato concluído: "+order.name,"reward")
	return true


# Recruits are separate from legacy pets and mounts. All transactions happen
# in a town, and a downed ally keeps its wounds through travel and the save.
func ally_command(id:String,command:String,value:String="")->bool:
	if not Allies.ALLIES.has(id) or state.is_empty(): return false
	var spec:Dictionary=Allies.ALLIES[id]
	var owned:Dictionary=_player.allies
	if command=="recruit":
		if owned.has(id) or state.mapId!=spec.town or _player.level<spec.level or _player.gold<spec.cost: return false
		_player.gold-=spec.cost
		owned[id]=Allies.fresh(id)
		_player.activeAlly=id
		_place_ally()
		_record(spec.name+" juntou-se à sua expedição.","reward")
		return true
	if not owned.has(id): return false
	var r:Dictionary=owned[id]
	if command=="mode":
		if _player.activeAlly!=id or not Allies.MODES.has(value): return false
		r.mode=value
		_sync_ally()
		return true
	if not _town(): return false
	match command:
		"select":
			if _player.activeAlly==id: return false
			_player.activeAlly=id
			_place_ally()
		"dismiss":
			if _player.activeAlly!=id: return false
			_player.activeAlly=""
			_place_ally()
		"rest":
			if r.hp==Allies.max_hp(id,r) and r.vigor==Allies.VIGOR: return false
			var price:int=Allies.rest_cost(r)
			if _player.gold<price: return false
			_player.gold-=price
			r.hp=Allies.max_hp(id,r)
			r.vigor=Allies.VIGOR
			if _player.activeAlly==id and state.ally.is_empty(): _place_ally()
		"upgrade":
			if value not in ["weapon","armor"] or r[value]>=2 or r.level<3+int(r[value])*3: return false
			var price:Dictionary=Allies.gear_cost(r[value])
			if _player.gold<price.gold or int(_player.inventory.get("iron_ore",0))<price.ore: return false
			_player.gold-=price.gold
			for n in int(price.ore): _remove_item("iron_ore")
			r[value]+=1
		_: return false
	_sync_ally()
	return true

func _ally_record()->Dictionary:
	return _player.allies.get(_player.activeAlly,{}) if not _player.is_empty() else {}

func _place_ally()->void:
	state.ally={}
	_ally_move=0.0
	_ally_action=0.0
	_ally_participation.clear()
	var r:Dictionary=_ally_record()
	if r.is_empty() or r.hp<=0: return
	var id:String=_player.activeAlly
	var spec:Dictionary=Allies.ALLIES[id]
	var pos:Vector2i=_point(_player)
	for d in DIRECTIONS:
		var q:Vector2i=pos+d
		if _walkable(q) and not _occupied(q):
			pos=q
			break
	var avatar:Dictionary={"name":spec.name,"classId":spec.classId,"skin":spec.skin,"hair":spec.hair,"tunic":spec.tunic}
	state.ally={"id":id,"x":pos.x,"y":pos.y,"facing":"down","avatar":avatar,"combatClass":spec.classId,"equipment":{"weapon":spec.weapon,"armor":"vest"}}
	_sync_ally()

func _sync_ally()->void:
	var r:Dictionary=_ally_record()
	if r.is_empty() or r.hp<=0:
		state.ally={}
		return
	if state.ally.is_empty(): return
	state.ally.hp=r.hp
	state.ally.maxHp=Allies.max_hp(_player.activeAlly,r)
	state.ally.vigor=r.vigor
	state.ally.mode=r.mode
	state.ally.level=r.level
	var base:String=Allies.ALLIES[_player.activeAlly].weapon
	var weapon:String=base+"_"+str(r.weapon) if r.weapon>0 else base
	state.ally.equipment.weapon=weapon if Content.ITEMS.has(weapon) else base
	if _player.activeAlly=="brann": state.ally.equipment.shield="woodshield"

func _tick_ally(dt:float)->void:
	var r:Dictionary=_ally_record()
	if r.is_empty() or r.hp<=0 or state.ally.is_empty(): return
	_ally_move=maxf(0,_ally_move-dt)
	_ally_action=maxf(0,_ally_action-dt)
	if _ally_move>0: return
	var origin:Vector2i=_point(state.ally)
	var hero:Vector2i=_point(_player)
	var separation:int=_distance(origin,hero)
	_ally_move=0.09 if separation>5 else 0.15
	# A mounted player can outrun a follower. Regroup only after leaving
	# danger, never to bypass a combat or restore supplies.
	if separation>12 and state.cooldowns.combat<=0 and _nearest_enemy(6).is_empty():
		_place_ally()
		return
	var desired:int=4 if r.mode=="retreat" else 1
	if r.mode=="retreat" and _distance(origin,hero)<3:
		for d in DIRECTIONS:
			var q:Vector2i=origin+d
			if _walkable(q) and not _occupied(q) and _distance(q,hero)>_distance(origin,hero):
				var danger:bool=false
				for enemy in state.enemies:
					if enemy.alive and _distance(q,_point(enemy))<=1:
						danger=true
						break
				if danger: continue
				_face(state.ally,q)
				state.ally.x=q.x
				state.ally.y=q.y
				return
	if _distance(origin,hero)<=desired and origin!=hero: return
	# Bounded breadth-first pursuit through genuine map cells. Does not reserve
	# tiles or block the player's corridors; no movement through walls.
	var queue:Array[Vector2i]=[origin]
	var first:Dictionary={origin:origin}
	var cursor:int=0
	var best:Vector2i=origin
	var score:int=_distance(origin,hero) if origin!=hero else 999
	while cursor<queue.size() and cursor<96:
		var here:Vector2i=queue[cursor]
		cursor+=1
		for d in DIRECTIONS:
			var q:Vector2i=here+d
			if first.has(q) or not _walkable(q) or _occupied(q) or q==hero: continue
			first[q]=q if here==origin else first[here]
			queue.append(q)
			var dist:int=_distance(q,hero)
			if dist<score:
				best=q
				score=dist
			if score<=desired: break
		if score<=desired: break
	if best==origin: return
	var step:Vector2i=first[best]
	_face(state.ally,step)
	state.ally.x=step.x
	state.ally.y=step.y

func _ally_ready(enemy:Dictionary,reach:int)->bool:
	var r:Dictionary=_ally_record()
	return not r.is_empty() and r.mode=="support" and r.hp>0 and r.vigor>0 and not state.ally.is_empty() and _ally_action<=0 and _distance(_point(state.ally),_point(_player))<=4 and _distance(_point(state.ally),_point(enemy))<=reach and _line_of_sight(_point(state.ally),_point(enemy))

func _ally_support(enemy:Dictionary)->void:
	var id:String=_player.activeAlly
	var r:Dictionary=_ally_record()
	if not _ally_ready(enemy,5): return
	_face(state.ally,_point(enemy))
	if id=="lyra" and enemy.hp>1:
		var damage:int=mini(enemy.hp-1,mini(2+r.level+2*r.weapon,maxi(1,roundi(_player.attack*0.12))))
		r.vigor-=1
		_ally_action=3.0
		_ally_participation[enemy.id]=id
		state.effects.append({"kind":"strike","x":enemy.x,"y":enemy.y,"text":"","ttl":0.25,"originX":state.ally.x,"originY":state.ally.y,"classId":"scout"})
		_tag_motion(state.effects[-1],"ally:"+str(state.ally.id),"shot",state.ally,enemy)
		_damage_enemy(enemy,damage,"damage")
	elif id=="mira" and r.vigor>=2 and _player.hp*10<_player.maxHp*7:
		var heal:int=mini(_player.maxHp-_player.hp,mini(3+r.level/2+2*r.weapon,maxi(1,roundi(_player.maxHp*0.08))))
		_player.hp+=heal
		r.vigor-=2
		_ally_action=8.0
		_ally_participation[enemy.id]=id
		_effect("heal",_player,"+"+str(heal))
	_sync_ally()

func _ally_guard(enemy:Dictionary,damage:int)->int:
	var id:String=_player.activeAlly
	var r:Dictionary=_ally_record()
	if not _ally_ready(enemy,2): return damage
	if id!="brann" or damage<=1: return damage
	var absorbed:int=mini(damage-1,mini(3+r.level/2+r.weapon,maxi(1,roundi(damage*0.12))))
	var loss:int=maxi(1,absorbed-int(r.armor))
	r.hp=maxi(0,int(r.hp)-loss)
	r.vigor-=1
	_ally_action=2.0
	_ally_participation[enemy.id]=id
	_effect("hurt",state.ally,-loss)
	if r.hp==0: _record(Allies.ALLIES[id].name+" caiu. Recupere-o em uma cidade.","combat")
	_sync_ally()
	return damage-absorbed

# Nearby ranged/support recruits can be caught in the enemy's blows.
func _ally_exposure(enemy:Dictionary,damage:int)->void:
	var r:Dictionary=_ally_record()
	if r.is_empty() or r.mode!="support" or state.ally.is_empty() or _player.activeAlly=="brann" or _distance(_point(state.ally),_point(enemy))>2: return
	var loss:int=maxi(1,roundi(damage*0.15)-int(r.armor))
	r.hp=maxi(0,int(r.hp)-loss)
	_effect("hurt",state.ally,-loss)
	if r.hp==0: _record(Allies.ALLIES[_player.activeAlly].name+" caiu. Recupere em uma cidade.","combat")
	_sync_ally()

func _ally_victory(enemy:Dictionary)->void:
	var id:String=str(_ally_participation.get(enemy.id,""))
	_ally_participation.erase(enemy.id)
	if id.is_empty() or not _player.allies.has(id): return
	var r:Dictionary=_player.allies[id]
	if r.level>=Allies.CAP: return
	var rank:String=str(enemy.get("rank","pawn"))
	# Repeated hunting of much weaker regions grants only one point.
	var reward:int=1 if rank=="minion" or _player.level>int(_terrain.max_level)+3 else (4 if rank in ["general","commander","boss","elite","story","watch"] else 2)
	r.xp+=reward
	if r.xp>=Allies.threshold(r.level):
		r.xp-=Allies.threshold(r.level)
		r.level+=1
		if r.level>=Allies.CAP: r.xp=0
		_record("%s · nível %d." % [Allies.ALLIES[id].name,r.level],"reward")
	_sync_ally()


func companion(id: String, kind: String) -> bool:
	var catalog: Dictionary = Content.PETS if kind == "pet" else Content.MOUNTS
	var owned: Dictionary = _player.pets if kind == "pet" else _player.mounts
	if id.is_empty():
		_player[kind] = ""
		_update_stats()
		return true
	if not catalog.has(id):
		return false
	if not owned.has(id):
		if not _town() or _player.gold < catalog[id].cost:
			return false
		_player.gold -= catalog[id].cost
		owned[id] = true
	_player[kind] = id
	_update_stats()
	_record(catalog[id].name+" acompanha você.","reward")
	return true


func buy_house() -> bool:
	if _player.house or not _town() or _player.gold < 750:
		return false
	_player.gold -= 750
	_player.house = true
	_record("Você adquiriu o Refúgio do Vale. A entrada fica na Vigília de Aurora.","reward")
	return true


func visit_home() -> bool:
	if not _player.house or state.mapId != "capital":
		return false
	_destination("home",Content.MAPS.home.start)
	return true


func plant(plot: int, crop: String) -> bool:
	if not _player.house or state.mapId != "home" or plot<0 or plot>=4 or not crop in ["herb","wood"]:
		return false
	var key: String = str(plot)
	if _player.farm.has(key) or _player.gold < 5 or int(_player.inventory.get(crop,0)) < 1:
		return false
	_remove_item(crop)
	_player.gold -= 5
	_player.farm[key] = {"crop":crop,"ready":Time.get_unix_time_from_system()+60.0}
	_record("Plantio iniciado. Colheita em 1 minuto.")
	return true


func harvest(plot: int) -> bool:
	var key: String = str(plot)
	if state.mapId != "home" or not _player.house or not _player.farm.has(key):
		return false
	var crop: Dictionary = _player.farm[key]
	if float(crop.ready)>Time.get_unix_time_from_system():
		return false
	_add_item(str(crop.crop),4)
	_player.farm.erase(key)
	_profession_xp("herbalism",8)
	_record("Colheita realizada! +4 recursos.","reward")
	return true


func customize_appearance(key: String, value: String) -> bool:
	if state.is_empty() or not _town() or not key in ["skin","hair","accent","eyes","hairStyle","detail","heritage","bodyType","silhouette","trimStyle","gender"]:
		return false
	var candidate: Dictionary=_player.avatar.duplicate()
	candidate[key]=value
	var normalized: Dictionary=_normalize_avatar(candidate)
	if normalized[key]!=value or normalized[key]==_player.avatar.get(key): return false
	_player.avatar=normalized
	_record("Você mudou sua aparência.","info")
	return true


func dye_tunic(color: String) -> bool:
	if not _town() or _player.gold < 20 or _player.avatar.tunic == color or not color in ["#4c8a77","#9e574d","#6c83ac","#a98249","#8165a2","#c1c9c0","#353d49","#c27c49","#e5dec9","#765038","#909598","#c6a04c","#277b80","#992d47"]:
		return false
	_player.gold -= 20
	_player.avatar.tunic = color
	_record("Sua túnica foi tingida.","reward")
	return true


func achievement_progress(id: String) -> int:
	var goal: Dictionary = Content.ACHIEVEMENTS[id]
	match goal.type:
		"maps": return _player.discovered.size()
		"kills":
			var total := 0
			for n in _player.bestiary.values(): total += int(n)
			return total
		"quests":
			var total := 0
			for q in _quest.expeditions.values():
				if q.stage=="complete": total+=1
			return total
		"level": return _player.level
		"refine":
			var maximum := 0
			for n in _player.refinements.values(): maximum=maxi(maximum,int(n))
			return maximum
	return 0


func claim_achievement(id: String) -> bool:
	if not Content.ACHIEVEMENTS.has(id) or _player.achievements.has(id):
		return false
	var goal: Dictionary = Content.ACHIEVEMENTS[id]
	if achievement_progress(id)<goal.count:
		return false
	_player.achievements[id] = true
	_player.gold += goal.gold
	_award_xp(goal.xp)
	_add_item("rune_fragment",goal.runes)
	_record("Conquista: "+goal.name,"reward")
	return true

func _stun_enemy(enemy: Dictionary, duration: float) -> void:
	enemy.stun = maxf(float(enemy.stun),duration*Biomes.control_factor(enemy))


func _mitigated_damage(raw: int, boss_attack: bool = false, rank_minimum: float = 0.0) -> int:
	# Armor remains valuable but cannot neutralize a much stronger enemy.
	return maxi(2,maxi(raw-int(_player.defense*0.85),ceili(raw*maxf(rank_minimum,0.34 if boss_attack else 0.25))))


func toggle_torch() -> bool:
	if state.is_empty():
		return false
	if _player.torchLit:
		_player.torchLit = false
		_record("Você apagou a tocha. O combustível restante foi preservado.")
		return true
	if _player.torchTime<=0:
		if int(_player.inventory.get("torch",0))<1:
			_record("Você não tem uma tocha. Compre, fabrique ou encontre uma na mina.")
			return false
		_remove_item("torch")
		_hunt_supply("torch")
		_player.torchTime = TORCH_SECONDS
	_player.torchLit = true
	_record("Você acendeu a tocha.","loot")
	return true


func _quest_item_reserved(id: String) -> bool:
	if id=="relic":
		return _quest.stage!="complete"
	for map_id in Content.QUESTS:
		if Content.QUESTS[map_id].token==id and _quest.expeditions.get(map_id,{}).get("stage")!="complete":
			return true
	return false


func _repair_quests() -> void:
	if not _quest.get("huntHistory") is Dictionary:
		_quest.huntHistory = {}
	var cave_kills: int = int(_quest.get("kills",0))
	var dead_cave := 0
	for enemy in _worlds.cave.enemies:
		if Biomes.challenge(enemy): continue
		if not enemy.alive and enemy.type!="warden":
			dead_cave += 1
		if enemy.type=="warden" and not enemy.alive:
			_quest.bossDefeated = true
	_quest.huntHistory.cave = mini(3,maxi(cave_kills,maxi(dead_cave,int(_quest.huntHistory.get("cave",0)))))
	if _quest.stage=="hunt":
		_quest.kills = int(_quest.huntHistory.cave)
	# Legacy saves can have lost the unique, non-respawning boss relic.
	if _quest.bossDefeated and _quest.stage!="complete" and not _player.inventory.has("relic"):
		var relic_exists := false
		for loot in _worlds.cave.loot:
			if loot.items.has("relic"): relic_exists = true
		if not relic_exists:
			for enemy in _worlds.cave.enemies:
				if enemy.type=="warden" and not enemy.alive:
					_worlds.cave.loot.append({"id":"loot-%d" % _next_loot_id,"x":enemy.x,"y":enemy.y,"items":{"relic":1},"gold":0})
					_next_loot_id += 1
					break
	for id in Content.QUESTS:
		var task: Dictionary = Content.QUESTS[id]
		var progress: Dictionary = _quest.expeditions.get(id,{})
		var dead := 0
		for enemy in _worlds[id].enemies:
			if not Biomes.challenge(enemy) and enemy.type==task.kill_type and not enemy.alive: dead+=1
		var zones := 0
		for region in Content.MAPS:
			for spawn in Content.MAPS[region].enemies:
				if spawn.type==task.kill_type:
					zones += 1
					break
		# A unique species' bestiary count can reconstruct pre-update progress even after respawn.
		var past: int = int(_player.bestiary.get(task.kill_type,0)) if zones==1 else 0
		var recorded: int = mini(task.count,maxi(past,maxi(dead,maxi(int(progress.get("kills",0)),int(_quest.huntHistory.get(id,0))))))
		_quest.huntHistory[id] = recorded
		if not progress.is_empty():
			progress.kills = task.count if progress.stage=="complete" else recorded
		if progress.get("stage")!="complete" and not _player.inventory.has(task.token):
			var found := false
			for loot in _worlds[id].loot:
				if loot.items.has(task.token): found=true
			if not found:
				for enemy in _worlds[id].enemies:
					if enemy.type==task.boss and (not enemy.alive or int(_player.bestiary.get(task.boss,0))>0):
						_worlds[id].loot.append({"id":"loot-%d" % _next_loot_id,"x":enemy.homeX,"y":enemy.homeY,"items":{task.token:1},"gold":0})
						_next_loot_id+=1
						break
	# A free, one-time supply near the mine entrance, available even for old saves.
	if not _quest.get("torchCacheAdded",false):
		var spawn: Dictionary = Content.MAPS.cave.start
		_worlds.cave.loot.append({"id":"loot-%d" % _next_loot_id,"x":spawn.x,"y":spawn.y,"items":{"torch":1},"gold":0})
		_next_loot_id+=1
		_quest.torchCacheAdded=true


func quick_potion(heals: bool) -> bool:
	var small: String = "health" if heals else "mana"
	var large: String = "greater_"+small
	var missing: int = (_player.maxHp-_player.hp) if heals else (_player.maxMana-_player.mana)
	var power: int = Content.ITEMS[large].get("heal" if heals else "mana",0)
	if _player.inventory.has(large) and (missing>=power or not _player.inventory.has(small)):
		return use_item(large)
	return use_item(small)


# Exploration is independent of quest and mastery progression. Features are reusable
# except treasure chests; unlocks and puzzle progress persist per campaign.
func _explored_flag(id: String) -> bool:
	return bool(_player.exploration.flags.get(id,false))


func _trigger_trap(feature: Dictionary) -> void:
	if _explored_flag(str(feature.disabled_by)) or float(_trap_times.get(feature.id,-10.0)) + 3.0 > float(state.time):
		return
	_trap_times[feature.id] = state.time
	_record("Armadilha! %s." % feature.name,"combat")
	_hurt(int(feature.damage))


func _activate_feature(feature: Dictionary) -> bool:
	if feature.kind=="era_ending":
		if Age.chapter(_player)<3:
			_record("O Oráculo ainda guarda a mesa do tratado.","quest");return false
		if Age.chapter(_player)==4:
			var finale:Dictionary=Age.ENDINGS[_player.era.ending]
			_open_notice("dialog",finale.name,finale.text);return true
		_open_notice("era_ending","O destino das âncoras","Os representantes aguardam sua decisão. A escolha é definitiva nesta campanha.")
		state.notice.feature_id=feature.id
		state.notice.choices=[]
		for ending in Age.ENDINGS:
			state.notice.choices.append({"id":ending,"text":Age.ENDINGS[ending].name+" · "+Age.ENDINGS[ending].text})
		return true
	if feature.kind in ["local_site","survey"] and _distance(_point(feature),_point(_player))<=1:
		_progress_resident_request("site",str(feature.id))
	if feature.kind in ["local_site","survey"] and _progress_city_task("site",feature.id):return true
	if feature.kind=="local_site":
		_player.exploration.flags[feature.id]=true
		_open_notice("dialog",feature.name,feature.text)
		return true
	if feature.kind=="civilization":
		var id:String=str(feature.get("civilization",""))
		if not Content.CIVILIZATIONS.SITES.has(id):return false
		var spec:Dictionary=Content.CIVILIZATIONS.SITES[id]
		_player.exploration.flags[feature.id]=true
		_open_notice("dialog",spec.name,"Território identificado · "+spec.family+"
"+spec.zone+"
Líder local: "+spec.roles[2][1]+". O confronto é opcional. "+("Vitória registrada." if Content.CIVILIZATIONS.defeated(_player,id) else "A primeira vitória rende uma insígnia única."))
		return true
	if feature.kind=="trial": return _open_trial(feature)
	if feature.kind=="legendary": return _open_legendary(feature)
	if feature.kind=="adventure": return _open_adventure(feature)
	if feature.kind in ["mystery_clue","mystery_seal"]: return _open_mystery(feature)
	var flags: Dictionary = _player.exploration.flags
	var id: String = feature.id
	match feature.kind:
		"passage":
			if feature.has("era_chapter") and Age.chapter(_player)<int(feature.era_chapter):
				_record("Travessia bloqueada: nível 45 para terras distantes; Conclave após os dois guardiões.","quest");return false
			for requirement in ["tool","key"]:
				if feature.has(requirement) and not _player.inventory.has(feature[requirement]):
					_record("%s: você precisa de %s." % [feature.name,Content.ITEMS[feature[requirement]].name],"quest")
					return false
			if feature.has("flag") and not _explored_flag(feature.flag):
				_record("Porta selada. Procure uma inscrição e as runas.","quest")
				return false
			var first: bool = not _explored_flag(id)
			flags[id] = true
			_destination(feature.to,feature.spawn)
			if first: _record("Nova passagem descoberta: %s." % feature.name,"quest")
			return true
		"chest":
			if _explored_flag(id):
				_record("Este baú já está vazio.")
				return false
			for required in feature.get("requires",[]):
				if not _explored_flag(required):
					_record("Registre os cinco marcos da região antes de abrir a relíquia.","quest")
					return false
			if feature.has("defeat") and not _explored_flag("defeat:"+str(feature.defeat)):
				_record("O guardião ainda protege este tesouro.","quest")
				return false
			flags[id] = true
			var rewards := PackedStringArray()
			for item in feature.items:
				_add_item(item,int(feature.items[item]))
				rewards.append("%s ×%d" % [Content.ITEMS[item].name,feature.items[item]])
			_player.gold += int(feature.gold)
			_award_xp(int(feature.xp))
			_record("%s: %d moedas, %d XP e %s." % [feature.name,feature.gold,feature.xp,", ".join(rewards)],"loot")
			if feature.has("requires"):
				_record("Missão de exploração concluída · "+_terrain.survey.name,"reward")
			_open_notice("dialog",feature.name,"%d moedas · %d XP\n%s" % [feature.gold,feature.xp,"\n".join(rewards)])
			return true
		"buried":
			if _explored_flag(id):
				_record("O esconderijo já foi esvaziado.")
				return false
			if not _player.inventory.has("shovel"):
				_record("Terra remexida. É necessária uma pá.","quest")
				return false
			_open_notice("riddle",feature.name,str(feature.question))
			state.notice["feature_id"]=id
			state.notice["choices"]=[]
			for i in feature.answers.size():
				state.notice.choices.append({"id":str(i),"text":str(feature.answers[i])})
			return true
		"survey":
			var first: bool = not _explored_flag(id)
			flags[id] = true
			var count := 0
			for zone in _terrain.zones:
				if _explored_flag(zone.marker): count += 1
			if first: _record("Marco registrado: %s · %d/5." % [feature.name,count],"quest")
			var hint := "Registre os cinco marcos para abrir a relíquia."
			if count==5:
				hint = "Todos os marcos foram encontrados. Procure a relíquia no último setor."+(" Derrote seu vigia." if not str(_terrain.survey.elite).is_empty() else "")
			if _terrain.zones[2].marker==id: hint+=" Observe marcas de terra remexida nos arredores; leve uma pá."
			_open_notice("dialog",feature.name,"%s\n%d/5 · %s" % [feature.text,count,hint])
			return true
		"inscription":
			flags[id] = true
			_open_notice("dialog",feature.name,feature.text)
			return true
		"rune":
			var puzzle: Dictionary = Content.PUZZLES[feature.puzzle]
			if _explored_flag(puzzle.flag):
				_record("As runas já estão alinhadas.")
				return true
			var progress: int = int(_player.exploration.sequence.get(feature.puzzle,0))
			if progress >= puzzle.order.size() or puzzle.order[progress] != id:
				_player.exploration.sequence[feature.puzzle] = 0
				_record("A luz das runas se apagou. Tente a sequência novamente.","quest")
				return false
			progress += 1
			_player.exploration.sequence[feature.puzzle] = progress
			if progress == puzzle.order.size():
				flags[puzzle.flag] = true
				_record("Runas alinhadas! A porta do observatório se abriu.","quest")
			else:
				_record("%s ativada (%d/%d)." % [feature.name,progress,puzzle.order.size()],"quest")
			return true
		"switch":
			flags[feature.flag] = true
			flags[id] = true
			_record("Alavanca acionada. As armadilhas desta região foram desarmadas.","quest")
			return true
		"trap":
			_record("Placa desarmada." if _explored_flag(feature.disabled_by) else "Placa de pressão: contorne-a ou procure uma alavanca.")
			return true
	return false


# Elemental combat, independent of the permanent weapon-practice system.
func _finite_bounded(value: Variant, low: float, high: float) -> float:
	if not (value is int or value is float) or not is_finite(float(value)): return low
	return clampf(float(value),low,high)


func _normalized_status(value: Variant) -> Dictionary:
	var data: Dictionary = {}
	if not value is Dictionary: return data
	for code in Rules.STATUS:
		if not value.get(code) is Dictionary: continue
		var entry: Dictionary = value[code]
		var left: float = _finite_bounded(entry.get("left",0),0,12)
		if left<=0: continue
		data[code] = {"left":left,"wait":_finite_bounded(entry.get("wait",1),0,1),"damage":int(_finite_bounded(entry.get("damage",0),0,100000))}
	return data


func _prepare_enemy_combat(enemy: Dictionary) -> void:
	if Living.RARE.has(enemy.id):
		enemy["rare"]=bool(enemy.get("rare",false))
	else:
		enemy.erase("rare")
	enemy.afflictions = _normalized_status(enemy.get("afflictions",{}))
	enemy.elementHits = int(_finite_bounded(enemy.get("elementHits",0),0,1000000))
	# Telegraphs and pursuit are transient; old saves cannot retain a stale target.
	AI.reset(enemy)


func _has_status(actor: Dictionary, code: String) -> bool:
	return float(actor.get("afflictions",{}).get(code,{}).get("left",0))>0


func _set_status(actor: Dictionary, code: String, seconds: float, damage: int = 0) -> void:
	if not actor.get("afflictions") is Dictionary: actor.afflictions = {}
	var old: Dictionary = actor.afflictions.get(code,{})
	# Refresh duration and keep the stronger effect. Do not restart its tick
	# timer on every attack or continuous weapon fire would prevent damage.
	actor.afflictions[code] = {"left":maxf(seconds,float(old.get("left",0))),"wait":float(old.get("wait",1.0)),"damage":maxi(damage,int(old.get("damage",0)))}


func _apply_enemy_affliction(enemy: Dictionary, code: String, duration: float, raw: int) -> void:
	if not enemy.alive: return
	var element: String = Rules.STATUS_ELEMENT[code]
	var damage: int = Rules.adjusted_damage(enemy.type,raw,element)
	_set_status(enemy,code,duration,damage)


func _tick_enemy_afflictions(enemy: Dictionary, dt: float) -> void:
	var statuses: Dictionary = enemy.get("afflictions",{})
	for code in statuses.keys():
		var entry: Dictionary = statuses[code]
		var elapsed: float = minf(dt,float(entry.left))
		entry.left = maxf(0,float(entry.left)-dt)
		if code in ["burn","venom","bleed"] and elapsed>0:
			entry.wait = float(entry.wait)-elapsed
			if entry.wait<=0.0001:
				entry.wait += 1.0
				_damage_enemy(enemy,int(entry.damage),"skill",Rules.STATUS_ELEMENT[code])
				if not enemy.alive: return
		if entry.left<=0: statuses.erase(code)


func _tick_player_afflictions(dt: float) -> void:
	_player.wardTime = maxf(0,float(_player.wardTime)-dt)
	for code in _player.afflictions.keys():
		var entry: Dictionary = _player.afflictions[code]
		var elapsed: float = minf(dt,float(entry.left))
		entry.left = maxf(0,float(entry.left)-dt)
		if code in ["burn","venom"] and elapsed>0:
			entry.wait = float(entry.wait)-elapsed
			if entry.wait<=0.0001:
				entry.wait += 1.0
				var element: String = Rules.STATUS_ELEMENT[code]
				var damage: int = maxi(1,roundi(int(entry.damage)*(1.0-Rules.resistance(_player,element,Content.ITEMS))*(1.0-_artifact(code))))
				var map_before: String = state.mapId
				_hurt(damage,true,element)
				if state.mapId!=map_before or state.notice!=null: return
		if entry.left<=0: _player.afflictions.erase(code)


func _enemy_hit(enemy: Dictionary, raw: int, boss: bool = false, override_element:String="",force_status:bool=false) -> void:
	if _guarded_traveler() or (enemy.has("siegeFront") and _player.level<int(_terrain.get("min_level",1)) and state.targetId==null and _terrain.get("road_tiles",{}).has(_point(_player))): return
	var element: String = Rules.attack_element(enemy.type) if override_element.is_empty() else override_element
	var resist: float = Rules.resistance(_player,element,Content.ITEMS)
	var spec: Dictionary = Content.ENEMY_TYPES[enemy.type]
	if float(enemy.get("injuryTime",0))>0:raw=maxi(1,roundi(raw*.85))
	var scaled:int=Biomes.attack_damage(_terrain,spec,enemy,raw)
	if enemy.get("aiSummoned",false):scaled=maxi(1,roundi(scaled*0.55))
	var damage: int = maxi(1,roundi(_mitigated_damage(scaled,boss,Biomes.damage_floor(enemy))*(1.0-resist)))
	var avoided: bool = state.cooldowns.evade>0
	var map_before: String = state.mapId
	if not avoided:
		damage=_ally_guard(enemy,damage)
		_ally_exposure(enemy,damage)
	_hurt(damage,false,element)
	if not avoided and state.mapId==map_before and state.notice==null and _skill_compatible("shield"): _practice_discipline("shield","strike")
	if avoided or state.mapId!=map_before or state.notice!=null or element=="physical" or enemy.get("rank","")=="minion": return
	enemy.elementHits = int(enemy.get("elementHits",0))+1
	# Repeated contact or a special attack creates a predictable threat.
	if not boss and not force_status and int(enemy.elementHits)%3!=0: return
	match element:
		"fire": _set_status(_player,"burn",4.0,maxi(1,mini(ceili(_player.maxHp*0.045),ceili(raw*0.14))))
		"poison": _set_status(_player,"venom",5.0,maxi(1,mini(ceili(_player.maxHp*0.04),ceili(raw*0.12))))
		"ice": _set_status(_player,"chill",3.0*(1.0-_artifact("chill")))
		"lightning": _set_status(_player,"shock",1.8)
		_: return
	_record("%s aplicou %s." % [Content.ENEMY_TYPES[enemy.type].name,{"fire":"queimadura","poison":"veneno","ice":"congelamento","lightning":"choque"}[element]],"combat")


# Both local and cooperative spellcasters use the same collateral targeting and
# elemental effects. An area cast triggers expedition companion support only once.
func _spell_splash(primary:Dictionary,center:Vector2i,data:Dictionary,raw:int)->void:
	if int(data.get("area",0))<=0 or state.notice!=null:return
	for other in state.enemies.duplicate():
		if other.id!=primary.id and _racial_target(other) and _within_range(center,_point(other),int(data.area)):
			_element_hit(other,maxi(1,roundi(raw*0.65)),"skill",data.element,true,false)


func _element_hit(enemy: Dictionary, raw: int, kind: String, element: String, status: bool, support:bool=true, host_attack:bool=true) -> int:
	if not enemy.alive or state.get("possessions",{}).has(enemy.id): return 0
	if host_attack and _player.injury.kind=="trauma":raw=maxi(1,roundi(raw*0.85))
	if host_attack and float(state.cooldowns.get("form",0))>0:
		var form:Dictionary=Evolution.form(_player)
		if element in form.get("elements",[]):raw=roundi(raw*float(form.get("power",1.0)))
	if enemy.id=="era-conclave-general":
		var phase:int=3 if enemy.hp<=enemy.maxHp*.25 else (2 if enemy.hp<=enemy.maxHp*.5 else 1)
		var weakness:String=["lightning","light","earth"][phase-1]
		raw=roundi(raw*(1.20 if element==weakness else .85))
	var damage: int = Rules.adjusted_damage(enemy.type,raw,element)
	# Opposing elemental casts can react once per window; ordinary attacks and
	# damage-over-time never trigger free combos.
	if status and kind in ["skill","rune"] and raw>0:
		var previous:String=str(enemy.get("comboElement",""))
		var age:float=float(state.time)-float(enemy.get("comboTime",-100.0))
		if age>=0 and age<=4.0 and float(state.time)>=float(enemy.get("comboReady",0.0)):
			var reaction:String=Rules.reaction(previous,element)
			if not reaction.is_empty():
				damage+=maxi(1,roundi(damage*0.15))
				enemy.comboReady=float(state.time)+6.0
				_effect("skill",enemy,reaction)
		enemy.comboElement=element
		enemy.comboTime=float(state.time)
	var actual: int = mini(damage,int(enemy.hp))
	_damage_enemy(enemy,damage,kind,element,Rules.multiplier(enemy.type,element))
	if host_attack and support and status and float(state.cooldowns.get("form",0))>0 and actual>0:
		var drain:float=float(Evolution.form(_player).get("leech",0.0))
		if drain>0:_player.hp=mini(_player.maxHp,_player.hp+roundi(actual*drain))
	if status and support and kind in ["damage","skill"] and actual>0 and enemy.alive: _ally_support(enemy)
	if not status or not enemy.alive: return actual
	match element:
		"fire": _apply_enemy_affliction(enemy,"burn",3.0,maxi(2,roundi(raw*0.14)))
		"poison": _apply_enemy_affliction(enemy,"venom",5.0,maxi(2,roundi(raw*0.10)))
		"ice":
			enemy.slow = maxf(float(enemy.slow),3.0)
			_set_status(enemy,"chill",3.0)
		"lightning":
			if kind=="rune" or randf()<0.18:
				_stun_enemy(enemy,0.9)
				_set_status(enemy,"shock",0.9)
	return actual


func _grant_rune_starter() -> void:
	if _player.level<3 or _player.runeStarterClaimed: return
	_player.runeStarterClaimed = true
	_add_item("rune_fire",2)
	_add_item("rune_ice",2)
	_add_item("antidote",1)
	_record("Kit de aprendiz: 2 runas de brasas, 2 de gelo e 1 antídoto. Escolha uma na Mochila → Runas.","reward")


func select_rune(id: String) -> bool:
	var item: Dictionary = Content.ITEMS.get(id,{})
	if item.get("kind")!="rune" or not _player.inventory.has(id): return false
	_player.selectedRune = id
	_record("%s preparada no atalho Runa." % item.name,"info")
	return true


func cast_rune(id: String = "") -> bool:
	if state.is_empty() or state.notice!=null: return false
	if id.is_empty(): id = _player.selectedRune
	var item: Dictionary = Content.ITEMS.get(id,{})
	if item.get("kind")!="rune" or not _player.inventory.has(id):
		_record("Equipe uma runa na Mochila → Runas. Compre ou fabrique novas.")
		return false
	if _player.level<int(item.level):
		_record("Runa exige nível %d." % item.level)
		return false
	var mana_cost:int=maxi(1,int(item.mana_cost)-int(_artifact("rune_cost")))
	if float(state.cooldowns.rune)>0 or _player.mana<mana_cost:
		_record("Runa recarregando ou mana insuficiente.")
		return false
	if _has_status(_player,"shock"):
		_record("Choque: aguarde para conjurar uma runa.")
		return false
	var element: String = item.rune_element
	var enemy: Dictionary = {}
	if element!="ward":
		enemy = _target_or_nearest()
		if enemy.is_empty() or not _within_range(_point(_player),_point(enemy),int(item.reach)):
			_record("Escolha um alvo visível a até %d passos." % item.reach)
			return false
	# Consume only after all checks; shared rune cooldown independent of techniques.
	_remove_item(id)
	_hunt_supply(id)
	_player.mana -= mana_cost
	state.cooldowns.rune = 5.5
	state.cooldowns.attack = maxf(float(state.cooldowns.attack),0.25)
	if element=="ward":
		_player.wardTime = 12.0
		_effect("heal",_player,"Proteção elemental")
		state.effects[-1].visualSpell="light"
		state.effects[-1].visualSpellId=id
		_record("Proteção elemental ativa por 12 segundos.","combat")
		return true
	_face(_player,_point(enemy))
	var raw: int = roundi((12.0+_player.level*0.6+int(_player.mastery.staff)*1.0+int(_player.passives.get("arcane",0))*0.8)*float(item.power))+6
	var position := _point(enemy)
	state.effects.append({"kind":"rune_burst","element":element,"x":enemy.x,"y":enemy.y,"originX":_player.x,"originY":_player.y,"ttl":0.5,"area":int(item.area),"text":""})
	state.effects[-1].visualSpellId=id
	_tag_motion(state.effects[-1],"hero","cast",_player,enemy)
	var hit: int = _element_hit(enemy,raw,"rune",element,true)
	if int(item.area)>0:
		for other in state.enemies:
			if other.id!=enemy.id and other.alive and not Biomes.neutral(other) and _within_range(position,_point(other),int(item.area)):
				_element_hit(other,roundi(raw*0.62),"rune",element,true)
	if element=="shadow" and hit>0:
		var recovered: int = maxi(1,roundi(hit*0.20))
		_player.hp = mini(_player.maxHp,_player.hp+recovered)
		_effect("heal",_player,"+%d" % recovered)
	# Runes train Arcanismo on actual offensive casts, not the equipped weapon.
	_practice_passive("arcane")
	return true


func _use_antidote(id: String) -> bool:
	if float(state.cooldowns.antidote)>0:
		_record("Antídoto recarregando.")
		return false
	if not _has_status(_player,"burn") and not _has_status(_player,"venom"):
		_record("Você não está envenenado nem queimando.")
		return false
	_remove_item(id)
	_hunt_supply(id)
	_player.afflictions.erase("burn")
	_player.afflictions.erase("venom")
	state.cooldowns.antidote = 8.0
	_effect("heal",_player,"Purificado")
	_record("Queimadura e veneno removidos.","combat")
	return true


# Ancestry, branching stories and local reputation are independent of the
# original campaign and stable across saves. Only completed choices confer trust.
func _prepare_living_player(player: Dictionary) -> void:
	if not player.get("lootDiscoveries") is Dictionary: player.lootDiscoveries={}
	for id in player.lootDiscoveries.keys():
		if not Content.ITEMS.get(id,{}).has("spoils") or player.lootDiscoveries[id]!=true: player.lootDiscoveries.erase(id)
	if player.get("inventory") is Dictionary:
		for id in player.inventory:
			var item:Dictionary=Content.ITEMS.get(id,{})
			if item.has("spoils"):
				player.lootDiscoveries[id]=true
				if item.get("unique",false) and _nonnegative_integer(player.inventory[id]) and player.inventory[id]>1: player.inventory[id]=1
	player.raceChosen=bool(player.get("raceChosen",false))
	for key in ["sideQuests","localReputation","affixes","rareDefeats"]:
		if not player.get(key) is Dictionary: player[key]={}
	var stories: Dictionary=player.sideQuests
	for id in stories.keys():
		var data: Variant=stories[id]
		if not Living.QUESTS.has(id) or not data is Dictionary or data.get("branch") not in ["aid","action"] or data.get("stage") not in ["active","complete"]:
			stories.erase(id)
			continue
		var q: Dictionary=Living.QUESTS[id]
		var task: Dictionary=q[data.branch].task
		data.kills=clampi(int(_finite_bounded(data.get("kills",0),0,int(task.get("count",0)))),0,int(task.get("count",0)))
		if data.branch=="aid":
			var roll: Dictionary=data.get("roll",{}) if data.get("roll") is Dictionary else {}
			var die: int=int(_finite_bounded(roll.get("die",1),1,20))
			var bonus: int=int(_finite_bounded(roll.get("bonus",0),0,7))
			data.roll={"die":die,"bonus":bonus,"dc":q.dc,"success":die+bonus>=int(q.dc)}
		else: data.erase("roll")
	for id in player.affixes.keys():
		var current: Array=Lore.normalize_affixes(player.affixes[id],Content.ITEMS.get(id,{}))
		if not player.get("inventory",{}) is Dictionary or not player.get("inventory",{}).has(id) or current.is_empty(): player.affixes.erase(id)
		else: player.affixes[id]=current
	for id in player.rareDefeats.keys():
		if not Living.RARE.has(id) or not _nonnegative_integer(player.rareDefeats[id]): player.rareDefeats.erase(id)


func _rebuild_local_reputation(player: Dictionary) -> void:
	player.localReputation={}
	for id in Trade.MARKETS:player.localReputation[id]=0
	for id in player.get("cityQuests",{}):
		var q:=Content.CITY_IDENTITY.quest(Content.MAPS,str(id))
		if not q.is_empty() and player.cityQuests[id].get("stage")=="complete":
			player.localReputation[q.map]+=3
	for id in player.get("regionalTrade",{}):
		if player.localReputation.has(id):player.localReputation[id]+=mini(25,int(player.regionalTrade[id]))
	for id in player.sideQuests:
		var progress: Dictionary=player.sideQuests[id]
		if progress.stage!="complete": continue
		var q: Dictionary=Living.QUESTS[id]
		var bonus: int=2 if progress.get("roll",{}).get("success",false) else 0
		player.localReputation[q.region]+=int(q[progress.branch].rep)+bonus


func choose_ancestry(id: String) -> bool:
	if state.is_empty() or _player.raceChosen or not Living.RACES.has(id) or not _town():
		return false
	_player.avatar.race=id
	Evolution.normalize(_player)
	_player.raceChosen=true
	_update_stats()
	_record("Ancestralidade definida: "+Living.RACES[id].name+".","reward")
	return true


func _prepare_city_quests(player:Dictionary)->void:
	var raw:Variant=player.get("cityQuests",{})
	player.cityQuests={}
	if not raw is Dictionary:return
	for id in raw:
		var q:=Content.CITY_IDENTITY.quest(Content.MAPS,str(id))
		var p:Variant=raw[id]
		if q.is_empty() or not p is Dictionary or p.get("stage") not in ["active","complete"]:continue
		var index:int=clampi(int(_finite_bounded(p.get("step",0),0,q.steps.size())),0,q.steps.size())
		player.cityQuests[id]={"stage":p.stage,"step":q.steps.size() if p.stage=="complete" else index}


func _city_task_text(q:Dictionary,progress:Dictionary)->String:
	var i:int=int(progress.get("step",0))
	if i>=q.steps.size():return "Retorne a quem lhe confiou a missão."
	var task:Dictionary=q.steps[i]
	return ("Converse com " if task.kind=="talk" else "Investigue ")+task.name+" · %d/%d"%[i+1,q.steps.size()]


func _open_city_quest(id:String)->void:
	var q:=Content.CITY_IDENTITY.quest(Content.MAPS,id)
	if q.is_empty():return
	var npc:=_find_id(_active_npcs(),q.npc)
	var p:Dictionary=_player.cityQuests.get(id,{})
	if p.is_empty():
		_open_notice("localquest",q.title,q.intro+"\nUma missão própria de "+_terrain.name+".")
		state.notice.choices=[{"id":"accept","text":"Aceitar missão local"}]
	elif p.stage=="complete":
		_open_notice("dialog",q.title,"Seu auxílio ficou registrado. Obrigado, viajante.")
		return
	elif p.step>=q.steps.size():
		_open_notice("localquest",q.title,"Seu trabalho foi útil à comunidade. Receba a recompensa.")
		state.notice.choices=[{"id":"finish","text":"Concluir · %d moedas · %d XP"%[q.gold,q.xp]}]
	else:
		_open_notice("dialog",q.title,_city_task_text(q,p))
		return
	state.notice.quest_id=id
	state.notice.npc=npc.id
	state.notice.npc_id=npc.id


func _progress_city_task(kind:String,id:String)->bool:
	# An active puzzle opens a choice; ordinary visits and conversations
	# advance one step only, after actually reaching the local landmark.
	for q in _terrain.get("city_quests",[]):
		var p:Dictionary=_player.cityQuests.get(q.id,{})
		if p.get("stage")!="active" or int(p.step)>=q.steps.size():continue
		var task:Dictionary=q.steps[p.step]
		if task.id!=id:continue
		if kind=="site" and task.kind=="puzzle":
			_open_notice("localquest",task.name,task.question)
			state.notice.quest_id=q.id
			state.notice.feature=id
			state.notice.choices=[]
			for i in task.answers.size():state.notice.choices.append({"id":"answer:"+str(i),"text":task.answers[i]})
			return true
		if task.kind==kind:
			p.step+=1
			_record("Missão local · "+q.title+" · "+_city_task_text(q,p),"quest")
	return false


func _city_choice(option:String)->bool:
	var n:Dictionary=state.notice
	var q:=Content.CITY_IDENTITY.quest(Content.MAPS,str(n.get("quest_id","")))
	if q.is_empty() or q.map!=state.mapId:return false
	var p:Dictionary=_player.cityQuests.get(q.id,{})
	if option.begins_with("answer:"):
		if p.get("stage")!="active" or p.step>=q.steps.size():return false
		var t:Dictionary=q.steps[p.step]
		var feature:=_find_id(_terrain.features,str(n.get("feature","")))
		if t.kind!="puzzle" or feature.is_empty() or feature.id!=t.id or _distance(_point(feature),_point(_player))>1:return false
		var answer:String=option.trim_prefix("answer:")
		if not answer.is_valid_int() or int(answer)!=int(t.correct):
			_open_notice("dialog",t.name,"A resposta não resolve o problema. Examine o local e tente novamente.")
			return false
		p.step+=1
		_player.exploration.flags[feature.id]=true
		_open_notice("dialog",t.name,"Você resolveu a questão. "+_city_task_text(q,p))
		_record("Missão local · "+q.title+" · "+_city_task_text(q,p),"quest")
		return true
	var npc:=_find_id(_active_npcs(),q.npc)
	if npc.is_empty() or _distance(_point(npc),_point(_player))>1:return false
	if option=="accept" and p.is_empty():
		_player.cityQuests[q.id]={"stage":"active","step":0}
		_record("Missão local aceita · "+q.title,"quest")
		_open_city_quest(q.id)
		return true
	if option=="finish" and p.get("stage")=="active" and p.step>=q.steps.size():
		p.stage="complete"
		_rebuild_local_reputation(_player)
		_player.gold+=int(q.gold)
		_award_xp(int(q.xp))
		_record("Missão local concluída · "+q.title,"reward")
		_open_notice("dialog",q.title,"Trabalho concluído · %d moedas · %d XP · +3 reputação local"%[q.gold,q.xp])
		return true
	return false


func _open_story(id: String) -> void:
	var q: Dictionary=Living.QUESTS[id]
	var npc: Dictionary=_find_id(_active_npcs(),id)
	var name: String=npc.get("name",q.title)
	var progress: Dictionary=_player.sideQuests.get(id,{})
	if progress.is_empty():
		var text: String=q.intro
		if _player.avatar.race==q.race: text+="\nReconheço seu povo, viajante."
		if int(_player.level)<int(q.level):
			_open_notice("dialog",name,text+"\nVolte ao atingir o nível %d." % q.level)
			return
		_open_notice("story",name,text+"\nEscolha uma abordagem. A decisão é permanente para esta missão.")
		state.notice.quest_id=id
		state.notice.choices=[
			{"id":"aid","text":q.aid.title+" · Teste de "+Lore.CHECKS[q.check]+" (CD %d)" % q.dc},
			{"id":"action","text":q.action.title+" · Combate"}
		]
	elif progress.stage=="complete":
		_open_notice("dialog",name,q[progress.branch].ending+"\nA missão foi concluída.")
	else:
		var branch: Dictionary=q[progress.branch]
		var text: String=branch.title+"\n"+Lore.task_text(branch.task,_player,progress,Content.ITEMS,Content.ENEMY_TYPES,Content.MAPS)
		if progress.has("roll"):
			var roll: Dictionary=progress.roll
			text+="\nD20: %d + %d = %d / CD %d · %s" % [roll.die,roll.bonus,roll.die+roll.bonus,roll.dc,"Sucesso" if roll.success else "Falha; a missão continua"]
		if Lore.task_ready(branch.task,_player,progress):
			_open_notice("story",name,text+"\nVocê pode concluir o compromisso.")
			state.notice.quest_id=id
			state.notice.choices=[{"id":"finish","text":"Concluir missão e receber recompensa"}]
		else: _open_notice("dialog",name,text+"\nRetorne quando estiver pronto.")


func _progress_story_hunt(species: String) -> void:
	for id in _player.sideQuests:
		var progress: Dictionary=_player.sideQuests[id]
		if progress.stage!="active": continue
		var branch: Dictionary=Living.QUESTS[id][progress.branch]
		var task: Dictionary=branch.task
		if task.kind=="hunt" and task.map==state.mapId and task.species==species and int(progress.kills)<int(task.count):
			progress.kills+=1
			if progress.kills>=int(task.count): _record("Objetivo cumprido · "+Living.QUESTS[id].title,"quest")


func dialogue_choice(option: String) -> bool:
	if state.is_empty() or not state.notice is Dictionary: return false
	var notice: Dictionary=state.notice
	if notice.kind=="resident_request" or (notice.kind=="era_social" and option=="request_view"):
		return _resident_choice(option)
	if notice.kind=="era_social":
		var npc:Dictionary=_find_id(_active_npcs(),notice.get("npc_id",""))
		if npc.is_empty() or not npc.get("ambient_resident",false) or _distance(_point(npc),_point(_player))>1:return false
		if option=="aid" and not _player.inventory.has("health"):return false
		if not Age.respond(_player,state.mapId,str(npc.id),option):return false
		if option=="aid":_remove_item("health")
		var life:Dictionary=npc.get("life",{})
		var reply:String="Obrigado por escutar. Há muito que recordar por aqui."
		match option:
			"listen":reply="Lembro de quando "+str(life.get("memory","a cidade precisou de ajuda"))+". Desde então quero "+str(life.get("dream","proteger os meus"))+"."
			"aid":reply="Você não precisava fazer isso. Vou cuidar melhor de mim e ajudar meus vizinhos."
			"dismiss":reply="Entendo. Não vou atrapalhar seu caminho."
		_open_notice("dialog",npc.name,reply+"\nConfiança atual: "+str(Age.bond(_player,state.mapId,str(npc.id)).trust))
		state.notice.npc_id=npc.id
		return true
	if notice.kind=="era_ending":
		var f:Dictionary=_find_id(_terrain.features,notice.get("feature_id",""))
		if f.is_empty() or f.kind!="era_ending" or _distance(_point(f),_point(_player))>1 or Age.chapter(_player)!=3 or not Age.ENDINGS.has(option):return false
		_player.era.ending=option
		var finale:Dictionary=Age.ENDINGS[option]
		_add_item(finale.reward,5)
		_player.gold+=500
		_award_xp(1200)
		_record("Legado concluído · "+finale.name,"reward")
		_open_notice("dialog",finale.name,finale.text+"\n500 moedas · 1200 XP · recompensa única.")
		return true
	if notice.kind=="localquest": return _city_choice(option)
	if notice.kind=="adventure": return _adventure_choice(option)
	if notice.kind=="mystery": return _answer_mystery(option)
	if notice.kind=="riddle":
		var f: Dictionary=_find_id(_terrain.get("features",[]),str(notice.get("feature_id","")))
		if f.is_empty() or f.kind!="buried" or _distance(_point(f),_point(_player))>1 or not _player.inventory.has("shovel") or _explored_flag(f.id): return false
		if not option.is_valid_int() or int(option)<0 or int(option)>=f.answers.size(): return false
		if int(option)!=int(f.correct):
			_open_notice("dialog",f.name,"O lacre permanece fechado. Releia o enigma e tente outra vez.")
			return false
		var chest: Dictionary=f.duplicate(true)
		chest.kind="chest"
		state.notice=null
		return _activate_feature(chest)
	if notice.kind!="story": return false
	var id: String=str(notice.get("quest_id",""))
	if not Living.QUESTS.has(id): return false
	var q: Dictionary=Living.QUESTS[id]
	var npc: Dictionary=_find_id(_active_npcs(),id)
	if state.mapId!=q.map or npc.is_empty() or _distance(_point(npc),_point(_player))>1: return false
	var progress: Dictionary=_player.sideQuests.get(id,{})
	if option in ["aid","action"]:
		if not progress.is_empty() or int(_player.level)<int(q.level): return false
		progress={"branch":option,"stage":"active","kills":0}
		if option=="aid":
			var die: int=randi_range(1,20)
			var bonus: int=Lore.check_bonus(_player,q.check)
			progress.roll={"die":die,"bonus":bonus,"dc":q.dc,"success":die+bonus>=int(q.dc)}
		_player.sideQuests[id]=progress
		_record("Missão aceita · "+q.title,"quest")
		_open_story(id)
		return true
	if option!="finish" or progress.is_empty() or progress.stage!="active": return false
	var branch: Dictionary=q[progress.branch]
	if not Lore.task_ready(branch.task,_player,progress): return false
	if branch.task.kind=="deliver":
		for i in int(branch.task.count): _remove_item(branch.task.item)
	progress.stage="complete"
	_rebuild_local_reputation(_player)
	_player.gold+=int(branch.gold)
	_add_item(branch.reward,2)
	_award_xp(int(branch.xp))
	_record("Missão concluída · "+q.title,"reward")
	_open_notice("dialog",npc.name,"%s\n%d moedas · %d XP · %s ×2\nReputação em %s: %d." % [branch.ending,branch.gold,branch.xp,Content.ITEMS[branch.reward].name,Content.MAPS[q.region].name,_player.localReputation[q.region]])
	return true


# Emergent adventures: one physically placed, persistent encounter at a time.
# The immutable map/spawn definitions and original quest state are not modified.
# An extra combatant is kept only in the active encounter and merged on view.
func _prepare_adventure(player: Dictionary) -> void:
	var raw: Variant=player.get("adventure",{})
	var random:=RandomNumberGenerator.new()
	random.randomize()
	var data: Dictionary=Adventure.fresh(Adventure.bounded(raw.get("seed",random.randi_range(1,1000000000)),1,1000000000) if raw is Dictionary else random.randi_range(1,1000000000))
	if not raw is Dictionary:
		player.adventure=data
		return
	for key in ["serial","completed","abandoned"]:
		data[key]=Adventure.bounded(raw.get(key,0),0,1000000000)
	data.remaining=Adventure.bounded(raw.get("remaining",Adventure.FIRST_DELAY),0,Adventure.MAX_DELAY)
	if raw.get("director",0)!=2: data.remaining=maxi(data.remaining,Adventure.FIRST_DELAY)
	if raw.get("seen_global") is Array:
		for kind in raw.seen_global:
			if Adventure.SCENES.has(kind) and kind not in data.seen_global: data.seen_global.append(kind)
	if raw.get("recent_kinds") is Array:
		for kind in raw.recent_kinds.slice(-5):
			if Adventure.SCENES.has(kind): data.recent_kinds.append(kind)
	if raw.get("recent") is Array:
		for code in raw.recent.slice(-Adventure.RECENT_STEPS):
			if code is String and code.length()<64: data.recent.append(code)
	if raw.get("regions") is Dictionary:
		for id in raw.regions:
			var r: Variant=raw.regions[id]
			if not Content.MAPS.has(id) or not r is Dictionary: continue
			var pending: Dictionary={}
			var p: Variant=r.get("pending")
			if p is Dictionary and p.get("kind") in ["favor","debt","fallout"]:
				var pending_map: String=str(p.get("map",""))
				if pending_map.is_empty() and raw.get("history") is Array:
					for h in raw.history:
						if h is Dictionary and Adventure.SCENES.has(h.get("kind","")) and Adventure.SCENES[h.kind].title==p.get("past","") and h.get("name")==p.get("name"):
							pending_map=str(h.get("map",""))
							break
				if pending_map in Adventure.SOCIAL_MAPS and Content.MAPS[pending_map].get("root_region",pending_map)==id:
					pending={"kind":p.kind,"name":str(p.get("name","Viajante")).left(24),"past":str(p.get("past","um encontro anterior")).left(80),"map":pending_map,"after":Adventure.bounded(p.get("after",data.serial+2),0,1000000000)}
			data.regions[id]={"trust":Adventure.bounded(r.get("trust",0),-20,20),"peril":Adventure.bounded(r.get("peril",0),0,20),"pending":pending,"last":str(r.get("last","")).left(64),"seen":[]}
			if r.get("seen") is Array:
				for kind in r.seen:
					if Adventure.SCENES.has(kind):
						if kind not in data.regions[id].seen: data.regions[id].seen.append(kind)
						if kind not in data.seen_global: data.seen_global.append(kind)
	if raw.get("history") is Array:
		for h in raw.history.slice(0,Adventure.HISTORY_LIMIT):
			if not h is Dictionary or not Adventure.SCENES.has(h.get("kind")) or not Content.MAPS.has(h.get("map")) or h.get("result") not in ["good","profit","lost"]: continue
			var scene: Dictionary=Adventure.SCENES[h.kind]
			var result: String=h.result
			var entry: Dictionary={"kind":h.kind,"title":scene.title,"map":h.map,"region":Content.MAPS[h.map].get("root_region",h.map),"name":str(h.get("name","Viajante")).left(24),"result":result,"text":scene[{"good":"good","profit":"bad","lost":"lost"}[result]],"id":Adventure.bounded(h.get("id",1),1,1000000000),"method":str(h.get("method","")).left(24),"past":str(h.get("past","")).left(80),"roll":_normalized_adventure_roll(h.get("roll",{}))}
			data.history.append(entry)
			var mem: Dictionary=Adventure.region(data,entry.region).duplicate(true)
			if entry.kind not in mem.seen: mem.seen.append(entry.kind)
			if entry.kind not in data.seen_global: data.seen_global.append(entry.kind)
			data.regions[entry.region]=mem
	if raw.get("director",0)!=2:
		for h in data.history.slice(0,5):
			data.recent_kinds.push_front(h.kind)
	var a: Variant=raw.get("active")
	if a is Dictionary and not a.is_empty() and Adventure.SCENES.has(a.get("kind")) and Content.MAPS.has(a.get("map")) and a.get("stage") in ["offer","site","detour","combat","return"]:
		var map: Dictionary=Content.MAPS[a.map]
		if _valid_position(map,a.get("origin")) and _valid_position(map,a.get("site")) and _valid_position(map,a.get("detour")) and _point(a.origin)!=_point(a.site) and _point(a.origin)!=_point(a.detour) and _point(a.site)!=_point(a.detour):
			var threat: String=str(a.get("threat",""))
			if not Content.ENEMY_TYPES.has(threat) or Content.ENEMY_TYPES[threat].get("boss",false) or not map.enemies.any(func(e): return e.type==threat): threat=""
			var active: Dictionary={"id":Adventure.bounded(a.get("id",data.serial),1,1000000000),"map":a.map,"region":map.get("root_region",a.map),"kind":a.kind,"stage":a.stage,"name":str(a.get("name","Viajante")).left(24),"past":str(a.get("past","um encontro anterior")).left(80),"origin":{"x":int(a.origin.x),"y":int(a.origin.y)},"site":{"x":int(a.site.x),"y":int(a.site.y)},"detour":{"x":int(a.detour.x),"y":int(a.detour.y)},"level":Adventure.bounded(a.get("level",1),1,100),"prepared":bool(a.get("prepared",false)),"method":str(a.get("method","")).left(24),"roll":_normalized_adventure_roll(a.get("roll",{})),"threat":threat}
			if active.stage=="combat":
				var foe: Variant=a.get("enemy")
				if threat.is_empty() or not _valid_position(map,foe) or not _valid_position(map,{"x":foe.get("homeX",-1),"y":foe.get("homeY",-1)}):
					active.stage="site"
				else:
					var enemy: Dictionary=_adventure_enemy(active,Vector2i(int(foe.homeX),int(foe.homeY)))
					enemy.x=int(foe.x)
					enemy.y=int(foe.y)
					var prior_max: int=Adventure.bounded(foe.get("maxHp",enemy.maxHp),1,1000000)
					var prior_hp: int=Adventure.bounded(foe.get("hp",prior_max),1,prior_max)
					enemy.hp=clampi(roundi(float(prior_hp)/prior_max*enemy.maxHp),1,enemy.maxHp)
					enemy.facing=_valid_facing(foe.get("facing"))
					enemy.afflictions=_normalized_status(foe.get("afflictions",{}))
					active.enemy=enemy
			data.active=active
			var mem: Dictionary=Adventure.region(data,active.region).duplicate(true)
			if active.kind not in mem.seen: mem.seen.append(active.kind)
			if active.kind not in data.seen_global: data.seen_global.append(active.kind)
			data.regions[active.region]=mem
			if active.kind not in data.recent_kinds:
				data.recent_kinds.append(active.kind)
				if data.recent_kinds.size()>5: data.recent_kinds.pop_front()
			data.serial=maxi(data.serial,int(active.id))
	for id in data.regions:
		if data.regions[id].pending.get("kind","") in data.seen_global: data.regions[id].pending={}
	player.adventure=data


func _normalized_adventure_roll(raw: Variant) -> Dictionary:
	if not raw is Dictionary or not raw.has("die"): return {}
	var die: int=Adventure.bounded(raw.die,1,20)
	var bonus: int=Adventure.bounded(raw.get("bonus",0),0,16)
	var dc: int=Adventure.bounded(raw.get("dc",12),1,30)
	return {"die":die,"bonus":bonus,"dc":dc,"success":die+bonus>=dc}


# Timed legendary hunts use the device's UTC clock. Save a high-water mark
# so an ordinary clock rollback cannot reopen a finished edition.
func _legendary_now()->int:
	var observed:int=int(legendary_clock.call()) if legendary_clock.is_valid() else int(Time.get_unix_time_from_system())
	var now:int=maxi(int(_player.legendary.lastSeen),observed)
	_player.legendary.lastSeen=now
	state.legendaryNow=now
	return now

func _legendary_active(now:int)->String:
	var active:=PackedStringArray()
	for id in Legends.EVENTS:
		if Legends.status(id,now)=="active": active.append(id)
	return ",".join(active)

func _refresh_legendary()->void:
	var now:int=_legendary_now()
	if _legendary_active(now)!=_legendary_window: _sync_legendary()

func _sync_legendary()->void:
	var now:int=_legendary_now()
	_legendary_window=_legendary_active(now)
	state.legendarySites=[]
	state.enemies=state.enemies.filter(func(e):return not e.has("legendaryEvent"))
	if not _legendary_enemy.is_empty():
		var id:String=_legendary_enemy.legendaryEvent
		if Legends.status(id,now)!="active" or _player.legendary.records[id].completed:
			if state.targetId==_legendary_enemy.id: _clear_action()
			_legendary_enemy={}
		elif state.mapId==Legends.EVENTS[id].arena.map and _legendary_enemy.alive:
			state.enemies.append(_legendary_enemy)
	for id in Legends.EVENTS:
		var spec:Dictionary=Legends.EVENTS[id]
		var record:Dictionary=_player.legendary.records[id]
		if Legends.status(id,now)!="active" or record.completed: continue
		for i in spec.clues.size():
			if spec.clues[i].map==state.mapId: state.legendarySites.append(Legends.marker(id,i))
		if state.mapId==spec.arena.map and record.clues.size()==spec.clues.size() and _legendary_enemy.is_empty():
			state.legendarySites.append(Legends.marker(id,-1))

func _open_legendary(marker:Dictionary)->bool:
	var id:String=str(marker.get("event",""))
	if not Legends.EVENTS.has(id) or Legends.status(id,_legendary_now())!="active": return false
	var spec:Dictionary=Legends.EVENTS[id]
	var record:Dictionary=_player.legendary.records[id]
	var part:int=int(marker.get("part",-2))
	if record.completed or part< -1 or part>=spec.clues.size(): return false
	var canonical:Dictionary=Legends.marker(id,part)
	if state.mapId!=canonical.map or _point(marker)!=_point(canonical) or _distance(_point(canonical),_point(_player))>1: return false
	if _player.level<spec.level:
		_record("Caçada lendária: nível %d necessário." % spec.level,"quest")
		return false
	if part>=0:
		if part not in record.clues: record.clues.append(part)
		_open_notice("dialog",canonical.name,canonical.text+"\nVestígios: %d/%d."%[record.clues.size(),spec.clues.size()])
		return true
	if record.clues.size()!=spec.clues.size() or not _legendary_enemy.is_empty(): return false
	var pos:Vector2i=_point(spec.spawn)
	if _occupied(pos) or pos==_point(_player):
		var found:bool=false
		for d in DIRECTIONS:
			var q:Vector2i=pos+d
			if _walkable(q) and not _occupied(q) and q!=_point(_player):
				pos=q
				found=true
				break
		if not found:
			_record("O covil está bloqueado. Afaste as criaturas e tente novamente.","quest")
			return false
	_legendary_enemy={"id":"legendary-foe-"+id,"legendaryEvent":id,"eventEnemy":true,"type":spec.type,"art_type":spec.type,"rank":spec.rank,"optional_encounter":true,"encounter_name":spec.name,"encounter_lore":spec.intro,"x":pos.x,"y":pos.y,"homeX":pos.x,"homeY":pos.y,"hp":spec.hp,"maxHp":spec.hp,"alive":true,"facing":"down","moveWait":0.4,"attackWait":1.2,"stun":0.0,"slow":0.0,"respawn":0.0,"afflictions":{},"shotTimer":0.0,"elementHits":0,"warning":0.0}
	_sync_legendary()
	_record(spec.name+" surgiu. Toque na criatura para iniciar o combate.","combat")
	return true

func _legendary_defeat(enemy:Dictionary)->void:
	var id:String=enemy.legendaryEvent
	enemy.alive=false
	var now:int=_legendary_now()
	if not Legends.EVENTS.has(id) or _legendary_enemy.is_empty() or enemy.id!=_legendary_enemy.id: return
	var spec:Dictionary=Legends.EVENTS[id]
	var record:Dictionary=_player.legendary.records[id]
	if Legends.status(id,now)=="active" and not record.completed and record.clues.size()==spec.clues.size():
		_basic_enemy_spoil(enemy)
		_ally_victory(enemy)
		record.completed=true
		record.finished=now
		_add_item(spec.trophy,1)
		_player.gold+=spec.gold
		_award_xp(spec.xp)
		_record("Caçada lendária concluída: "+spec.name+". Troféu exclusivo recebido.","reward")
		_open_notice("dialog",spec.title,"Troféu recebido: "+Content.ITEMS[spec.trophy].name+"\n%d moedas · %d XP. Esta vitória permanecerá no histórico."%[spec.gold,spec.xp])
	if state.targetId==enemy.id: _clear_combat_target()
	_legendary_enemy={}
	_sync_legendary()


# Three-wave permanent trials, independent of campaign and seasonal hunts.
func _sync_trial()->void:
	state.trialSites=[]
	state.enemies=state.enemies.filter(func(e):return not e.has("trialEvent"))
	state.trial=_trial
	if not _trial.is_empty() and not _trial_enemy.is_empty() and _trial_enemy.alive:
		state.enemies.append(_trial_enemy)
	for id in Trials.TRIALS:
		var spec:Dictionary=Trials.TRIALS[id]
		if spec.map==state.mapId and not _player.trials[id].complete and _trial.is_empty():
			state.trialSites.append(Trials.marker(id))

func _trial_spawn()->bool:
	var id:String=_trial.id
	var spec:Dictionary=Trials.TRIALS[id]
	var wave:Array=spec.waves[int(_trial.wave)]
	var start:Vector2i=_point(spec.spawn)
	var chosen:Vector2i=NO_TILE
	var blocked:Dictionary=_adventure_forbidden()
	# Prefer the authored spawn, but allow a nearby legal cell if a roaming
	# enemy or an adventure site currently occupies it.
	for q in [start,start+Vector2i.UP,start+Vector2i.LEFT,start+Vector2i.DOWN,start+Vector2i.RIGHT]:
		if _walkable(q) and not _occupied(q) and not blocked.has(q) and q!=_point(_player):
			chosen=q
			break
	if chosen==NO_TILE: return false
	_trial_enemy={"id":"trial-foe-"+id+"-"+str(_trial.wave),"trialEvent":id,"eventEnemy":true,"type":wave[0],"rank":wave[2],"optional_encounter":true,"encounter_name":wave[3],"encounter_lore":spec.intro,"x":chosen.x,"y":chosen.y,"homeX":chosen.x,"homeY":chosen.y,"hp":wave[1],"maxHp":wave[1],"alive":true,"facing":"down","moveWait":0.4,"attackWait":1.2,"stun":0.0,"slow":0.0,"respawn":0.0,"afflictions":{},"shotTimer":0.0,"elementHits":0,"warning":0.0}
	_sync_trial()
	_record("Provação · onda %d/3: %s."%[int(_trial.wave)+1,wave[3]],"combat")
	return true

func _open_trial(marker:Dictionary)->bool:
	var id:String=str(marker.get("trial",""))
	if not Trials.TRIALS.has(id) or not _trial.is_empty():return false
	var spec:Dictionary=Trials.TRIALS[id]
	var canonical:Dictionary=Trials.marker(id)
	if state.mapId!=spec.map or _point(marker)!=_point(canonical) or _distance(_point(marker),_point(_player))>1 or _player.trials[id].complete:return false
	if _player.level<spec.level:
		_record("Provação: nível %d necessário."%spec.level,"quest")
		return false
	_trial={"id":id,"wave":0,"left":float(spec.seconds)}
	if not _trial_spawn():
		_trial={}
		_sync_trial()
		_record("O círculo está ocupado. Afaste as criaturas e tente novamente.","quest")
		return false
	_player.trials[id].attempts=mini(1000000,int(_player.trials[id].attempts)+1)
	_record("Permaneça a até %d passos do selo. Três ondas; %s restantes."%[spec.radius,Trials.clock(_trial.left)],"quest")
	return true

func _tick_trial(dt:float)->void:
	if _trial.is_empty(): return
	var spec:Dictionary=Trials.TRIALS[_trial.id]
	_trial.left=maxf(0,float(_trial.left)-dt)
	if _trial.left<=0:
		_fail_trial("o tempo se esgotou")
	elif state.mapId!=spec.map or _distance(_point(_player),_point(spec))>spec.radius:
		_fail_trial("você saiu do círculo")

func _fail_trial(reason:String)->void:
	if _trial.is_empty():return
	if not _trial_enemy.is_empty():
		_ally_participation.erase(_trial_enemy.id)
		if state.targetId==_trial_enemy.id: _clear_action()
		_trial_enemy.alive=false
	_trial={}
	_trial_enemy={}
	_sync_trial()
	_record("Provação interrompida: "+reason+". Tente novamente no selo.","quest")

func _trial_defeat(enemy:Dictionary)->void:
	enemy.alive=false
	if _trial.is_empty() or _trial_enemy.is_empty() or enemy.id!=_trial_enemy.id:return
	var id:String=_trial.id
	var spec:Dictionary=Trials.TRIALS[id]
	if _trial.left<=0 or _distance(_point(_player),_point(spec))>spec.radius:
		_fail_trial("limite da prova excedido")
		return
	if state.targetId==enemy.id:_clear_combat_target()
	_basic_enemy_spoil(enemy)
	if int(_trial.wave)+1<spec.waves.size():
		_ally_participation.erase(enemy.id)
		_trial.wave+=1
		_trial_enemy={}
		_sync_trial()
		if not _trial_spawn(): _fail_trial("o próximo adversário não pôde surgir")
		return
	var r:Dictionary=_player.trials[id]
	if not r.complete:
		_ally_victory(enemy)
		r.complete=true
		r.remaining=ceili(_trial.left)
		_add_item(spec.trophy,1)
		_player.gold+=spec.gold
		_award_xp(spec.xp)
		_record("Provação concluída: "+spec.name,"reward")
		_open_notice("dialog",spec.name,"Troféu recebido: "+Content.ITEMS[spec.trophy].name+"\n%d moedas · %d XP."%[spec.gold,spec.xp])
	_trial={}
	_trial_enemy={}
	_sync_trial()

func _sync_adventure() -> void:
	var a: Dictionary=_player.adventure.active
	state.adventureSites=[]
	var raised:Array=state.enemies.filter(func(e):return e.get("aiSummoned",false) and e.alive)
	state.enemies=_worlds[state.mapId].enemies.duplicate()
	state.enemies.append_array(raised)
	state.enemies.append_array(_siege_units.filter(func(e):return e.alive))
	_prune_enemy_minions(0.0)
	if not a.is_empty() and a.map==state.mapId:
		state.adventureSites.append(Adventure.marker(a))
		if a.stage=="combat" and a.has("enemy"):
			state.enemies.append(a.enemy)
	_sync_legendary()
	_sync_trial()


func _adventure_forbidden() -> Dictionary:
	var occupied: Dictionary={}
	for e in _active_npcs()+_terrain.exits+_terrain.get("features",[])+_terrain.get("resources",[])+state.get("legendarySites",[])+state.get("trialSites",[]):
		occupied[_point(e)]=true
	for e in state.enemies:
		occupied[Vector2i(int(e.homeX),int(e.homeY))]=true
		if e.alive: occupied[_point(e)]=true
	for loot in state.loot: occupied[_point(loot)]=true
	return occupied


# Bounded BFS, avoiding actual static actors, traps and map exits. Placement
# uses walking distance rather than a straight-line radius through walls.
func _adventure_tile(origin: Vector2i, minimum: int, maximum: int, blocked: Dictionary, random: RandomNumberGenerator, predicate: Callable=Callable()) -> Vector2i:
	var queue: Array[Vector2i]=[origin]
	var seen: Dictionary={origin:0}
	var candidates: Array[Vector2i]=[]
	var head:=0
	while head<queue.size():
		var point: Vector2i=queue[head]
		head+=1
		var walked: int=seen[point]
		if walked>=minimum and not blocked.has(point) and (not predicate.is_valid() or predicate.call(point)):
			# Ensure at least two accessible adjacent cells, not an isolated corner.
			var neighbors:=0
			for d in DIRECTIONS:
				if _walkable(point+d) and not blocked.has(point+d): neighbors+=1
			if neighbors>=2: candidates.append(point)
		if walked>=maximum: continue
		for d in DIRECTIONS:
			var next: Vector2i=point+d
			if not seen.has(next) and not blocked.has(next) and _walkable(next):
				seen[next]=walked+1
				queue.append(next)
	if candidates.is_empty(): return NO_TILE
	return candidates[random.randi_range(0,candidates.size()-1)]


func _adventure_step() -> void:
	var data: Dictionary=_player.adventure
	if not data.active.is_empty() or state.mapId=="home" or _terrain.get("public_city",false) or state.notice!=null or _action.get("kind","")=="attack": return
	if int(_terrain.get("min_level",1))>int(_player.level)+3: return
	var token: String="%s:%d,%d" % [state.mapId,_player.x,_player.y]
	if token in data.recent: return
	data.recent.append(token)
	if data.recent.size()>Adventure.RECENT_STEPS: data.recent.pop_front()
	data.remaining=maxi(0,int(data.remaining)-1)
	if data.remaining>0: return
	if not _nearest_enemy(3).is_empty() or state.cooldowns.combat>0: return
	if not _generate_adventure(): data.remaining=Adventure.FIRST_DELAY


func _generate_adventure() -> bool:
	var data: Dictionary=_player.adventure
	if not data.active.is_empty() or state.mapId=="home" or _terrain.get("public_city",false): return false
	var random:=Adventure.rng(data,17)
	var base_blocked:=_adventure_forbidden()
	var start:=_point(_player)
	var region: String=_terrain.get("root_region",state.mapId)
	var memory: Dictionary=Adventure.region(data,region)
	var minutes: int=int(_player.worldMinutes)
	var night: bool=minutes<360 or minutes>=1140
	var allowed: Array=Adventure.MAP_SCENES.get(state.mapId,[]).duplicate()
	var anchors: Dictionary=Adventure.ANCHORS
	allowed=allowed.filter(func(id): return not anchors.has(id) or _distance(start,Vector2i(anchors[id][0],anchors[id][1]))<=12)
	if allowed.is_empty() and memory.pending.is_empty(): return false
	var kind: String=Adventure.select(data,_terrain,night,random,allowed if not allowed.is_empty() else ["__none__"])
	if kind.is_empty(): return false
	var scene: Dictionary=Adventure.SCENES[kind]
	var predicate:=Callable()
	if anchors.has(kind):
		predicate=func(p): return _distance(p,Vector2i(anchors[kind][0],anchors[kind][1]))<=5
	var origin:=NO_TILE
	var site:=NO_TILE
	var detour:=NO_TILE
	# A narrow corridor may be unable to hold three sites. Sample a few
	# coherent arrangements before deferring until more exploration.
	for attempt in 4:
		var blocked: Dictionary=base_blocked.duplicate()
		origin=_adventure_tile(start,3,7,blocked,random,predicate)
		if origin==NO_TILE: return false
		blocked[origin]=true
		site=_adventure_tile(start,12,22,blocked,random)
		if site==NO_TILE: site=_adventure_tile(start,7,12,blocked,random)
		if site==NO_TILE: continue
		blocked[site]=true
		detour=_adventure_tile(site,6,12,blocked,random)
		if detour==NO_TILE: detour=_adventure_tile(site,3,6,blocked,random)
		if detour!=NO_TILE: break
	if site==NO_TILE or detour==NO_TILE: return false
	var pending: Dictionary=memory.get("pending",{})
	var sequel: bool=scene.tone=="followup" and pending.get("kind","")==kind
	var name: String=str(pending.get("name","Viajante")) if sequel else str(Adventure.NAMES[random.randi_range(0,Adventure.NAMES.size()-1)])
	var threat: String=""
	if not _town() and (kind in ["caravan","courier","hunter","cave","fallout"] or Adventure.flow(kind)=="hunt"):
		var pool: Array=[]
		for enemy in _terrain.enemies:
			if not Biomes.challenge(enemy) and not enemy.get("elite",false) and not Content.ENEMY_TYPES[enemy.type].get("boss",false) and int(Content.ENEMY_TYPES[enemy.type].get("respawn",0))>0 and not enemy.type in pool and (Adventure.flow(kind)!="hunt" or enemy.type in scene.species):
				pool.append(enemy.type)
		if not pool.is_empty(): threat=pool[random.randi_range(0,pool.size()-1)]
	if Adventure.flow(kind)=="hunt" and threat.is_empty(): return false
	data.serial+=1
	data.active={"id":data.serial,"kind":kind,"map":state.mapId,"region":region,"name":name,"past":str(pending.get("past","um encontro anterior")) if sequel else "","stage":"offer","origin":{"x":origin.x,"y":origin.y},"site":{"x":site.x,"y":site.y},"detour":{"x":detour.x,"y":detour.y},"level":clampi(mini(int(_player.level),int(_terrain.get("max_level",100))),1,100),"prepared":false,"method":"","roll":{},"threat":threat}
	# Followups are consumed only after a real site could be generated.
	if sequel:
		memory.pending={}
		data.regions[region]=memory
	Adventure.note_encounter(data,data.active)
	_sync_adventure()
	_record("Algo chamou sua atenção: "+Adventure.marker(data.active).name+". Veja o Atlas ou Diário.","quest")
	return true


func _adventure_enemy(a: Dictionary, point: Vector2i) -> Dictionary:
	var spec: Dictionary=Content.ENEMY_TYPES[a.threat]
	var hp: int=roundi(maxf(float(Content.MAPS[a.map].pawn_hp),float(spec.hp)*1.8)*1.15)
	return {"id":"adventure-foe-%d" % a.id,"type":a.threat,"eventEnemy":true,"x":point.x,"y":point.y,"homeX":point.x,"homeY":point.y,"hp":hp,"maxHp":hp,"alive":true,"facing":"down","moveWait":0.4,"attackWait":1.2,"stun":0.0,"slow":0.0,"respawn":0.0,"afflictions":{},"shotTimer":0.0,"elementHits":0,"warning":0.0}


func _open_adventure(marker: Dictionary) -> bool:
	var a: Dictionary=_player.adventure.active
	if a.is_empty() or a.map!=state.mapId or marker.adventure_id!=a.id or _distance(_point(marker),_point(_player))>1: return false
	var scene: Dictionary=Adventure.SCENES[a.kind]
	var text: String=""
	var choices: Array=[]
	match a.stage:
		"offer":
			text=Adventure.fill(scene.intro,a)
			var flow: String=Adventure.flow(a.kind)
			if flow=="aid":
				choices=[{"id":"give","text":scene.test+" · entrega "+Content.ITEMS[scene.supply].name,"disabled":not _player.inventory.has(scene.supply)},{"id":"volunteer","text":scene.prepare+" · +45 min"},{"id":"ignore","text":"Seguir viagem · sem aceitar"}]
			elif flow in ["inspect","hazard"]:
				choices=[{"id":"study","text":scene.test+" · %s: d20 + %d / CD %d"%[Lore.CHECKS[scene.check],_adventure_bonus(a),_adventure_dc(a)]},{"id":"secure","text":scene.prepare+" · consome "+Content.ITEMS[scene.supply].name,"disabled":not _player.inventory.has(scene.supply)},{"id":"ignore","text":"Deixar como está · sem aceitar"}]
			elif flow=="puzzle":
				for i in scene.answers.size(): choices.append({"id":"answer:"+str(i),"text":scene.answers[i]})
				choices.append({"id":"ignore","text":"Não responder · seguir viagem"})
			elif flow=="hunt":
				choices=[{"id":"follow","text":"Seguir os rastros e confrontar a ameaça"},{"id":"ignore","text":"Evitar a ameaça · sem aceitar"}]
			else:
				if not _player.inventory.has(scene.supply): text+="\nVocê não tem "+Content.ITEMS[scene.supply].name+", mas ainda pode investigar."
				choices=[{"id":"prepare","text":scene.prepare+" · consome "+Content.ITEMS[scene.supply].name+" (+2 no teste)","disabled":not _player.inventory.has(scene.supply)},{"id":"follow","text":scene.lead},{"id":"ignore","text":"Seguir viagem · sem aceitar"}]
		"site":
			text=scene.discovery
			if Adventure.flow(a.kind)=="hunt":
				choices=[{"id":"fight","text":scene.fight+" · "+Content.ENEMY_TYPES[a.threat].name}] if not a.threat.is_empty() else [{"id":"ignore","text":"A ameaça se afastou; encerrar"}]
			else:
				var dc: int=_adventure_dc(a)
				choices=[{"id":"test","text":scene.test+" · %s: d20 + %d / CD %d" % [Lore.CHECKS[scene.check],_adventure_bonus(a),dc]}]
				if not a.threat.is_empty():
					choices.append({"id":"fight","text":scene.fight+" · combate real: "+Content.ENEMY_TYPES[a.threat].name})
		"combat":
			text="A ameaça está viva. Use suas armas e habilidades para vencer a criatura; pode recuar e voltar mais tarde."
		"detour":
			text=scene.detour_text+"\nO teste anterior falhou. Agora a escolha é entre tempo e ferimento."
			choices=[{"id":"detour","text":"Contornar com cuidado · +35 min no relógio do mundo"},{"id":"force","text":"Forçar a passagem · +5 min, até 12% da vida máxima, sem morrer"}]
		"return":
			text=Adventure.fill(scene.return_text,a)+"\nSua escolha mudará a confiança e o perigo desta região."
			choices=[{"id":"share","text":scene.share+" · %d moedas, confiança +%d, perigo -2" % [_adventure_gold(a,true),4 if a.prepared else 3]},{"id":"keep","text":scene.keep+" · %d moedas, confiança -2, perigo +2" % _adventure_gold(a,false)}]
	_open_notice("adventure" if not choices.is_empty() else "dialog",scene.title,text)
	if not choices.is_empty():
		state.notice.adventure_id=a.id
		state.notice.choices=choices
	return true


func _adventure_bonus(a: Dictionary) -> int:
	return Lore.check_bonus(_player,Adventure.SCENES[a.kind].check)+(2 if a.prepared else 0)+(1 if _player.torchLit and _terrain.get("weather","")=="cave" else 0)


func _adventure_dc(a: Dictionary) -> int:
	var memory: Dictionary=Adventure.region(_player.adventure,a.region)
	return 12+mini(4,int(memory.peril)/4)+(1 if a.kind=="night" else 0)


func _adventure_gold(a: Dictionary, generous: bool) -> int:
	return (12+int(a.level)*3) * (1 if generous else 2)


func _adventure_choice(option: String) -> bool:
	var data: Dictionary=_player.adventure
	var a: Dictionary=data.active
	if a.is_empty() or a.map!=state.mapId or state.notice.get("adventure_id",-1)!=a.id: return false
	var marker: Dictionary=Adventure.marker(a)
	if _distance(_point(marker),_point(_player))>1: return false
	var scene: Dictionary=Adventure.SCENES[a.kind]
	match a.stage:
		"offer":
			if option=="ignore":
				return _skip_adventure_offer()
			var flow: String=Adventure.flow(a.kind)
			if flow=="aid":
				if option=="give":
					if not _player.inventory.has(scene.supply): return false
					_remove_item(scene.supply)
					a.prepared=true
				elif option=="volunteer": Calendar.advance(_player,45.0)
				else: return false
				a.method=option
				return _finish_adventure("good")
			if flow in ["inspect","hazard"]:
				if option=="secure":
					if not _player.inventory.has(scene.supply): return false
					_remove_item(scene.supply)
					a.prepared=true
					a.method="secure"
					return _finish_adventure("good")
				if option!="study": return false
				a.roll=Adventure.dice(data,a,_adventure_bonus(a),_adventure_dc(a))
				a.method="study"
				if not a.roll.success and flow=="hazard":
					_player.hp-=mini(maxi(0,int(_player.hp)-1),maxi(1,roundi(float(_player.maxHp)*0.08)))
				return _finish_adventure("good" if a.roll.success else "lost")
			if flow=="puzzle":
				if not option.begins_with("answer:") or not option.trim_prefix("answer:").is_valid_int(): return false
				var index: int=int(option.trim_prefix("answer:"))
				if index<0 or index>=scene.answers.size(): return false
				a.method="puzzle"
				return _finish_adventure("good" if index==scene.correct else "lost")
			if flow=="hunt" and option!="follow": return false
			if option not in ["prepare","follow"]: return false
			if option=="prepare":
				if not _player.inventory.has(scene.supply): return false
				_remove_item(scene.supply)
				a.prepared=true
			a.stage="site"
			_sync_adventure()
			_open_notice("dialog",scene.title,"Você acompanha a pista. "+scene.site+" está assinalado no Atlas e no Diário.")
		"site":
			if Adventure.flow(a.kind)=="hunt" and option!="fight":
				if option=="ignore" and a.threat.is_empty(): return _finish_adventure("lost")
				return false
			if option=="test":
				a.roll=Adventure.dice(data,a,_adventure_bonus(a),_adventure_dc(a))
				var roll: Dictionary=a.roll
				a.method="test"
				a.stage="return" if roll.success else "detour"
				_sync_adventure()
				_open_notice("dialog",scene.title,"D20 %d + %d = %d / CD %d · %s\n%s\n%s" % [roll.die,roll.bonus,roll.die+roll.bonus,roll.dc,"Sucesso" if roll.success else "Falha",scene.success if roll.success else scene.failure,"Volte a "+a.name+"." if roll.success else "A nova pista está no Atlas."])
			elif option=="fight" and not a.threat.is_empty():
				var blocked:=_adventure_forbidden()
				blocked[_point(a.site)]=true
				blocked[_point(_player)]=true
				var spawn: Vector2i=_adventure_tile(_point(a.site),2,5,blocked,Adventure.rng(data,23))
				if spawn==NO_TILE:
					_open_notice("dialog",scene.title,"A criatura recuou entre as pedras. Você pode resolver a situação por investigação.")
					a.threat=""
					return false
				a.enemy=_adventure_enemy(a,spawn)
				a.stage="combat"
				a.method="combat"
				_sync_adventure()
				_open_notice("dialog",scene.title,"A criatura apareceu! Termine a conversa para iniciar o combate.")
			else: return false
		"detour":
			if option not in ["detour","force"]: return false
			var cost:=0
			Calendar.advance(_player,5.0 if option=="force" else 35.0)
			if option=="force":
				cost=mini(maxi(0,int(_player.hp)-1),maxi(1,roundi(float(_player.maxHp)*0.12)))
				_player.hp-=cost
			a.method="forced" if option=="force" else "detour"
			a.stage="return"
			_sync_adventure()
			_open_notice("dialog",scene.title,("Você abre caminho, sofrendo %d de dano." % cost if cost>0 else "Você encontra uma rota segura.")+" O objetivo foi recuperado; volte a "+a.name+".")
		"return":
			if option not in ["share","keep"]: return false
			return _finish_adventure("good" if option=="share" else "profit")
		_: return false
	return true


func _adventure_defeat(enemy: Dictionary) -> void:
	var a: Dictionary=_player.adventure.active
	if a.is_empty() or a.stage!="combat" or a.get("enemy",{}).get("id")!=enemy.id: return
	enemy.alive=false
	_basic_enemy_spoil(enemy)
	a.erase("enemy")
	if Adventure.flow(a.kind)=="hunt":
		a.method="combat"
		_finish_adventure("good")
		return
	a.stage="return"
	a.method="combat"
	_clear_action()
	_sync_adventure()
	_record("Ameaça vencida! Retorne a "+a.name+" para decidir o destino do achado.","quest")


func _skip_adventure_offer() -> bool:
	Adventure.skip(_player.adventure)
	if _player.trackedQuest=="adventure": _player.trackedQuest=""
	_clear_action()
	_sync_adventure()
	state.notice=null
	_record("Você seguiu viagem sem aceitar o encontro.")
	return true


func abandon_adventure() -> bool:
	if state.is_empty() or _player.adventure.active.is_empty() or state.notice!=null: return false
	if _player.adventure.active.stage=="offer": return _skip_adventure_offer()
	return _finish_adventure("lost")


func _finish_adventure(result: String) -> bool:
	var data: Dictionary=_player.adventure
	var a: Dictionary=data.active
	if a.is_empty(): return false
	var scene: Dictionary=Adventure.SCENES[a.kind]
	var reward: String=""
	if result!="lost":
		var flow: String=Adventure.flow(a.kind)
		var gold: int=_adventure_gold(a,result=="good") if flow in ["trail","aid"] else 0
		var xp: int=(24+int(a.level)*8) if flow=="trail" else (12+int(a.level)*4)
		_player.gold+=gold
		_award_xp(xp)
		_add_item(scene.reward,1)
		reward="\n"+("%d moedas · " % gold if gold>0 else "")+"%d XP · %s" % [xp,Content.ITEMS[scene.reward].name]
	var h: Dictionary=Adventure.record_outcome(data,a,result)
	if _player.trackedQuest=="adventure": _player.trackedQuest=""
	_clear_action()
	_sync_adventure()
	_record(("Aventura encerrada · " if result=="lost" else "Aventura concluída · ")+h.title,"quest")
	var memory: Dictionary=Adventure.region(data,h.region)
	var roll_text: String=""
	if not a.get("roll",{}).is_empty() and Adventure.flow(a.kind)!="trail":
		roll_text="\nD20 %d + %d / CD %d · %s" % [a.roll.die,a.roll.bonus,a.roll.dc,"Sucesso" if a.roll.success else "Falha"]
	_open_notice("dialog",h.title,h.text+roll_text+reward+"\nConfiança regional %d · Perigo %d." % [memory.trust,memory.peril])
	return true

# Archives and seals share the normal tap-to-interact path; no map transitions
# or combat statistics are modified by an investigation.
func _open_mystery(feature:Dictionary)->bool:
	var id:String=feature.mystery
	if not Mysteries.CASES.has(id) or _distance(_point(feature),_point(_player))>1: return false
	var spec:Dictionary=Mysteries.CASES[id]
	var flags:Dictionary=_player.exploration.flags
	if feature.kind=="mystery_clue":
		var first:bool=not flags.get(feature.id,false)
		flags[feature.id]=true
		if first: _record("Pista registrada: "+spec.title,"quest")
		_open_notice("dialog",spec.title,"Inscrição "+str(int(feature.part)+1)+"/2\n"+spec.clues[int(feature.part)]+"\n\nConsulte Menu → Mistérios do Vale.")
		return true
	flags[feature.id+"-seen"]=true
	if flags.get(feature.id,false):
		_open_notice("dialog",spec.title,spec.ending+"\n\nO selo já foi desvendado.")
		return true
	var clues:int=Mysteries.clue_count(id,flags)
	if clues<2:
		_open_notice("dialog",spec.title,"O selo exige duas inscrições. Pistas reunidas: %d/2. Consulte o caderno de mistérios."%clues)
		return true
	var remaining:int=int(_player.mysteryLocks.get(id,0))-Mysteries.now(_player)
	if remaining>0:
		_open_notice("dialog",spec.title,"As runas estão apagadas. Aguarde %d minutos do mundo antes de tentar novamente."%remaining)
		return true
	_open_notice("mystery",spec.title,spec.question+"\nO selo aceita apenas uma resposta por hora do mundo.")
	state.notice.feature_id=feature.id
	state.notice.choices=[]
	for i in spec.answers.size(): state.notice.choices.append({"id":str(i),"text":spec.answers[i]})
	return true


func _answer_mystery(option:String)->bool:
	var feature:Dictionary=_find_id(_terrain.get("features",[]),str(state.notice.get("feature_id","")))
	if feature.is_empty() or feature.kind!="mystery_seal" or _distance(_point(feature),_point(_player))>1: return false
	var id:String=feature.mystery
	var spec:Dictionary=Mysteries.CASES[id]
	var flags:Dictionary=_player.exploration.flags
	if flags.get(feature.id,false) or Mysteries.clue_count(id,flags)!=2 or int(_player.mysteryLocks.get(id,0))>Mysteries.now(_player): return false
	if not option.is_valid_int() or int(option)<0 or int(option)>=spec.answers.size(): return false
	if int(option)!=int(spec.correct):
		_player.mysteryLocks[id]=Mysteries.now(_player)+60
		_open_notice("dialog",spec.title,"A resposta não corresponde às inscrições. O selo se apaga por uma hora do mundo. Revise suas pistas.")
		return false
	flags[feature.id]=true
	_player.mysteryLocks.erase(id)
	var gifts:=PackedStringArray()
	for item in spec.items:
		_add_item(item,int(spec.items[item]))
		gifts.append("%s ×%d"%[Content.ITEMS[item].name,spec.items[item]])
	_player.gold+=int(spec.gold)
	_record("Mistério desvendado: "+spec.title,"reward")
	_open_notice("dialog",spec.title,spec.ending+"\n\n%d moedas · %s"%[spec.gold,", ".join(gifts)])
	return true

# Racial companions are encounter state only, never persisted with the save.
func _racial_target(enemy:Dictionary)->bool:
	return not enemy.is_empty() and enemy.alive and not Biomes.neutral(enemy) and not state.possessions.has(enemy.id)

func _can_possess(enemy:Dictionary,owner:String)->bool:
	if not _racial_target(enemy) or enemy.get("aiSummoned",false) or enemy.get("rank","pawn") not in ["pawn","minion"] or enemy.get("elite",false) or enemy.get("rare",false) or enemy.get("eventEnemy",false) or enemy.has("legendaryEvent") or enemy.has("trialEvent") or Biomes.legacy_boss(enemy.type,Content.ENEMY_TYPES[enemy.type]):return false
	for control in state.possessions.values():
		if control.owner==owner:return false
	return not _town()

func _possess(enemy:Dictionary,owner:String,duration:float,attack:int)->void:
	AI.clear_warning(enemy)
	state.possessions[enemy.id]={"owner":owner,"left":duration,"wait":0.0,"damage":maxi(2,roundi(attack*0.65)+3)}
	state.cooldowns.combat=maxf(state.cooldowns.combat,duration)
	_effect("skill",enemy,"Possuído")
	state.effects[-1].visualSpell="possess"
	_record("Possessão: "+str(Content.ENEMY_TYPES[enemy.type].name)+" sob domínio por %ds."%duration,"combat")

func _summon_spot(hero:Dictionary)->Vector2i:
	var cells:Array[Vector2i]=_vocation_summon_cells(hero)
	return cells[0] if not cells.is_empty() else NO_TILE

func _can_summon(hero:Dictionary,owner:String)->bool:
	return not _town() and not state.summons.values().any(func(s):return s.owner==owner) and _summon_spot(hero)!=NO_TILE

func _summon(hero:Dictionary,owner:String,spec:Dictionary,key:String="")->void:
	var pos:Vector2i=_summon_spot(hero)
	if pos==NO_TILE:return
	var slot:String=owner if key.is_empty() else key
	state.summons[slot]={"id":"summon:"+slot,"owner":owner,"x":pos.x,"y":pos.y,"facing":"down","left":spec.duration,"wait":0.0,"move":0.0,"damage":maxi(2,roundi(hero.attack*float(spec.factor))+3),"avatar":{"name":spec.name,"race":"undead","classId":"guardian","skin":"#c5c5b9","hair":"#58515e","tunic":"#51485a","eyes":"#a8cfff","heritage":"0","bodyType":"0"}}
	var summoned_race:String=str(spec.get("race","undead"))
	state.summons[slot].avatar.race=summoned_race
	state.summons[slot].avatar.classId=str(spec.get("classId","guardian"))
	state.summons[slot].range=int(spec.get("range",1))
	state.summons[slot].element=str(spec.get("element","shadow"))
	if summoned_race!="undead":
		var look:Array=Ancestry.look(summoned_race)
		state.summons[slot].avatar.skin=look[1][0]
		state.summons[slot].avatar.hair=look[3]
		state.summons[slot].avatar.eyes=look[4]
	_effect("heal",state.summons[slot],"Invocado")
	state.effects[-1].visualSpell="necromancy" if summoned_race=="undead" else state.summons[slot].element
	_record(str(spec.name)+" por %ds."%spec.duration,"combat")

func _racial_owner(owner:String)->Dictionary:
	if owner=="host":return _player
	for hero in state.get("party",[]):
		if str(hero.get("peer",""))==owner:return hero
	return {}

func _tick_racial_companions(dt:float)->void:
	var map_id:String=state.mapId
	for id in state.possessions.keys():
		var control:Dictionary=state.possessions[id]
		var pawn:Dictionary=_find_id(state.enemies,id)
		var hero:Dictionary=_racial_owner(control.owner)
		control.left-=dt
		if control.left<=0 or pawn.is_empty() or not pawn.alive or hero.is_empty():
			state.possessions.erase(id)
			continue
		control.wait=maxf(0,control.wait-dt)
		if control.wait>0:continue
		var closest:Dictionary={}
		var best:int=4
		for enemy in state.enemies:
			if _racial_target(enemy) and _distance(_point(pawn),_point(enemy))<best and _line_of_sight(_point(pawn),_point(enemy)):
				closest=enemy
				best=_distance(_point(pawn),_point(enemy))
		if not closest.is_empty():
			control.wait=1.4
			_face(pawn,_point(closest))
			state.effects.append({"kind":"rune_burst","element":"shadow","x":closest.x,"y":closest.y,"originX":pawn.x,"originY":pawn.y,"ttl":0.35,"area":0,"text":""})
			_element_hit(closest,control.damage,"skill","shadow",false)
		if state.mapId!=map_id or state.notice!=null:return
	for slot in state.summons.keys():
		var summon:Dictionary=state.summons[slot]
		var owner:String=str(summon.owner)
		var hero:Dictionary=_racial_owner(owner)
		summon.left-=dt
		if summon.left<=0 or hero.is_empty():
			state.summons.erase(slot)
			continue
		summon.wait=maxf(0,summon.wait-dt)
		summon.move=maxf(0,summon.move-dt)
		var enemy:Dictionary=_find_id(state.enemies,state.targetId if owner=="host" else hero.get("racialTarget"))
		var chasing:bool=_racial_target(enemy) and _distance(_point(hero),_point(enemy))<=6
		if chasing and _within_range(_point(summon),_point(enemy),int(summon.get("range",1))):
			if summon.wait<=0:
				summon.wait=1.4
				_face(summon,_point(enemy))
				state.effects.append({"kind":"strike","x":enemy.x,"y":enemy.y,"originX":summon.x,"originY":summon.y,"classId":str(summon.avatar.classId),"ttl":0.25,"text":""})
				_tag_motion(state.effects[-1],str(summon.id),"shot" if summon.avatar.classId=="scout" else "strike",summon,enemy)
				_element_hit(enemy,summon.damage,"skill",str(summon.get("element","shadow")),false)
			if state.mapId!=map_id or state.notice!=null:return
			continue
		var goal:Vector2i=_point(enemy) if chasing else _point(hero)
		if summon.move>0 or _distance(_point(summon),goal)<=1:continue
		var best:Vector2i=_point(summon)
		for d in DIRECTIONS:
			var pos:Vector2i=_point(summon)+d
			if _vocation_safe_cell(pos) and pos!=_point(hero) and _distance(pos,goal)<_distance(best,goal):best=pos
		if best!=_point(summon):
			_face(summon,best)
			summon.x=best.x
			summon.y=best.y
			summon.move=0.25

# Specialization training counts only validated casts made against an enemy
# or effective support during a real encounter. No city spell farming.
func _lineage_threat(hero:Dictionary)->bool:
	if _town():return false
	for foe in state.enemies:
		if _racial_target(foe) and _distance(_point(hero),_point(foe))<=5 and _line_of_sight(_point(hero),_point(foe)):return true
	return false

func _practice_lineage(hero:Dictionary,foe:Dictionary,spec:Dictionary)->void:
	if not spec.get("racial",false) or _town():return
	if foe.is_empty() and not _lineage_threat(hero):return
	# A neutral optional encounter can count only when a damaging cast actually provokes it.
	if not foe.is_empty() and (not foe.get("alive",false) or state.possessions.has(foe.id)):return
	if hero.get("lineageMastery",{}).get("race")!=Evolution.race_of(hero):Evolution.normalize(hero)
	var before:int=Evolution.rank(hero)
	if Evolution.train(hero) and Evolution.rank(hero)>before and hero==_player:_lineage_rank_notice(hero)

func _lineage_rank_notice(hero:Dictionary)->void:
	var degree:int=Evolution.rank(hero)
	_record("Maestria ancestral · Grau %d. %s"%[degree,"Retorne à sua cidade natal para escolher um caminho." if degree==1 else ("Magia suprema disponível com um caminho ativo." if degree==2 else "Seus poderes ancestrais atingiram o auge.")],"reward")

func can_select_lineage(hero:Dictionary,cooldowns:Dictionary,spells:Dictionary)->bool:
	if state.is_empty() or not _town() or state.mapId!=Content.HOMELANDS.city_for(Evolution.race_of(hero)):return false
	if spells.values().any(func(cd):return float(cd)>0):return false
	for key in ["combat","attack","skill","advanced","guard","evade"]:
		if float(cooldowns.get(key,0))>0:return false
	return true

func select_lineage(id:String)->bool:
	if not can_select_lineage(_player,state.cooldowns,state.classCooldowns) or not Evolution.select_path(_player,id):
		_record("Escolha um caminho ancestral disponível na sua cidade natal, após todas as recargas.","info")
		return false
	_record("Caminho ancestral: "+Evolution.active(_player).name+".","reward")
	return true

func accept_regional_alert(id:String)->bool:
	if state.is_empty() or not state.notice==null or not _player.discovered.has(id):return false
	if not Chronicle.accept(_player,id):return false
	_record("Alerta aceito: "+Chronicle.REGIONS[id].title,"quest")
	return true

func claim_regional_alert()->bool:
	if state.is_empty() or state.notice!=null:return false
	var reward:int=Chronicle.claim(_player)
	if reward<=0:return false
	_player.gold+=reward
	_record("Alerta regional resolvido · %d moedas."%reward,"reward")
	return true

# Civilian schedules use copied positions; static quest actors remain available.
func _active_npcs()->Array:
	return state.get("npcs",_terrain.npcs) if is_same(_civilian_terrain,_terrain) else _terrain.npcs

func _reset_civilians()->void:
	_civilian_terrain=_terrain
	state.civilianMap=_terrain.id
	state.npcs=_terrain.npcs.duplicate(true)
	# Reserve streets, narrow corridors and the approach to essential
	# interactions. Residents can inhabit courtyards without blocking quests.
	_civilian_reserved={}
	if _terrain.get("town",false) or state.npcs.any(func(n):return n.get("ambient_resident",false)):
		for road in _terrain.get("road_tiles",{}):_civilian_reserved[road]=true
		for y in range(1,_terrain.height-1):
			for x in range(1,_terrain.width-1):
				var cell:=Vector2i(x,y)
				if not _walkable(cell):continue
				var token:String=_terrain.tiles[y][x]
				if token in [":","="]:
					_civilian_reserved[cell]=true
					continue
				# A two-neighbor tile may be a corridor, not a safe standing spot.
				var open_neighbors:int=0
				for d in DIRECTIONS:
					if _walkable(cell+d):open_neighbors+=1
				if open_neighbors<3:_civilian_reserved[cell]=true
		var essential:Array=_terrain.exits+_terrain.get("features",[])+_terrain.get("resources",[])
		essential+=state.npcs.filter(func(n):return not n.get("ambient_resident",false))
		for entity in essential:
			var cell:=_point(entity)
			_civilian_reserved[cell]=true
			for d in DIRECTIONS:_civilian_reserved[cell+d]=true
	for npc in state.npcs:
		Population.enrich(_terrain,npc)
		if not npc.get("caravan",false):
			if Residents.resident(npc):npc.residentPlan=Residents.plan(_terrain,npc)
			npc.routine=Residents.schedule(npc,_player,state.time).label
	_refresh_resident_markers()
	_civilian_wait=0.0
	_civilian_cursor=0
	_sync_caravan()

func _civilian_blocked()->Dictionary:
	var blocked:Dictionary={_point(_player):true,_point(_terrain.start):true}
	for e in _terrain.exits+_terrain.get("features",[])+_terrain.get("resources",[]):blocked[_point(e)]=true
	for e in state.get("enemies",[]):
		if e.alive:blocked[_point(e)]=true
	for npc in _active_npcs():blocked[_point(npc)]=true
	return blocked

func _reachable_near(origin:Vector2i,radius:int,blocked:Dictionary,reserved:Dictionary={})->Dictionary:
	var steps:Dictionary={origin:origin}
	var queue:Array[Vector2i]=[origin]
	var cursor:int=0
	while cursor<queue.size():
		var pos:Vector2i=queue[cursor];cursor+=1
		for direction in DIRECTIONS:
			var q:Vector2i=pos+direction
			if steps.has(q) or blocked.has(q) or reserved.has(q) or _distance(q,origin)>radius or not _walkable(q):continue
			steps[q]=q if pos==origin else steps[pos]
			queue.append(q)
	return steps

func _sync_caravan()->void:
	if state.is_empty() or not state.has("npcs"):return
	var town:bool=_terrain.get("town",false)
	var active:bool=town and _terrain.id!="home" and Chronicle.phase(_terrain.id,_player)=="caravan"
	var old:Dictionary=_find_id(state.npcs,"caravan:"+_terrain.id)
	if not active:
		if not old.is_empty():state.npcs.erase(old)
		return
	if not old.is_empty():return
	var used:Dictionary=_civilian_blocked()
	var entry:Vector2i=_point(_terrain.start)
	var candidates:Array[Vector2i]=[]
	for q in _reachable_near(entry,8,used):
		if _distance(q,entry)>=4 and not _terrain.get("road_tiles",{}).has(q) and str(_terrain.tiles[q.y][q.x]) in [".","=","p"]:candidates.append(q)
	if candidates.is_empty():return
	var first:Vector2i=candidates[0]
	state.npcs.append({"id":"caravan:"+_terrain.id,"name":"Caravana de "+_terrain.name,"kind":"traveler","caravan":true,"ambient_resident":true,"x":first.x,"y":first.y,"anchorX":first.x,"anchorY":first.y,"facing":"right","routine":"Transporte de mercadorias","appearance":{"race":_terrain.get("dominant_race","human"),"classId":"guardian","skin":"#b69173","hair":"#44382d","tunic":"#8c7651","accent":"#d1b57c"}})

func _end_resident_chat(npc:Dictionary)->void:
	var other:=_find_id(state.npcs,str(npc.get("socialWith","")))
	npc.erase("socialWith");npc.erase("socialLine");npc.erase("socialName")
	npc.socialUntil=0.0
	npc.socialNext=state.time+10.0
	if not other.is_empty() and other.get("socialWith","")==npc.id:
		other.erase("socialWith");other.erase("socialLine");other.erase("socialName")
		other.socialUntil=0.0
		other.socialNext=state.time+10.0


func _start_resident_chat(a:Dictionary,b:Dictionary)->void:
	var lines:=Residents.social_lines(_terrain,_player,a,b)
	for i in 2:
		var npc:Dictionary=a if i==0 else b
		var other:Dictionary=b if i==0 else a
		npc.socialWith=other.id
		npc.socialName=other.name
		npc.socialLine=lines[i]
		npc.socialUntil=state.time+5.0
		npc.routine="Conversa com "+str(other.name)
		_face(npc,_point(other))


func _resident_protected(npc:Dictionary)->bool:
	# The current talk target remains approachable, even in a panic.
	return _distance(_point(npc),_point(_player))<=2 or ((_action.get("kind")=="talk" and _action.get("id")==npc.id) or (_action.get("kind")=="track_walk" and _action.get("npc_id")==npc.id))


func _tick_civilians(dt:float)->void:
	_civilian_wait+=dt
	if _civilian_wait<.5:return
	var elapsed:float=_civilian_wait
	_civilian_wait=0.0
	if not is_same(_civilian_terrain,_terrain) or state.npcs.is_empty():return
	_refresh_resident_markers()
	var siege:bool=not Politics.siege_for(_player,state.mapId).is_empty()
	var threats:Array=state.get("enemies",[]).filter(func(e):return e.get("alive",false) and not Biomes.neutral(e) and not state.get("possessions",{}).has(e.id))
	var blocked:Dictionary=_civilian_blocked()
	# All cheap status updates happen here; pathfinding remains round-robin.
	for npc in state.npcs:
		if npc.get("caravan",false):continue
		if npc.has("socialWith") and (state.time>=float(npc.get("socialUntil",0)) or _resident_protected(npc) or siege):
			_end_resident_chat(npc)
		if not Residents.resident(npc):
			npc.routine=Residents.schedule(npc,_player,state.time).label
			if siege and Residents.outfit(npc)=="guard":npc.routine="Vigia de emergência · defendendo o posto"
	var budget:int=mini(8,mini(state.npcs.size(),maxi(1,ceili(state.npcs.size()*elapsed/2.5))))
	for step in budget:
		var npc:Dictionary=state.npcs[posmod(_civilian_cursor,state.npcs.size())]
		_civilian_cursor=posmod(_civilian_cursor+1,state.npcs.size())
		if not npc.get("ambient_resident",false):continue
		var origin:=_point(npc)
		var anchor:=Vector2i(npc.get("anchorX",npc.get("residentPlan",{}).get("home",origin).x),npc.get("anchorY",npc.get("residentPlan",{}).get("home",origin).y))
		if not npc.has("anchorX"):npc.anchorX=anchor.x;npc.anchorY=anchor.y
		var schedule:=Residents.schedule(npc,_player,state.time)
		var guard:bool=Residents.outfit(npc)=="guard"
		var closest_enemy:=NO_TILE
		var distance:=999
		for enemy in threats:
			var d:=_distance(origin,_point(enemy))
			if d<distance:distance=d;closest_enemy=_point(enemy)
		var danger:bool=distance<=6 or siege
		npc.alert=danger
		if danger:
			if npc.has("socialWith"):_end_resident_chat(npc)
			if guard:
				npc.routine="Em alerta · vigia a ameaça"
				if closest_enemy!=NO_TILE:_face(npc,closest_enemy)
				continue
			npc.routine="Busca abrigo · "+str(npc.get("residentPlan",{}).get("shelterName","pátio protegido"))
		elif npc.has("socialWith"):
			npc.routine="Conversa com "+str(npc.socialName)
			continue
		else:npc.routine="Transporte de mercadorias" if npc.get("caravan",false) else schedule.label
		if _resident_protected(npc):continue
		# A genuine paired dialogue only begins once two people are near.
		if not danger and schedule.mode=="social" and not npc.get("caravan",false) and state.time>=float(npc.get("socialNext",0)):
			for other in state.npcs:
				if other.id==npc.id or not Residents.resident(other) or other.has("socialWith") or other.get("alert",false) or _resident_protected(other) or state.time<float(other.get("socialNext",0)):continue
				if Residents.outfit(other)=="guard" or _distance(origin,_point(other))>2 or Age.relation(str(npc.id),str(other.id))=="rival":continue
				if not _line_of_sight(origin,_point(other)):continue
				_start_resident_chat(npc,other);break
			if npc.has("socialWith"):continue
		var goal:Vector2i=schedule.goal
		if npc.get("caravan",false):goal=anchor+Vector2i(6 if int(state.time/10.0)%2 else -5,0)
		if danger:goal=npc.get("residentPlan",{}).get("shelter",anchor)
		var navigation:Dictionary=blocked
		if npc.get("caravan",false):
			navigation=blocked.duplicate()
			for road in _terrain.get("road_tiles",{}):navigation[road]=true
		# Search only a nearby courtyard; reserve all essential streets and
		# interactions. Residents never teleport through buildings or occupy exits.
		var paths:=_reachable_near(origin,8,navigation,{} if npc.get("caravan",false) else _civilian_reserved)
		var closest:=origin
		var crowd:Dictionary={}
		if not danger and not npc.get("caravan",false) and _terrain.get("town",false):
			for other in state.npcs:
				if other.id==npc.id:continue
				var at:=_point(other)
				if _distance(origin,at)>12:continue
				for dx in range(-2,3):
					for dy in range(-2,3):
						var dist:=absi(dx)+absi(dy)
						if dist<=2:
							var point:=at+Vector2i(dx,dy)
							crowd[point]=int(crowd.get(point,0))+(3-dist)*5
		var best:=_distance(origin,goal)*3+int(crowd.get(origin,0))
		if danger and closest_enemy!=NO_TILE:best-=mini(12,_distance(origin,closest_enemy))*8
		for q in paths:
			if _distance(q,anchor)>12:continue
			var score:=_distance(q,goal)*3+int(crowd.get(q,0))
			if danger and closest_enemy!=NO_TILE:
				if _distance(q,closest_enemy)<_distance(origin,closest_enemy) or _distance(paths[q],closest_enemy)<_distance(origin,closest_enemy):continue
				score-=mini(12,_distance(q,closest_enemy))*8
			if score<best:best=score;closest=q
		if closest==origin:continue
		var next:Vector2i=paths[closest]
		blocked.erase(origin);blocked[next]=true
		_face(npc,next);npc.x=next.x;npc.y=next.y


func _update_politics()->void:
	_politics_slot=Calendar.slot(_player)
	for message in Politics.advance(_player):_record(message,"quest")
	_sync_siege()

func _sync_siege()->void:
	var front:String=Politics.siege_for(_player,state.mapId)
	var key:String=front+":"+state.mapId+":"+str(_player.politics.get(front,{}).get("cycle",-1)) if not front.is_empty() else ""
	if key==_siege_key:return
	state.enemies=state.enemies.filter(func(e):return not e.has("siegeFront"))
	_siege_units=[]
	_siege_key=key
	if front.is_empty():return
	var blocked:Dictionary=_civilian_blocked()
	var origin:Vector2i=_point(_terrain.start)
	var connected:Dictionary=_reachable_near(origin,18,blocked)
	for i in 3:
		if i in _player.politics[front].defeated:continue
		var chosen:Vector2i=NO_TILE
		for q in connected:
			if _distance(q,origin)<9 or _distance(q,origin)>15 or _distance(q,_point(_player))<6 or blocked.has(q) or _terrain.get("road_tiles",{}).has(q):continue
			chosen=q;break
		if chosen==NO_TILE:continue
		blocked[chosen]=true
		var kind:String=Politics.Fronts[front].troops[i] if int(_player.politics[front].owner)==0 else "raider"
		var hp:int=maxi(80,roundi(float(_terrain.get("pawn_hp",400))*0.65))
		var e:Dictionary={"id":"siege:"+front+":"+str(i),"siegeFront":front,"siegeUnit":i,"type":kind,"rank":"pawn","x":chosen.x,"y":chosen.y,"homeX":chosen.x,"homeY":chosen.y,"hp":hp,"maxHp":hp,"alive":true,"facing":"down","moveWait":0.4,"attackWait":1.5,"stun":0.0,"slow":0.0,"respawn":0.0,"afflictions":{},"elementHits":0,"warning":0.0}
		AI.reset(e)
		_siege_units.append(e)
		state.enemies.append(e)
	_record("Cerco em "+_terrain.name+"! Defenda a cidade de três invasores.","quest")

func _siege_defeat(enemy:Dictionary)->void:
	enemy.alive=false
	if state.targetId==enemy.id:_clear_combat_target()
	if Politics.defeat(_player,enemy.siegeFront,int(enemy.siegeUnit)):
		_basic_enemy_spoil(enemy)
		var reward:int=60 if _player.era.ending=="guard" else 45
		_player.gold+=reward
		_award_xp(35)
		_record("Cidade defendida! %d moedas · 35 XP. "%reward+_player.politics[enemy.siegeFront].last,"reward")
		_sync_siege()

func _normalize_injury(p:Dictionary)->void:
	var raw:Variant=p.get("injury",{})
	var d:Dictionary=raw if raw is Dictionary else {}
	var left:float=_finite_bounded(d.get("left",0),0,45)
	var kind:String=str(d.get("kind",""))
	p.injury={"kind":kind if left>0 and kind in ["fracture","trauma"] else "","left":left}
func _injury_text(kind:String)->String:
	return "Fratura · movimento reduzido" if kind=="fracture" else "Trauma · ataque reduzido"

func start_charge()->bool:
	if state.is_empty() or state.notice!=null or not _charge_target.is_empty() or float(state.cooldowns.get("chargeReady",0))>0 or _player.stamina<20:return false
	var enemy:Dictionary=_target_or_nearest()
	if enemy.is_empty() or not _racial_target(enemy) or not _within_range(_point(_player),_point(enemy),_player.range):return false
	_clear_action()
	state.targetId=enemy.id
	_charge_target=str(enemy.id)
	_charge_weapon=str(_player.equipment.weapon)
	_charged_for=0.0
	state.charge=0.001
	return true
func _tick_charge(dt:float)->void:
	if _charge_target.is_empty():return
	var foe:Dictionary=_find_id(state.enemies,_charge_target)
	if foe.is_empty() or not _racial_target(foe) or _charge_weapon!=_player.equipment.weapon or not _within_range(_point(_player),_point(foe),_player.range):
		cancel_charge();return
	_charged_for=minf(1.5,_charged_for+dt)
	state.charge=maxf(.001,_charged_for)
func cancel_charge()->void:
	_charge_target="";_charge_weapon="";_charged_for=0.0
	if not state.is_empty():state.charge=0.0
func release_charge()->bool:
	if _charge_target.is_empty():return false
	var foe:Dictionary=_find_id(state.enemies,_charge_target)
	var duration:float=_charged_for
	cancel_charge()
	if duration<0.65 or foe.is_empty() or not _racial_target(foe) or not _within_range(_point(_player),_point(foe),_player.range) or _player.stamina<20:return false
	_player.stamina-=20
	state.cooldowns.chargeReady=5.0
	state.cooldowns.attack=maxf(float(state.cooldowns.attack),float(_player.attackDelay))
	_face(_player,_point(foe))
	_strike_effect(foe,"ability")
	_effect("skill",foe,"Golpe carregado")
	_element_hit(foe,roundi(_player.attack*lerpf(1.45,2.2,duration/1.5)),"skill",Classes.attack_element(_player),true)
	_practice_weapon_hit(_weapon_branch())
	if foe.alive:
		foe.injuryTime=8.0
		_effect("skill",foe,"Ferimento crítico")
		if not Biomes.challenge(foe):_stun_enemy(foe,0.6)
	return true

func activate_form()->bool:
	if state.is_empty() or state.notice!=null or not Evolution.awakened(_player) or float(state.cooldowns.get("formReady",0))>0 or _player.mana<30:return false
	_player.mana-=30
	state.cooldowns.form=18.0
	state.cooldowns.formReady=65.0
	_player.formLock=65.0
	_effect("level",_player,Evolution.form(_player).name)
	return true
