extends RefCounted
## Species motion is cosmetic; encounter geometry stays entirely in the model.
const SWIFT=["rat","wolf","frost_wolf","glacial_fox","void_beast","aurora_stag","wild_boar","dune_lizard","ember_lizard","bog","root_lurker"]
const FLIGHT=["mine_bat","mist_crow","ash_vulture","giant_wasp"]
const FLOATING=["shade","echo_sprite","archive_wisp","chained_wraith","veil_serpent","void_larva"]
const CRAWLING=["spider","scorpion","crystal_crawler","amber_beetle","tide_crawler","glacial_spider","cave_centipede","crystal_larva","tomb_scarab","frost_mite","ember_mite","giant_leech"]
const COILING=["sand_wyrm","sea_serpent","root_keeper","root_worm","tide_eel"]
const HEAVY=["sentinel","warden","runeguard","colossus","treant","magma_colossus","ice_golem","deep_knight","abyss_guard","winter_titan","echo_guard","ember_golem","star_sentry","glacial_colossus","relic_guard","saffron_sentinel","troll_warrior"]
const WINGED=["dragon_young","dragon_drake","frost_drake","night_dragon","marsh_hydra","leviathan","beast_king","ember_empress"]
const SIZE={
	"rat":.82,"mine_bat":.8,"crystal_larva":.8,"giant_wasp":.82,"frost_mite":.78,"ember_mite":.78,"void_larva":.85,
	"mushling":.88,"mist_crow":.86,"tomb_scarab":.86,"glacial_fox":.9,
	"wolf":1.04,"aurora_stag":1.15,"wild_boar":1.08,"troll_warrior":1.22,"orc_champion":1.12,
	"dragon_young":.85,"dragon_drake":1.65,"frost_drake":1.8,"night_dragon":1.8,
	"marsh_hydra":1.28,"leviathan":1.35,"winter_titan":1.32,"magma_colossus":1.28,"glacial_colossus":1.22,
	"beast_king":1.28,"ember_empress":1.3,"colossus":1.18,"sand_wyrm":1.24,"root_keeper":1.12,"sea_serpent":1.15
}
static func motion(id:String)->String:
	if id in FLIGHT:return "flight"
	if id in FLOATING:return "float"
	if id in CRAWLING:return "crawl"
	if id in COILING:return "coil"
	if id in SWIFT:return "leap"
	if id in HEAVY:return "heavy"
	if id in WINGED:return "wing"
	return "walk"
static func magnify(id:String)->float:
	return float(SIZE.get(id,1.0))
