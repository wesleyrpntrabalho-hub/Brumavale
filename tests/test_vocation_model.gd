extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const V=preload("res://game/vocation_rules.gd")
var failures:int=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var m:=M.new()
	m.start({"name":"Ari","race":"human","classId":"mystic"})
	m._destination("cave",C.MAPS.cave.start)
	m.dismiss_notice()
	var p:Dictionary=m.state.player
	var enemy:Dictionary={}
	for candidate in m.state.enemies:
		if m._racial_target(candidate):
			enemy=candidate
			break
	var point:=Vector2i(int(p.x),int(p.y))
	var placed:bool=false
	for d in M.DIRECTIONS:
		var q:Vector2i=point+d
		if m._walkable(q) and not m._occupied(q) and m._line_of_sight(point,q) and not enemy.is_empty():
			enemy.x=q.x
			enemy.y=q.y
			placed=true
			break
	check(placed,"valid combat fixture")
	if placed:
		m.state.targetId=enemy.id
		var spell:Dictionary=V.skills("human","mystic")[0]
		var mana:int=int(p.mana)
		var hp:int=int(enemy.hp)
		check(not m.cast_class_skill(V.skills("orc","mystic")[0].id),"wrong race rejected")
		check(not m.cast_class_skill(V.skills("human","guardian")[0].id),"wrong class rejected")
		check(not m.cast_class_skill(V.skills("human","mystic")[4].id),"locked spell rejected")
		check(int(p.mana)==mana and int(enemy.hp)==hp,"invalid spells have no side effects")
		check(m.cast_class_skill(spell.id),"valid starter spell")
		check(int(p.mana)==mana-int(spell.cost) and int(enemy.hp)<hp,"real damage and mana cost")
		check(not m.cast_class_skill(spell.id),"cooldown enforced")
	var orc:=M.new()
	orc.start({"name":"Orc","race":"orc","classId":"guardian","vocationMode":true})
	var human:=M.new()
	human.start({"name":"Human","race":"human","classId":"guardian","vocationMode":true})
	check(orc.state.player.maxHp>human.state.player.maxHp,"racial vitality")
	check(orc.state.player.maxMana<human.state.player.maxMana,"racial magical affinity")
	check(not orc._can_equip(C.ITEMS.bow),"class cannot equip bow")
	check(orc._can_equip(C.ITEMS.sword),"warrior sword allowed")
	check(not orc.cast_class_skill("lineage_orc_strike"),"legacy racial bypass blocked in vocation mode")
	var copy:=M.new()
	check(copy.restore(orc.save()),"new mode save roundtrip")
	check(copy.state.player.avatar.get("vocationMode",false),"mode preserved")
	check(copy.state.player.inventory==orc.state.player.inventory,"inventory preserved")
	var legacy:=M.new()
	legacy.start({"name":"Legacy","race":"orc","classId":"guardian"})
	check(not legacy.state.player.avatar.get("vocationMode",false),"legacy character remains unchanged")
	check(legacy._can_equip(C.ITEMS.bow),"legacy weapon rules retained")
	# Migration retains even a now-incompatible equipped legacy weapon.
	legacy.state.player.inventory["bow"]=1
	check(legacy.use_item("bow"),"legacy bow equipped")
	var old_inv:Dictionary=legacy.state.player.inventory.duplicate(true)
	var old_mastery:Dictionary=legacy.state.player.mastery.duplicate(true)
	var old_gold:int=legacy.state.player.gold
	var old_level:int=legacy.state.player.level
	legacy.state.cooldowns.combat=2.0
	check(not legacy.adopt_vocation(),"migration blocked during combat")
	legacy.state.cooldowns.combat=0.0
	check(legacy.adopt_vocation(),"safe migration")
	check(legacy.state.player.inventory==old_inv and legacy.state.player.mastery==old_mastery,"migration keeps items and mastery")
	check(legacy.state.player.gold==old_gold and legacy.state.player.level==old_level,"migration keeps progress")
	check(legacy.state.player.equipment.weapon=="sword","incompatible weapon replaced without deletion")
	check(not legacy.adopt_vocation(),"cannot multiply attributes repeatedly")
	var migrated:=M.new()
	check(migrated.restore(legacy.save()),"migrated save roundtrip")
	check(migrated.state.player.avatar.vocationMode and migrated.state.player.inventory==old_inv,"migration survives restore")
	var wand:=M.new()
	wand.start({"name":"Wand","race":"human","classId":"mystic","starterWeapon":"wand_starter","vocationMode":true})
	check(wand.state.player.equipment.weapon=="wand_starter","wand starter")
	var staff:=M.new()
	staff.start({"name":"Staff","race":"human","classId":"mystic","vocationMode":true})
	check(wand.state.player.range<staff.state.player.range and wand.state.player.attackDelay<staff.state.player.attackDelay,"distinct wand handling")
	check(not orc._can_equip(C.ITEMS.wand_starter),"warrior cannot equip wand")
	check(wand._can_equip(C.ITEMS.staff),"mage can still use staff")
	check(C.SHOP_ITEMS.has("wand_starter") and C.SHOP_ITEMS.has("wand_crystal"),"wands are purchasable")
	for race in V.CATALOG:
		for class_id in V.CLASSES:
			for spec in V.skills(race,class_id):
				check(M.VocationCombat.supports(spec),"executor registration "+str(spec.id))
	print("VOCATION MODEL: ",failures," failures")
	quit(1 if failures else 0)
