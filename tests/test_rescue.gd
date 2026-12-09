extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const R=preload("res://game/rescue_rules.gd")
const T=preload("res://game/quest_tracker.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var art:Texture2D=preload("res://assets/ui/rescue_vertical.jpg")
	check(art!=null and art.get_width()==480 and art.get_height()==854,"approved portrait artwork is imported")
	var m:=M.new()
	m.start({"name":"Resgate","classId":"guardian"})
	m._destination("cave",C.MAPS.cave.start)
	var before:Dictionary=m.state.player.inventory.duplicate(true)
	var death:=T.point(m.state.player)
	var expected:=R.rescue_city("cave",death,m.state.player)
	m._lose_fight()
	check(R.town(m.state.mapId) and m.state.mapId==expected,"rescue to nearby town")
	check(m.state.notice.kind=="rescue","rescue loading notice")
	check(m.state.player.inventory==before,"death does not change items")
	check(T.current(m.state).map=="cave" and T.current(m.state).point==death,"return marker")
	check(not T.plan(m.state,T.current(m.state)).next.is_empty(),"return route")
	var saved:=m.save()
	var restored:=M.new()
	check(restored.restore(saved),"restore rescue save")
	check(T.current(restored.state).point==death,"marker persisted")
	m.dismiss_notice()
	m._destination("cave",{"x":death.x,"y":death.y})
	check(T.entry(m.state,"rescue_return").status=="complete","arrival completes return")
	var regular:Dictionary={"rank":"pawn"}
	var spec:Dictionary={"respawn":15,"boss":false}
	check(R.respawn_seconds({"rank":"minion"},spec,{"min_level":1})==30.0,"minion 30 seconds")
	check(R.respawn_seconds(regular,spec,{"min_level":1})<R.respawn_seconds(regular,spec,{"min_level":50}),"level based timer")
	check(R.respawn_seconds({"rank":"boss"},spec,{"min_level":10})==180.0,"boss 180 seconds")
	check(R.respawn_seconds(regular,{"respawn":0},{"min_level":1})==0.0,"unique enemy does not respawn")
	print("RESCUE TEST: ",failures," failures")
	quit(1 if failures>0 else 0)
