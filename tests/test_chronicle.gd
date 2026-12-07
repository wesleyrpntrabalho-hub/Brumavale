extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const Chronicle=preload("res://game/world_chronicle.gd")
const Cal=preload("res://game/world_calendar.gd")
const E=preload("res://game/lineage_advancement.gd")
const Myst=preload("res://game/mystery_rules.gd")
const R=preload("res://game/combat_rules.gd")
const Lore=preload("res://game/living_rules.gd")
var failures:int=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var m:=M.new()
	m.start({"name":"Cronista","race":"human","starterWeapon":"sword"})
	var p:Dictionary=m.state.player
	check(p.chronicle.active.is_empty(),"fresh chronicle")
	check(m.guard() and is_equal_approx(float(p.stamina),70.0) and not m.guard(),"manual guard cost/cooldown")
	var hp:int=p.hp
	m._hurt(20)
	check(p.hp==hp-9,"manual guard mitigates direct damage")
	check(Chronicle.rare_factor("mist")>Chronicle.rare_factor("clear"),"weather rare modifier")
	check(not m.accept_regional_alert("cave"),"undiscovered alert blocked")
	m._destination("cave",C.MAPS.cave.start)
	check(Chronicle.region(C.MAPS.cave)=="cave","map region")
	check(m.accept_regional_alert("cave") and not m.accept_regional_alert("cave"),"one active alert")
	check(not m.claim_regional_alert(),"early claim blocked")
	for i in 3:Chronicle.defeat(p,"forest")
	check(p.chronicle.active.progress==0,"wrong region ignored")
	for i in 3:Chronicle.defeat(p,"cave")
	var gold:int=p.gold
	check(m.claim_regional_alert() and p.gold==gold+18 and not m.claim_regional_alert(),"reward once")
	check(not m.accept_regional_alert("cave"),"repeat blocked")
	Cal.advance(p,1440)
	check(m.accept_regional_alert("cave"),"new day")
	Chronicle.defeat(p,"cave")
	check(m.restore(JSON.stringify(m.save())),"save restore")
	p=m.state.player
	check(p.chronicle.active.progress==1,"alert persisted")
	check(Chronicle.visit(p,"village","merchant")==0 and Chronicle.visit(p,"village","merchant")==1,"NPC memory")
	Cal.advance(p,1800)
	m.tick(.1)
	check(p.chronicle.active.is_empty(),"expiration")
	check(R.reaction("fire","ice")=="Choque térmico" and R.reaction("ice","ice").is_empty(),"element recipes")
	var foe:Dictionary=m.state.enemies[0]
	foe.hp=1000;foe.maxHp=1000;foe.alive=true
	m._element_hit(foe,10,"skill","fire",true)
	var before:int=foe.hp
	m._element_hit(foe,10,"skill","ice",true)
	check(before-foe.hp>R.adjusted_damage(foe.type,10,"ice"),"combo damages")
	before=foe.hp
	m._element_hit(foe,10,"skill","fire",true)
	check(before-foe.hp==R.adjusted_damage(foe.type,10,"fire"),"combo cooldown")
	p.level=40;p.lineageMastery.practice=160;p.lineageMastery.path="tempest"
	check(not E.awakened(p),"secret locked")
	p.exploration.flags[Myst.site_id("lantern",2)]=true
	p.exploration.flags[Myst.site_id("roots",2)]=true
	check(E.awakened(p) and E.signature(p).cost==35,"secret unlock and mana")
	var prices:Dictionary={}
	for i in 3:
		prices[Chronicle.market_factor("capital",p)]=true
		Cal.advance(p,1440)
		check(Lore.buy_price("capital_merchant","health",C.ITEMS.health,p)>Lore.sell_price("capital_merchant","health",C.ITEMS.health),"no buyback exploit")
	check(prices.size()==3,"market phases")
	m.start({"name":"Legacy","race":"human","starterWeapon":"sword"})
	var saved:Dictionary=m.save()
	saved.player.erase("chronicle")
	check(m.restore(JSON.stringify(saved)) and m.state.player.chronicle.active.is_empty(),"old save defaults")
	print("CHRONICLE TESTS: ","OK" if failures==0 else failures)
	quit(failures)
