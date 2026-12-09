extends RefCounted
## Weapon feel and signature powers are derived from immutable item IDs.
## No changes to saved items; starter balance and magical mastery remain intact.
const PALETTE={"physical":"#d5cbb6","fire":"#f8a060","ice":"#a7e9ff","lightning":"#f5e27a","light":"#ffe5a3","heal":"#b0e9ab","earth":"#a5ba80","shadow":"#c59bee","poison":"#b3dd76"}
const TRAITS={
	"crystal":{"name":"Reflexo cristalino","text":"Reduz a velocidade do alvo por 2,6s e recupera 4% da mana máxima.","element":"ice","cd":7.0},
	"ricochet":{"name":"Ricochete da maré","text":"Dispara contra um segundo inimigo não neutro até duas quadrículas do alvo, por 27% do ataque.","element":"ice","cd":6.0},
	"renew":{"name":"Pulso vital","text":"Recupera 3% da vida máxima ao acertar (mín. 1).","element":"light","cd":8.0},
	"focus":{"name":"Reserva arcana","text":"Recupera 7% da mana máxima ao acertar.","element":"light","cd":7.0},
	"tempo":{"name":"Fôlego restaurado","text":"Recupera 14 pontos de vigor ao acertar.","element":"light","cd":7.0},
	"cleave":{"name":"Eco cortante","text":"Atinge um segundo inimigo não neutro junto ao alvo, por 35% do ataque.","element":"physical","cd":5.0},
	"frost":{"name":"Maré congelante","text":"Mantém o alvo lento por 5,6s, em vez dos 3s elementais.","element":"ice","cd":6.0},
	"burn":{"name":"Combustão profunda","text":"Queimadura reforçada por 4s (22% do ataque por segundo).","element":"fire","cd":7.0},
	"shock":{"name":"Ruptura elétrica","text":"Interrompe inimigos comuns por 0,65s; resistência dos chefes respeitada.","element":"lightning","cd":7.0},
	"weaken":{"name":"Marca do vazio","text":"Enfraquece o ataque do inimigo durante 3s.","element":"shadow","cd":7.0},
	"drain":{"name":"Sede do abismo","text":"Recupera vida equivalente a 12% do dano causado, até 5% da vida máxima.","element":"shadow","cd":6.0},
	"guard":{"name":"Voto protetor","text":"Concede 1,2s de guarda após acertar.","element":"light","cd":8.0},
	"execute":{"name":"Gume terminal","text":"Acerto contra inimigo abaixo de 35% de vida causa 18% a mais de dano.","element":"shadow","cd":6.0},
	"pierce":{"name":"Ponta penetrante","text":"Acerto a duas ou mais quadrículas causa 18% a mais de dano.","element":"physical","cd":5.0},
	"duel":{"name":"Resposta do duelista","text":"Acerto corpo a corpo causa 14% a mais de dano.","element":"physical","cd":5.0}
}
# Biome drops are hand-authored, not randomized recolours.
const FAMOUS={
	"spoils_caverns_legend":["crystal","Prisão cristalina",1.08,0],
	"spoils_forest_legend":["cleave","Raiz partida",1.12,0],
	"spoils_marsh_legend":["pierce","Ponta dos afogados",1.12,1],
	"spoils_ruins_legend":["guard","Último juramento",1.04,0],
	"spoils_desert_legend":["shock","Tempestade ocre",.98,0],
	"spoils_ice_legend":["frost","Inverno eterno",1.1,0],
	"spoils_coast_legend":["ricochet","Onda partida",1.09,0],
	"spoils_volcano_legend":["burn","Chama ancestral",1.06,0],
	"spoils_void_legend":["weaken","Nono crepúsculo",1.08,0],
	"frontier_axe":["cleave","Corte da ravina",1.10,0],
	"frontier_crossbow":["pierce","Disparo da penumbra",1.10,0],
	"frontier_blade":["duel","Corte do horizonte",1.05,0],
	"frontier_spear":["pierce","Vigília distante",1.15,1],
	"rare_wanderer_blade":["drain","Sede do errante",.98,0]
}
const BRANCH_ORDER=["sword","dagger","axe","greatsword","spear","bow","crossbow","staff"]
const FAMILY_SIGNATURES={
	"4":["guard","renew","tempo","guard","pierce","tempo","pierce","focus"],
	"6":["frost","tempo","cleave","cleave","pierce","frost","weaken","frost"],
	"7":["execute","drain","weaken","execute","pierce","weaken","execute","drain"],
	"8":["renew","drain","guard","cleave","pierce","tempo","shock","focus"]
}
static func profile(id:String,item:Dictionary)->Dictionary:
	var branch:=str(item.get("branch","sword"))
	var rarity:=str(item.get("rarity","Comum"))
	var result:Dictionary={"delay":1.0,"power":1.0,"reach":0,"trait":"","name":"","text":"","element":str(item.get("element","physical"))}
	if int(item.get("level",0))>0:
		# Three small handling styles; similar DPS, not only vertical upgrades.
		var variant:=posmod(id.hash(),3)
		result.delay=[.94,1.0,1.08][variant]
		result.power=[.96,1.0,1.05][variant]
	var row:Array=FAMOUS.get(id,[])
	if row.is_empty() and rarity in ["Lendário","Mítico"]:
		var idx:=BRANCH_ORDER.find(branch)
		var tier:=id.get_slice("_",id.get_slice_count("_")-1)
		var traits:Array=FAMILY_SIGNATURES.get(tier,[])
		if idx>=0:
			var perk:String=traits[idx] if not traits.is_empty() else ["duel","drain","cleave","guard","pierce","tempo","weaken","focus"][idx]
			row=[perk,TRAITS[perk].name+" · "+str(item.name),result.delay,0]
	if not row.is_empty():
		var code:String=row[0]
		result.merge({"trait":code,"name":row[1],"text":TRAITS[code].text,"cd":TRAITS[code].cd,"traitElement":TRAITS[code].element,"delay":float(row[2]),"reach":int(row[3])},true)
		if int(row[3])>0:result.power=.94
	if item.get("weapon_form","")=="wand":
		result.delay=maxf(.76,float(result.delay)*.82)
		result.power=float(result.power)*.85
		result.reach=int(result.reach)-1
	return result

static func hue(item:Dictionary)->Color:
	var element:=str(item.get("element",""))
	var tint:=Color(PALETTE.get(element,"#c3d3d0"))
	if item.has("regional_tint") or item.has("tint"):tint=tint.lerp(Color(item.get("regional_tint",item.get("tint","#ffffff"))),.52)
	return tint

static func bonus(profile:Dictionary,health_fraction:float,distance:int)->float:
	match str(profile.get("trait","")):
		"execute":return 1.18 if health_fraction<=.35 else 1.0
		"pierce":return 1.18 if distance>=2 else 1.0
		"duel":return 1.14 if distance==1 else 1.0
	return 1.0
