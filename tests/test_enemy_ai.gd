extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const AI=preload("res://game/enemy_ai.gd")
const B=preload("res://game/biomes.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")

func foe(id:String,type:String,point:Vector2i,rank:String="pawn")->Dictionary:
	var e:Dictionary={"id":id,"type":type,"x":point.x,"y":point.y,"homeX":point.x,"homeY":point.y,"rank":rank,"hp":400,"maxHp":400,"alive":true,"moveWait":0.0,"attackWait":0.0,"stun":0.0,"slow":0.0,"respawn":0.0,"facing":"down","afflictions":{}}
	if rank!="pawn": e.optional_encounter=true
	AI.reset(e)
	return e

func player(m,point:Vector2i)->void:
	m.state.player.x=point.x
	m.state.player.y=point.y

func arena(m,blocked:Array=[])->void:
	m._destination("cave",C.MAPS.cave.start)
	var map:Dictionary=C.MAPS.cave.duplicate(true)
	map.width=20
	map.height=20
	map.npcs=[{"x":9,"y":10}]
	map.exits=[{"x":10,"y":9}]
	map.tiles=[]
	for y in range(20):
		var row:=""
		for x in range(20):
			row+="#" if Vector2i(x,y) in blocked or x==0 or y==0 or x==19 or y==19 else "."
		map.tiles.append(row)
	m._terrain=map
	m.state.enemies=[]
	player(m,Vector2i(10,10))
	m.state.player.hp=m.state.player.maxHp
	m.state.player.afflictions.clear()
	m.state.effects=[]
	m.state.cooldowns.evade=0.0
	m.state.cooldowns.guard=0.0

func advance(m,e:Dictionary,seconds:float)->void:
	for i in ceili(seconds/0.1):
		m._update_enemy(e,0.1)

func _run()->void:
	seed(1440)
	var m:=M.new()
	m.start({"name":"Tática","classId":"guardian"})
	var styles:Dictionary={}
	for id in C.ENEMY_TYPES:
		var code:=AI.style(id)
		check(AI.STYLE.has(code) and not AI.description(id).is_empty(),"profile "+id)
		styles[code]=int(styles.get(code,0))+1
	check(styles.size()==4,"four distinct tactics")
	print("SPECIES TACTICS ",styles)
	for kind in AI.MOVES:
		var shape:=AI.shape(kind,Vector2i(5,5),Vector2i(8,5),0 if kind=="heavy" else 2)
		var unique:Dictionary={}
		for tile in shape: unique[tile]=true
		check(shape.size()==unique.size() and Vector2i(8,5) in shape,"fixed unique aim "+kind)
	check(AI.shape("burst",Vector2i.ZERO,Vector2i(5,5),2).size()==13,"diamond")
	check(AI.shape("line",Vector2i.ZERO,Vector2i(5,5),2).size()==5,"line")
	check(AI.shape("sweep",Vector2i.ZERO,Vector2i(5,5),2).size()==15,"sweep")
	check(AI.shape("cross",Vector2i.ZERO,Vector2i(5,5),3).size()==13,"cross")
	# Pack alerts one same-family ally, never optional opponents, other
	# species, or enemies beyond their home radius.
	arena(m)
	var rat:=foe("r1","rat",Vector2i(10,8))
	var ally:=foe("r2","rat",Vector2i(12,8))
	var second:=foe("r3","rat",Vector2i(8,8))
	var neutral:=foe("g","rat",Vector2i(11,8),"general")
	var other:=foe("other","wolf",Vector2i(11,9))
	m.state.enemies=[rat,neutral,other,ally,second]
	rat.moveWait=100.0
	m._update_enemy(rat,.1)
	check(rat.aiAlert and ally.get("aiMemory",0)>0 and second.get("aiMemory",0)==0 and neutral.get("aiMemory",0)==0 and other.get("aiMemory",0)==0,"bounded selective pack alert")
	var previous:Dictionary=neutral.duplicate(true)
	m._update_enemy(neutral,.1)
	check(B.neutral(neutral) and neutral==previous,"neutral general never awakened by pack")
	m._alert_pack(ally,Vector2i(10,10))
	check(second.get("aiMemory",0)==0,"no invisible relay")
	# A hunter remembers a seen target but cannot look through a wall;
	# it can take a bounded detour around a short blocking tile.
	arena(m,[Vector2i(6,6)])
	var hunter:=foe("hunter","spider",Vector2i(5,6))
	m.state.enemies=[hunter]
	player(m,Vector2i(7,6))
	check(not m._line_of_sight(Vector2i(5,6),Vector2i(7,6)),"blocked vision")
	m._update_enemy(hunter,.1)
	check(B.point(hunter)==Vector2i(5,6),"no first detection through wall")
	AI.remember(hunter,Vector2i(7,6),3.0)
	hunter.moveWait=0
	m._update_enemy(hunter,.1)
	check(B.point(hunter)!=Vector2i(5,6) and B.point(hunter)!=Vector2i(6,6),"local detour")
	player(m,Vector2i(18,18))
	advance(m,hunter,8.0)
	check(hunter.aiMemory<=0 and m._distance(B.point(hunter),Vector2i(5,6))<=1,"memory expires and returns home")
	arena(m)
	var runner:=foe("runner","rat",Vector2i(3,3))
	runner.x=11
	m.state.enemies=[runner]
	player(m,Vector2i(13,3))
	m._update_enemy(runner,.1)
	check(runner.aiReturning and runner.x<11,"leash forces return despite visible hero")
	check(not m._enemy_cell_free(Vector2i(9,10),runner,Vector2i(10,10),10) and not m._enemy_cell_free(Vector2i(10,9),runner,Vector2i(10,10),10),"NPC and exit excluded")
	# Ranged repositioning is bounded by a recovery timer.
	arena(m)
	var ranged:=foe("ranged","archive_wisp",Vector2i(11,10))
	m.state.enemies=[ranged]
	ranged.attackWait=1.0
	m._update_enemy(ranged,.1)
	check(m._distance(B.point(ranged),B.point(m.state.player))>1 and ranged.aiRetreat>0,"ranged makes room")
	# A heavy pawn commits to one tile and can be stunned out of it.
	arena(m)
	var brute:=foe("brute","sentinel",Vector2i(11,10))
	m.state.enemies=[brute]
	m._update_enemy(brute,.1)
	check(brute.warningKind=="heavy" and brute.warningTiles.size()==1,"heavy warning")
	var hp:int=m.state.player.hp
	player(m,Vector2i(10,11))
	advance(m,brute,.9)
	check(m.state.player.hp==hp and brute.warning==0,"step off exact threatened tile")
	player(m,Vector2i(10,10))
	brute.attackWait=0
	m._update_enemy(brute,.1)
	brute.stun=1.0
	m._update_enemy(brute,.1)
	check(brute.warning==0 and brute.get("warningTiles",[]).is_empty(),"interruptible pawn")
	# Ranked attacks rotate; warning geometry is fixed and walls clip it.
	arena(m,[Vector2i(12,11)])
	for rank in ["general","commander","boss","elite"]:
		var e:=foe(rank,"sentinel",Vector2i(10,12),rank)
		e.hp=350
		m.state.enemies=[e]
		player(m,Vector2i(10,10))
		var sequence:Array=AI.sequence(rank)
		for kind in sequence:
			e.specialWait=0.0
			e.attackWait=0.0
			m._update_enemy(e,.1)
			check(e.get("warningKind","")==kind,"rank sequence "+rank+" "+kind)
			var frozen:Array=e.get("warningTiles",[]).duplicate(true)
			check(frozen.any(func(t):return B.point(t)==Vector2i(10,10)),"aim included")
			check(not frozen.any(func(t):return B.point(t)==Vector2i(12,11)),"solid wall excluded")
			player(m,Vector2i(7,7))
			hp=m.state.player.hp
			m._update_enemy(e,.1)
			check(e.warningTiles==frozen,"no re-aim during windup")
			advance(m,e,1.4)
			check(m.state.player.hp==hp and e.warning==0,"safe tile receives no damage")
			player(m,Vector2i(10,10))
		e.hp=200
		e.specialWait=99.0
		m._update_enemy(e,.1)
		check(e.enraged and e.warning>0,"half-health phase "+rank)
	# Actual hit, not just a geometry check; sidestep and evade remain valid.
	arena(m)
	var g:=foe("general-hit","rat",Vector2i(10,12),"general")
	g.hp=350
	g.specialWait=0.0
	m.state.enemies=[g]
	m._update_enemy(g,.1)
	hp=m.state.player.hp
	advance(m,g,1.4)
	check(m.state.player.hp<hp and g.warning==0 and m.state.effects.any(func(f):return f.kind=="enemy_impact"),"marked tile hit with matching effect")
	# Canonical world save: wounds, progress and route persist; old and new
	# telegraphs never persist across restart or region transition.
	m.start({"name":"Persistência","classId":"guardian"})
	m._destination("cave",C.MAPS.cave.start)
	var actual:Dictionary=m.state.enemies.filter(func(e):return e.rank=="general")[0]
	actual.hp-=10
	actual.warning=1.0
	actual.warningKind="burst"
	actual.warningTiles=[{"x":1,"y":1}]
	actual.aiMemory=2.0
	m.state.player.gold=93
	m.track_quest("campaign")
	var old:Dictionary=m.save()
	check(actual.warning==1.0 and old.worlds.cave.enemies.filter(func(e):return e.id==actual.id)[0].warning==0,"save cleans only copied transient state")
	var old_enemy:Dictionary=old.worlds.cave.enemies.filter(func(e):return e.id==actual.id)[0]
	old_enemy.warning=1.0
	old_enemy.warningX=1
	old_enemy.warningY=1
	var actual_hp:int=actual.hp
	check(m.restore(JSON.stringify(old)),"v14 save restore")
	actual=m.state.enemies.filter(func(e):return e.rank=="general")[0]
	check(actual.hp==actual_hp and actual.warning==0 and not actual.has("warningTiles") and m.state.player.gold==93 and m.state.player.trackedQuest=="campaign","persistent progress and no stale hit")
	actual.warning=1.0
	m._destination("village",C.MAPS.village.start)
	check(actual.warning==0,"transition cancels mark")
	print("ENEMY AI TESTS: ","OK" if failures==0 else str(failures)+" failures")
	quit(1 if failures else 0)
