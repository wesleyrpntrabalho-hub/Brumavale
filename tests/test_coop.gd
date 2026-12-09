extends SceneTree
const Model = preload("res://game/model.gd")
const Network = preload("res://game/network.gd")
var model = Model.new()
var network = Network.new()
var host_mode := false
var elapsed := 0.0
var sent := false
var initial := Vector2i.ZERO
var dodge_sent:=false
var dodge_origin:=Vector2i.ZERO
var move_confirmed_at:=-1.0

func _initialize() -> void:
	call_deferred("_start")
func _start() -> void:
	host_mode = "--host" in OS.get_cmdline_user_args()
	network.name = "Coop"
	root.add_child(network)
	model.start({"name":"Anfitrião" if host_mode else "Visitante","classId":"guardian"})
	if host_mode:
		if not network.host(model):
			quit(1)
			return

		while model.state.player.level<6: model._award_xp(model.state.player.nextXp-model.state.player.xp)
		model.state.player.gold=150
		if not model.ally_command("brann","recruit"):
			push_error("Host ally recruitment failed")
			quit(1)
			return
		# Select an unobstructed corridor after recruitment; map revisions may move NPCs.
		var found:=false
		for y in range(2, 24):
			for x in range(3, 32):
				var p:=Vector2i(x,y)
				var clear:=true
				for dx in range(-2,2):
					var tile:=p+Vector2i(dx,0)
					if not model._walkable(tile) or model._occupied(tile) or model._terrain.exits.any(func(e):return model._point(e)==tile):clear=false
				if clear:
					model.state.player.x=x
					model.state.player.y=y
					found=true
					break
			if found:break
		if not found:
			push_error("No clear coop test corridor")
			quit(1)
			return
	else:
		if not network.join("127.0.0.1",model.state.player.avatar):
			quit(1)
			return
	process_frame.connect(_step)
func _step() -> void:
	var dt := root.get_process_delta_time()
	elapsed += dt
	network.tick(model,dt)
	if host_mode:
		if elapsed > 25.0:
			print("HOST OK")
			network.stop()
			quit()
	else:
		if not network.snapshot.is_empty():
			var pos := Vector2i(network.snapshot.player.x,network.snapshot.player.y)
			if not sent:
				initial = pos
				network.send("move",Vector2i.RIGHT)
				sent = true
			elif (pos != initial or dodge_sent) and network.snapshot.party.size() == 1 and network.snapshot.get("ally",{}).get("id","")=="brann":
				if not dodge_sent:
					if move_confirmed_at<0:move_confirmed_at=elapsed
					if elapsed-move_confirmed_at<0.35:return
					dodge_origin=pos
					network.send("dodge",Vector2i.LEFT)
					dodge_sent=true
				elif pos!=dodge_origin and float(network.snapshot.cooldowns.get("dodge",0))>0 and float(network.snapshot.player.stamina)<90:
					print("COOP OK: ",initial," → ",dodge_origin," → ",pos," · dodge validated")
					network.stop()
					quit()
		if elapsed > 20.0:
			push_error("Coop movement not received: "+network.status)
			network.stop()
			quit(1)
