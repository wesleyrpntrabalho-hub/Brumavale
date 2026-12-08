extends RefCounted
const Politics=preload("res://game/frontier_sim.gd")
const Chronicle=preload("res://game/world_chronicle.gd")
const Trade=preload("res://game/trade_rules.gd")
const Regional=preload("res://game/regional_economy.gd")
const Data=preload("res://game/living_world.gd")
const City=preload("res://game/city.gd")
const LootRules=preload("res://game/loot_rules.gd")
const CHECKS={"presence":"Presença","lore":"Saber","survival":"Sobrevivência"}

static func race_id(avatar: Dictionary) -> String:
	var id: String=str(avatar.get("race","human"))
	return id if Data.RACES.has(id) else "human"

static func race(avatar: Dictionary) -> Dictionary:
	return Data.RACES[race_id(avatar)]

static func check_bonus(player: Dictionary,skill: String) -> int:
	var racial: int=int(race(player.get("avatar",{})).checks.get(skill,0))
	# Character progression contributes up to +4; no XP purchase.
	return racial+mini(4,floori(float(int(player.get("level",1)))/10))

static func shop_profile(merchant: String) -> Dictionary:
	var local:=Regional.profile(merchant)
	return local if not local.is_empty() else City.SHOPS.get(merchant,Data.SHOPS.get(merchant,{}))

static func shop_items(merchant: String,base: Array) -> Array:
	if City.SHOPS.has(merchant): return City.SHOPS[merchant].stock.duplicate()
	var stock:=Regional.stock(merchant)
	if not stock.is_empty():return stock
	return base+Data.SHOPS.get(merchant,{}).get("stock",[])

static func buy_price(merchant: String,id: String,item: Dictionary,player: Dictionary) -> int:
	var shop: Dictionary=shop_profile(merchant)
	var base: int=int(item.get("buy",0))
	if base<=0: return 0
	var factor: float=float(shop.get("factor",1.0)) if id in shop.get("specialty",shop.get("stock",[])) else 1.0
	var rep: int=int(player.get("localReputation",{}).get(shop.get("region",""),0))
	var trust: int=int(player.get("adventure",{}).get("regions",{}).get(shop.get("region",""),{}).get("trust",0))
	var discount: float=minf(0.15,floori(float(rep)/5)*0.03) + minf(0.05,maxi(0,trust)/4*0.01)
	var floor_factor:=1.0
	for region in Trade.MARKETS:
		if id in Trade.MARKETS[region].goods:floor_factor=1.5;break
	# The daily economy affects consumables only, keeping equipment progression stable.
	var region_id:String=str(shop.get("region",""))
	if item.get("kind")=="consumable" and not region_id.is_empty():
		factor*=Chronicle.market_factor(region_id,player)*Politics.market_factor(region_id,player)
		if region_id=="harbor" and player.get("era",{}).get("ending","") in ["seal","free"]:factor*=0.94 if player.era.ending=="seal" else 0.90
	# All market buybacks and regional orders remain below the purchase price.
	return maxi(ceili(int(item.get("sell",0))*maxf(floor_factor,1.5))+1,roundi(base*factor*(1.0-discount)))

static func sell_price(merchant: String,id: String,item: Dictionary) -> int:
	var factor:=1.0
	# A fishing port pays a little more for fish, and the capital values ores.
	if merchant=="harbor_merchant" and id in ["fish","salmon","deep_fish","moon_fish"]: factor=1.15
	elif merchant=="capital_merchant" and id in ["copper","iron_ore","silver_ore","star_ore"]: factor=1.15
	return maxi(0,roundi(int(item.get("sell",0))*factor*Trade.sell_bonus(merchant,id,Trade.day())))

static func normalize_affixes(value: Variant,item: Dictionary) -> Array:
	var result: Array=[]
	var seen: Dictionary={}
	if not value is Array or item.get("kind")!="equipment" or item.get("unique",false): return result
	for entry in value:
		if not entry is Dictionary: continue
		var key: String=str(entry.get("key",""))
		var spec: Dictionary=Data.AFFIXES.get(key,{})
		if spec.is_empty() or key in seen or item.get("slot","") not in spec.slots: continue
		var rank: Variant=entry.get("rank",0)
		if not (rank is int or rank is float) or not is_finite(float(rank)) or float(rank)!=floorf(float(rank)) or rank<1 or rank>3: continue
		result.append({"key":key,"rank":int(rank)})
		seen[key]=true
		if result.size()>=2: break
	return result

static func roll_affixes(item: Dictionary,boss: bool,rare: bool) -> Array:
	if item.get("kind")!="equipment" or item.get("unique",false) or (not rare and randf()>(0.45 if boss else 0.18)): return []
	var eligible: Array=[]
	for key in Data.AFFIXES:
		if item.slot in Data.AFFIXES[key].slots: eligible.append(key)
	if eligible.is_empty(): return []
	eligible.shuffle()
	var count: int=mini(eligible.size(),2 if rare or (boss and randf()<0.35) else 1)
	var result: Array=[]
	for i in count:
		var roll: float=randf()
		var rank: int=3 if roll<(0.25 if rare else 0.08) else (2 if roll<0.43 or rare else 1)
		result.append({"key":eligible[i],"rank":rank})
	return result

static func affix_score(values: Array) -> int:
	var score:=0
	for e in values: score+=int(e.rank)
	return score

static func affix_text(entry: Dictionary) -> String:
	var spec: Dictionary=Data.AFFIXES.get(entry.get("key",""),{})
	if spec.is_empty(): return ""
	var rank: int=clampi(int(entry.get("rank",1)),1,3)
	var value: float=float(spec.values[rank-1])
	var names={"attack":"ataque","defense":"defesa","crit":"crítico","leech":"roubo de vida","fire":"fogo","ice":"gelo","lightning":"raio","poison":"veneno","shadow":"sombra","light":"luz"}
	var bonus: String=("+%d %s" % [int(value),names[spec.stat]]) if spec.stat in ["attack","defense"] else ("+%.1f%% %s" % [value*100.0,names.get(spec.stat,spec.stat)])
	return "%s %s · %s" % [spec.name,["I","II","III"][rank-1],bonus]

static func gear_stats(player: Dictionary,items: Dictionary,sets: Dictionary,branch: String) -> Dictionary:
	var result={"attack":0,"defense":0,"crit":0.0,"leech":0.0,"resists":{},"sets":{}}
	for slot in player.get("equipment",{}):
		if slot=="shield" and branch!="sword": continue
		var id: String=player.equipment[slot]
		var item: Dictionary=items.get(id,{})
		for e in normalize_affixes(player.get("affixes",{}).get(id,[]),item):
			var spec: Dictionary=Data.AFFIXES[e.key]
			var value: float=float(spec.values[int(e.rank)-1])
			if spec.stat in ["attack","defense"]: result[spec.stat]+=int(value)
			elif spec.stat in ["crit","leech"]: result[spec.stat]+=value
			else: result.resists[spec.stat]=float(result.resists.get(spec.stat,0.0))+value
		var set_id: String=item.get("set","")
		if sets.has(set_id): result.sets[set_id]=int(result.sets.get(set_id,0))+1
	for id in result.sets:
		var count: int=int(result.sets[id])
		var spec: Dictionary=sets[id]
		var bonus: Dictionary={}
		if spec.has("stages"):
			bonus=spec.stages[mini(count,spec.stages.size())-1]
		elif count>=2:
			bonus=spec
		else:
			bonus={"attack":floori(float(spec.attack)*0.25),"defense":maxi(1,floori(float(spec.defense)*0.25))}
		result.attack+=int(bonus.get("attack",0))
		result.defense+=int(bonus.get("defense",0))
		for element in bonus.get("resists",{}):
			result.resists[element]=float(result.resists.get(element,0.0))+float(bonus.resists[element])
	result.crit=minf(0.15,float(result.crit)+float(race(player.get("avatar",{})).get("crit",0.0))+LootRules.artifact_value(player,items,"crit"))
	result.leech=minf(0.10,float(result.leech))
	return result

static func enemy_name(enemy: Dictionary,base: String) -> String:
	if enemy.get("rank","")=="minion":return base+" · Minion"
	if enemy.has("encounter_name"): return str(enemy.encounter_name)
	if bool(enemy.get("rare",false)) and Data.RARE.has(str(enemy.get("id",""))): return Data.RARE[enemy.id].name
	return str(enemy.get("elite_name",base))

static func task_text(task: Dictionary,player: Dictionary,progress: Dictionary,items: Dictionary,enemies: Dictionary,maps: Dictionary) -> String:
	match task.kind:
		"deliver": return "Entregue %s · %d/%d" % [items[task.item].name,mini(int(player.get("inventory",{}).get(task.item,0)),int(task.count)),task.count]
		"hunt": return "Derrote %s em %s · %d/%d" % [enemies[task.species].name,maps[task.map].name,progress.get("kills",0),task.count]
		"survey": return "Registre o marco %s em %s · %s" % [maps[task.map].zones[0].name,maps[task.map].name,"Concluído" if player.get("exploration",{}).get("flags",{}).get(task.marker,false) else "Pendente"]
	return ""

static func task_ready(task: Dictionary,player: Dictionary,progress: Dictionary) -> bool:
	match task.kind:
		"deliver": return int(player.get("inventory",{}).get(task.item,0))>=int(task.count)
		"hunt": return int(progress.get("kills",0))>=int(task.count)
		"survey": return bool(player.get("exploration",{}).get("flags",{}).get(task.marker,false))
	return false
