extends RefCounted
## Twelve local industries, natural resources and market identities.
const CULTURES = {
	"capital":{"merchant":"capital_merchant","title":"Mercado dos Estandartes","merchant_name":"","source":"ruins","material":"reg_capital_material","material_name":"Aço de Aurora","kind":"mining","tint":"#bd9a68","gear":["reg_capital_weapon","reg_capital_armor"],"specialty":["living_helm","aurora_tonic","rune_light","rune_ward"],"goods":["iron_ore","silver_ore","star_ore","ancient_wood","reg_asterion_material"],"factor":0.95},
	"harbor":{"merchant":"harbor_merchant","title":"Empório dos Recifes","merchant_name":"","source":"isles","material":"reg_harbor_material","material_name":"Coral cinzento","kind":"fishing","tint":"#65b0b9","gear":["reg_harbor_weapon","reg_harbor_armor"],"specialty":["living_boots","tide_tonic","rune_ice","antidote"],"goods":["fish","salmon","deep_fish","moon_fish","reg_vargom_material"],"factor":0.95},
	"arvendal":{"merchant":"arvendal-merchant","title":"Bazar das Raízes","merchant_name":"Sael da Seiva","source":"forest","material":"reg_arvendal_material","material_name":"Fibra de raiz rubra","kind":"woodcutting","tint":"#8baa67","gear":["reg_arvendal_weapon","reg_arvendal_armor"],"specialty":["longbow","antidote","rune_poison","herbal_tea"],"goods":["wood","oak","herb","reg_vargom_material","reg_kragtor_material"],"factor":0.95},
	"kragtor":{"merchant":"kragtor-merchant","title":"Forja dos Clãs","merchant_name":"Ghor da Bigorna","source":"forest","material":"reg_kragtor_material","material_name":"Couro de espinheiro","kind":"herbalism","tint":"#9e835e","gear":["reg_kragtor_weapon","reg_kragtor_armor"],"specialty":["axe_starter","woodshield","greater_health","travel_stew"],"goods":["wood","copper","iron_ore","reg_arvendal_material","reg_khazren_material"],"factor":0.95},
	"khazren":{"merchant":"khazren-merchant","title":"Galeria de Cobre","merchant_name":"Bera Cinzel","source":"underrealm","material":"reg_khazren_material","material_name":"Bronze de veios fundos","kind":"mining","tint":"#bc9667","gear":["reg_khazren_weapon","reg_khazren_armor"],"specialty":["greatsword_starter","mail","woodshield"],"goods":["iron_ore","silver_ore","copper","reg_grimfenda_material","reg_noxaria_material"],"factor":0.95},
	"grimfenda":{"merchant":"grimfenda-merchant","title":"Oficina da Catraca","merchant_name":"Brix Sucata","source":"cave","material":"reg_grimfenda_material","material_name":"Engrenagem de breu","kind":"mining","tint":"#b6a967","gear":["reg_grimfenda_weapon","reg_grimfenda_armor"],"specialty":["crossbow_starter","dagger_starter","antidote","rune_poison"],"goods":["copper","wood","iron_ore","reg_khazren_material","reg_capital_material"],"factor":0.95},
	"vargom":{"merchant":"vargom-merchant","title":"Mercado das Canoas","merchant_name":"Gurma das Garças","source":"marsh","material":"reg_vargom_material","material_name":"Junco de águas negras","kind":"herbalism","tint":"#72a48b","gear":["reg_vargom_weapon","reg_vargom_armor"],"specialty":["spear_starter","antidote","greater_health","herbal_tea"],"goods":["fish","herb","sage","reg_harbor_material","reg_arvendal_material"],"factor":0.95},
	"nexadria":{"merchant":"nexadria-merchant","title":"Casa dos Relicários","merchant_name":"Ivor da Inscrição","source":"crypt","material":"reg_nexadria_material","material_name":"Pó de lápide","kind":"mining","tint":"#aca0bd","gear":["reg_nexadria_weapon","reg_nexadria_armor"],"specialty":["runestaff","rune_shadow","rune_ward","greater_mana"],"goods":["silver_ore","herb","copper","reg_veilhaven_material","reg_noxaria_material"],"factor":0.95},
	"drakhar":{"merchant":"drakhar-merchant","title":"Forja das Escamas","merchant_name":"Varesh do Mirante","source":"frosthold","material":"reg_drakhar_material","material_name":"Geada cristalizada","kind":"mining","tint":"#a9d4de","gear":["reg_drakhar_weapon","reg_drakhar_armor"],"specialty":["ironblade","mail","rune_ice","greater_health"],"goods":["iron_ore","silver_ore","star_ore","reg_khazren_material","reg_harbor_material"],"factor":0.95},
	"noxaria":{"merchant":"noxaria-merchant","title":"Fundição da Brasa","merchant_name":"Zara do Filtro","source":"eclipse","material":"reg_noxaria_material","material_name":"Vidro de cinza","kind":"mining","tint":"#d48d70","gear":["reg_noxaria_weapon","reg_noxaria_armor"],"specialty":["runestaff","rune_fire","rune_shadow","greater_mana"],"goods":["iron_ore","silver_ore","herb","reg_nexadria_material","reg_drakhar_material"],"factor":0.95},
	"asterion":{"merchant":"asterion-merchant","title":"Oficina das Lentes","merchant_name":"Cyra do Zênite","source":"sanctuary","material":"reg_asterion_material","material_name":"Cristal de lente celeste","kind":"mining","tint":"#c5b7df","gear":["reg_asterion_weapon","reg_asterion_armor"],"specialty":["runestaff","rune_lightning","rune_light","greater_mana"],"goods":["star_ore","silver_ore","sunpetal","reg_capital_material","reg_veilhaven_material"],"factor":0.95},
	"veilhaven":{"merchant":"veilhaven-merchant","title":"Casa das Lanternas","merchant_name":"Tess do Pátio","source":"crypt","material":"reg_veilhaven_material","material_name":"Fibra de véu","kind":"herbalism","tint":"#917ea9","gear":["reg_veilhaven_weapon","reg_veilhaven_armor"],"specialty":["dagger_starter","rune_shadow","rune_ward","antidote"],"goods":["herb","nightflower","wood","reg_nexadria_material","reg_asterion_material"],"factor":0.95},
}

const ESSENTIALS=["health","mana","torch","rope","shovel","helm_1","legs_1","boots_1","ring_1","mail","woodshield","ironblade","longbow","runestaff","greater_health","greater_mana"]

static func profile(merchant:String)->Dictionary:
	for city in CULTURES:
		var c:Dictionary=CULTURES[city]
		if c.merchant==merchant:
			return {"region":city,"title":c.title,"description":"Artigos típicos e artesanato produzido com "+c.material_name.to_lower()+". Aceita encomendas e oferece descontos por serviços à comunidade.","stock":c.gear+c.specialty,"specialty":c.gear+c.specialty,"factor":c.factor}
	return {}

static func stock(merchant:String)->Array:
	var p:=profile(merchant)
	if p.is_empty():return []
	var result:Array=ESSENTIALS.duplicate()
	for id in p.stock:
		if not id in result:result.append(id)
	return result

static func material_city(id:String)->String:
	for region in CULTURES:
		if CULTURES[region].material==id:return region
	return ""
