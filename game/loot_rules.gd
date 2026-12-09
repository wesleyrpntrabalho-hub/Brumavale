extends RefCounted
## A region's scarce gear is independent of the original reward tables.
## The Nine Seals each have one immutable artifact (accessory slot).
const B=preload("res://game/biomes.gd")
const RARITIES={"Comum":0,"Incomum":1,"Raro":2,"Épico":3,"Lendário":4,"Mítico":5}
const COLORS=["#899678","#a9dc8e","#80bada","#ba92e6","#ebbd70","#ef8d96"]
const CHANCES={"pawn":0.02,"story":0.10,"watch":0.12,"general":0.18,"commander":0.23,"boss":0.28}
const SUFFIX={"pawn":"rare","story":"rare","watch":"rare","general":"rare","commander":"epic","boss":"legend","elite":"artifact"}

static func id_for(family:String,rank:String)->String:
	if not B.FAMILIES.has(family) or not SUFFIX.has(rank): return ""
	return "spoils_"+family+"_"+SUFFIX[rank]

static func roll_id(family:String,rank:String,first:bool,roll:float,artifact_pending_or_owned:bool=false)->String:
	if rank=="elite": return "" if artifact_pending_or_owned else id_for(family,rank)
	if first and rank in ["general","commander","boss"]: return id_for(family,rank)
	return id_for(family,rank) if roll<float(CHANCES.get(rank,0.0)) else ""

static func source(item:Dictionary)->String:
	match item.get("spoils_rank",""):
		"general": return "2% dos peões locais; 100% na primeira vitória contra um General da região; 18% nas seguintes. Guardiões da história: 10%; vigias: 12%."
		"commander": return "Comandante da região · primeira vitória: 100%; seguintes: 23%."
		"boss": return "Chefe do selo · primeira vitória: 100%; seguintes: 28%."
		"elite": return "Guardião de Elite · único por personagem e garantido na primeira vitória."
		_: return ""

static func artifact_value(player:Dictionary,items:Dictionary,perk:String)->float:
	var item:Dictionary=items.get(player.get("equipment",{}).get("accessory",""),{})
	return float(item.get("artifact_value",0)) if item.get("artifact","")==perk else 0.0

static func rarity(item:Dictionary)->int:
	return int(RARITIES.get(item.get("rarity","Comum"),0))

static func spoils_rarity(loot:Dictionary,items:Dictionary)->int:
	var highest:=0
	for id in loot.get("items",{}):
		var item:Dictionary=items.get(id,{})
		if item.has("spoils"): highest=maxi(highest,rarity(item))
	return highest

# Guarantee a collectible reward even if a future catalog entry is missing.
# Do not add gold when valid items or existing gold are already present.
static func ensure_nonempty(loot:Dictionary,catalog:Dictionary)->void:
	var entries:Dictionary=loot.get("items",{})
	for id in entries.keys():
		if not catalog.has(id) or int(entries[id])<=0:entries.erase(id)
	loot.items=entries
	loot.gold=maxi(0,int(loot.get("gold",0)))
	if entries.is_empty() and loot.gold==0:loot.gold=1
