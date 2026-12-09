extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const L=preload("res://game/loot_rules.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	for kind in C.ENEMY_TYPES:
		var spec:Dictionary=C.ENEMY_TYPES[kind]
		var reward:Dictionary={"items":{str(spec.get("drop","")):1},"gold":int(spec.get("gold",0))}
		L.ensure_nonempty(reward,C.ITEMS)
		check(reward.gold>0 or not reward.items.is_empty(),"nonempty catalog reward "+kind)
		for id in reward.items:check(C.ITEMS.has(id) and reward.items[id]>0,"valid reward "+kind)
	var empty:Dictionary={"items":{"invalid_test_item":1},"gold":0}
	L.ensure_nonempty(empty,C.ITEMS)
	check(empty.gold==1 and empty.items.is_empty(),"missing catalog fallback")
	var m:=M.new()
	m.start({"name":"Loot audit","classId":"guardian"})
	m._destination("cave",C.MAPS.cave.start)
	m.set_auto_loot(false)
	var original:Dictionary=m.state.enemies[0].duplicate(true)
	for kind in C.ENEMY_TYPES:
		var enemy:Dictionary=original.duplicate(true)
		enemy.id="loot-audit:"+kind
		enemy.type=kind
		enemy.rank="pawn"
		enemy.alive=true
		enemy.erase("elite")
		enemy.erase("rare")
		enemy.erase("trophy")
		m.state.loot.clear()
		m._defeat_enemy(enemy)
		check(not m.state.loot.is_empty(),"actual corpse "+kind)
		if not m.state.loot.is_empty():
			var drop:Dictionary=m.state.loot[-1]
			check(drop.gold>0 or not drop.items.is_empty(),"actual nonempty reward "+kind)
			for id in drop.items:check(C.ITEMS.has(id) and drop.items[id]>0,"actual valid item "+kind)
		m.dismiss_notice()
	for auto in [false,true]:
		m.set_auto_loot(auto)
		m.state.loot.clear()
		var enemy:Dictionary=original.duplicate(true)
		enemy.id="loot-audit:summon"
		enemy.aiSummoned=true
		enemy.alive=true
		var old:int=int(m.state.player.inventory.get("torch",0))
		m._defeat_enemy(enemy)
		m._defeat_enemy(enemy)
		if auto:check(int(m.state.player.inventory.get("torch",0))==old+1 and m.state.loot.is_empty(),"summon auto loot once")
		else:check(m.state.loot.size()==1 and m.state.loot[0].items.get("torch",0)==1,"summon corpse once")
	quit(1 if failures else 0)
