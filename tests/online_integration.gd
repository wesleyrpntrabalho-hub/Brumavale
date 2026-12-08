extends SceneTree
## Live Godot clients connect through the real Python relay. No fake transport.
const Model=preload("res://game/model.gd")
const Net=preload("res://game/network.gd")
const Evolution=preload("res://game/lineage_advancement.gd")
const C=preload("res://game/content.gd")
var clients:Array=[]
var models:Array=[]
var failures:=0
var url:String

func _initialize()->void:
	call_deferred("_run")

func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)

func _client(name:String)->Node:
	var m=Model.new()
	m.start({"name":name,"classId":"guardian"})
	var n=Net.new()
	root.add_child(n)
	clients.append(n)
	models.append(m)
	return n

func _wait(condition:Callable,seconds:float=5.0)->bool:
	var until:=Time.get_ticks_msec()+int(seconds*1000)
	while Time.get_ticks_msec()<until:
		for i in clients.size():clients[i].tick(models[i],.025)
		if condition.call():return true
		await create_timer(.025).timeout
	return false

func _run()->void:
	url=OS.get_environment("BRUMAVALE_RELAY_TEST")
	if url.is_empty():url="ws://127.0.0.1:18263/ws"
	var host=_client("Anfitrião")
	var first=_client("Estrela")
	var second=_client("Corvo")
	var third=_client("Cinza")
	var extra=_client("Excedente")
	var stranger=_client("Outra sala")
	var m=models[0]
	var solo=models[1].save()
	m.state.player.x=14;m.state.player.y=14
	m._add_item("torch",3)
	m._add_item("health",2)
	check(not Net.valid_relay("ws://publico.example/ws"),"reject insecure internet")
	check(Net.normalize_code(" abcd2-efgh3 ")=="ABCD2EFGH3","normalize invitation")
	check(host.host_online(m,url),"host creates live socket")
	check(await _wait(func():return host.info().ready and host.room_code.length()==10,35.0),"server generates private invitation")
	var code:String=host.room_code
	check(first.join_online(code,models[1].state.player.avatar,url),"first guest joins")
	check(second.join_online(code,models[2].state.player.avatar,url),"second guest joins")
	check(third.join_online(code,models[3].state.player.avatar,url),"third guest joins")
	check(await _wait(func():return not first.snapshot.is_empty() and not second.snapshot.is_empty() and not third.snapshot.is_empty() and first.snapshot.party.size()==3),"four simultaneous Godot players receive world")
	check(host._guests.size()==3 and host.info().count==4,"authoritative four-person roster")
	check(first.snapshot.player.avatar.name=="Estrela" and second.snapshot.player.avatar.name=="Corvo","independent appearances")
	check(first.snapshot.party[0].peer==1 and not first.snapshot.party[0].has("bank"),"other player snapshots contain appearance not private bank data")
	check(extra.join_online(code,models[4].state.player.avatar,url),"fifth guest connects to check capacity")
	check(await _wait(func():return extra.mode=="offline" and "cheia" in extra.status),"fifth guest refused")
	check(stranger.host_online(models[5],url),"second isolated room")
	check(await _wait(func():return stranger.info().ready and stranger.room_code!=code),"independent invitation")
	var before:=Vector2i(first.snapshot.player.x,first.snapshot.player.y)
	first.send("move",Vector2i.RIGHT)
	check(await _wait(func():return Vector2i(first.snapshot.player.x,first.snapshot.player.y)!=before),"movement travels guest → relay → host → snapshot")
	check(Vector2i(m.state.player.x,m.state.player.y)==Vector2i(14,14),"guest cannot move host")
	check(await _wait(func():return not second.snapshot.party.filter(func(g):return g.avatar.name=="Estrela" and Vector2i(g.x,g.y)!=before).is_empty()),"other guest sees movement")
	var dodge_origin:=Vector2i(first.snapshot.player.x,first.snapshot.player.y)
	first.send("dodge",Vector2i.LEFT)
	check(await _wait(func():return Vector2i(first.snapshot.player.x,first.snapshot.player.y).x<dodge_origin.x and first.snapshot.cooldowns.get("dodge",0)>0 and first.snapshot.player.stamina<90),"directional dodge crosses relay, host validates vigor and cooldown")
	check(Vector2i(m.state.player.x,m.state.player.y)==Vector2i(14,14),"dodge does not move host")
	var guest:Dictionary=host._guests[first._online_id]
	guest.hero.hp=2
	guest.hero.mana=guest.hero.maxMana
	var old_host_hp:int=m.state.player.hp
	check(await _wait(func():return first.snapshot.player.hp==2),"damage state synchronized")
	first.send("class_skill",Evolution.HEAL_ID)
	check(await _wait(func():return first.snapshot.player.hp>2),"universal heal works online")
	check(m.state.player.hp==old_host_hp,"guest heal never alters host")
	var host_health:int=m.state.player.inventory.get("health",0)
	guest.hero.hp=1
	check(await _wait(func():return first.snapshot.player.hp==1),"damage after heal synchronized")
	first.send("quick_potion",true)
	check(await _wait(func():return first.snapshot.player.hp>1 and first.snapshot.cooldowns.get("healthPotion",0)>0),"guest potion independent")
	check(m.state.player.inventory.get("health",0)==host_health,"host potions untouched")
	first.send("torch")
	check(await _wait(func():return first.snapshot.player.torchLit),"guest torch works")
	check(not m.state.player.torchLit,"host torch untouched")
	m._destination("cave",{"x":18,"y":12})
	check(await _wait(func():return first.snapshot.mapId=="cave" and second.snapshot.mapId=="cave" and third.snapshot.mapId=="cave"),"map transition replicated to all")
	check(first.snapshot.player.x==18 and first.snapshot.player.y==12,"visitor arrives with host")
	# Use an existing enemy at a walkable nearby coordinate to exercise real damage.
	var foe:Dictionary=m.state.enemies.filter(func(e):return e.alive and m._racial_target(e))[0]
	var found:=false
	for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
		var at:Vector2i=Vector2i(18,12)+d
		if m._walkable(at) and not m._occupied(at):
			foe.x=at.x;foe.y=at.y
			found=true
			break
	check(found,"combat fixture uses walkable cell")
	var hp:int=foe.hp
	first.send("attack")
	check(await _wait(func():return foe.hp<hp),"visitor combat changes authoritative enemy")
	check(await _wait(func():return first.snapshot.enemies.filter(func(e):return e.id==foe.id)[0].hp==foe.hp),"combat snapshot replicated")
	first.stop()
	check(await _wait(func():return host._guests.size()==2 and second.snapshot.party.size()==2),"disconnect cleans roster")
	check(models[1].save()==solo,"guest's saved campaign unchanged")
	check(first.join_online(code,models[1].state.player.avatar,url),"rejoin freed slot")
	check(await _wait(func():return host._guests.size()==3 and not first.snapshot.is_empty()),"rejoin receives fresh complete state")
	host.stop()
	check(await _wait(func():return first.mode=="offline" and second.mode=="offline" and third.mode=="offline",22.0),"host closure returns all guests offline (including proxy heartbeat timeout)")
	check(stranger.mode=="host" and stranger.info().ready,"closing one room does not affect other room")
	check(models[1].save()==solo and models[1].save().version==14,"solo save preserved")
	for n in clients:n.stop()
	print("ONLINE GAMEPLAY: 4 player rooms, movement, dodge, heal, supplies, combat, region change, rejoin, isolation and preserved saves · ", "OK" if failures==0 else "%d failures"%failures)
	quit(failures)
