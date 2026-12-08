extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const W=preload("res://game/world_view.gd")
const L=preload("res://boot/launcher.gd")
const Loot=preload("res://game/loot_rules.gd")
const S=preload("res://game/audio.gd")
var failures:=0

func check(ok:bool,what:String)->void:
	if not ok:
		failures+=1
		push_error(what)

func _initialize()->void:
	call_deferred("_run")

func _run()->void:
	seed(51201)
	var m:=M.new()
	m.start({"name":"Saque","classId":"guardian"})
	var p:Dictionary=m.state.player
	check(p.autoLoot,"new character auto loot enabled")
	m._destination("cave",C.MAPS.cave.start)
	check(m.begin_hunt(),"hunt report starts")
	var enemy:Dictionary=m.state.enemies.filter(func(e):return e.rank=="pawn" and e.type=="mushling")[0]
	var spec:Dictionary=C.ENEMY_TYPES[enemy.type]
	var ground_before:int=m.state.loot.size()
	var before_gold:int=p.gold
	var before_item:int=p.inventory.get(spec.drop,0)
	m._damage_enemy(enemy,enemy.hp,"damage")
	check(m.state.loot.size()==ground_before,"normal monster leaves no uncollected reward")
	check(p.inventory.get(spec.drop,0)==before_item+1 and p.gold==before_gold+spec.gold,"items and gold directly credited")
	check(p.huntReport.kills==1 and p.huntReport.gold==spec.gold and p.huntReport.items.get(spec.drop,0)>=1 and p.huntReport.xp>0,"hunt accounts for automatic loot")
	var after_gold:int=p.gold
	m._damage_enemy(enemy,9999,"damage")
	check(p.gold==after_gold,"dead enemy cannot double credit")
	var warden:Dictionary=m.state.enemies[C.MAPS.cave.base_enemy_count-1]
	m._damage_enemy(warden,warden.hp,"skill")
	check(p.inventory.get("relic",0)==1 and m.state.quest.bossDefeated and m.state.loot.size()==ground_before,"campaign trophy delivered automatically")
	m._destination("root_lake",C.MAPS.root_lake.start)
	var elite:Dictionary=m._find_id(m.state.enemies,"biome-root_lake-elite")
	check(not elite.is_empty(),"elite encounter available")
	if not elite.is_empty():
		m._damage_enemy(elite,elite.hp,"skill")
		check(p.inventory.get(elite.trophy,0)==1 and p.lootDiscoveries.has(Loot.id_for("caverns","elite")) and m.state.loot.is_empty(),"elite trophy and artifact auto delivered")
		check(p.quality.values().has(3),"automatic collection preserves elite item quality")
		check(not p.affixes.is_empty(),"automatic collection preserves enchantments")
	# Opt-out and legacy drops preserve the original collection flow.
	m.set_auto_loot(false)
	m._destination("forest",C.MAPS.forest.start)
	enemy=m.state.enemies[0]
	before_gold=p.gold
	m._damage_enemy(enemy,enemy.hp,"damage")
	check(m.state.loot.size()==1 and p.gold==before_gold,"manual preference still works")
	var drop:Dictionary=m.state.loot[0]
	check(m.restore(JSON.stringify(m.save())) and not m.state.player.autoLoot and m.state.loot.size()==1,"manual preference and outstanding loot persist")
	p=m.state.player
	m._pickup(m.state.loot[0])
	check(p.gold==before_gold+int(drop.gold) and m.state.loot.is_empty(),"manual corpse still collectable")
	var legacy:Dictionary=m.save()
	legacy.player.erase("autoLoot")
	check(m.restore(JSON.stringify(legacy)) and m.state.player.autoLoot,"older saved characters get auto loot")
	# Startup safety without touching a real player's data (CI uses isolated XDG_DATA_HOME).
	var boot:=L.new()
	var pack_rev:int=L.BASE_REVISION+7
	boot._write_revision(L.BOOT_PENDING,pack_rev)
	check(boot._recover_interrupted_boot(),"interrupted startup detected")
	check(boot._blocked_revision==pack_rev and boot._read_revision(L.BLOCKED_PACK)==pack_rev,"failed update quarantined")
	boot._write_revision(L.BOOT_PENDING,L.BASE_REVISION)
	check(boot._recover_interrupted_boot(),"bundled interrupted startup detected")
	DirAccess.remove_absolute(L.BOOT_PENDING)
	DirAccess.remove_absolute(L.BLOCKED_PACK)
	check(not boot._recover_interrupted_boot(),"healthy startup not trapped in recovery")
	boot._enable_safe_mode()
	boot.free()
	# Safe mode is deliberately lighter while preserving the scene and torch.
	var world:=W.new()
	root.add_child(world)
	await process_frame
	check(world._safe_rendering and world._relief.is_empty() and world._motes==null,"safe GPU profile avoids normal textures and GPU particles")
	m._destination("cave",C.MAPS.cave.start)
	m._add_item("torch",1)
	m.toggle_torch()
	world.update_world(m,0.12)
	await process_frame
	check(world._hero_light.enabled and not world._hero_light.shadow_enabled and world._occluders.is_empty(),"safe mode preserves torch without GPU shadows")
	check(world._chunk_nodes.size()>0,"safe mode renders playable terrain")
	var sound:=S.new()
	root.add_child(sound)
	sound.muted=false
	sound.tick(m.state)
	check(sound._safe_audio and sound._music.stream is AudioStreamOggVorbis and sound._ambiences.is_empty(),"safe startup uses bundled audio")
	sound.queue_free()
	world.queue_free()
	await process_frame
	ProjectSettings.set_setting("brumavale/safe_mode",false)
	print("HOTFIX TESTS: ","OK" if failures==0 else "%d failures"%failures)
	quit(failures)
