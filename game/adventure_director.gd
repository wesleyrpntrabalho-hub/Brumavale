extends RefCounted
## The director combines authored situations with real locations and persistent
## consequences. No network, model inference, or real-time clock dependency.

const HISTORY_LIMIT = 24
const NAMES = ["Iria", "Mael", "Soren", "Nara", "Edrin", "Liora", "Varek", "Talia", "Rovan", "Selene", "Odran", "Mira", "Daren", "Neris", "Valen", "Elara"]
const SCENES = {
	"caravan": {
		"title":"Sangue na estrada","actor":"Mercador ferido","icon":"traveler","tone":"road",
		"intro":"{name} está sentado junto à estrada, com a capa rasgada. Sua caravana desapareceu, e levava remédios destinados a uma enfermaria.",
		"supply":"health","prepare":"Entregar uma poção e ouvir os detalhes","lead":"Seguir as marcas das rodas sem gastar suprimentos",
		"site":"Carroça abandonada","discovery":"A carroça foi virada. Uma caixa de remédios permanece presa sob as tábuas, cercada de marcas recentes.",
		"check":"survival","test":"Examinar as marcas e retirar a caixa sem chamar atenção","success":"Você retira a caixa intacta e encontra um selo da enfermaria.","failure":"As tábuas cedem e a caixa desliza para uma vala. As marcas indicam uma rota lateral.",
		"fight":"Afastar a criatura que rondava a carroça","detour":"Vala da estrada","detour_text":"Por baixo da encosta há uma maneira de alcançar a caixa. Você pode dar a volta ou atravessar os destroços.",
		"return_text":"{name} reconhece o selo. Os remédios chegaram às suas mãos.",
		"share":"Devolver os remédios e aceitar apenas a gratidão","keep":"Exigir pagamento pelo resgate",
		"good":"Os remédios chegaram aos feridos. O mercador contou sua história à enfermaria.","bad":"O mercador precisou vender parte da carga para pagar a dívida. Outros viajantes ouviram a notícia.",
		"lost":"Sem ajuda, a carga foi saqueada antes de chegar à enfermaria.","reward":"health"
	},
	"courier": {
		"title":"A carta sem destino","actor":"Mensageira aflita","icon":"traveler","tone":"road",
		"intro":"{name} procura uma bolsa de cartas perdida. Uma delas contém o aviso de uma emboscada a uma patrulha.",
		"supply":"torch","prepare":"Oferecer uma tocha para iluminar a trilha","lead":"Procurar a bolsa seguindo pegadas",
		"site":"Bolsa na lama","discovery":"A bolsa está presa entre pedras. Há um lacre com o símbolo de uma patrulha, e o terreno é traiçoeiro.",
		"check":"survival","test":"Resgatar o lacre sem estragar as cartas","success":"A bolsa e o aviso saem secos.","failure":"Uma corrente de água arrasta a bolsa até uma margem inferior.",
		"fight":"Expulsar a criatura que se aproximou das cartas","detour":"Margem abaixo","detour_text":"A bolsa ficou retida em um tronco. Há uma passagem mais longa pelas pedras.",
		"return_text":"{name} abre a carta urgente e confirma que a patrulha corre perigo.",
		"share":"Entregar o aviso imediatamente","keep":"Cobrar pela carta antes de devolvê-la",
		"good":"A patrulha recebeu o alerta e mudou de rota. A mensageira lembra de você.","bad":"O atraso custou suprimentos à patrulha. Seu nome ficou associado ao incidente.",
		"lost":"O aviso nunca chegou; uma patrulha retornou ferida.","reward":"mana"
	},
	"shrine": {
		"title":"O santuário esquecido","actor":"Erudito errante","icon":"traveler","tone":"dark","origin":"Caderno junto a um marco",
		"intro":"Você encontra um caderno preso sob uma pedra. A assinatura é de {name}, um estudioso das inscrições antigas. Seu relato indica um santuário que emite um brilho inexplicável e pede que alguém o investigue; ele voltará ao marco.",
		"supply":"mana","prepare":"Preparar uma oferenda de mana conforme o caderno","lead":"Examinar o santuário por conta própria",
		"site":"Pedra que sussurra","discovery":"Símbolos pulsantes cercam uma pequena relíquia. O brilho se intensifica quando você se aproxima.",
		"check":"lore","test":"Interpretar os símbolos e liberar a relíquia","success":"A inscrição se apaga e a relíquia se solta.","failure":"A inscrição desperta uma corrente de energia, revelando outra pedra que ancora o selo.",
		"fight":"Defender o santuário da criatura atraída pelo brilho","detour":"Âncora do selo","detour_text":"Uma segunda inscrição mantém o ritual ativo. Há um caminho seguro pelas bordas do círculo.",
		"return_text":"{name} reconhece uma relíquia menor, anterior à fundação do Vale.",
		"share":"Confiar a relíquia aos estudiosos","keep":"Vender a relíquia a um colecionador",
		"good":"O santuário se aquietou. Os estudiosos guardam um relato do seu feito.","bad":"O colecionador pagou bem, mas os estudiosos perderam a peça necessária para decifrar o santuário.",
		"lost":"O brilho persistiu e afastou viajantes da trilha.","reward":"rune_fragment"
	},
	"hunter": {
		"title":"Pegadas interrompidas","actor":"Mateira inquieta","icon":"traveler","tone":"road",
		"intro":"{name} procura seu irmão, que saiu para caçar antes do amanhecer. Encontrou apenas uma ponta de flecha quebrada.",
		"supply":"health","prepare":"Oferecer uma poção para tratar o caçador","lead":"Seguir os rastros com cuidado",
		"site":"Abrigo improvisado","discovery":"Você encontra o caçador preso sob galhos e pedras. Ele está consciente, mas não consegue se mover.",
		"check":"survival","test":"Soltar os galhos e conduzi-lo em segurança","success":"O caçador recupera os movimentos e consegue seguir você.","failure":"Um galho cede, bloqueando a passagem mais curta. O caçador indica um caminho alternativo.",
		"fight":"Proteger o caçador da criatura atraída pelo sangue","detour":"Trilha do caçador","detour_text":"A trilha alternativa passa por pedras soltas e um pequeno declive.",
		"return_text":"{name} reencontra o irmão. Ambos agradecem por terem sobrevivido.",
		"share":"Dispensar parte da recompensa da família","keep":"Exigir uma recompensa maior pelo risco",
		"good":"A família passou a abrigar viajantes que atravessam a região.","bad":"A família voltou para casa, mas agora evita oferecer ajuda a estranhos.",
		"lost":"O caçador se machucou ainda mais tentando escapar sozinho.","reward":"health"
	},
	"night": {
		"title":"Uma voz após o crepúsculo","actor":"Vigia sem sono","icon":"traveler","tone":"night","origin":"Lanterna caída",
		"intro":"Uma lanterna apagada repousa junto à trilha. Há um bilhete do vigia {name}: um sino toca onde não há torre. Ele deixou a lanterna como sinal e voltará para buscar quem ajudar na investigação.",
		"supply":"torch","prepare":"Preparar uma tocha para seguir os sinais do vigia","lead":"Seguir o som na escuridão",
		"site":"Sino enterrado","discovery":"Um velho sino está semioculto na terra. Cordões e símbolos recentes revelam que alguém o usava para amedrontar viajantes.",
		"check":"lore","test":"Desmontar o mecanismo sem acionar os cordões","success":"Você revela o mecanismo e conserva suas provas.","failure":"O sino ecoa. Uma caixa de provas cai por uma abertura lateral.",
		"fight":"Afastar a criatura atraída pelos sinos","detour":"Abertura lateral","detour_text":"Os cordões passam por uma velha caixa esculpida. É possível contornar o mecanismo.",
		"return_text":"{name} observa as provas e percebe que o medo foi provocado de propósito.",
		"share":"Entregar as provas para tranquilizar os moradores","keep":"Guardar o mecanismo e cobrar por seu silêncio",
		"good":"O vigia esclareceu o mistério e os viajantes voltaram a usar a estrada.","bad":"O mistério persistiu nos rumores; os vigias ficaram desconfiados.",
		"lost":"O sino continuou a tocar. Viajantes passaram a evitar a região.","reward":"rune_fragment"
	},
	"cave": {
		"title":"O eco dos mineiros","actor":"Mineiro exausto","icon":"traveler","tone":"dark",
		"intro":"{name} saiu de uma galeria às pressas. Deixou para trás um saco de ferramentas e o mapa do caminho de volta.",
		"supply":"torch","prepare":"Oferecer uma tocha e combinar sinais","lead":"Seguir as marcas deixadas nas pedras",
		"site":"Ferramentas soterradas","discovery":"Entre rochas quebradas, você vê a ponta de uma bolsa. A galeria está instável.",
		"check":"survival","test":"Retirar a bolsa sem provocar um desabamento","success":"As ferramentas e o mapa foram recuperados.","failure":"Uma pedra desaba sobre a bolsa. Você enxerga uma passagem por trás dela.",
		"fight":"Expulsar a criatura que fez ninho entre as ferramentas","detour":"Passagem de serviço","detour_text":"A galeria lateral leva ao outro lado do desabamento.",
		"return_text":"{name} recupera seu mapa e pode voltar à superfície com segurança.",
		"share":"Devolver o material sem exigir tudo que ele tem","keep":"Cobrar parte do valor das ferramentas",
		"good":"O mapa foi compartilhado entre mineiros, reduzindo os acidentes.","bad":"O mineiro perdeu parte das ferramentas para pagar sua dívida.",
		"lost":"O mineiro ficou sem meios de trabalhar e outros se perderam na galeria.","reward":"copper"
	},
	"dispute": {
		"title":"Duas promessas","actor":"Mediador preocupado","icon":"traveler","tone":"road",
		"intro":"{name} tenta resolver uma disputa sobre um baú de suprimentos. Os dois donos se acusam, e ambos afirmam ter um comprovante.",
		"supply":"mana","prepare":"Oferecer suprimentos ao mediador enquanto ele reúne testemunhas","lead":"Investigar o baú e buscar documentos",
		"site":"Baú em disputa","discovery":"O baú contém dois recibos contraditórios. Um terceiro selo pode identificar o verdadeiro destinatário.",
		"check":"presence","test":"Convencer uma testemunha a revelar o que viu","success":"A testemunha explica como os recibos foram trocados.","failure":"A testemunha teme represálias e some; deixou um recibo escondido.",
		"fight":"Proteger os suprimentos da criatura que se aproximou","detour":"Esconderijo do recibo","detour_text":"O recibo foi guardado sob uma pedra marcada, além de entulho solto.",
		"return_text":"{name} compara as provas. O destino dos suprimentos agora está claro.",
		"share":"Resolver a disputa conforme as provas","keep":"Exigir parte dos suprimentos como pagamento",
		"good":"Os comerciantes voltaram a negociar e lembram de sua mediação.","bad":"A disputa acabou, mas o custo extra deixou uma das famílias ressentida.",
		"lost":"Os grupos romperam o acordo e os suprimentos se perderam.","reward":"health"
	},
	"favor": {
		"title":"Uma promessa cumprida","actor":"Viajante conhecido","icon":"traveler","tone":"followup",
		"intro":"{name} reconhece você: a notícia de sua ajuda em «{past}» chegou longe. Uma remessa de agradecimento sumiu durante o percurso.",
		"supply":"torch","prepare":"Oferecer uma tocha e procurar a remessa juntos","lead":"Procurar o presente perdido",
		"site":"Remessa escondida","discovery":"Um pacote foi escondido para protegê-lo de saqueadores. O selo da pessoa que você ajudou está intacto.",
		"check":"survival","test":"Recuperar a remessa sem estragar os presentes","success":"O pacote sai intacto de seu esconderijo.","failure":"O pacote desliza para uma cavidade próxima.",
		"fight":"Afastar a criatura que rondava o presente","detour":"Cavidade próxima","detour_text":"A remessa pode ser alcançada por uma rota alternativa.",
		"return_text":"{name} agradece outra vez e encontra o destinatário no lacre: você.",
		"share":"Compartilhar o presente com quem precisa","keep":"Aceitar o presente integralmente",
		"good":"Sua bondade inspirou outros viajantes.","bad":"Você recebeu o presente completo; os viajantes perceberam sua preferência por pagamento.",
		"lost":"A remessa se perdeu e a viagem foi em vão.","reward":"rune_fragment"
	},
	"debt": {
		"title":"O preço de uma escolha","actor":"Viajante ressentido","icon":"traveler","tone":"followup",
		"intro":"{name} ouviu falar do pagamento exigido em «{past}». Uma família precisou deixar suprimentos na estrada para cobrir a dívida; pede que você os recupere.",
		"supply":"health","prepare":"Oferecer uma poção como gesto de boa vontade","lead":"Investigar a carga abandonada",
		"site":"Suprimentos perdidos","discovery":"O fardo da família contém remédios e documentos, mas está preso em meio aos destroços.",
		"check":"presence","test":"Negociar o acesso aos suprimentos e recuperá-los","success":"Você consegue recuperar o fardo e os documentos.","failure":"Um desentendimento atrasa o resgate; a carga é deslocada para outro ponto.",
		"fight":"Proteger o fardo de uma criatura faminta","detour":"Carga deslocada","detour_text":"O fardo ficou preso em um caminho mais estreito. É possível contorná-lo.",
		"return_text":"{name} espera sua decisão sobre a devolução dos suprimentos.",
		"share":"Devolver a carga e reparar a dívida moral","keep":"Ficar com parte da carga recuperada",
		"good":"A família aceitou o gesto e começou a recuperar a confiança.","bad":"A família divulgou sua segunda exigência. A desconfiança cresceu.",
		"lost":"A família perdeu o que restava de seus suprimentos.","reward":"health"
	},
	"fallout": {
		"title":"Consequências na estrada","actor":"Socorrista cansado","icon":"traveler","tone":"followup",
		"intro":"{name} conta que o episódio «{past}» ficou sem solução. Alguém tentou resolver sozinho e deixou um pedido de socorro.",
		"supply":"health","prepare":"Entregar uma poção ao socorrista","lead":"Buscar a pessoa que deixou o pedido",
		"site":"Pedido de socorro","discovery":"Há sinais de luta e pegadas recentes. Uma pessoa está presa a poucos passos dali.",
		"check":"survival","test":"Seguir as pegadas e conduzir a pessoa em segurança","success":"Você alcança a pessoa e a ajuda a sair.","failure":"O caminho desmorona. Ela aponta uma rota pela encosta.",
		"fight":"Afastar a criatura que a impede de sair","detour":"Encosta estreita","detour_text":"A pessoa aguarda você contornar as pedras.",
		"return_text":"{name} recebe quem foi resgatado e agradece pela segunda chance.",
		"share":"Ajudar sem exigir o pagamento completo","keep":"Cobrar a recompensa pelo resgate",
		"good":"A situação anterior foi finalmente resolvida. A região respira aliviada.","bad":"O resgate ocorreu, mas o ressentimento pela história anterior permaneceu.",
		"lost":"O socorrista desistiu da busca. A região continuou mais perigosa.","reward":"health"
	}
}

static func fresh(seed_value: int) -> Dictionary:
	return {"seed":clampi(seed_value,1,1000000000),"serial":0,"remaining":20,"recent":[],"active":{},"history":[],"regions":{},"completed":0,"abandoned":0}

static func rng(data: Dictionary, salt: int=0) -> RandomNumberGenerator:
	var result:=RandomNumberGenerator.new()
	result.seed=int(data.seed)*1000003 + int(data.serial)*7919 + salt*101
	return result

static func fill(text: String, a: Dictionary) -> String:
	return text.replace("{name}",str(a.get("name","Viajante"))).replace("{past}",str(a.get("past","um encontro anterior")))

static func region(data: Dictionary, id: String) -> Dictionary:
	return data.get("regions",{}).get(id,{"trust":0,"peril":0,"pending":{},"last":""})

static func select(data: Dictionary, map: Dictionary, night: bool, random: RandomNumberGenerator) -> String:
	var key: String=map.get("root_region",map.id)
	var memory: Dictionary=region(data,key)
	var pending: Dictionary=memory.get("pending",{})
	if SCENES.has(pending.get("kind","")):
		return pending.kind
	var underground: bool=map.get("weather","")=="cave"
	var choices:Array=["cave","shrine","hunter","courier"] if underground else ["caravan","courier","hunter","dispute","shrine"]
	if map.get("weather","") in ["ash","storm","fog"]: choices.append("shrine")
	if night and not underground: choices.append_array(["night","night","night"])
	if int(memory.peril)>=3: choices.append_array(["hunter","cave" if underground else "caravan"])
	# Avoid repeating the most recent situation within that region.
	if str(memory.last) in choices:
		choices=choices.filter(func(id): return id!=memory.last)
	return str(choices[random.randi_range(0,choices.size()-1)])

static func stage_title(a: Dictionary) -> String:
	match a.get("stage",""):
		"offer": return "Encontro"
		"site": return "Seguir a pista"
		"combat": return "Vencer a ameaça"
		"detour": return "Complicação"
		"return": return "Tomar a decisão"
	return ""

static func marker(a: Dictionary) -> Dictionary:
	if a.is_empty(): return {}
	var stage: String=a.stage
	var loc: Dictionary=a.origin if stage in ["offer","return"] else (a.detour if stage=="detour" else a.site)
	var scene: Dictionary=SCENES[a.kind]
	var object_origin: bool=stage=="offer" and scene.has("origin")
	var name: String=scene.origin if object_origin else (scene.actor+" · "+a.name if stage in ["offer","return"] else (scene.detour if stage=="detour" else scene.site))
	return {"id":"adventure-site","kind":"adventure","x":loc.x,"y":loc.y,"stage":stage,"name":name,"person":stage in ["offer","return"] and not object_origin,"scene_kind":a.kind,"character":a.name,"adventure_id":a.id}

static func bounded(value: Variant,lo:int,hi:int) -> int:
	if not (value is int or value is float) or not is_finite(float(value)): return lo
	return clampi(int(value),lo,hi)

static func dice(data: Dictionary, a: Dictionary, bonus:int, difficulty:int) -> Dictionary:
	var random:=rng(data,43)
	var die:int=random.randi_range(1,20)
	return {"die":die,"bonus":bonus,"dc":difficulty,"success":die+bonus>=difficulty}

static func record_outcome(data: Dictionary, a: Dictionary, result: String) -> Dictionary:
	var mem: Dictionary=region(data,a.region).duplicate(true)
	var scene: Dictionary=SCENES[a.kind]
	var text: String=scene.lost
	if result=="good":
		mem.trust=clampi(int(mem.trust)+3+(1 if a.get("prepared",false) else 0),-20,20)
		mem.peril=maxi(0,int(mem.peril)-2)
		data.completed+=1
		text=scene.good
	elif result=="profit":
		mem.trust=maxi(-20,int(mem.trust)-2)
		mem.peril=mini(20,int(mem.peril)+2)
		data.completed+=1
		text=scene.bad
	else:
		mem.trust=maxi(-20,int(mem.trust)-1)
		mem.peril=mini(20,int(mem.peril)+3)
		data.abandoned+=1
	mem.last=a.kind
	# A sequel remembers the actor and prior story; do not recursively chain
	# sequel after sequel, so the world can develop unrelated situations too.
	mem.pending={} if scene.tone=="followup" else {"kind":{"good":"favor","profit":"debt","lost":"fallout"}[result],"name":a.name,"past":scene.title}
	data.regions[a.region]=mem
	var history: Dictionary={"title":scene.title,"kind":a.kind,"map":a.map,"region":a.region,"name":a.name,"result":result,"text":text,"method":a.get("method",""),"past":a.get("past",""),"roll":a.get("roll",{}).duplicate(true),"id":a.id}
	data.history.push_front(history)
	if data.history.size()>HISTORY_LIMIT: data.history.resize(HISTORY_LIMIT)
	data.active={}
	var random:=rng(data,79)
	data.remaining=random.randi_range(35,65)
	data.recent=[]
	return history
