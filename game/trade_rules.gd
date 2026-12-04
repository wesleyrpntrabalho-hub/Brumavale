extends RefCounted
## Regional demand changes once per UTC day. Orders are personal, not network auctions.
const MARKETS={
	"village":{"name":"Cidade do Vale","merchant":"vale_broker","goods":["copper","wood","herb","oak","iron_ore"]},
	"harbor":{"name":"Porto das Marés","merchant":"harbor_merchant","goods":["fish","salmon","deep_fish","moon_fish","wood"]},
	"capital":{"name":"Vigília de Aurora","merchant":"capital_merchant","goods":["iron_ore","silver_ore","star_ore","ancient_wood","sunpetal"]},
}

static func day()->int:
	return floori(Time.get_unix_time_from_system()/86400.0)

static func demand(region:String,date:int)->String:
	var goods:Array=MARKETS.get(region,{}).get("goods",[])
	return "" if goods.is_empty() else goods[posmod(date,goods.size())]

static func region_for(merchant:String)->String:
	for region in MARKETS:
		if MARKETS[region].merchant==merchant: return region
	return ""

static func sell_bonus(merchant:String,id:String,date:int)->float:
	return 1.2 if id==demand(region_for(merchant),date) else 1.0

static func order(region:String,date:int,items:Dictionary)->Dictionary:
	if not MARKETS.has(region): return {}
	var id:String=demand(region,date)
	var count:int=6
	var value:int=int(items[id].sell)
	# No gold arbitrage from shop purchases; all orders require finite gathered stock.
	return {"id":id,"count":count,"gold":count*value*3/2,"key":"trade:"+region,"region":region}

static func yield_bonus(level:int)->int:
	return mini(2,level/15)

static func profession_rank(level:int)->String:
	if level>=30: return "Mestre"
	if level>=15: return "Veterano"
	if level>=7: return "Oficial"
	return "Aprendiz"
