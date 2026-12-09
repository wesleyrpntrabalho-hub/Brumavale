extends SceneTree
const C=preload("res://game/content.gd")
const M=preload("res://game/model.gd")
const G=preload("res://game/equipment_identity.gd")
const V=preload("res://game/visuals.gd")
const AI=preload("res://game/enemy_ai.gd")
const Creature=preload("res://game/creature_identity.gd")
const Audio=preload("res://game/audio.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func foe(id:String,species:String,pos:Vector2i,rank:String="pawn")->Dictionary:
	var e:Dictionary={"id":id,"type":species,"x":pos.x,"y":pos.y,"homeX":pos.x,"homeY":pos.y,"rank":rank,"hp":100000,"maxHp":100000,"alive":true,"moveWait":0.0,"attackWait":0.0,"stun":0.0,"slow":0.0,"respawn":0.0,"facing":"down","afflictions":{}}
	if rank!="pawn":e.optional_encounter=true
	AI.reset(e)
	return e
func equip(m,id:String)->void:
	m._add_item(id,1)
	var item:Dictionary=C.ITEMS[id]
	m.state.player.mastery[item.get("branch","sword")]=maxi(50,int(item.get("mastery",0)))
	check(m.use_item(id),"equip "+id)
func aim(m,enemy:Dictionary)->void:
	m.state.cooldowns.attack=0.0
	m._basic_attack(enemy)
func _run()->void:
	seed(1600)
	var icon_hashes:Dictionary={}
	var art:=V.EQUIPMENT.get_image()
	var relics:=V.RELICS.get_image()
	var weapons:=0
	var traits:Dictionary={}
	for id in C.ITEMS:
		var item:Dictionary=C.ITEMS[id]
		if item.kind!="equipment":continue
		var tex:AtlasTexture=V.item_texture(id,item)
		check(tex.atlas in [V.EQUIPMENT,V.RELICS,V.WAND_ICONS],"individual item "+id)
		var source:Image=art if tex.atlas==V.EQUIPMENT else (relics if tex.atlas==V.RELICS else V.WAND_ICONS.get_image())
		var digest:=source.get_region(Rect2i(tex.region)).get_data().hex_encode().sha256_text()
		check(not icon_hashes.has(digest),"unique icon "+id)
		icon_hashes[digest]=true
		if item.slot!="weapon":continue
		weapons+=1
		var profile:=G.profile(id,item)
		if item.get("weapon_form","")=="wand":
			check(profile.delay>=.76 and profile.delay<=.9 and profile.reach==-1,"bounded wand handling "+id)
		else:check(profile.delay>=.9 and profile.delay<=1.2 and profile.reach in [0,1],"bounded handling "+id)
		if item.get("rarity","") in ["Lendário","Mítico"]:
			check(G.TRAITS.has(profile.trait),"legendary mechanics "+id)
			traits[profile.trait]=true
	check(icon_hashes.size()==206 and V.GearAtlas.INDEX.size()==194 and V.WAND_INDEX.size()==3,"206 unique gear icons")
	check(weapons==123 and traits.size()>=12,"weapon variety")
	var biome_traits:Dictionary={}
	for family in C.BIOMES.FAMILIES:
		var id:String="spoils_"+family+"_legend"
		biome_traits[G.profile(id,C.ITEMS[id]).trait]=true
	check(biome_traits.size()==9,"nine different regional signatures")
	var m:=M.new()
	m.start({"name":"Identidade","classId":"guardian"})
	var p:Dictionary=m.state.player
	p.level=80
	p.nextXp=m._level_threshold(p.level)
	m._destination("cave",C.MAPS.cave.start)
	var arena:Dictionary=C.MAPS.cave.duplicate(true)
	arena.width=20;arena.height=20;arena.npcs=[];arena.exits=[];arena.tiles=[]
	for y in 20:
		arena.tiles.append("#".repeat(20) if y in [0,19] else "#"+".".repeat(18)+"#")
	m._terrain=arena
	p.x=10;p.y=10
	var target:=foe("target","rat",Vector2i(11,10))
	var second:=foe("second","rat",Vector2i(11,11))
	var neutral:=foe("neutral","rat",Vector2i(12,10),"general")
	m.state.enemies=[target,neutral,second]
	equip(m,"spoils_caverns_legend")
	p.mana=0
	aim(m,target)
	check(p.mana>0 and target.slow>=2.6 and m.state.cooldowns.weaponTrait>0,"crystal proc through basic attack")
	var mana:int=p.mana
	var cooldown:float=m.state.cooldowns.weaponTrait
	aim(m,target)
	check(p.mana==mana and m.state.cooldowns.weaponTrait==cooldown,"signature cooldown")
	equip(m,"spoils_forest_legend")
	check(m.state.cooldowns.weaponTrait==cooldown,"switch does not bypass cooldown")
	m.state.cooldowns.weaponTrait=0.0
	aim(m,target)
	check(second.hp<second.maxHp and neutral.hp==neutral.maxHp,"cleave excludes neutral")
	equip(m,"spoils_coast_legend")
	second.x=11;second.y=12
	second.hp=second.maxHp
	m.state.cooldowns.weaponTrait=0.0
	aim(m,target)
	check(second.hp<second.maxHp and neutral.hp==neutral.maxHp,"ricochet reaches two tiles")
	equip(m,"frontier_spear")
	check(p.range==3,"distinct spear reach")
	target.x=13;target.y=10
	var hp:int=target.hp
	m.state.cooldowns.weaponTrait=0.0
	aim(m,target)
	check(target.hp<hp and m.state.cooldowns.weaponTrait>0,"spear actual distant hit")
	target.x=11
	equip(m,"spoils_ruins_legend")
	m.state.cooldowns.weaponTrait=0.0
	aim(m,target)
	check(m.state.cooldowns.guard>=1.2,"actual protection")
	equip(m,"spoils_desert_legend")
	m.state.cooldowns.weaponTrait=0.0
	aim(m,target)
	check(target.stun>0.0,"actual lightning interruption")
	equip(m,"spoils_ice_legend")
	m.state.cooldowns.weaponTrait=0.0
	aim(m,target)
	check(target.slow>=5.6 and target.afflictions.chill.left>=5.6,"frost lasts longer than the ordinary ice element")
	equip(m,"spoils_volcano_legend")
	m.state.cooldowns.weaponTrait=0.0
	aim(m,target)
	check(target.afflictions.has("burn") and target.afflictions.burn.left>=4.0,"burn lasts longer than the ordinary fire element")
	equip(m,"spoils_void_legend")
	m.state.cooldowns.weaponTrait=0.0
	aim(m,target)
	check(target.get("injuryTime",0)>0,"actual weakening")
	# A real enemy chooses its individual warning. Moving out of the locked
	# quadricles before impact avoids damage, without any new HUD action.
	for species in ["wolf","wild_boar","venom_toad"]:
		p.x=10;p.y=10;p.hp=p.maxHp
		var e:=foe(species,species,Vector2i(8,10))
		m.state.enemies=[e]
		e.aiTacticWait=0.0
		m._update_enemy(e,.1)
		check(e.get("warningKind","")==AI.tactic(species).kind,"actual species attack "+species)
		if e.get("warning",0)>0:
			p.x=15;p.y=15
			m._resolve_enemy_warning(e,C.ENEMY_TYPES[species],Vector2i(15,15))
			check(p.hp==p.maxHp,"position avoids warning "+species)
	for id in AI.SPECIES_TACTICS:
		check(C.ENEMY_TYPES.has(id) and AI.MOVES.has(AI.tactic(id).kind),"valid species tactic "+id)
	for id in AI.BOSS_FAMILIES:
		check(C.ENEMY_TYPES.has(id) and AI.boss_pattern(id,"boss",1)!=AI.boss_pattern(id,"boss",3),"boss phases "+id)
	check(Creature.motion("mine_bat")=="flight" and Creature.motion("cave_centipede")=="crawl" and Creature.magnify("frost_drake")>Creature.magnify("rat"),"distinct movement and silhouette sizes")
	m._destination("village",C.MAPS.village.start)
	var save:=m.save()
	var restored:=M.new()
	check(save.version==14 and restored.restore(save),"save v14 compatibility")
	check(restored.state.player.equipment.weapon=="spoils_void_legend" and restored.state.player.attackDelay==p.attackDelay,"identity reconstructed from save")
	var audio:=Audio.new()
	check(audio._region_music("combat:ice").data!=audio._region_music("explore:ice").data,"battle music differs")
	check(audio._region_music("explore:ice").data!=audio._region_music("explore:forest").data,"distinct regional music")
	check(audio._weather_sound("clear","forest").data!=audio._weather_sound("clear","caverns").data,"distinct ambient sound")
	for region in C.BIOMES.FAMILIES:
		audio._region_music("combat:"+region)
		audio._weather_sound("clear",region)
	check(audio._tracks.size()<=4 and audio._ambiences.size()<=4,"bounded audio cache")
	audio.free()
	print("IDENTITY UPGRADE: ",icon_hashes.size()," icons, ",weapons," weapons, ",traits.size()," signature mechanics; ",failures," failures")
	quit(0 if failures==0 else 1)
