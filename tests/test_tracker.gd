extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const T=preload("res://game/quest_tracker.gd")
const L=preload("res://game/living_world.gd")
const Main=preload("res://game/main.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func walk_until_idle(m)->void:
	for i in range(2400):
		if m._action.is_empty() or m.state.notice!=null: break
		m.tick(.12)

func reveal(m,map_id:String,point:Vector2i)->void:
	if not m.state.player.discovered.has(map_id): m.state.player.discovered[map_id]={}
	m.state.player.discovered[map_id]["%d,%d" % [floori(point.x/6.0),floori(point.y/6.0)]]=true

func _run()->void:
	var m:=M.new()
	m.start({"name":"Rastreador","classId":"guardian"})
	m.set_auto_loot(false)
	var p:Dictionary=m.state.player
	var initial:Dictionary=m.save()
	check(p.trackedQuest=="","tracking is opt-in")
	var entries:=T.catalog(m.state)
	var local_count:=0
	for city in C.MAPS.values():local_count+=city.get("city_quests",[]).size()
	check(entries.size()==1+C.QUESTS.size()+L.QUESTS.size()+C.MAPS.size()+local_count,"catalog spans campaign and local quests")
	var ids:Dictionary={}
	for e in entries:
		check(not ids.has(e.id) and T.valid_id(e.id),"stable unique quest IDs")
		ids[e.id]=true
		check(T.STATUS.has(e.status),"valid quest status")
	check(T.entry(m.state,"survey:root_vault").map=="" and T.entry(m.state,"survey:root_vault").point==T.NONE,"hidden depth survey does not disclose location")
	check(not m.track_quest("missing") and not m.track_quest("expedition:forest") and not m.track_quest("survey:cave"),"invalid and locked quests rejected")
	var elder:Dictionary=m._find_id(C.MAPS.village.npcs,"elder")
	check(m.track_quest("campaign"),"campaign selectable")
	check(T.current(m.state).point==T.point(elder),"find real elder")
	var gold:int=p.gold
	check(m.follow_tracked_quest(),"walk to elder")
	walk_until_idle(m)
	check(m.state.mapId=="village" and m.state.notice==null and m._distance(T.point(p),T.point(elder))<=1 and p.gold==gold and m.state.quest.stage=="available","walking stops near NPC without accepting quest")
	check(m.talk("elder") and m.state.notice!=null,"manual interaction still required")
	m.dismiss_notice()
	var e:=T.current(m.state)
	check(e.map=="cave" and e.status=="active","hunt retargets cave")
	var plan:=T.plan(m.state,e)
	check(not plan.steps.is_empty() and plan.next.to=="cave" and plan.next.kind=="gate","route uses actual gate")
	check(m.follow_tracked_quest(),"walk to cave")
	walk_until_idle(m)
	check(m.state.mapId=="cave" and p.trackedQuest=="campaign" and m.state.targetId==null,"real travel through gate preserves tracking")
	# Complete the campaign using the original model rules; tracker observes,
	# never modifies, the objective and loot stages.
	for i in range(3):
		var enemy:Dictionary=m.state.enemies[i]
		m._damage_enemy(enemy,enemy.hp,"damage")
	check(T.current(m.state).map=="village","kills redirect to elder")
	m._destination("village",C.MAPS.village.start)
	m.talk("elder")
	walk_until_idle(m)
	m.dismiss_notice()
	check(T.current(m.state).map=="cave" and m.state.quest.stage=="warden","warden stage updates target")
	m._destination("cave",C.MAPS.cave.start)
	var warden:Dictionary=m.state.enemies.filter(func(x):return x.type=="warden")[0]
	reveal(m,"cave",T.point(warden))
	check(T.current(m.state).kind=="hunt","known guardian marked")
	m._damage_enemy(warden,warden.hp,"damage")
	check(T.current(m.state).kind=="loot","dead guardian retargets known loot")
	m._pickup(m.state.loot.back())
	check(T.current(m.state).map=="village","relic redirects home")
	m._destination("village",C.MAPS.village.start)
	m.talk("elder")
	walk_until_idle(m)
	m.dismiss_notice()
	check(T.current(m.state).status=="complete" and T.plan(m.state,T.current(m.state)).next.is_empty(),"complete quest no longer navigable")
	check(not m.track_quest("campaign"),"completed quest cannot be newly selected")
	# Existing side quest branches and survey flags remain the authority.
	p.sideQuests.story_village={"branch":"aid","stage":"active","kills":0}
	p.inventory.erase("herb")
	check(m.track_quest("story:story_village") and T.current(m.state).map=="","deliver missing material has no fake location")
	m._add_item("herb",3)
	check(T.current(m.state).map=="village" and T.current(m.state).kind=="npc","delivery ready redirects to giver")
	p.sideQuests.story_village={"branch":"action","stage":"active","kills":2}
	check(T.current(m.state).map=="cave" and T.current(m.state).hint.contains("2/4"),"hunt branch tracks actual count")
	p.sideQuests.story_village.kills=4
	check(T.current(m.state).map=="village","story hunt returns when done")
	check(m.track_quest("survey:village"),"discovered region survey trackable")
	var zone:Dictionary=C.MAPS.village.zones[0]
	var marker:Dictionary=m._find_id(C.MAPS.village.features,zone.marker)
	p.discovered.village.erase("%d,%d" % [floori(marker.x/6.0),floori(marker.y/6.0)])
	check(T.current(m.state).point==T.NONE,"unseen marker remains hidden")
	reveal(m,"village",T.point(marker))
	check(T.current(m.state).point==T.point(marker),"known marker precisely tracked")
	p.exploration.flags[zone.marker]=true
	check(T.current(m.state).hint.contains("1/5"),"survey progresses without changing rules")
	# Route validates the original graph, never discloses undiscovered secret
	# links, never invents a shortcut, never bypasses tool requirements.
	for map_id in C.MAPS:
		if map_id=="home" or C.MAPS[map_id].has("root_region"): continue
		var r:=T.route("village",map_id,p)
		check(map_id=="village" or not r.is_empty(),"public route "+map_id)
		var previous:="village"
		for step in r:
			check(step.from==previous and step.block=="","contiguous legal edge "+map_id)
			previous=step.to
		check(previous==map_id,"route ends at requested region "+map_id)
	var secret:Dictionary=m._find_id(C.MAPS.forest.features,"buried_roots")
	reveal(m,"forest",T.point(secret))
	check(T._edges("forest",p,true).all(func(x):return x.to!="root_vault"),"secret not shown before opening")
	p.exploration.flags[secret.id]=true
	p.inventory.erase("shovel")
	check(T._edges("forest",p,false).all(func(x):return x.to!="root_vault"),"tool locked route unavailable")
	var blocked:Array=T._edges("forest",p,true).filter(func(x):return x.to=="root_vault")
	check(blocked.size()==1 and blocked[0].block.contains(C.ITEMS.shovel.name),"tool requirement explained")
	m._add_item("shovel",1)
	check(T._edges("forest",p,false).any(func(x):return x.to=="root_vault"),"known route available with tool")
	check(T.route("village","home",p).is_empty(),"unowned home not used as shortcut")
	check(not m.track_quest("travel:root_vault"),"undiscovered depth not selectable as free travel")
	check(m.track_quest("travel:forest") and T.current(m.state).map=="forest","free destination selectable")
	m._destination("forest",C.MAPS.forest.start)
	check(p.trackedQuest=="","arriving clears one-off travel")
	m._destination("village",C.MAPS.village.start)
	check(m.track_quest("survey:village"),"restore quest tracking after travel")
	var saved:Dictionary=m.save()
	var restored:=M.new()
	check(restored.restore(JSON.stringify(saved)) and restored.state.player.trackedQuest=="survey:village","tracking round trip")
	check(restored.state.player.level==p.level and restored.state.player.inventory.size()==p.inventory.size() and restored.state.quest.stage==m.state.quest.stage,"save progress preserved")
	for item in p.inventory:
		check(restored.state.player.inventory.get(item,0)==p.inventory[item],"inventory count preserved "+item)
	initial.player.erase("trackedQuest")
	check(restored.restore(initial) and restored.state.player.trackedQuest=="","original 1.12.0 save migrates")
	initial.player.trackedQuest={"invalid":true}
	check(restored.restore(initial) and restored.state.player.trackedQuest=="","malformed tracker normalized")
	# Full integration: Journal filter, pin, HUD, Atlas, walk button, and no
	# visual revision to the actual world or the character creator.
	var main:=Main.new()
	main.save_path="user://brumavale-tracker-test.json"
	DirAccess.remove_absolute(main.save_path)
	DirAccess.remove_absolute(main.save_path+".bak")
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main._start_game({"name":"Jornada","classId":"guardian"})
	var ui=main.ui
	ui.toggle_panel("journal")
	check(ui._active_panel=="journal","journal opens")
	for filter in ["active","available","complete","all"]:
		ui._set_journal_filter(filter)
		check(ui._journal_filter==filter and ui._panel_body.get_child_count()>0,"journal filter "+filter)
	main.handle_action("track_quest","campaign")
	check(main.model.state.player.trackedQuest=="campaign" and ui._objective_label.text.contains("◇"),"HUD follows pinned quest")
	ui.toggle_panel("map")
	check(ui._active_panel=="map","tracked atlas opens")
	var before_time:float=main.model.state.time
	main._process(.12)
	check(main.model.state.paused and main.model.state.time==before_time,"solo journey planning pauses play")
	# Simulate the logical safe area independently of the host display's
	# asynchronous root-window resizing and font metrics.
	ui.set_anchors_preset(Control.PRESET_TOP_LEFT)
	for dims in [Vector2(360,640),Vector2(640,360),Vector2(1152,720)]:
		ui.size=dims
		ui._layout()
		for frame in range(6): await process_frame
		print("TRACKER LAYOUT ",dims," ui=",ui.size," atlas=",ui._panel.get_rect()," min=",ui._panel.get_combined_minimum_size()," body=",ui._panel_body.get_combined_minimum_size()," scroll=",ui._panel_scroll.size)
		check(ui.size.is_equal_approx(dims),"simulated safe area "+str(dims))
		check(ui._panel.get_rect().end.x<=dims.x+1 and ui._panel.get_rect().end.y<=dims.y+1,"tracked atlas fits "+str(dims))
		check(ui._panel_body.size.x<=ui._panel_scroll.size.x+1 and ui._panel_scroll.size.y>100,"atlas scroll area fits "+str(dims))
	ui._follow_tracked()
	check(ui._active_panel=="" and not main.model._action.is_empty(),"explicit follow closes panel and walks")
	main.handle_action("track_quest","")
	check(main.model.state.player.trackedQuest=="","clear tracking")
	DirAccess.remove_absolute(main.save_path)
	DirAccess.remove_absolute(main.save_path+".bak")
	main.queue_free()
	print("TRACKER TESTS: ","OK" if failures==0 else str(failures)+" failures"," · ",entries.size()," historical missions")
	quit(0 if failures==0 else 1)
