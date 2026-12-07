extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const AI=preload("res://game/enemy_ai.gd")
const B=preload("res://game/biomes.gd")
const T=preload("res://game/quest_tracker.gd")
const R=preload("res://game/combat_rules.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:call_deferred("_run")
func actor(id:String,kind:String,at:Vector2i,rank:String="pawn")->Dictionary:
	var e:Dictionary={"id":id,"type":kind,"rank":rank,"x":at.x,"y":at.y,"homeX":at.x,"homeY":at.y,"hp":400,"maxHp":400,"alive":true,"facing":"down","moveWait":0.0,"attackWait":0.0,"stun":0.0,"slow":0.0,"respawn":0.0,"afflictions":{}}
	AI.reset(e)
	return e
func place(m,at:Vector2i)->void:
	m.state.player.x=at.x;m.state.player.y=at.y
func arena(m,blocked:Array=[])->void:
	m.start({"name":"Instinto","race":"human","starterWeapon":"sword"})
	m._destination("cave",C.MAPS.cave.start)
	var map:Dictionary=C.MAPS.cave.duplicate(true)
	map.width=24;map.height=24;map.npcs=[];map.exits=[];map.features=[];map.resources=[];map.road_tiles={}
	map.tiles=[]
	for y in map.height:
		var row:=""
		for x in map.width:row+="#" if Vector2i(x,y) in blocked or x==0 or y==0 or x==23 or y==23 else "."
		map.tiles.append(row)
	m._terrain=map
	m.state.enemies=[];m.state.effects=[]
	place(m,Vector2i(10,10))
func advance(m,e:Dictionary,seconds:float)->void:
	for i in ceili(seconds/0.1):m._update_enemy(e,0.1)
func raised(m)->Array:return m.state.enemies.filter(func(e):return e.get("aiSummoned",false))
func _run()->void:
	seed(1350)
	var m:=M.new()
	for id in AI.ROLES:
		check(C.ENEMY_TYPES.has(id) and AI.description(id).contains(AI.ROLE_HINTS[AI.role(id)]),"role and bestiary "+id)
	# Orc group: real channel, bounded healing and selection exclusions.
	arena(m)
	var shaman:=actor("shaman","orc_shaman",Vector2i(12,10))
	var guard:=actor("guard","orc_warrior",Vector2i(12,12))
	var wounded:=actor("wounded","orc_archer",Vector2i(11,11))
	var other:=actor("other","goblin_scout",Vector2i(13,10))
	var neutral:=actor("neutral","orc_champion",Vector2i(13,11),"general")
	neutral.optional_encounter=true
	var controlled:=actor("controlled","orc_warrior",Vector2i(11,10))
	m.state.enemies=[shaman,guard,wounded,other,neutral,controlled]
	m.state.possessions[controlled.id]={"owner":"host","left":8.0}
	wounded.hp=150;guard.hp=200;other.hp=20;neutral.hp=10;controlled.hp=5
	for e in [shaman,guard,wounded,other,neutral,controlled]:AI.remember(e,Vector2i(10,10),5)
	check(m._orc_heal_target(shaman)==wounded,"heal weakest eligible orc, never foreign neutral or possessed")
	shaman.aiTacticWait=0.0
	m._update_enemy(shaman,0.1)
	check(shaman.get("aiCastKind","")=="mend" and shaman.aiCastTarget==wounded.id and wounded.hp==150,"telegraphed heal, no instant healing")
	advance(m,shaman,1.3)
	check(wounded.hp==190 and guard.hp==200 and shaman.aiTacticUses==1,"bounded 10 percent heal on intended target")
	shaman.aiTacticWait=0.0
	m._update_enemy(shaman,0.1)
	shaman.stun=1.0
	m._update_enemy(shaman,0.1)
	check(not shaman.has("aiCastKind") and wounded.hp==190 and shaman.aiTacticUses==1,"interruption prevents heal")
	shaman.stun=0.0;shaman.aiTacticWait=0.0;shaman.aiTacticUses=2
	m._update_enemy(shaman,0.1)
	check(not shaman.has("aiCastKind"),"no unlimited heals")
	# Vanguard occupies a tile between shaman and adventurer. The forced
	# candidate must be a legal tile and cannot cross a blocking wall.
	arena(m)
	shaman=actor("shaman","orc_shaman",Vector2i(12,10))
	guard=actor("guard","orc_warrior",Vector2i(12,12))
	AI.remember(shaman,Vector2i(10,10),5)
	m.state.enemies=[shaman,guard]
	var goal:Vector2i=m._formation_goal(guard,"vanguard",Vector2i(10,10),B.point(guard),7)
	check(goal==Vector2i(11,10) and guard.aiGuarding,"vanguard intercepts road to shaman")
	var before:=B.point(guard)
	m._update_enemy(guard,0.1)
	check(m._distance(B.point(guard),goal)<m._distance(before,goal),"vanguard actually moves toward protective slot")
	# Goblin scout seeks the side opposite its engaged partner.
	arena(m)
	var scout:=actor("scout","goblin_scout",Vector2i(12,10))
	var alchemist:=actor("alchemist","goblin_alchemist",Vector2i(10,11))
	AI.remember(alchemist,Vector2i(10,10),5)
	m.state.enemies=[scout,alchemist]
	goal=m._formation_goal(scout,"ambusher",Vector2i(10,10),B.point(scout),7)
	check(goal!=B.point(alchemist) and m._distance(goal,B.point(alchemist))>=2 and m._distance(goal,Vector2i(10,10))==1,"scout takes distinct flank")
	alchemist.aiTacticWait=0.0
	m._update_enemy(alchemist,0.1)
	check(alchemist.get("warningKind","")=="acid" and alchemist.warningTiles.size()>=4,"corrosive marked area")
	var frozen:Array=alchemist.warningTiles.duplicate(true)
	place(m,Vector2i(8,8))
	var hp:int=m.state.player.hp
	m._update_enemy(alchemist,0.1)
	check(alchemist.warningTiles==frozen,"acid never reaims")
	advance(m,alchemist,1.1)
	check(m.state.player.hp==hp and not m.state.player.afflictions.has("venom"),"acid sidestep avoids damage and poison")
	place(m,Vector2i(10,10))
	alchemist.aiTacticWait=0
	m._update_enemy(alchemist,0.1)
	advance(m,alchemist,1.3)
	check(m.state.player.hp<hp and m.state.player.afflictions.has("venom"),"acid contact causes poison")
	# Dragons announce a frozen corridor, clipped by walls. Moving away
	# avoids the impact; the boss phase changes its repertoire.
	arena(m,[Vector2i(11,11)])
	var drake:=actor("drake","dragon_drake",Vector2i(10,13))
	m.state.enemies=[drake]
	drake.aiTacticWait=0
	m._update_enemy(drake,0.1)
	check(drake.get("warningKind","")=="breath" and drake.warningTiles.size()>5 and not drake.warningTiles.any(func(t):return B.point(t)==Vector2i(11,11)),"breath wide readable and wall-clipped")
	var aimed:Array=drake.warningTiles.duplicate(true)
	place(m,Vector2i(5,10));hp=m.state.player.hp
	advance(m,drake,1.6)
	check(m.state.player.hp==hp and drake.warning==0 and m.state.effects.back().tiles==aimed,"breath uses same fixed impact cells")
	arena(m)
	var boss:=actor("boss","warden",Vector2i(10,12),"story")
	m.state.enemies=[boss]
	for stage in [1,2,3]:
		boss.hp=[350,200,100][stage-1]
		boss.specialWait=0
		boss.attackWait=0
		m._update_enemy(boss,0.1)
		check(boss.get("aiPhaseStage",1)==stage and boss.warningKind==AI.boss_pattern(boss.type,"story",stage)[0],"boss phase "+str(stage))
		AI.clear_warning(boss)
	check(AI.boss_pattern("night_dragon","story",1)!=AI.boss_pattern("night_dragon","story",3),"dragon final phase differs")
	# Predators gain pursuit memory and speed, never exceed the ordinary leash.
	arena(m)
	var wolf:=actor("wolf","wolf",Vector2i(10,13))
	m.state.enemies=[wolf]
	m._update_enemy(wolf,0.1)
	var normal_speed:float=wolf.moveWait
	wolf.x=10;wolf.y=13;wolf.moveWait=0
	m.state.player.hp=30
	m._update_enemy(wolf,0.1)
	check(wolf.aiHunt and wolf.aiMemory>AI.memory("wolf") and wolf.moveWait<normal_speed,"low-health hunt speeds pursuit")
	wolf.x=10;wolf.y=22;wolf.moveWait=0
	m._update_enemy(wolf,0.1)
	check(wolf.get("aiReturning",false) and not wolf.aiHunt and wolf.y<22,"predator honors leash")
	# Necromancy is actually spawned, attackable, limited, ephemeral and
	# excluded from quest, XP, loot, possession, and canonical save records.
	arena(m)
	var caster:=actor("necromancer","undead_necromancer",Vector2i(12,10))
	m.state.enemies=[caster]
	caster.aiTacticWait=0
	m._update_enemy(caster,0.1)
	check(caster.get("aiCastKind","")=="raise" and raised(m).is_empty(),"raise telegraphed")
	advance(m,caster,1.6)
	check(raised(m).size()==1,"real skeleton raised")
	if raised(m).size()==1:
		var skeleton:Dictionary=raised(m)[0]
		check(skeleton.maxHp==72 and skeleton.aiLife==12 and not m._can_raise_enemy(caster) and not m._can_possess(skeleton,"host"),"one minion, bounded HP and immunity to possession")
		# Actual contact hurts, but less than an ordinary regional skeleton.
		var adjacent:Vector2i=B.point(skeleton)+Vector2i.UP
		if adjacent==B.point(caster):adjacent=B.point(skeleton)+Vector2i.LEFT
		place(m,adjacent)
		var before_hp:int=m.state.player.hp
		skeleton.attackWait=0
		m._update_enemy(skeleton,0.1)
		var minion_damage:int=before_hp-m.state.player.hp
		m.state.player.hp=m.state.player.maxHp
		var ordinary:Dictionary=actor("normal","wandering_skeleton",B.point(skeleton))
		m._enemy_hit(ordinary,C.ENEMY_TYPES.wandering_skeleton.damage,false)
		var normal_damage:int=m.state.player.maxHp-m.state.player.hp
		check(minion_damage>0 and minion_damage<normal_damage,"minion creates weaker real damage")
		place(m,Vector2i(10,10))
		m.state.player.hp=m.state.player.maxHp
		var xp:int=m.state.player.xp
		var gold:int=m.state.player.gold
		var bestiary:Dictionary=m.state.player.bestiary.duplicate(true)
		var kills:int=m.state.quest.kills
		var loot:int=m.state.loot.size()
		m.state.quest.stage="hunt"
		m.state.player.discovered.cave={"1,1":true,"2,1":true,"1,2":true,"2,2":true}
		m.state.enemies=[skeleton,caster]
		caster.alive=false
		check(T.entry(m.state,"campaign").point==T.NONE,"summoned actors not quest targets")
		caster.alive=true
		m._damage_enemy(skeleton,skeleton.hp,"damage")
		m._prune_enemy_minions(0)
		check(raised(m).is_empty() and m.state.player.xp==xp and m.state.player.gold==gold and m.state.player.bestiary==bestiary and m.state.quest.kills==kills and m.state.loot.size()==loot,"no reward farming")
		check(m._raise_enemy(caster),"second bounded summon")
		m._prune_enemy_minions(12.1)
		check(raised(m).is_empty(),"summon expires")
		check(m._raise_enemy(caster),"replacement")
		caster.alive=false
		m._prune_enemy_minions(0)
		check(raised(m).is_empty(),"summon disappears with dead caster")
	caster.alive=true;caster.aiTacticUses=0;caster.aiTacticWait=0;caster.stun=0
	m._update_enemy(caster,0.1)
	caster.stun=1
	m._update_enemy(caster,0.1)
	check(not caster.has("aiCastKind") and raised(m).is_empty(),"raise interrupted")
	# Global limit protects performance and prevents runaway summoning chains.
	arena(m)
	var casters:Array=[]
	for i in 4:casters.append(actor("caster-"+str(i),"undead_necromancer",Vector2i(3+i*5,6)))
	m.state.enemies=casters.duplicate()
	for i in 3:check(m._raise_enemy(casters[i]),"raise under global cap "+str(i))
	check(raised(m).size()==3 and not m._raise_enemy(casters[3]),"global cap three")
	# Real region and canonical save round-trip.
	m.start({"name":"Salvamento","race":"human","starterWeapon":"bow"})
	var found:Dictionary={}
	for id in C.MAPS:
		var candidates:Array=m._worlds[id].enemies.filter(func(e):return AI.role(e.type)=="necromancer")
		if not candidates.is_empty():
			m._destination(id,C.MAPS[id].start);found=candidates[0];break
	check(not found.is_empty(),"real necromancer population")
	if not found.is_empty():
		check(m._raise_enemy(found),"real terrain spawn")
		m._start_enemy_cast(found,"raise",{},1.5)
		var snapshot:Dictionary=m.save()
		check(not snapshot.worlds[m.state.mapId].enemies.filter(func(e):return e.id==found.id)[0].has("aiCastKind"),"save clears cast without mutating live state")
		check(snapshot.worlds[m.state.mapId].enemies.size()==C.MAPS[m.state.mapId].enemies.size(),"canonical count preserved")
		check(m.restore(JSON.stringify(snapshot)) and raised(m).is_empty(),"save excludes transient summons")
		m._destination("village",C.MAPS.village.start)
		check(raised(m).is_empty(),"region transition clears summons")
	print("INSTINCT: ",AI.ROLES.size()," species with specialized roles; ",failures," failures")
	quit(1 if failures else 0)
