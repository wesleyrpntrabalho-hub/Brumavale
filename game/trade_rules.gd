extends RefCounted
## Regional demand changes once per UTC day. Orders are personal, not network auctions.
const MARKETS={
	"village":{"name":"Cidade do Vale","merchant":"vale_broker","goods":["copper","wood","herb","oak","iron_ore"]},
	"capital":{"name":"Mercado dos Estandartes","merchant":"capital_merchant","goods":["iron_ore","silver_ore","star_ore","ancient_wood","reg_asterion_material"]},
	"harbor":{"name":"Empório dos Recifes","merchant":"harbor_merchant","goods":["fish","salmon","deep_fish","moon_fish","reg_vargom_material"]},
	"arvendal":{"name":"Bazar das Raízes","merchant":"arvendal-merchant","goods":["wood","oak","herb","reg_vargom_material","reg_kragtor_material"]},
	"kragtor":{"name":"Forja dos Clãs","merchant":"kragtor-merchant","goods":["wood","copper","iron_ore","reg_arvendal_material","reg_khazren_material"]},
	"khazren":{"name":"Galeria de Cobre","merchant":"khazren-merchant","goods":["iron_ore","silver_ore","copper","reg_grimfenda_material","reg_noxaria_material"]},
	"grimfenda":{"name":"Oficina da Catraca","merchant":"grimfenda-merchant","goods":["copper","wood","iron_ore","reg_khazren_material","reg_capital_material"]},
	"vargom":{"name":"Mercado das Canoas","merchant":"vargom-merchant","goods":["fish","herb","sage","reg_harbor_material","reg_arvendal_material"]},
	"nexadria":{"name":"Casa dos Relicários","merchant":"nexadria-merchant","goods":["silver_ore","herb","copper","reg_veilhaven_material","reg_noxaria_material"]},
	"drakhar":{"name":"Forja das Escamas","merchant":"drakhar-merchant","goods":["iron_ore","silver_ore","star_ore","reg_khazren_material","reg_harbor_material"]},
	"noxaria":{"name":"Fundição da Brasa","merchant":"noxaria-merchant","goods":["iron_ore","silver_ore","herb","reg_nexadria_material","reg_drakhar_material"]},
	"asterion":{"name":"Oficina das Lentes","merchant":"asterion-merchant","goods":["star_ore","silver_ore","sunpetal","reg_capital_material","reg_veilhaven_material"]},
	"veilhaven":{"name":"Casa das Lanternas","merchant":"veilhaven-merchant","goods":["herb","nightflower","wood","reg_nexadria_material","reg_asterion_material"]},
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
