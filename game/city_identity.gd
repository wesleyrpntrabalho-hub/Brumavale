extends RefCounted
## Authored geography and local stories. No ruling house or divine patron is
## established here: these are everyday traditions and independent citizens.
const B=preload("res://game/biomes.gd")
const STEPS=[Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]
# [dimensions, start, exit hint, residential NPC range, architectural layout]
const PLANS={
	"arvendal":[[76,55],[36,26],[37,49],[13,22],"grove"],
	"kragtor":[[82,48],[40,31],[40,43],[19,30],"camp"],
	"khazren":[[88,54],[18,27],[5,27],[11,19],"forge"],
	"grimfenda":[[69,48],[14,15],[4,21],[20,34],"mine"],
	"vargom":[[70,56],[35,30],[35,51],[8,14],"wetland"],
	"nexadria":[[78,58],[39,31],[39,52],[11,20],"crypt"],
	"drakhar":[[89,55],[44,33],[44,49],[15,27],"ice"],
	"noxaria":[[80,54],[39,27],[73,27],[18,28],"ash"],
	"asterion":[[66,52],[33,26],[33,46],[9,16],"star"],
	"veilhaven":[[65,48],[11,25],[60,25],[10,18],"veil"],
	"capital":[[0,0],[0,0],[0,0],[24,38],"keep"],
	"harbor":[[0,0],[0,0],[0,0],[16,26],"coast"]
}
# Actual recognizable, accessible locations. First five keep the old survey IDs;
# remaining sites are specific interactive city landmarks.
const SITES={
	"arvendal":[["Clareira da Raiz-Mãe",36,20,"As raízes antigas sustentam passarelas e moradias."],["Jardim das Sementes",13,13,"Cultivadores preservam espécies do bosque."],["Oficina dos Arqueiros",60,13,"Arcos são moldados sem ferir árvores vivas."],["Ponte das Folhas",14,39,"Uma passagem de madeira sobre o riacho."],["Vigília do Bosque",60,43,"Sentinelas observam a floresta."],["Viveiro da Bruma",35,43,"Mudas são protegidas da umidade."]],
	"kragtor":[["Pátio dos Clãs",40,16,"Espaço de reunião e treino entre famílias orcs."],["Círculo de Combate",62,14,"Marcas de treino, não de sacrifício."],["Forja de Campanha",12,15,"Machados e ferramentas são reparados aqui."],["Mercado das Peles",15,34,"Artesãos negociam couro e tecido."],["Muralha das Lanças",68,35,"A guarda vigia a fronteira."],["Totens dos Caçadores",39,39,"Trocas de relatos de caça."],["Estábulos de Guerra",56,38,"Equipamentos de viagem e montaria."]],
	"khazren":[["Salão da Bigorna",18,27,"O som das forjas atravessa o salão."],["Oficina de Bronze",38,13,"Artesãos moldam ligas para ferramentas."],["Arquivo da Pedra",66,12,"Inscrições registram a estabilidade dos túneis."],["Galeria dos Bastiões",69,39,"Pilares sustentam as câmaras."],["Depósito de Minério",39,42,"Veios catalogados aguardam transporte."],["Mecanismo de Ventilação",45,27,"Ar circula entre as galerias."]],
	"grimfenda":[["Mercado das Engrenagens",16,15,"Peças pequenas, mecanismos e trocas rápidas."],["Guincho de Carga",31,11,"Uma máquina antiga transporta caixas."],["Fosso dos Cristais",52,10,"Cristais iluminam a galeria."],["Oficina de Sucata",53,30,"Mecânicos reaproveitam metal."],["Rota dos Carregadores",18,38,"Mercadores passam por esta galeria."],["Bancada de Testes",33,28,"Engrenagens são testadas sem perigo."],["Arquivo de Contratos",50,41,"Acordos de comércio local."]],
	"vargom":[["Ilha da Fogueira",35,29,"O centro comunitário fica acima da água."],["Cais das Canoas",12,12,"Canoas pequenas atravessam o pântano."],["Palafitas dos Curandeiros",54,12,"Ervas secam acima do brejo."],["Ponte das Garças",13,42,"Uma ponte liga as ilhas."],["Mercado das Redes",56,42,"Peixe seco, cordas e redes."],["Poço de Água Clara",35,45,"Água é filtrada antes do consumo."]],
	"nexadria":[["Avenida dos Nomes",39,21,"Memoriais de mortos conscientes ladeiam a via."],["Arquivo de Memórias",16,13,"Escribas preservam lembranças e nomes."],["Jardim do Silêncio",60,13,"Um espaço de descanso e contemplação."],["Câmara dos Relicários",16,43,"Objetos de antigas vidas são guardados."],["Oficina de Restauro",60,43,"Máscaras e vestes são reparadas."],["Salão das Vigílias",39,44,"Lamparinas marcam as horas."]],
	"drakhar":[["Salão das Escamas",44,23,"Lajes e pilares lembram escamas de dragões."],["Vigília Invernal",15,13,"Sentinelas observam as montanhas."],["Pátio da Forja Fria",73,13,"Armaduras são moldadas para o frio."],["Mirante dos Dragões",74,42,"Observa-se dragões verdadeiros a distância."],["Alojamento das Linhagens",14,42,"Moradias dos descendentes humanoides."],["Arquivo das Rotas Aéreas",44,11,"Mapas de ninhos e correntes de vento."],["Ponte do Gelo",44,45,"Uma passagem robusta cruza a neve."]],
	"noxaria":[["Praça do Basalto",39,27,"Lajes negras guardam o calor do solo."],["Forja Rubra",17,13,"Metal é trabalhado perto das brasas."],["Galeria de Vidro Negro",61,12,"O vidro vulcânico é lapidado."],["Câmara do Crepúsculo",17,43,"Um abrigo protegido das cinzas."],["Mercado das Cinzas",61,43,"Tecidos, filtros e ferramentas."],["Ponte das Brasas",40,40,"Uma passagem evita o calor das fendas."],["Reservatório das Máscaras",39,12,"Filtros protegem quem cruza a região."]],
	"asterion":[["Círculo do Zênite",33,26,"Uma marca geométrica indica o zênite."],["Observatório das Lentes",33,8,"Lentes de cristal observam as estrelas."],["Galeria dos Mapas",13,17,"Cartógrafos registram trajetos."],["Jardim das Constelações",53,17,"Luzes pequenas desenham constelações."],["Câmara dos Relógios",33,44,"Instrumentos medem a passagem das horas."],["Arquivo do Horizonte",53,39,"Registros dos viajantes."]],
	"veilhaven":[["Travessa dos Véus",11,25,"Tecidos protegem janelas e viajantes."],["Pátio das Lanternas",28,11,"Lanternas suaves iluminam a passagem."],["Casa dos Refugiados",47,12,"Viajantes encontram abrigo."],["Mercado do Silêncio",28,36,"Mercadorias são trocadas discretamente."],["Vigília da Penumbra",52,35,"Guardiões observam as criptas."],["Arquivo de Nomes",46,25,"Os moradores registram nomes de viajantes."]],
	"capital":[["Arquivo de Aurora",25,15,"Copistas catalogam documentos do Vale."],["Pátio dos Artesãos",15,23,"Oficinas abastecem viajantes."],["Quartel da Vigília",47,17,"Guardas conferem sinais das estradas."],["Mercado das Rotas",70,27,"Mercadores organizam comboios."],["Praça dos Contratos",25,40,"Acordos são registrados nesta praça."],["Torre dos Sinais",65,45,"Mensagens chegam das fronteiras."]],
	"harbor":[["Cais das Cartas",17,15,"Cartas náuticas são conferidas antes de zarpar."],["Estaleiro",34,13,"Casco e cordame são reparados."],["Mercado do Sal",22,32,"Pescadores vendem suas capturas."],["Farol da Maré",58,21,"O farol indica a passagem segura."],["Armazém das Redes",55,38,"Guardam-se redes e mantimentos."],["Registro das Ilhas",78,25,"Navegadores anotam recifes e caminhos."]]
}
# [title, giver, intro, itinerary of landmark indices, optional riddle at site]
const QUESTS={
	"arvendal":[["O viveiro ameaçado","Liora, cultivadora","Verifique as mudas e o jardim; a névoa está mudando os brotos.",[5,1]],["O arco de madeira viva","Elar, arqueiro","Compare as ferramentas com os caminhos da ponte e da oficina.",[3,2]],["Rondas entre raízes","Maer, sentinela","Confira o coração da clareira e a vigília.",[0,4]]],
	"kragtor":[["Armas sem ferrugem","Gorak, armeiro","Inspecione a forja e o pátio de treino.",[2,1]],["Peles para o inverno","Ugra, artesã","Confira o estoque de peles e os estábulos.",[3,6]],["A vigia dos clãs","Brak, batedor","Verifique os totens e a muralha.",[5,4]],["Treino disciplinado","Rokha, instrutora","Leia as marcas do círculo de combate; não é preciso lutar contra moradores.",[1]]],
	"khazren":[["O ar sob a rocha","Toren, engenheiro","Confira a ventilação e as inscrições de sustentação.",[5,2]],["Liga da bigorna","Dagna, ferreira","Confira a oficina e o depósito de minério.",[1,4]]],
	"grimfenda":[["Guincho emperrado","Nib, mecânico","Inspecione as peças do guincho e teste a bancada.",[1,5]],["Cristais sem dono","Vix, avaliadora","Registre o fosso e os contratos de venda.",[2,6]],["Sucata útil","Grek, comerciante","Vá à oficina de sucata e à rota de carregadores.",[3,4]],["Contas das engrenagens","Fenn, escrivão","Confira o mercado e o arquivo de contratos.",[0,6]]],
	"vargom":[["Água para o brejo","Mogha, curandeira","Verifique o poço e as palafitas.",[5,2]],["Canoas entre as ilhas","Urr, barqueiro","Confira o cais e a ponte das garças.",[1,3]]],
	"nexadria":[["Um nome preservado","Sera, memorialista","Localize as inscrições do arquivo e da avenida; ninguém deve desaparecer da memória.",[1,0]],["A máscara restaurada","Vor, restaurador","Examine os relicários e a oficina.",[3,4]],["Lamparinas do silêncio","Neril, vigia","Confira o jardim e o salão das vigílias.",[2,5]]],
	"drakhar":[["Censo dos ninhos","Ishkar, observador","São dragões verdadeiros, não nosso povo. Confira o mirante e as rotas aéreas.",[3,5]],["Armaduras contra o frio","Rhaela, forjadora","Inspecione a forja e a ponte do gelo.",[2,6]],["Vigília das escamas","Vark, sentinela","Confira a vigília e o salão das escamas.",[1,0]],["Memória das linhagens","Saryx, cronista","Visite as moradias e o arquivo.",[4,5]]],
	"noxaria":[["Máscaras para as cinzas","Eshra, artesã","Inspecione os filtros e o mercado antes da próxima nuvem de cinzas.",[6,4]],["Vidro que não corta","Reth, lapidador","Confira a galeria e a forja.",[2,1]],["O abrigo da brasa","Malth, vigia","Verifique a ponte e a câmara protegida.",[5,3]]],
	"asterion":[["Lentes fora do eixo","Ael, observadora","Confira as lentes e o círculo do zênite.",[1,0]],["Horas desencontradas","Iren, relojoeiro","Registre os relógios e o arquivo.",[4,5]],["Mapas celestes","Seth, cartógrafo","Compare a galeria dos mapas com as luzes do jardim.",[2,3]]],
	"veilhaven":[["Uma lanterna acesa","Nyra, artesã","Confira o pátio das lanternas e a vigília.",[1,4]],["Nomes sob o véu","Miren, registradora","Registre a casa dos refugiados e o arquivo de nomes.",[2,5]]],
	"capital":[["Sinais das estradas","Avel, mensageiro","Verifique a torre de sinais e o quartel.",[5,2]],["O registro dos comboios","Darin, escrivão","Confira o mercado e o arquivo.",[3,0]],["A encomenda dos artesãos","Licia, artesã","Registre os contratos e o pátio de artesãos.",[4,1]]],
	"harbor":[["Cartas para as ilhas","Neris, navegadora","Confira as cartas e o registro dos recifes.",[0,5]],["O farol sem neblina","Marev, vigia","Confira o farol e as redes do armazém.",[3,4]],["Reparo do estaleiro","Tav, carpinteiro","Inspecione o estaleiro e o mercado.",[1,2]],["Maré de retorno","Orel, pescador","Confira os sinais do cais e do farol.",[0,3]]]
}
# Distinct house forms and road plans rather than a recoloured universal grid.
static func rect(g:Array,x:int,y:int,w:int,h:int,t:String)->void:
	for yy in range(maxi(1,y),mini(g.size()-1,y+h)):
		for xx in range(maxi(1,x),mini(g[yy].size()-1,x+w)): g[yy][xx]=t
static func house(g:Array,x:int,y:int,w:int,h:int,style:String)->void:
	rect(g,x,y,w,h,"H")
	rect(g,x,y+h-1,w,1,"W")
	g[y+h-1][x+w/2]="D"
	for dy in h:
		for dx in w:
			var trim:=false
			match style:
				"grove","star": trim=dy in [0,h-1] and dx in [0,w-1] or dy==0 and dx in [1,w-2]
				"camp": trim=dy==0 and (dx<2 or dx>w-3) or dy==1 and dx in [0,w-1]
				"ice": trim=dy in [1,h-2] and dx in [0,w-1]
				"ash": trim=dy==0 and dx%2==1
				"crypt","mine","veil": trim=dy==0 and dx in [0,w-1]
				"wetland": trim=dy in [0,h-1] and dx in [0,w-1]
			if trim:g[y+dy][x+dx]="."
static func houses(g:Array,style:String,blocks:Array)->void:
	for r in blocks: house(g,r[0],r[1],r[2],r[3],style)
static func point(e:Dictionary)->Vector2i:return Vector2i(e.x,e.y)
static func grid_point(p:Vector2i)->Dictionary:return {"x":p.x,"y":p.y}
static func paint_road(g:Array,a:Vector2i,b:Vector2i,width:int=2)->void:
	# A wide axial path over existing ground; preserves bridge over water.
	var p:=a
	while true:
		for dy in range(-width,width+1):
			for dx in range(-width,width+1):
				var q:=p+Vector2i(dx,dy)
				if q.x<1 or q.y<1 or q.y>=g.size()-1 or q.x>=g[0].size()-1: continue
				if g[q.y][q.x]=="~":g[q.y][q.x]="="
				elif not g[q.y][q.x] in ["H","W","D","#"]:g[q.y][q.x]=":"
		if p==b:break
		if p.x!=b.x:p.x+=signi(b.x-p.x)
		elif p.y!=b.y:p.y+=signi(b.y-p.y)

static func layout(id:String)->Dictionary:
	var p:Array=PLANS[id]
	var w:int=p[0][0]
	var h:int=p[0][1]
	var style:String=p[4]
	var spawn:=Vector2i(p[1][0],p[1][1])
	var gate:=Vector2i(p[2][0],p[2][1])
	var g:Array=[]
	for y in h:
		var row:Array=[]
		for x in w: row.append("#" if x==0 or y==0 or x==w-1 or y==h-1 else ("," if (x*37+y*13)%8==0 else "."))
		g.append(row)
	match style:
		"grove":
			for y in range(2,h-2,3):
				for x in range(2,w-2,4):
					if (x*13+y*29)%5<2 and Vector2i(x,y).distance_to(spawn)>13:g[y][x]="T"
			rect(g,2,32,w-4,3,"~")
			for x in [13,34,60]:rect(g,x,31,4,5,"=")
			houses(g,style,[[5,5,10,6],[21,8,8,6],[48,5,10,7],[61,17,8,6],[5,41,9,8],[22,39,7,7],[48,39,8,7],[65,42,7,7]])
			rect(g,30,16,12,7,":")
			for q in [Vector2i(33,19),Vector2i(39,19)]:g[q.y][q.x]="T"
		"camp":
			rect(g,4,4,w-8,2,"F");rect(g,4,h-6,w-8,2,"F");rect(g,4,4,2,h-8,"F");rect(g,w-6,4,2,h-8,"F")
			for r in [[38,4,5,3],[38,h-7,5,4],[4,23,3,5],[w-7,23,4,5]]:rect(g,r[0],r[1],r[2],r[3],".")
			houses(g,style,[[10,8,12,7],[25,8,8,8],[46,7,11,7],[65,8,10,7],[10,28,9,7],[23,35,8,7],[52,28,9,7],[65,34,9,7],[29,17,8,6]])
			rect(g,35,21,17,12,":")
			for x in [36,50]:g[24][x]="!"
			rect(g,57,16,17,8,":")
		"forge":
			for x in [29,57]:
				rect(g,x,2,3,h-4,"#")
				for yy in [11,25,40]:rect(g,x,yy,3,5,":")
			houses(g,style,[[7,6,13,10],[7,36,14,10],[37,5,13,10],[36,35,17,10],[66,4,15,10],[65,31,17,13]])
			for x in [11,20,39,48,67,77]:g[20][x]="!"
			rect(g,8,22,17,9,":");rect(g,34,23,19,9,":");rect(g,64,20,17,9,":")
		"mine":
			for r in [[5,5,15,4],[25,3,6,15],[42,7,5,18],[15,24,14,5],[30,34,15,4],[55,16,9,5],[52,37,14,5]]:rect(g,r[0],r[1],r[2],r[3],"#")
			houses(g,style,[[7,30,8,7],[31,7,9,6],[48,26,10,6],[27,18,9,6],[35,39,10,6],[55,5,8,6]])
			for x in [20,39,58]:g[22][x]="c"
			rect(g,8,11,14,7,":")
		"wetland":
			rect(g,1,1,w-2,h-2,"~")
			for r in [[4,4,23,17],[43,4,23,17],[23,21,24,19],[4,37,23,15],[43,37,23,15]]:rect(g,r[0],r[1],r[2],r[3],".")
			for r in [[26,12,18,4],[33,17,4,28],[16,20,4,18],[54,20,4,18],[25,43,19,4]]:rect(g,r[0],r[1],r[2],r[3],"=")
			houses(g,style,[[7,6,11,7],[46,7,13,7],[27,23,9,6],[6,39,9,6],[15,46,9,5],[50,39,12,7]])
			rect(g,30,30,10,7,":");rect(g,33,47,5,6,"=")
		"crypt":
			rect(g,35,3,9,h-6,":");rect(g,4,28,w-8,6,":")
			houses(g,style,[[6,6,12,9],[23,7,7,10],[46,7,7,10],[60,6,12,9],[6,38,12,12],[22,39,8,9],[46,39,8,9],[60,38,12,12],[33,7,13,8]])
			for x in [8,22,31,48,56,70]:
				for y in [22,35]:g[y][x]="c"
		"ice":
			for r in [[4,4,w-8,3],[4,h-7,w-8,3],[4,4,3,h-8],[w-7,4,3,h-8],[28,6,3,19],[59,6,3,19]]:rect(g,r[0],r[1],r[2],r[3],"#")
			rect(g,40,4,8,4,":");rect(g,40,h-8,8,5,":");rect(g,28,16,3,6,":");rect(g,59,16,3,6,":")
			houses(g,style,[[9,8,14,8],[65,8,15,9],[34,11,19,10],[9,35,15,10],[64,35,15,10],[30,38,9,7],[49,38,9,7]])
			rect(g,34,24,22,12,":")
			for x in [33,55]:g[25][x]="c"
		"ash":
			rect(g,2,18,26,3,"~");rect(g,50,18,w-52,3,"~");rect(g,2,34,26,3,"~");rect(g,50,34,w-52,3,"~")
			for x in [12,63]:
				rect(g,x,17,5,5,"=");rect(g,x,33,5,5,"=")
			houses(g,style,[[7,5,12,8],[24,6,10,8],[46,5,10,8],[61,6,13,9],[6,39,13,8],[25,40,11,8],[46,39,11,8],[63,39,11,8]])
			for x in [23,35,44,58]: g[25][x]="!"
			rect(g,31,20,18,12,":")
		"star":
			for y in range(2,h-2):
				for x in range(2,w-2):
					var d:float=Vector2(x-spawn.x,y-spawn.y).length()
					if absf(d-13)<1.4 or absf(d-6)<1.3:g[y][x]=":"
			houses(g,style,[[25,3,16,8],[5,10,8,8],[53,10,8,8],[5,33,10,8],[51,33,10,8],[25,39,16,7]])
			for q in [Vector2i(33,20),Vector2i(27,26),Vector2i(39,26),Vector2i(33,32)]:g[q.y][q.x]="c"
		"veil":
			houses(g,style,[[5,5,14,8],[23,4,10,8],[39,5,16,8],[8,31,12,10],[24,26,10,6],[40,31,15,9],[51,15,9,6]])
			rect(g,19,14,3,17,":");rect(g,34,14,3,20,":");rect(g,9,22,51,5,":")
			for x in [16,28,40,54]:g[19][x]="c"
	# All districts reachable from the main avenue. Site footprints are placed
	# on the nearest existing open tile, never inside a wall or house.
	for site in SITES[id]:
		paint_road(g,spawn,Vector2i(site[1],site[2]))
	paint_road(g,spawn,gate)
	rect(g,spawn.x-1,spawn.y-1,3,3,":")
	rect(g,gate.x-1,gate.y-1,3,3,":")
	var tiles:Array=[]
	for row in g:tiles.append("".join(row))
	return {"tiles":tiles,"width":w,"height":h,"start":grid_point(spawn),"gate_hint":grid_point(gate),"layout_id":style,"redesigned_city":true}

static func reachable(m:Dictionary)->Dictionary:
	var start:=point(m.start)
	var seen:Dictionary={start:true}
	var queue:Array[Vector2i]=[start]
	var used:Dictionary={}
	for e in m.npcs+m.exits:used[point(e)]=true
	var i:=0
	while i<queue.size():
		var p:Vector2i=queue[i];i+=1
		for d in STEPS:
			var q:Vector2i=p+d
			if not seen.has(q) and not used.has(q) and B.walkable(m,q):
				seen[q]=true;queue.append(q)
	return seen
static var _placement_cache:Dictionary={}
static func clear_cache()->void:_placement_cache.clear()
static func reserve(m:Dictionary)->Dictionary:
	_placement_cache.erase(m.id)
	var used:Dictionary={point(m.start):true}
	for e in m.npcs+m.features+m.exits+m.resources+m.enemies: used[point(e)]=true
	for p in m.get("arrival_cells",[]):used[p]=true
	return used
static func place(m:Dictionary,aim:Vector2i,used:Dictionary,people:bool=false)->Vector2i:
	if not _placement_cache.has(m.id):_placement_cache[m.id]=reachable(m)
	var cells:Dictionary=_placement_cache[m.id]
	var result:=Vector2i(-1,-1)
	var best:=2147483647
	for p:Vector2i in cells:
		if used.has(p):continue
		if people:
			var open:=0
			for d in STEPS:
				if cells.has(p+d) and not used.has(p+d):open+=1
			if open<3:continue
		var value:int=(p-aim).length_squared()
		if value<best:result=p;best=value
	if result.x>=0:used[result]=true
	return result

static func citizen_count(id:String)->int:
	if not PLANS.has(id):return 18 if id=="village" else 8
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash("brumavale-city-130:"+id)
	var bounds:Array=PLANS[id][3]
	return rng.randi_range(bounds[0],bounds[1])
static func quest(maps:Dictionary,id:String)->Dictionary:
	var city:String=id.split("-localquest-",false,1)[0]
	if not maps.has(city):return {}
	for q in maps[city].get("city_quests",[]):
		if q.id==id:return q
	return {}
