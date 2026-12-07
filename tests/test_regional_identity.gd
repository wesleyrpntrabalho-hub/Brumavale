extends SceneTree
const C=preload("res://game/content.gd")
const M=preload("res://game/model.gd")
const W=preload("res://game/world_view.gd")
const L=preload("res://game/living_rules.gd")
const A=preload("res://game/ancestry_rules.gd")
const T=preload("res://game/trade_rules.gd")
const Main=preload("res://game/main.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:call_deferred("_run")
func hash_sprite(world,avatar:Dictionary)->String:
	return world.avatar_texture(avatar).get_image().get_data().hex_encode().sha256_text()
func _run()->void:
	var world:=W.new()
	root.add_child(world)
	var m:=M.new()
	m.terrain_override=world.is_walkable
	var portraits:Dictionary={}
	var stocks:Dictionary={}
	var outfits:Dictionary={}
	var bodies:Dictionary={}
	var resource_count:=0
	var collected_count:=0
	var npc_count:=0
	for race in C.HOMELANDS.BIRTHPLACES:
		var id:String=C.HOMELANDS.city_for(race)
		var city:Dictionary=C.MAPS[id]
		var culture:Dictionary=C.REGIONAL.CULTURES[id]
		var names:Dictionary={}
		var dominant:=0
		for npc in city.npcs:
			npc_count+=1
			check(npc.has("appearance") and npc.has("bio"),"named visual "+npc.id)
			check(not names.has(npc.name),"unique name per city "+npc.name)
			names[npc.name]=true
			var h:=hash_sprite(world,npc.appearance)
			check(not portraits.has(h),"actual distinct NPC raster "+npc.id+" and "+str(portraits.get(h,"")))
			portraits[h]=npc.id
			outfits[npc.appearance.outfit]=true
			if npc.race==race:dominant+=1
		check(float(dominant)/city.npcs.size()>=.70,"dominant local ancestry "+id)
		var stock:Array=L.shop_items(culture.merchant,C.SHOP_ITEMS)
		check(not stocks.has(str(stock)),"distinct stock "+id)
		stocks[str(stock)]=true
		check(culture.gear[0] in stock and culture.gear[1] in stock and culture.material not in stock,"exclusive local goods "+id)
		for item_id in stock:check(C.ITEMS.has(item_id) and C.ITEMS[item_id].get("buy",0)>0,"valid stock "+item_id)
		for other in C.REGIONAL.CULTURES:
			if other==id:continue
			for item_id in C.REGIONAL.CULTURES[other].gear:check(not item_id in stock,"not a foreign gear shop")
		# Each cosmetic body type is visually distinct and changes no attributes.
		var shape_hashes:Dictionary={}
		for body in 3:
			var avatar:Dictionary={"race":race,"classId":"guardian","name":"Viajante","skin":A.look(race)[1][0],"bodyType":str(body)}
			m.start(avatar)
			var p:Dictionary=m.state.player
			var stats:Dictionary={"hp":p.maxHp,"mana":p.maxMana,"def":p.defense,"atk":p.attack}
			if body==0:bodies[race]=stats
			check(bodies[race]==stats,"cosmetic only "+race)
			shape_hashes[hash_sprite(world,p.avatar)]=true
		check(shape_hashes.size()==3,"unique body types "+race)
		var p:Dictionary=m.state.player
		p.gold=5000
		p.professions.smithing.level=10
		var merchant:Dictionary=m._find_id(city.npcs,culture.merchant)
		check(not merchant.is_empty() and merchant.race==race,"local merchant "+id)
		m._open_npc(merchant)
		check(m.state.notice.kind=="shop" and m.state.notice.npc_id==merchant.id,"portrait/shop notice")
		var before:int=p.gold
		var price:int=L.buy_price(culture.merchant,culture.gear[0],C.ITEMS[culture.gear[0]],p)
		check(m.buy(culture.gear[0]) and p.gold==before-price,"purchase regional gear "+id)
		check(not m.buy(C.REGIONAL.CULTURES["capital" if id!="capital" else "harbor"].gear[0]),"foreign stock rejected")
		m.dismiss_notice()
		# Gather the real nodes from the connected map, never from a shop.
		var region:Dictionary=C.MAPS[culture.source]
		m._destination(region.id,region.start)
		for n in region.resources:
			if n.get("regional_city","")!=id:continue
			resource_count+=1
			check(n.material==culture.material and not region.road_tiles.has(Vector2i(n.x,n.y)),"regional source "+n.id)
			for d in M.DIRECTIONS:
				var point:Vector2i=Vector2i(n.x,n.y)+d
				if m._walkable(point) and not m._occupied(point):
					p.x=point.x;p.y=point.y;break
			var own:int=p.inventory.get(n.material,0)
			check(m.gather(n.id) and int(p.inventory.get(n.material,0))>own,"gather regional material "+n.id)
			check(not m.gather(n.id),"resource cooldown "+n.id)
			collected_count+=1
		m._add_item(culture.material,4)
		m._add_item("wood",2)
		m._add_item("copper",1)
		var recipe:String=culture.gear[1]
		check(not m.craft(recipe),"craft only in regional workshop")
		var other_city:String="capital" if id!="capital" else "harbor"
		m._destination(other_city,C.MAPS[other_city].start)
		check(not m.craft(recipe),"no crafting in foreign town")
		m._destination(id,city.start)
		check(m.craft(recipe) and p.inventory.has(recipe),"regional craft "+id)
		var order:Dictionary=T.order(id,T.day(),C.ITEMS)
		m._add_item(order.id,order.count)
		var rep:int=p.localReputation[id]
		check(m.regional_order(id) and p.localReputation[id]==rep+2,"local reputation "+id)
		check(not m.regional_order(id),"one order per day")
		check(p.localReputation[other_city]==0,"separate reputation "+id)
		for day in range(5):
			var daily:Dictionary=T.order(id,day,C.ITEMS)
			check(L.sell_price(culture.merchant,daily.id,C.ITEMS[daily.id])>=C.ITEMS[daily.id].sell,"market value")
		check(m.restore(JSON.stringify(m.save())) and m.state.player.avatar.bodyType=="2" and m.state.player.localReputation[id]==rep+2 and not m.regional_order(id),"save regional economy "+id)
	check(resource_count==24 and portraits.size()==npc_count and stocks.size()==12 and outfits.size()>=5 and collected_count==24,"diverse people and markets")
	# Actual creator cards are clickable buttons with textures from game renderer.
	var main:=Main.new()
	main.save_path="user://brumavale-regional-identity-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main.ui._show_creator()
	for size_px in [Vector2(360,640),Vector2(640,360),Vector2(1152,720)]:
		main.ui.size=size_px
		main.ui._layout()
		for frame in 4:await process_frame
		print("CREATOR ",size_px," body ",main.ui._editor_body.size," min ",main.ui._editor_body.get_combined_minimum_size()," scroll ",main.ui._editor_scroll.size)
		check(main.ui._editor_body.size.x<=main.ui._editor_scroll.size.x+1 and main.ui._editor_body.get_combined_minimum_size().x<=main.ui._editor_scroll.size.x+1,"responsive gallery "+str(size_px))
		for id in main.ui._race_card_art:
			check(main.ui._race_card_art[id].texture!=null,"race portrait card "+id)
		for id in main.ui._class_card_art:
			check(main.ui._class_card_art[id].texture!=null,"class portrait card")
	main.ui.size=Vector2(360,640)
	main.ui._layout()
	for id in C.HOMELANDS.BIRTHPLACES:
		main.ui._select_race(id)
		for frame in 3:await process_frame
		check(main.ui._editor_body.get_combined_minimum_size().x<=main.ui._editor_scroll.size.x+1,"mobile creation for "+id)
	main.ui._race_buttons.dragonkin.pressed.emit()
	main.ui._class_buttons.mystic.pressed.emit()
	main.ui._body_option.item_selected.emit(2)
	check(main.ui._avatar.race=="dragonkin" and main.ui._avatar.classId=="mystic" and main.ui._avatar.bodyType=="2" and main.ui._creator_identity.text.contains("Drakhar"),"creator selection")
	main._start_game(main.ui._avatar)
	check(main.model.state.mapId=="drakhar" and main.model.state.player.avatar.bodyType=="2","spawn custom hero")
	var shop_id:String=C.REGIONAL.CULTURES.drakhar.merchant
	main.model._open_npc(main.model._find_id(C.MAPS.drakhar.npcs,shop_id))
	main.ui.update_state(main.model.state)
	main.ui.show_notice(main.model.state.notice)
	for tab in ["craft","sell","buy"]:main.ui._select_city_shop_tab(tab)
	check(main.ui._notice.npc_id==shop_id,"shop portrait interface")
	main.queue_free()
	world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://brumavale-regional-identity-test.json"))
	print("REGIONAL IDENTITIES: ",npc_count," NPCs, ",portraits.size()," distinct sprites, ",stocks.size()," different markets, ",resource_count," gatherable nodes; outfits ",outfits.size())
	print("BRUMAVALE REGIONAL IDENTITY: ","OK" if failures==0 else "FAILED")
	quit(failures)
