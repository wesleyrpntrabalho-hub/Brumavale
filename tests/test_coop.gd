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
		model.state.player.x = 14
		model.state.player.y = 14
		while model.state.player.level<6: model._award_xp(model.state.player.nextXp-model.state.player.xp)
		model.state.player.gold=150
		if not model.ally_command("brann","recruit"):
			push_error("Host ally recruitment failed")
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
		if elapsed > 7.0:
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
					dodge_origin=pos
					network.send("dodge",Vector2i.LEFT)
					dodge_sent=true
				elif pos!=dodge_origin and float(network.snapshot.cooldowns.get("dodge",0))>0 and float(network.snapshot.player.stamina)<90:
					print("COOP OK: ",initial," → ",dodge_origin," → ",pos," · dodge validated")
					network.stop()
					quit()
		if elapsed > 6.0:
			push_error("Coop movement not received: "+network.status)
			network.stop()
			quit(1)
