extends RefCounted
## The director combines authored situations with real locations and persistent
## consequences. No network, model inference, or real-time clock dependency.

const HISTORY_LIMIT = 48
const RECENT_STEPS = 96
const FIRST_DELAY = 72
const MIN_DELAY = 150
const MAX_DELAY = 240
const ANCHORS = {"city_relief":[24,33],"city_ledger":[6,45],"harbor_mooring":[35,18],"harbor_manifest":[28,22],"capital_archive":[47,33],"capital_infirmary":[32,33]}
const SOCIAL_MAPS = ["village","harbor","capital","forest","cave","desert","mountains"]
const MAP_SCENES = {
	"auroral_reach":["era_aurora"],
	"saffron_coast":["era_cistern"],
	"conclave":["era_treaty"],
	"verdant_sanctum":["secret_seed"],
	"ashen_catacomb":["secret_crown"],
	"echo_grotto":["depth_echo"],
	"fracture_ways":["depth_fracture"],
	"silent_abyss":["depth_lantern"],
	"village": ["city_relief","city_ledger","caravan","courier","dispute","night"],
	"harbor": ["harbor_mooring","harbor_manifest","caravan","courier","dispute","night"],
	"capital": ["capital_archive","capital_infirmary","caravan","courier","dispute","night"],
	"cave": ["mine_support","cave"],
	"amber_galleries": ["amber_imprint"],
	"root_lake": ["root_pulse"],
	"root_vault": ["root_collapse"],
	"underrealm": ["blind_marker"],
	"forest": ["forest_tracks","forest_vow","hunter","shrine","night"],
	"marsh": ["marsh_bell","marsh_bog"],
	"ruins": ["ruins_decree"],
	"valdren_library": ["library_margins"],
	"valdren_observatory": ["observatory_alignment"],
	"sanctuary": ["sanctuary_memorial"],
	"crypt": ["crypt_vigil"],
	"eclipse_ossuary": ["ossuary_order"],
	"eclipse_vault": ["vault_cipher"],
	"desert": ["desert_shadow","desert_column","caravan","courier"],
	"mountains": ["mountain_shelter","caravan","hunter"],
	"frosthold": ["frosthold_oath"],
	"frozen_depths": ["ice_fracture"],
	"isles": ["isles_keel"],
	"tide_tunnel": ["tide_current"],
	"aurora_cistern": ["cistern_gate"],
	"volcano": ["volcano_vent"],
	"eclipse": ["eclipse_echo"],
	"citadel": ["citadel_signal"],
	"citadel_reliquary": ["reliquary_fissure"],
	"home": [],
}
const NAMES = ["Iria", "Mael", "Soren", "Nara", "Edrin", "Liora", "Varek", "Talia", "Rovan", "Selene", "Odran", "Mira", "Daren", "Neris", "Valen", "Elara"]
const SCENES = {
	"era_aurora":{"title":"O cobre que canta","actor":"Torre de cobre","icon":"traveler","tone":"local","flow":"inspect","intro":"O vento atravessa uma torre. As placas gravadas lembram os antigos acordos dos clãs.","supply":"mana","reward":"rune_fragment","test":"Ler a vibração das placas","prepare":"Revelar as inscrições","check":"lore","good":"Você registra o juramento dos clãs.","bad":"Você registra o juramento dos clãs.","lost":"O vento encobre os sinais.","failure":"O vento encobre os sinais.","origin":"Torre de cobre"},
	"era_cistern":{"title":"O pacto das águas","actor":"Canal esculpido","icon":"traveler","tone":"local","flow":"inspect","intro":"Os relevos da cisterna indicam como as casas dividiam a água antes da seca.","supply":"torch","reward":"copper","test":"Ler os relevos","prepare":"Iluminar os canais","check":"lore","good":"Você encontra o antigo acordo de partilha.","bad":"Você encontra o antigo acordo de partilha.","lost":"A areia encobre os sinais.","failure":"A areia encobre os sinais.","origin":"Canal esculpido"},
	"era_treaty":{"title":"A assinatura apagada","actor":"Tabuleta partida","icon":"traveler","tone":"local","flow":"inspect","intro":"Uma tabuleta contém os nomes dos representantes que propuseram a vigília transoceânica.","supply":"mana","reward":"rune_fragment","test":"Restaurar a leitura","prepare":"Canalizar mana na tabuleta","check":"lore","good":"O tratado ganha uma testemunha contemporânea.","bad":"O tratado ganha uma testemunha contemporânea.","lost":"A Bruma apaga os sinais.","failure":"A Bruma apaga os sinais.","origin":"Tabuleta partida"},
	"secret_seed":{"title":"A semente do Eclipse","actor":"Nicho de sementes","icon":"traveler","tone":"local","flow":"inspect","intro":"Uma semente repousa num nicho coberto de seiva cristalizada.","supply":"mana","reward":"herb","test":"Investigar as camadas de seiva","prepare":"Revelar os anéis de crescimento com mana","check":"lore","good":"A semente preservou marcas do bosque anterior ao Eclipse.","bad":"A semente preservou marcas do bosque anterior ao Eclipse.","lost":"A resina encobre os sinais.","failure":"A resina encobre os sinais.","origin":"Nicho de sementes"},
	"secret_crown":{"title":"O último juramento do rei","actor":"Inscrição real","icon":"traveler","tone":"local","flow":"inspect","intro":"Uma coroa de pedra cobre uma inscrição que sobrevivia às cinzas.","supply":"torch","reward":"rune_fragment","test":"Decifrar a inscrição","prepare":"Iluminar o brasão","check":"lore","good":"O rei jurou preservar a memória dos que resistiram ao Eclipse.","bad":"O rei jurou preservar a memória dos que resistiram ao Eclipse.","lost":"As cinzas ocultam o juramento.","failure":"As cinzas ocultam o juramento.","origin":"Inscrição real"},

	"depth_echo": {"title": "O eco dos mineiros", "actor": "Parede marcada", "icon": "traveler", "tone": "local", "flow": "inspect", "intro": "Um conjunto de riscos indica quantos ecos restam até o lago.", "supply": "torch", "reward": "iron_ore", "test": "Decifrar os riscos", "prepare": "Iluminar os sinais", "check": "lore", "good": "Você registra o caminho de retorno.", "bad": "Você registra o caminho de retorno.", "lost": "O eco encobre os sinais.", "failure": "O eco encobre os sinais.", "origin": "Parede marcada"},
	"depth_fracture": {"title": "O veio comprimido", "actor": "Veio de quartzo", "icon": "traveler", "tone": "local", "flow": "inspect", "intro": "A rocha pulsa ao redor de uma antiga braçadeira de Valdren.", "supply": "wood", "reward": "rune_fragment", "test": "Examinar as rachaduras", "prepare": "Firmar a braçadeira", "check": "lore", "good": "A antiga contenção permanece estável.", "bad": "A antiga contenção permanece estável.", "lost": "O veio vibra e a leitura se perde.", "failure": "O veio vibra e a leitura se perde.", "origin": "Veio de quartzo"},
	"depth_lantern": {"title": "A lanterna apagada", "actor": "Lanterna de pedra", "icon": "traveler", "tone": "local", "flow": "inspect", "intro": "Uma lanterna sem óleo guarda um sinal do antigo Portão do Silêncio.", "supply": "torch", "reward": "rune_fragment", "test": "Interpretar o símbolo", "prepare": "Acender uma tocha junto à lanterna", "check": "lore", "good": "Você registra o símbolo dos cartógrafos.", "bad": "Você registra o símbolo dos cartógrafos.", "lost": "As sombras escondem a gravação.", "failure": "As sombras escondem a gravação.", "origin": "Lanterna de pedra"},
	"city_relief": {"title": "A mesa dos viajantes","actor": "Auxiliar da estalagem","icon": "traveler","tone": "local","flow": "aid","intro": "Uma auxiliar da Lanterna organiza uma mesa para viajantes que perderam seus suprimentos na Mina do Breu. Faltam remédios para quem chega ferido.","supply": "health","reward": "herb","test": "Doar uma poção","prepare": "Ajudar a preparar e distribuir as refeições","check": "lore","good": "A estalagem acolhe os viajantes. Uma mineira agradece pela ajuda.","bad": "A estalagem acolhe os viajantes. Uma mineira agradece pela ajuda.","lost": "A mesa ficou sem os remédios necessários.","failure": "A mesa ficou sem os remédios necessários."},
	"city_ledger": {"title": "O livro do mercado","actor": "Escrivã do mercado","icon": "traveler","tone": "local","flow": "puzzle","intro": "A escriba apresenta um livro de contas: Garrik recebeu menos cobre do que o Mercado dos Coletores registrou. Há duas somas incompatíveis. O registro informa: saíram 18 sacos; 5 foram devolvidos e 2 entregues à armeira. Garrik recebeu o restante. Quantos?","supply": "mana","reward": "copper","test": "Conferir as somas e as marcas dos sacos","prepare": "Usar uma poção de mana e decifrar o registro com atenção","check": "presence","good": "Você identifica o erro sem acusar nenhum comerciante injustamente.","bad": "Você identifica o erro sem acusar nenhum comerciante injustamente.","lost": "As marcas estão borradas; o erro permanece sem explicação.","failure": "As marcas estão borradas; o erro permanece sem explicação.","answers": ["9 sacos","11 sacos","13 sacos"],"correct": 1},
	"harbor_mooring": {"title": "O cabo antes da maré","actor": "Mestre de embarcação","icon": "traveler","tone": "local","flow": "aid","intro": "Um barco de pesca perdeu uma amarra. A maré sobe, e o mestre precisa prender a proa antes que ela bata no cais.","supply": "wood","reward": "fish","test": "Ceder madeira para uma cunha de amarração","prepare": "Ajudar a prender o barco com as cordas disponíveis","check": "lore","good": "O barco permanece seguro e os pescadores dividem a captura.","bad": "O barco permanece seguro e os pescadores dividem a captura.","lost": "O barco ficou exposto à maré.","failure": "O barco ficou exposto à maré."},
	"harbor_manifest": {"title": "Os nomes do manifesto","actor": "Livro de carga","icon": "traveler","tone": "local","flow": "puzzle","intro": "Um manifesto resgatado de um navio menciona a frota que tomou o sétimo selo. As datas não coincidem com as crônicas do porto. O manifesto diz: a frota saiu um dia antes da maré cheia; a pérola só foi registrada depois da chegada aos recifes. Qual fato pode ser provado?","supply": "mana","reward": "rune_fragment","test": "Cruzar os símbolos com as crônicas da Maré","prepare": "Usar mana para examinar os sinais esmaecidos","check": "lore","good": "O manifesto confirma que os capitães esconderam a origem da Pérola da Maré.","bad": "O manifesto confirma que os capitães esconderam a origem da Pérola da Maré.","lost": "A umidade destruiu parte do registro.","failure": "A umidade destruiu parte do registro.","origin": "Livro de carga","answers": ["A pérola estava com a frota antes da saída","A pérola foi registrada depois da chegada aos recifes","O selo jamais saiu do altar"],"correct": 1},
	"capital_archive": {"title": "Uma lacuna em Valdren","actor": "Escrivão da Vigília","icon": "traveler","tone": "local","flow": "puzzle","intro": "O arquivo da Vigília tem duas versões da noite do Eclipse. Uma lista de decretos permite saber quais ordens foram emitidas antes da queda. As ordens são numeradas: 6 inicia a sincronização, 8 ordena interrompê-la e 9 relata a ruptura. Qual ordem imediatamente antecede a ruptura?","supply": "mana","reward": "rune_fragment","test": "Confrontar os decretos e a cronologia","prepare": "Usar mana para revelar as anotações apagadas","check": "lore","good": "As ordens comprovam que a ruptura começou no coração da cidadela.","bad": "As ordens comprovam que a ruptura começou no coração da cidadela.","lost": "Você não identifica qual decreto foi alterado.","failure": "Você não identifica qual decreto foi alterado.","answers": ["A ordem de mobilização","A ordem de refúgio","A ordem de interromper a sincronização"],"correct": 2},
	"capital_infirmary": {"title": "A enfermaria da Vigília","actor": "Ajudante dos guardas","icon": "traveler","tone": "local","flow": "aid","intro": "Uma patrulha que voltou das criptas precisa de atendimento. A enfermaria está sem poções suficientes para o turno.","supply": "health","reward": "herb","test": "Entregar uma poção aos guardas","prepare": "Trabalhar na triagem dos feridos","check": "lore","good": "A fila de feridos diminui sem que ninguém seja deixado para trás.","bad": "A fila de feridos diminui sem que ninguém seja deixado para trás.","lost": "A enfermaria continua sobrecarregada.","failure": "A enfermaria continua sobrecarregada."},
	"mine_support": {"title": "Escoras sob pressão","actor": "Viga rachada","icon": "traveler","tone": "local","flow": "hazard","intro": "Uma escora de madeira range sob o teto da Mina do Breu. A galeria ainda é usada pelos mineiros do Vale; um desabamento cortaria a saída.","supply": "wood","reward": "copper","test": "Avaliar a pressão e reposicionar a viga","prepare": "Ceder madeira e reforçar a escora","check": "survival","good": "A galeria se estabiliza; ficam marcas de picareta de Valdren na rocha.","bad": "A galeria se estabiliza; ficam marcas de picareta de Valdren na rocha.","lost": "A viga se parte e você precisa recuar entre pedras.","failure": "A viga se parte e você precisa recuar entre pedras.","origin": "Viga rachada"},
	"amber_imprint": {"title": "A vida dentro do âmbar","actor": "Veio de âmbar","icon": "traveler","tone": "local","flow": "inspect","intro": "Dentro de um bloco de âmbar há a silhueta intacta de um inseto ancestral. O cristal pulsa como os registros das escavações de Valdren descreviam.","supply": "mana","reward": "copper","test": "Examinar a ressonância do cristal","prepare": "Usar mana para medir as pulsações","check": "lore","good": "A ressonância confirma que a energia do primeiro selo reanimou a fauna.","bad": "A ressonância confirma que a energia do primeiro selo reanimou a fauna.","lost": "Você perde a frequência antes de registrá-la.","failure": "Você perde a frequência antes de registrá-la.","origin": "Veio de âmbar"},
	"root_pulse": {"title": "O pulso de Nharok","actor": "Raiz luminosa","icon": "traveler","tone": "local","flow": "puzzle","intro": "A raiz que mergulha no lago pulsa junto da água. Ela conduz a energia da primeira âncora; uma fissura começa a separar a fibra da pedra. Um desenho antigo mostra as setas: rocha → raiz → lago. A fissura está entre raiz e lago. O que deve permanecer ligado?","supply": "mana","reward": "rune_fragment","test": "Ler a direção do pulso na raiz","prepare": "Canalizar mana para reparar a junção","check": "lore","good": "Você restabelece o fluxo local sem perturbar o Coração da Rocha.","bad": "Você restabelece o fluxo local sem perturbar o Coração da Rocha.","lost": "A raiz perde brilho e a leitura se torna impossível.","failure": "A raiz perde brilho e a leitura se torna impossível.","origin": "Raiz luminosa","answers": ["Rocha e lago sem a raiz","A raiz ao lago, mantendo o fluxo desde a rocha","O lago isolado das raízes"],"correct": 1},
	"root_collapse": {"title": "O nó das raízes","actor": "Raízes comprimidas","icon": "traveler","tone": "local","flow": "hazard","intro": "Duas raízes cresceram dentro de uma antiga passagem de serviço. A pressão deslocou pedras que protegem um veio secundário do selo.","supply": "wood","reward": "copper","test": "Aliviar a pressão sem ferir as raízes","prepare": "Usar madeira para calçar as pedras","check": "survival","good": "A pressão diminui; a conexão entre mina e bosque continua preservada.","bad": "A pressão diminui; a conexão entre mina e bosque continua preservada.","lost": "Uma pedra se solta durante a tentativa.","failure": "Uma pedra se solta durante a tentativa.","origin": "Raízes comprimidas"},
	"blind_marker": {"title": "A marca sem luz","actor": "Pedra gravada","icon": "traveler","tone": "local","flow": "inspect","intro": "A marca de um explorador termina em três riscos. Mais abaixo, as rochas vivas vibram sem luz: o sinal pode orientar a volta de futuras expedições.","supply": "torch","reward": "iron_ore","test": "Distinguir os riscos pela textura","prepare": "Acender uma tocha para completar o mapa da galeria","check": "lore","good": "Você identifica a direção da galeria segura e preserva a marca.","bad": "Você identifica a direção da galeria segura e preserva a marca.","lost": "A vibração impede a leitura dos riscos.","failure": "A vibração impede a leitura dos riscos.","origin": "Pedra gravada"},
	"forest_tracks": {"title": "A trilha rompida","actor": "Rastros de animais","icon": "traveler","tone": "local","flow": "hunt","intro": "Perto de uma trilha de peregrinos, um predador rondou as árvores e expulsou animais menores. Os rastros são recentes; a ameaça pode ser afastada.","supply": "health","reward": "fang","test": "Confrontar o animal que ameaça a trilha","prepare": "","check": "survival","good": "Os animais voltaram a circular pela trilha de peregrinos.","bad": "Os animais voltaram a circular pela trilha de peregrinos.","lost": "A trilha permaneceu perigosa.","failure": "A trilha permaneceu perigosa.","origin": "Rastros de animais","site": "Rastros de animais","discovery": "Os rastros se concentram aqui. Prepare suas armas antes de provocar a criatura.","fight": "Confrontar o animal que ameaça a trilha","species": ["wild_boar","wolf"]},
	"forest_vow": {"title": "O voto dos druidas","actor": "Estela dos druidas","icon": "traveler","tone": "local","flow": "inspect","intro": "Uma estela coberta de raízes contém um voto de proteção a Vyrna. O texto distingue peregrinos de invasores, antes da corrupção.","supply": "mana","reward": "herb","test": "Interpretar os símbolos druidas","prepare": "Canalizar mana para revelar as letras","check": "lore","good": "O antigo voto revela que Vyrna foi criada para proteger, não caçar.","bad": "O antigo voto revela que Vyrna foi criada para proteger, não caçar.","lost": "Os símbolos permanecem indecifráveis.","failure": "Os símbolos permanecem indecifráveis.","origin": "Estela dos druidas"},
	"marsh_bell": {"title": "O nome dos afogados","actor": "Sino submerso","icon": "traveler","tone": "local","flow": "inspect","intro": "A borda de um sino emerge da lama. Os nomes gravados são de famílias da cidade que afundou quando o terceiro selo rompeu.","supply": "mana","reward": "rune_fragment","test": "Copiar os nomes e identificar o selo","prepare": "Usar mana para revelar as inscrições sob o lodo","check": "lore","good": "Você preserva os nomes e a memória da cidade desaparecida.","bad": "Você preserva os nomes e a memória da cidade desaparecida.","lost": "A lama encobre a inscrição antes da leitura.","failure": "A lama encobre a inscrição antes da leitura.","origin": "Sino submerso"},
	"marsh_bog": {"title": "O chão que respira","actor": "Lama instável","icon": "traveler","tone": "local","flow": "hazard","intro": "Bolhas rompem o chão ao redor de uma passagem inundada. A terra pode ceder sob o peso de um viajante.","supply": "wood","reward": "herb","test": "Testar a firmeza e marcar um caminho","prepare": "Usar madeira para firmar a margem","check": "survival","good": "Uma passagem estável fica assinalada para quem atravessar o pântano.","bad": "Uma passagem estável fica assinalada para quem atravessar o pântano.","lost": "A margem cede durante a tentativa.","failure": "A margem cede durante a tentativa.","origin": "Lama instável"},
	"ruins_decree": {"title": "O último decreto","actor": "Placa de bronze","icon": "traveler","tone": "local","flow": "inspect","intro": "Uma placa caída de Valdren registra a ordem de mobilização da guarda real. A última linha foi raspada depois do Eclipse.","supply": "mana","reward": "rune_fragment","test": "Interpretar os vestígios do decreto","prepare": "Usar mana para revelar o texto raspado","check": "lore","good": "Você descobre que parte da guarda tentou desobedecer às ordens dos reis.","bad": "Você descobre que parte da guarda tentou desobedecer às ordens dos reis.","lost": "O bronze está danificado demais para leitura completa.","failure": "O bronze está danificado demais para leitura completa.","origin": "Placa de bronze"},
	"library_margins": {"title": "Nas margens dos códices","actor": "Folha de pergaminho","icon": "traveler","tone": "local","flow": "inspect","intro": "Entre os escombros do arquivo, uma folha contém as notas de um escriba sobre o custo de manipular os selos.","supply": "mana","reward": "rune_fragment","test": "Decifrar as anotações do escriba","prepare": "Canalizar mana para recuperar a tinta","check": "lore","good": "O texto mostra que os escribas avisaram a corte sobre o risco.","bad": "O texto mostra que os escribas avisaram a corte sobre o risco.","lost": "A tinta se desmancha antes que possa copiá-la.","failure": "A tinta se desmancha antes que possa copiá-la.","origin": "Folha de pergaminho"},
	"observatory_alignment": {"title": "O céu interrompido","actor": "Disco de observação","icon": "traveler","tone": "local","flow": "puzzle","intro": "Um disco de observação aponta para o momento em que os nove selos deveriam ser sincronizados. A graduação foi movida à força. A placa diz: alinhar primeiro a Lua; depois a Estrela; por último o Sol. Qual é a ordem correta?","supply": "mana","reward": "rune_fragment","test": "Reconstituir o alinhamento original","prepare": "Usar mana para fixar o disco e ler as marcas","check": "lore","good": "O disco revela que a sincronização foi interrompida deliberadamente.","bad": "O disco revela que a sincronização foi interrompida deliberadamente.","lost": "A posição antiga perdeu-se entre as marcações.","failure": "A posição antiga perdeu-se entre as marcações.","origin": "Disco de observação","answers": ["Lua · Estrela · Sol","Sol · Lua · Estrela","Estrela · Sol · Lua"],"correct": 0},
	"sanctuary_memorial": {"title": "Os que resistiram","actor": "Mural votivo","icon": "traveler","tone": "local","flow": "inspect","intro": "Um mural de oferendas registra peregrinos que protegeram a primeira prisão. Algumas inscrições foram cobertas por fuligem.","supply": "torch","reward": "rune_fragment","test": "Identificar os símbolos dos antigos defensores","prepare": "Usar a luz de uma tocha para copiar os nomes","check": "lore","good": "Você recupera os nomes dos peregrinos esquecidos.","bad": "Você recupera os nomes dos peregrinos esquecidos.","lost": "A fuligem torna impossível distinguir as últimas inscrições.","failure": "A fuligem torna impossível distinguir as últimas inscrições.","origin": "Mural votivo"},
	"crypt_vigil": {"title": "Um juramento funerário","actor": "Urna lacrada","icon": "traveler","tone": "local","flow": "inspect","intro": "Uma urna traz o brasão dos soldados mortos no Eclipse. Uma inscrição pede que o descanso dos guardas não seja profanado.","supply": "mana","reward": "rune_fragment","test": "Ler o juramento sem abrir a urna","prepare": "Canalizar mana para revelar o brasão intacto","check": "lore","good": "O juramento confirma a tentativa da guarda de encerrar a ruptura.","bad": "O juramento confirma a tentativa da guarda de encerrar a ruptura.","lost": "O brasão permanece oculto.","failure": "O brasão permanece oculto.","origin": "Urna lacrada"},
	"ossuary_order": {"title": "A ordem dos ossos","actor": "Insígnia funerária","icon": "traveler","tone": "local","flow": "puzzle","intro": "Uma insígnia entre os ossos da guarda tem a mesma marca das ordens seladas de Valdren. Ela identifica o batalhão deixado para trás. O batalhão da Torre usava um escudo; o da Ponte, dois círculos; o do Portão, uma espada. A insígnia mostra dois círculos. De que batalhão veio?","supply": "mana","reward": "rune_fragment","test": "Reconstruir a identificação do batalhão","prepare": "Canalizar mana para ler a insígnia corroída","check": "lore","good": "A insígnia liga os mortos à defesa desesperada do quarto selo.","bad": "A insígnia liga os mortos à defesa desesperada do quarto selo.","lost": "Parte do metal se desfez antes da leitura.","failure": "Parte do metal se desfez antes da leitura.","origin": "Insígnia funerária","answers": ["Da Torre","Da Ponte","Do Portão"],"correct": 1},
	"vault_cipher": {"title": "A cifra de Aurelion","actor": "Estante de pedra","icon": "traveler","tone": "local","flow": "puzzle","intro": "Um fragmento de códice preserva a cifra do último arquivista. Ele separou a instrução de proteção da fórmula que poderia abrir a prisão. No fragmento, o arquivista escreveu: as linhas com símbolo de escudo protegem; as com chave abrem. Qual linha deve ser copiada?","supply": "mana","reward": "rune_fragment","test": "Decifrar apenas o texto de proteção","prepare": "Usar mana para copiar a cifra sem violá-la","check": "lore","good": "A proteção fica compreendida; a fórmula perigosa permanece intacta.","bad": "A proteção fica compreendida; a fórmula perigosa permanece intacta.","lost": "As letras se embaralham e a cifra fica ilegível.","failure": "As letras se embaralham e a cifra fica ilegível.","origin": "Estante de pedra","answers": ["As linhas marcadas com chave","Toda a fórmula","A linha marcada com escudo"],"correct": 2},
	"desert_shadow": {"title": "O abrigo das dunas","actor": "Guia de caravana","icon": "traveler","tone": "local","flow": "aid","intro": "Um guia encontrou a sombra de uma coluna antiga, mas seus companheiros estão exaustos pelo calor. Ele prepara um abrigo temporário.","supply": "health","reward": "rune_fragment","test": "Ceder suprimentos ao grupo","prepare": "Ajudar a estender o abrigo e organizar o repouso","check": "lore","good": "A caravana pode retomar a rota sem perder seus viajantes.","bad": "A caravana pode retomar a rota sem perder seus viajantes.","lost": "A caravana continua exposta ao calor.","failure": "A caravana continua exposta ao calor."},
	"desert_column": {"title": "A coluna da tempestade","actor": "Coluna soterrada","icon": "traveler","tone": "local","flow": "inspect","intro": "O vento desenterrou uma coluna que retinha a tempestade do quinto selo. As marcas indicam que comerciantes removeram uma peça essencial.","supply": "mana","reward": "rune_fragment","test": "Copiar as marcas deixadas pela remoção","prepare": "Canalizar mana para revelar o encaixe original","check": "lore","good": "A inscrição explica por que a tempestade começou após a escavação.","bad": "A inscrição explica por que a tempestade começou após a escavação.","lost": "O vento encobre as marcas antes da leitura.","failure": "O vento encobre as marcas antes da leitura.","origin": "Coluna soterrada"},
	"mountain_shelter": {"title": "A chama do abrigo","actor": "Viajante encasacado","icon": "traveler","tone": "local","flow": "aid","intro": "Um viajante tenta manter um pequeno abrigo aquecido antes de continuar pela cordilheira. A lenha está acabando.","supply": "wood","reward": "health","test": "Ceder madeira para manter o fogo","prepare": "Ajudar a isolar o abrigo contra o vento","check": "lore","good": "O abrigo continua utilizável para os viajantes da cordilheira.","bad": "O abrigo continua utilizável para os viajantes da cordilheira.","lost": "A tempestade apaga o fogo.","failure": "A tempestade apaga o fogo."},
	"frosthold_oath": {"title": "A promessa do inverno","actor": "Laje glacial","icon": "traveler","tone": "local","flow": "inspect","intro": "No mausoléu, uma laje preserva a promessa de que o calor jamais alcançaria o sexto selo. O texto antecede a obsessão de Iskarn.","supply": "mana","reward": "rune_fragment","test": "Ler as palavras sob o gelo","prepare": "Canalizar mana para destacar as runas","check": "lore","good": "O texto distingue o antigo dever do guardião de sua atual obsessão.","bad": "O texto distingue o antigo dever do guardião de sua atual obsessão.","lost": "O gelo torna a gravação ilegível.","failure": "O gelo torna a gravação ilegível.","origin": "Laje glacial"},
	"ice_fracture": {"title": "A fissura no núcleo","actor": "Fissura glacial","icon": "traveler","tone": "local","flow": "hazard","intro": "O gelo estala ao redor de uma fissura secundária. O pulso do núcleo de Iskarn torna a travessia instável.","supply": "wood","reward": "rune_fragment","test": "Avaliar a fissura e aliviar a pressão","prepare": "Usar madeira para firmar a borda sem aquecer o gelo","check": "survival","good": "A fissura fica estável sem ameaçar a prisão glacial.","bad": "A fissura fica estável sem ameaçar a prisão glacial.","lost": "O gelo cede e você recua ferido.","failure": "O gelo cede e você recua ferido.","origin": "Fissura glacial"},
	"isles_keel": {"title": "A quilha da frota","actor": "Destroço naval","icon": "traveler","tone": "local","flow": "inspect","intro": "Uma prancha traz a marca da frota que roubou o sétimo selo. As marcas de calafetagem escondem um nome gravado.","supply": "mana","reward": "fish","test": "Examinar a madeira em busca do nome","prepare": "Usar mana para revelar a inscrição","check": "lore","good": "A prancha vincula o naufrágio aos capitães que traíram o altar.","bad": "A prancha vincula o naufrágio aos capitães que traíram o altar.","lost": "O sal destruiu a parte essencial do nome.","failure": "O sal destruiu a parte essencial do nome.","origin": "Destroço naval"},
	"tide_current": {"title": "A comporta clandestina","actor": "Trilho de comporta","icon": "traveler","tone": "local","flow": "hazard","intro": "A corrente pulsa por um trilho antigo. Uma comporta dos mercadores está presa e a água ameaça cobrir a passagem lateral.","supply": "wood","reward": "fish","test": "Avaliar a corrente e aliviar a comporta","prepare": "Usar madeira para fixar a comporta parcialmente","check": "survival","good": "A água baixa na passagem lateral.","bad": "A água baixa na passagem lateral.","lost": "A corrente arrasta pedras contra você.","failure": "A corrente arrasta pedras contra você.","origin": "Trilho de comporta"},
	"cistern_gate": {"title": "A água da Vigília","actor": "Registro de escoamento","icon": "traveler","tone": "local","flow": "hazard","intro": "O canal da cisterna reaproveita uma comporta de Valdren. Detritos bloqueiam a vazão que abastece a Vigília.","supply": "wood","reward": "silver_ore","test": "Desobstruir a saída respeitando a corrente","prepare": "Usar madeira para proteger a abertura enquanto remove os detritos","check": "survival","good": "O escoamento volta a funcionar.","bad": "O escoamento volta a funcionar.","lost": "A água invade a passagem durante a tentativa.","failure": "A água invade a passagem durante a tentativa.","origin": "Registro de escoamento"},
	"volcano_vent": {"title": "A respiração da forja","actor": "Duto de basalto","icon": "traveler","tone": "local","flow": "hazard","intro": "Um duto da forja ancestral expele vapor e cinzas. A energia do oitavo selo ainda passa pelas pedras, e a pressão sobe.","supply": "mana","reward": "rune_fragment","test": "Observar os intervalos e aliviar a pressão","prepare": "Canalizar mana para dissipar a energia do duto","check": "survival","good": "A pressão diminui sem quebrar a forja de Ignivar.","bad": "A pressão diminui sem quebrar a forja de Ignivar.","lost": "Uma rajada de vapor escapa antes do ajuste.","failure": "Uma rajada de vapor escapa antes do ajuste.","origin": "Duto de basalto"},
	"eclipse_echo": {"title": "O eco da ruptura","actor": "Fragmento de pedra negra","icon": "traveler","tone": "local","flow": "inspect","intro": "Uma pedra repete fragmentos da noite em que a Bruma escapou: não são vozes humanas, mas memórias retidas na matéria.","supply": "mana","reward": "rune_fragment","test": "Separar as memórias da influência da Bruma","prepare": "Canalizar mana para examinar o fragmento à distância","check": "lore","good": "O eco confirma a primeira ruptura na cidadela.","bad": "O eco confirma a primeira ruptura na cidadela.","lost": "As memórias se misturam e se tornam indecifráveis.","failure": "As memórias se misturam e se tornam indecifráveis.","origin": "Fragmento de pedra negra"},
	"citadel_signal": {"title": "O último sinal da guarda","actor": "Estandarte petrificado","icon": "traveler","tone": "local","flow": "puzzle","intro": "Um antigo estandarte aponta para dentro da cidadela. A guarda tentou fechar o portão, mesmo quando os protetores se voltaram contra ela. O código militar diz: estandarte voltado para fora ordena avanço; para dentro, fechamento do portão; no chão, retirada. Este aponta para dentro. Qual ordem foi dada?","supply": "mana","reward": "rune_fragment","test": "Ler os códigos militares do estandarte","prepare": "Usar mana para revelar as marcas da defesa","check": "lore","good": "Os códigos revelam a retirada que salvou parte dos sobreviventes.","bad": "Os códigos revelam a retirada que salvou parte dos sobreviventes.","lost": "A Bruma apaga as marcas antes da leitura.","failure": "A Bruma apaga as marcas antes da leitura.","origin": "Estandarte petrificado","answers": ["Fechar o portão","Avançar","Retirar todos os guardas"],"correct": 0},
	"reliquary_fissure": {"title": "A voz atrás do selo","actor": "Fissura da prisão","icon": "traveler","tone": "local","flow": "hazard","intro": "Uma fissura menor vibra nas pedras do relicário. Um sussurro promete poder a quem ampliar a abertura, repetindo a tentação de Nocthar.","supply": "mana","reward": "rune_fragment","test": "Identificar o fluxo e reduzir a fissura","prepare": "Canalizar mana para conter a ressonância sem ampliar a abertura","check": "survival","good": "A fissura se aquieta; o sussurro perde sua força.","bad": "A fissura se aquieta; o sussurro perde sua força.","lost": "A ressonância repele você com uma onda de energia.","failure": "A ressonância repele você com uma onda de energia.","origin": "Fissura da prisão"},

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
	return {"seed":clampi(seed_value,1,1000000000),"serial":0,"director":2,"remaining":FIRST_DELAY,"recent":[],"recent_kinds":[],"seen_global":[],"active":{},"history":[],"regions":{},"completed":0,"abandoned":0}

static func rng(data: Dictionary, salt: int=0) -> RandomNumberGenerator:
	var result:=RandomNumberGenerator.new()
	result.seed=int(data.seed)*1000003 + int(data.serial)*7919 + salt*101
	return result

static func fill(text: String, a: Dictionary) -> String:
	return text.replace("{name}",str(a.get("name","Viajante"))).replace("{past}",str(a.get("past","um encontro anterior")))

static func region(data: Dictionary, id: String) -> Dictionary:
	return data.get("regions",{}).get(id,{"trust":0,"peril":0,"pending":{},"last":"","seen":[]})

static func flow(kind: String) -> String:
	return str(SCENES[kind].get("flow","trail"))

static func note_encounter(data: Dictionary, a: Dictionary) -> void:
	var mem: Dictionary=region(data,a.region).duplicate(true)
	if not mem.has("seen"): mem.seen=[]
	if a.kind not in mem.seen: mem.seen.append(a.kind)
	if not data.has("seen_global"): data.seen_global=[]
	if a.kind not in data.seen_global: data.seen_global.append(a.kind)
	# Do not leave rumors pointing to a sequel already encountered elsewhere.
	for id in data.regions:
		if data.regions[id].get("pending",{}).get("kind","")==a.kind:
			data.regions[id].pending={}
	if mem.get("pending",{}).get("kind","")==a.kind: mem.pending={}
	mem.last=a.kind
	data.regions[a.region]=mem
	if not data.has("recent_kinds"): data.recent_kinds=[]
	data.recent_kinds.append(a.kind)
	if data.recent_kinds.size()>5: data.recent_kinds.pop_front()

static func select(data: Dictionary, map: Dictionary, night: bool, random: RandomNumberGenerator, available: Array=[]) -> String:
	var key: String=map.get("root_region",map.id)
	var memory: Dictionary=region(data,key)
	var pending: Dictionary=memory.get("pending",{})
	var recent: Array=data.get("recent_kinds",[])
	var seen: Array=data.get("seen_global",[])
	# A sequel returns to the exact place of its original story, after other
	# encounters, never in another floor simply sharing the same region.
	if map.id in SOCIAL_MAPS and SCENES.has(pending.get("kind","")) and pending.get("map","")==map.id and int(data.serial)>=int(pending.get("after",0)) and pending.kind not in recent and pending.kind not in seen:
		return pending.kind
	var choices: Array=[]
	for id in MAP_SCENES.get(map.id,[]):
		if id in seen or id in memory.get("seen",[]) or id==memory.last or id in recent or (not available.is_empty() and id not in available): continue
		if id=="night" and not night: continue
		choices.append(id)
	if choices.is_empty(): return ""
	# Prefer a different kind of action than the preceding encounter, then
	# local authored scenes over generic road situations.
	if not recent.is_empty() and SCENES.has(recent.back()):
		var diverse: Array=choices.filter(func(id): return flow(id)!=flow(recent.back()))
		if not diverse.is_empty(): choices=diverse
	var local: Array=choices.filter(func(id): return flow(id)!="trail")
	if not local.is_empty() and random.randf()<0.7: choices=local
	return str(choices[random.randi_range(0,choices.size()-1)])

static func delay(data: Dictionary) -> void:
	data.remaining=rng(data,79).randi_range(MIN_DELAY,MAX_DELAY)
	data.recent=[]

static func skip(data: Dictionary) -> void:
	data.active={}
	delay(data)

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
	var name: String=scene.origin if object_origin else (scene.actor+" · "+a.name if stage in ["offer","return"] else (scene.get("detour",scene.actor) if stage=="detour" else scene.get("site",scene.actor)))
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
		if flow(a.kind) in ["trail","aid"]: mem.trust=clampi(int(mem.trust)+3+(1 if a.get("prepared",false) else 0),-20,20)
		if flow(a.kind) in ["trail","hazard","hunt"]: mem.peril=maxi(0,int(mem.peril)-2)
		data.completed+=1
		text=scene.good
	elif result=="profit":
		mem.trust=maxi(-20,int(mem.trust)-2)
		mem.peril=mini(20,int(mem.peril)+2)
		data.completed+=1
		text=scene.bad
	else:
		if flow(a.kind) in ["trail","aid"]: mem.trust=maxi(-20,int(mem.trust)-1)
		if flow(a.kind) in ["trail","hunt"]: mem.peril=mini(20,int(mem.peril)+3)
		elif flow(a.kind)=="hazard": mem.peril=mini(20,int(mem.peril)+1)
		data.abandoned+=1
	mem.last=a.kind
	# A sequel remembers the actor and prior story; do not recursively chain
	# sequel after sequel, so the world can develop unrelated situations too.
	if scene.tone=="followup":
		mem.pending={}
	elif flow(a.kind)=="trail" and a.map in SOCIAL_MAPS and mem.pending.is_empty() and (result!="good" or rng(data,83).randi_range(0,2)==0):
		var kind: String={"good":"favor","profit":"debt","lost":"fallout"}[result]
		if kind not in data.get("seen_global",[]):
			mem.pending={"kind":kind,"name":a.name,"past":scene.title,"map":a.map,"after":int(data.serial)+2}
	if not mem.has("seen"): mem.seen=[]
	if a.kind not in mem.seen: mem.seen.append(a.kind)
	if a.kind not in data.seen_global: data.seen_global.append(a.kind)
	data.regions[a.region]=mem
	var history: Dictionary={"title":scene.title,"kind":a.kind,"map":a.map,"region":a.region,"name":a.name,"result":result,"text":text,"method":a.get("method",""),"past":a.get("past",""),"roll":a.get("roll",{}).duplicate(true),"id":a.id}
	data.history.push_front(history)
	if data.history.size()>HISTORY_LIMIT: data.history.resize(HISTORY_LIMIT)
	data.active={}
	delay(data)
	return history
