extends Control

signal playfield_changed(area: Rect2)
signal action(name: String, payload: Variant)

const VocationArt=preload("res://game/vocation_art.gd")
const Content = preload("res://game/content.gd")
const ArtDirection=preload("res://game/art_direction.gd")
const Model = preload("res://game/model.gd")
const Mysteries = preload("res://game/mystery_rules.gd")
const Factions = preload("res://game/faction_rules.gd")
const Calendar = preload("res://game/world_calendar.gd")
const Lore = preload("res://game/living_rules.gd")
const Living = preload("res://game/living_world.gd")
const Adventure = preload("res://game/adventure_director.gd")
const Rules = preload("res://game/combat_rules.gd")
const AI = preload("res://game/enemy_ai.gd")
const LootRules = preload("res://game/loot_rules.gd")
const Biomes = preload("res://game/biomes.gd")
const Classes = preload("res://game/class_rules.gd")
const Lineages = preload("res://game/lineage_rules.gd")
const Evolution = preload("res://game/lineage_advancement.gd")
const Ancestry=preload("res://game/ancestry_rules.gd")
const Trials = preload("res://game/trial_rules.gd")
const Tracker = preload("res://game/quest_tracker.gd")

const INK := Color("0d1219")
const PAPER := Color("f4e8d0")
const QUIET := Color("bdc9ca")
const GOLD := Color("f0c689")
const COPPER := Color("a38359")
const BORDER := Color("637167")
const PANEL := Color("1a232a")
const GearIdentity=preload("res://game/equipment_identity.gd")
const Residents=preload("res://game/resident_life.gd")
const Age=preload("res://game/age_rules.gd")
const Politics=preload("res://game/frontier_sim.gd")
const Chronicle=preload("res://game/world_chronicle.gd")
const CLASS_SYMBOLS := {"guardian": "⚔", "scout": "➶", "mystic": "✦"}
const SHORT_SKILLS := {"guardian": "Escudo", "scout": "Tiro", "mystic": "Pulso"}
const Trade=preload("res://game/trade_rules.gd")
var _recipe_filter: String="all"
const TITLES := {"civilizations":"Civilizações e territórios","trials":"Provações do Vale","legendary":"Caçadas Lendárias","mysteries":"Mistérios do Vale","world":"Mundo Vivo","relics":"Relicário do Vale","appearance":"Aparência do aventureiro","chronicles":"Crônicas dos Nove Selos","adventures":"Crônicas de aventura","identity":"Ficha do personagem","inventory": "Mochila", "journal": "Diário", "skills": "Habilidades", "settings": "Menu da aventura", "map":"Atlas de Brumavale", "professions":"Profissões e fabricação", "factions":"Facções", "coop":"Grupo online","commerce":"Banco e contratos","companions":"Companheiros e montarias","property":"Refúgio do Vale","bestiary":"Bestiário","hunt":"Registro de caçada","combat":"Combate elemental"}
const MapView = preload("res://game/map_view.gd")
const FeedScroll = preload("res://game/feed_scroll.gd")
const Visuals = preload("res://game/visuals.gd")
const ICONS = {
	"equipped":preload("res://assets/ui/icons/equipped.svg"),
	"head":preload("res://assets/ui/icons/head.svg"),
	"legs":preload("res://assets/ui/icons/legs.svg"),
	"boots":preload("res://assets/ui/icons/boots.svg"),
	"ring":preload("res://assets/ui/icons/ring.svg"),
	"all":preload("res://assets/ui/icons/all.svg"),
	"weapon":preload("res://assets/ui/icons/weapon.svg"),
	"armor":preload("res://assets/ui/icons/armor.svg"),
	"shield":preload("res://assets/ui/icons/shield.svg"),
	"potion":preload("res://assets/ui/icons/potion.svg"),
	"mana":preload("res://assets/ui/icons/mana.svg"),
	"tool":preload("res://assets/ui/icons/tool.svg"),
	"material":preload("res://assets/ui/icons/material.svg"),
	"quest":preload("res://assets/ui/icons/quest.svg"),
	"power":preload("res://assets/ui/icons/power.svg"),
	"rune":preload("res://assets/ui/icons/advanced.svg"),
	"advanced":preload("res://assets/ui/icons/advanced.svg"),
	"heal":preload("res://assets/ui/icons/heal.svg"),
	"interact":preload("res://assets/ui/icons/interact.svg")
}
const INVENTORY_CATEGORIES = [
	["all","Tudo"],["equipped","Em uso"],["weapon","Armas"],["armor","Armaduras"],["shield","Escudos/joias"],
	["potion","Poções"],["rune","Runas"],["tool","Ferramentas"],["material","Materiais"],["quest","Missões"]
]
const PALETTES := [
	["skin", "PELE", [["#f0bd97", "Clara"], ["#c78662", "Dourada"], ["#955938", "Morena"], ["#633e32", "Escura"], ["#a9aaba", "Pálida"], ["#688e80", "Feérica"]]],
	["hair", "CABELO", [["#382a29", "Castanho"], ["#95533a", "Ruivo"], ["#c8a462", "Loiro"], ["#ded4bf", "Grisalho"], ["#1c222c", "Negro"], ["#7b547e", "Violeta"], ["#775235","Castanho claro"], ["#faf2df","Branco"], ["#a22e35","Vermelho"], ["#325b91","Azul"], ["#597a39","Verde"]]],
	["tunic", "ROUPA", [["#4c8a77", "Verde"], ["#9e574d", "Vermelha"], ["#6c83ac", "Azul"], ["#a98249", "Ocre"], ["#353d49", "Carvão"], ["#8165a2", "Ametista"], ["#e5dec9","Marfim"], ["#765038","Marrom"], ["#909598","Cinza"], ["#c6a04c","Ouro"], ["#277b80","Turquesa"], ["#992d47","Carmesim"]]],
	["accent", "ORNAMENTO", [["#c69a62","Bronze"],["#d3d8d2","Prata"],["#768d9b","Aço"],["#864b57","Vinho"],["#a4b96d","Oliva"],["#e0b75d","Ouro"]]],
	["eyes", "OLHOS", [["#b5c9b5","Verdes"],["#96b6dd","Azuis"],["#c9a063","Âmbar"],["#725045","Castanhos"],["#dcb0e5","Lilás"],["#d4dadc","Cinza"]]],
]

const APPEARANCE_CHOICES := {"hairStyle":[["classic","Clássico"],["cropped","Curto"],["long","Longo"],["braid","Trançado"],["bald","Raspado"],["tied","Preso"],["crest","Crista"],["shaved","Laterais raspadas"]],"detail":[["none","Sem adorno"],["beard","Barba"],["scar","Cicatriz"],["circlet","Diadema"],["cloak","Manto"],["earring","Brinco"],["mark","Pintura facial"],["brooch","Broche"]],"silhouette":[["rugged","Corte reto"],["graceful","Corte bordado"]],"trimStyle":[["plain","Liso"],["embroidered","Bordado"],["contrast","Faixas contrastantes"]]}
const STYLE_LABELS={"hairStyle":"PENTEADO / CRISTA","detail":"DETALHE","silhouette":"MODELO DE VESTE","trimStyle":"ACABAMENTO"}
var _style_options: Dictionary = {}
var _custom_pickers:Dictionary={}
var _preview_facing:String="down"
var _skin_option:OptionButton
var _heritage_option:OptionButton
var _preview_race:String=""
var _body_option:OptionButton
var _race_card_art:Dictionary={}
var _class_card_art:Dictionary={}
var _creator_identity:Label
var _creator_cache_class:String=""
var _creator_portrait_key:String=""
var _title_backdrop: TextureRect
var _front: VBoxContainer
var _front_actions: VBoxContainer
var _front_title: Label
var _front_status: Label
var _front_continue: Button
var _slot_buttons:Array[Button]=[]
var _selected_save_slot:int=0
var _gender_option:OptionButton
var _splash: Button
var _prompt: Label
var _menu_stage := "front"
var _title_time := 0.0

var avatar_texture_provider: Callable

var _avatar := {"name": "Ari", "race":"human", "heritage":"0", "bodyType":"1", "gender":"male", "classId": "guardian", "starterWeapon":"sword", "skin": "#c78662", "hair": "#382a29", "tunic": "#4c8a77", "accent":"#c69a62", "eyes":"#b5c9b5", "hairStyle":"classic", "detail":"none", "silhouette":"rugged", "trimStyle":"plain"}
var _state: Dictionary = {}
var _class_buttons: Dictionary = {}
var _race_buttons: Dictionary = {}
var _race_description: Label
var _swatches: Array = []
var _tabs: Dictionary = {}
var _bars: Dictionary = {}
var _meter_labels: Dictionary = {}
var _active_panel := ""
var _journal_filter := "active"
var _destinations_heading: Label
var _pane_signature := ""
var _shop_signature := ""
var _city_shop_tab := "buy"
var _player_portrait_key := ""
var _notice: Dictionary = {}
var _rescue_screen:Control
var _rescue_image:TextureRect
var _rescue_status:Label
var _rescue_progress:ProgressBar
var _rescue_elapsed:float=0.0
var _rescue_has_art:bool=false
var _toast_time := 0.0
var _title_face: Font
var _menu: Control
var _menu_shade: TextureRect
var _editor_scroll: FeedScroll
var _editor_body: VBoxContainer
var _menu_caption: Label
var _menu_title: Label
var _name_field: LineEdit
var _class_description: Label
var _hero_preview: TextureRect
var _appearance_preview:TextureRect
var _message: Label
var _start_button: Button
var _play: Control
var _action_dock: ColorRect
var _dock_divider: ColorRect
var _playfield_rect := Rect2()
var _player_card: PanelContainer
var _player_portrait: TextureRect
var _player_name: Label
var _player_class: Label
var _tab_row: HBoxContainer
var _location: PanelContainer
var _location_label: Label
var _target: PanelContainer
var _target_label: Label
var _status: PanelContainer
var _status_label: Label
var _toast: PanelContainer
var _toast_label: Label
var _objective: PanelContainer
var _objective_label: Label
var _money: Label
var _keyboard_tip: Label
var _hotbar_plate: Panel
var _combat: HBoxContainer
var _extra_combat: HBoxContainer
var _hotbar: Dictionary = {}
var _inventory_filter := "all"
var _inventory_shade: ColorRect
var _inventory_tabs: GridContainer
var _inventory_buttons: Dictionary = {}
var _inventory_status: Label
var _panel: PanelContainer
var _panel_title: Label
var _panel_scroll: FeedScroll
var _panel_body: VBoxContainer
var _modal: ColorRect
var _dialog: PanelContainer
var _dialog_title: Label
var _dialog_scroll: FeedScroll
var _dialog_body: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Interface text is independent of the nearest-filtered pixel art.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_title_face = preload("res://assets/ui/fonts/DejaVuSerif-Bold.ttf")
	_build_theme()
	_build_menu()
	_build_play()
	_build_dialog()
	_build_rescue_screen()
	resized.connect(_layout)
	_panel.minimum_size_changed.connect(_relayout_inventory)
	_layout()
	show_menu(false)


func _process(delta: float) -> void:
	if is_instance_valid(_rescue_screen) and _rescue_screen.visible:
		_rescue_elapsed+=minf(delta,.1)
		_rescue_progress.value=minf(100.0,_rescue_elapsed/2.8*100.0)
		if _rescue_elapsed>=2.8:_close_notice()
	if _menu_stage=="title" and _menu.visible:
		_title_time+=delta
		_prompt.modulate.a=0.72+sin(_title_time*2.4)*0.24
	if _toast_time > 0.0:
		_toast_time -= delta
		if _toast_time <= 0.0:
			_toast.hide()


func show_menu(has_save: bool, message: String = "") -> void:
	_front_continue.visible = has_save
	_front_status.text = message if not message.is_empty() else ("Save %d selecionado · %s"%[_selected_save_slot+1,"Aventura disponível" if has_save else "Nova aventura"])
	_message.text = message
	_message.visible = not message.is_empty()
	_close_panel()
	show_notice({})
	_toast.hide()
	_play.hide()
	_menu.show()
	_editor_scroll.scroll_vertical = 0
	_show_front()


func set_save_slots(slots:Array,index:int)->void:
	_selected_save_slot=index
	for i in range(mini(2,slots.size())):
		var info:Dictionary=slots[i]
		var label:String="Vazio"
		if info.get("valid",false):label=str(info.name).left(18)+" · Nv. "+str(info.level)
		elif info.get("occupied",false):label="Recuperação"
		_slot_buttons[i].text="Save %d\n%s"%[i+1,label]
		_slot_buttons[i].set_pressed_no_signal(i==index)
		_slot_buttons[i].tooltip_text=label+(" · "+str(info.get("race",""))+" · "+str(info.get("classId","")) if info.get("valid",false) else "")

func show_title() -> void:
	_menu_stage="title"
	_editor_scroll.hide()
	_menu_caption.hide()
	_front.show()
	_front_actions.hide()
	_prompt.show()
	_splash.show()
	_splash.grab_focus()


func _show_front() -> void:
	_menu_stage="front"
	_splash.hide()
	_prompt.hide()
	_editor_scroll.hide()
	_menu_caption.hide()
	_front.show()
	_front_actions.show()


func _show_creator() -> void:
	_menu_stage="creator"
	_start_button.text="Começar no save %d   ✦"%(_selected_save_slot+1)
	_splash.hide()
	_front.hide()
	_editor_scroll.show()
	_editor_scroll.scroll_vertical=0
	_update_creator()
	_layout()


func show_play() -> void:
	_menu.hide()
	_toast.hide()
	_play.show()
	_close_panel()


func is_modal_open() -> bool:
	return (is_instance_valid(_modal) and _modal.visible) or (is_instance_valid(_rescue_screen) and _rescue_screen.visible)


func is_interaction_blocked() -> bool:
	return is_modal_open() or is_inventory_open() or is_planner_open() or not _play.visible


func is_inventory_open() -> bool:
	return _active_panel=="inventory" and is_instance_valid(_panel) and _panel.visible


func is_planner_open() -> bool:
	return _active_panel in ["journal","map","relics","world","factions","mysteries","legendary","trials","civilizations"] and is_instance_valid(_panel) and _panel.visible


func cancel_top() -> bool:
	if is_modal_open():
		_close_notice()
		return true
	if not _active_panel.is_empty():
		_close_panel()
		return true
	return false


func show_toast(text: String) -> void:
	if _menu.visible:
		_message.text = text
		_message.visible = not text.is_empty()
		return
	_toast_label.text = text
	_toast_time = 3.1
	_toast.show()


func toggle_panel(panel_name: String) -> void:
	if not _play.visible or is_modal_open():
		return
	if _active_panel == panel_name or not TITLES.has(panel_name):
		_close_panel()
		return
	_panel_scroll.reset_gesture()
	_active_panel = panel_name
	_panel_title.text = TITLES[panel_name]
	_panel_title.tooltip_text = TITLES[panel_name]
	if panel_name=="inventory":
		_inventory_filter = "all"
	_inventory_shade.visible = panel_name in ["inventory","journal","map","relics","world","factions","mysteries","legendary","trials","civilizations"]
	_inventory_tabs.visible = panel_name=="inventory"
	_inventory_status.visible = panel_name in ["inventory","journal","map","relics","world","factions","mysteries","legendary","trials","civilizations"]
	_inventory_status.text = ("JOGO PAUSADO  ·  Organize seus equipamentos" if panel_name=="inventory" else ("JOGO PAUSADO  ·  Consulte seu relicário" if panel_name=="relics" else "JOGO PAUSADO  ·  Consulte o clima" if panel_name=="world" else "JOGO PAUSADO  ·  Planeje sua próxima jornada")) if _state.get("network",{}).get("mode","offline")=="offline" else "COOPERATIVO  ·  Mundo em andamento"
	_layout()
	_pane_signature = ""
	_panel_scroll.scroll_vertical = 0
	for key in _tabs:
		_tabs[key].set_pressed_no_signal(key == panel_name)
	_refresh_panel()
	_panel.show()
	if panel_name=="coop":_command("coop_open")


func show_notice(notice: Dictionary) -> void:
	if is_instance_valid(_rescue_screen):_rescue_screen.hide()
	if notice.get("kind","")=="rescue":
		_notice=notice.duplicate()
		_modal.hide()
		_close_panel()
		_rescue_elapsed=0.0
		_rescue_progress.value=0.0
		_rescue_status.text=str(notice.get("city","")) if _rescue_has_art else str(notice.get("city",""))+" · Recuperando..."
		_layout_rescue_screen()
		_rescue_screen.show()
		return
	if notice.is_empty():
		_notice = {}
		_modal.hide()
		if OS.has_feature("android") or ProjectSettings.get_setting("brumavale/safe_mode",false):_clear_children(_dialog_body)
		return
	if _notice.get("merchant","")!=notice.get("merchant",""): _city_shop_tab="buy"
	_notice = notice.duplicate()
	_shop_signature = ""
	_dialog_title.text = str(notice.get("title", "Conversa"))
	_dialog_scroll.reset_gesture()
	_dialog_scroll.scroll_vertical = 0
	_refresh_dialog()
	_modal.show()
	_close_panel()


func update_shop(state: Dictionary) -> void:
	update_state(state)


func update_state(state: Dictionary) -> void:
	_state = state
	if not state.has("player"):
		return
	var player: Dictionary = state.player
	var avatar: Dictionary = player.get("avatar", {})
	_player_name.text = str(avatar.get("name", "Andarilho"))
	_player_class.text = "%s · Nv. %d" % [Lore.race(avatar).name, player.get("level", 1)]
	_player_class.tooltip_text=Lineages.tradition(avatar.get("race","human"))+" · "+Lore.race(avatar).name
	var avatar_key := str(avatar)
	if _player_portrait_key != avatar_key:
		_player_portrait_key = avatar_key
		_set_portrait(_player_portrait, avatar)
	_set_meter("hp", "VIDA", player.get("hp", 0), player.get("maxHp", 1))
	_set_meter("mana", "MANA", player.get("mana", 0), player.get("maxMana", 1))
	_set_meter("xp", "XP", player.get("xp", 0), player.get("nextXp", 1))
	var map_id: String = state.get("mapId", "village")
	var data: Dictionary = Content.MAPS.get(map_id, {})
	var mins: int = int(player.get("worldMinutes",480))
	var zone_name: String = _floor_name(data)
	for zone in data.get("city_districts",[])+data.get("zones",[]):
		var rect: Array=zone.rect
		if Rect2i(rect[0],rect[1],rect[2],rect[3]).has_point(Vector2i(player.x,player.y)):
			zone_name=zone.name
			break
	_location_label.text = "%s · %02d:%02d" % [zone_name,mins/60,mins%60]
	_location_label.tooltip_text=_floor_name(data)+" · "+zone_name+" · "+Calendar.period_name(player)+" · "+Calendar.summary(data,player)
	var quest: Dictionary = state.get("quest", {})
	var objective := str(quest.get("objective", ""))
	var heading_to_mine: bool = (quest.get("stage") == "hunt" and int(quest.get("kills", 0)) < 3) or (quest.get("stage") == "warden" and not bool(quest.get("bossDefeated", false)))
	if map_id == "village" and heading_to_mine:
		objective += " A mina fica a nordeste."
	if zone_name!=_floor_name(data) and data.has("survey"):
		var flags: Dictionary=player.get("exploration",{}).get("flags",{})
		var count:=0
		for zone in data.zones:
			if flags.get(zone.marker,false): count+=1
		if not flags.get(data.survey.treasure,false):
			objective="Exploração · %d/5 marcos · %s" % [count,"registre os marcos" if count<5 else ("derrote o vigia" if not str(data.survey.elite).is_empty() and not flags.get("defeat:"+str(data.survey.elite),false) else "encontre a relíquia")]
	var adventure: Dictionary=player.get("adventure",{}).get("active",{})
	if not adventure.is_empty() and adventure.map==map_id:
		objective="◇ "+Adventure.SCENES[adventure.kind].title+" · "+Adventure.stage_title(adventure)+" · Diário"
	var tracked:Dictionary=Tracker.current(state)
	if not tracked.is_empty() and tracked.status in ["active","available"]:
		objective="◇ "+tracked.title+" · "+tracked.hint
		if not tracked.map.is_empty() and tracked.map!=map_id:
			objective="◇ "+Content.MAPS[tracked.map].name+" · "+tracked.hint
	var trial:Dictionary=state.get("trial",{})
	if not trial.is_empty():
		objective="◇ %s · Onda %d/3 · %s"%[Trials.TRIALS[trial.id].name,int(trial.wave)+1,Trials.clock(trial.left)]
	_objective_label.text = objective
	_objective_label.tooltip_text=objective
	_money.text = "%d moedas" % player.get("gold",0)
	var found_target := false
	var target_id: Variant = state.get("targetId")
	if target_id != null and target_id != "":
		for enemy in state.get("enemies", []):
			if enemy.get("id") == target_id and enemy.get("alive", false):
				var enemy_spec: Dictionary = Content.ENEMY_TYPES.get(enemy.get("type"), {})
				var advice:String=Rules.weakness_brief(str(enemy.type))
				if enemy.id=="era-conclave-general":
					var stage:int=3 if enemy.hp<=enemy.maxHp*.25 else (2 if enemy.hp<=enemy.maxHp*.5 else 1)
					advice="Âncora %d · vulnerável a %s"%[stage,["raio","luz","terra"][stage-1]]
				if float(enemy.get("warning",0))>0:
					advice="! "+AI.MOVES.get(enemy.get("warningKind","burst"),AI.MOVES.burst).name+" · "+AI.MOVES.get(enemy.get("warningKind","burst"),AI.MOVES.burst).hint
				elif float(enemy.get("aiCastTime",0))>0:
					advice="! "+AI.MOVES.get(enemy.get("aiCastKind","raise"),AI.MOVES["raise"]).name+" · interrompa"
				elif float(enemy.get("shotTimer",0))>0: advice="! Disparo · saia da marca"
				elif float(enemy.get("counterWindow",0))>0:advice="BRECHA · próximo ataque básico +15%"
				elif enemy.get("aiGuarding",false):advice="Vanguarda · protege o xamã"
				elif enemy.get("aiHunt",false):advice="Predador · persegue feridos"
				elif int(enemy.get("aiPhaseStage",1))>=2:advice="Fase %d · "%int(enemy.aiPhaseStage)+advice
				if enemy.get("rank","")=="minion":advice="Minion · ameaça baixa · "+advice
				if enemy.get("aiSummoned",false):advice="Invocação temporária · sem espólio"
				_target_label.text = "%s · %d/%d PV\n%s" % [(Lore.enemy_name(enemy,enemy_spec.get("name","Alvo")) if enemy.has("legendaryEvent") or enemy.has("trialEvent") else ("Ameaça: "+enemy_spec.get("name","Alvo") if enemy.get("eventEnemy",false) else Lore.enemy_name(enemy,enemy_spec.get("name", "Alvo")))), enemy.get("hp", 0), enemy.get("maxHp", 0), advice]
				_target_label.tooltip_text = Rules.family_name(enemy.type)+" · "+Biomes.rank_name(enemy)+" · "+str(enemy.get("encounter_lore",""))+"\nFraquezas: "+Rules.affinity_text(enemy.type,true)+"\nResistências: "+Rules.affinity_text(enemy.type,false)+"\nAtaque: "+Rules.element_name(Rules.attack_element(enemy.type))+"\n"+AI.description(enemy.type)
				found_target = true
				break
	_target.visible = found_target
	var statuses := PackedStringArray()
	for code in player.get("afflictions",{}):
		if Rules.STATUS.has(code):
			statuses.append("%s %ds" % [Rules.STATUS[code].name,ceili(float(player.afflictions[code].left))])
	if float(player.get("wardTime",0))>0: statuses.append("Proteção %ds" % ceili(float(player.wardTime)))
	var injury:Dictionary=player.get("injury",{})
	if float(injury.get("left",0))>0:statuses.append("%s %ds" % ["Fratura" if injury.kind=="fracture" else "Trauma",ceili(float(injury.left))])
	if float(state.get("cooldowns",{}).get("form",0))>0:statuses.append("%s %ds" % [Evolution.form(player).name,ceili(float(state.cooldowns.form))])
	var equipped_id:String=player.get("equipment",{}).get("weapon","")
	var equipped_item:Dictionary=Content.ITEMS.get(equipped_id,{})
	if not equipped_item.is_empty():
		var perk:=GearIdentity.profile(equipped_id,equipped_item)
		if not str(perk["trait"]).is_empty():
			var left:float=float(state.get("cooldowns",{}).get("weaponTrait",0))
			_status_label.tooltip_text=str(perk.name)+" · "+str(perk.text)+(" · %.1fs"%left if left>0 else " · Pronto")
			if left>0:statuses.append("Relíquia %ds"%ceili(left))
		else:_status_label.tooltip_text=""
	_status_label.text = " · ".join(statuses)
	_status.visible = not statuses.is_empty()
	_update_hotbar(player,state)
	if _panel.visible:
		_refresh_panel()
	if is_modal_open() and _notice.get("kind") == "shop":
		_refresh_dialog()


func _build_theme() -> void:
	var palette := Theme.new()
	palette.default_font = preload("res://assets/ui/fonts/DejaVuSans.ttf")
	palette.default_font_size = 14
	palette.set_color("font_color", "Label", PAPER)
	palette.set_color("font_color", "Button", PAPER)
	palette.set_color("font_focus_color", "Button", PAPER)
	palette.set_color("font_hover_color", "Button", GOLD)
	palette.set_color("font_pressed_color", "Button", GOLD)
	palette.set_color("font_disabled_color", "Button", Color("adb8bd"))
	palette.set_stylebox("normal", "Button", _metal_frame(Color("26333b"), BORDER, 8))
	palette.set_stylebox("hover", "Button", _metal_frame(Color("374845"), COPPER, 8))
	palette.set_stylebox("pressed", "Button", _metal_frame(Color("493a30"), GOLD, 8))
	palette.set_stylebox("disabled", "Button", _metal_frame(Color("202831"), Color("444f56"), 8))
	palette.set_stylebox("focus", "Button", _box(Color.TRANSPARENT, GOLD, 1, 3, 8))
	palette.set_type_variation("GoldButton", "Button")
	palette.set_color("font_color", "GoldButton", INK)
	palette.set_color("font_focus_color", "GoldButton", INK)
	palette.set_color("font_hover_color", "GoldButton", INK)
	palette.set_color("font_pressed_color", "GoldButton", INK)
	palette.set_stylebox("normal", "GoldButton", _metal_frame(Color("d8ac72"), Color("ffe1aa"), 9, true))
	palette.set_stylebox("hover", "GoldButton", _metal_frame(Color("edc690"), Color("ffedc3"), 9, true))
	palette.set_stylebox("pressed", "GoldButton", _metal_frame(Color("bd8a5c"), Color("f4ce99"), 9, true))
	palette.set_type_variation("SlotButton", "Button")
	palette.set_color("icon_disabled_color", "SlotButton", Color("9ca7aa"))
	palette.set_stylebox("normal", "SlotButton", _metal_frame(Color("222e36"), BORDER, 3))
	palette.set_stylebox("hover", "SlotButton", _metal_frame(Color("394644"), COPPER, 3))
	palette.set_stylebox("pressed", "SlotButton", _metal_frame(Color("493a30"), GOLD, 3))
	palette.set_stylebox("disabled", "SlotButton", _metal_frame(Color("192128"), Color("414b53"), 3))
	palette.set_stylebox("focus", "SlotButton", _box(Color.TRANSPARENT, GOLD, 1, 3, 3))
	palette.set_type_variation("AttackButton", "SlotButton")
	palette.set_stylebox("normal", "AttackButton", _metal_frame(Color("58312c"), Color("b77859"), 3))
	palette.set_stylebox("hover", "AttackButton", _metal_frame(Color("774338"), Color("df9d66"), 3))
	palette.set_stylebox("pressed", "AttackButton", _metal_frame(Color("784c39"), GOLD, 3))
	palette.set_stylebox("normal", "LineEdit", _metal_frame(INK, BORDER, 9))
	palette.set_stylebox("focus", "LineEdit", _box(Color.TRANSPARENT, GOLD, 1, 3, 9))
	palette.set_color("font_color", "LineEdit", PAPER)
	palette.set_color("caret_color", "LineEdit", GOLD)
	palette.set_color("selection_color", "LineEdit", Color("655144"))
	palette.set_stylebox("panel", "PanelContainer", _metal_frame(PANEL, COPPER, 10, true))
	palette.set_stylebox("panel", "TooltipPanel", _metal_frame(INK, COPPER, 8))
	palette.set_color("font_color", "TooltipLabel", PAPER)
	palette.set_stylebox("scroll", "VScrollBar", _box(INK, Color.TRANSPARENT, 0, 1, 3))
	palette.set_stylebox("grabber", "VScrollBar", _box(BORDER, Color.TRANSPARENT, 0, 1, 3))
	palette.set_stylebox("grabber_highlight", "VScrollBar", _box(COPPER, Color.TRANSPARENT, 0, 1, 3))
	palette.set_stylebox("grabber_pressed", "VScrollBar", _box(GOLD, Color.TRANSPARENT, 0, 1, 3))
	theme = palette

func _metal_frame(background: Color, rim: Color, pad: int, engraved := false) -> StyleBoxTexture:
	const SIDE := 28
	const LAST := SIDE - 1
	var face := Image.create_empty(SIDE, SIDE, false, Image.FORMAT_RGBA8)
	for y in range(SIDE):
		for x in range(SIDE):
			var side_x := mini(x, LAST - x)
			var side_y := mini(y, LAST - y)

			var edge := mini(mini(side_x, side_y), side_x + side_y - 3)
			if edge < 0:
				continue
			var lit := mini(x, y) <= mini(LAST - x, LAST - y)
			var color := background
			match edge:
				0: color = Color("090d13")
				1: color = rim if lit else rim.darkened(0.26)
				2: color = background.darkened(0.45)
				3: color = background.lightened(0.12) if lit else background.darkened(0.2)
				4: color = background.lightened(0.04) if lit else background.darkened(0.08)
			if engraved and absi(side_x - 7) + absi(side_y - 7) <= 2:
				color = rim if side_x == 7 and side_y == 7 else rim.darkened(0.22)
			face.set_pixel(x, y, color)
	var frame := StyleBoxTexture.new()
	frame.texture = ImageTexture.create_from_image(face)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		frame.set_texture_margin(side, 10.0)
		frame.set_content_margin(side, pad)
	return frame


func _box(background: Color, border: Color, thickness: int, radius: int, pad: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = background
	box.border_color = border
	box.set_border_width_all(thickness)
	box.set_corner_radius_all(radius)
	box.content_margin_left = pad
	box.content_margin_right = pad
	box.content_margin_top = pad
	box.content_margin_bottom = pad
	return box


func _label(text: String, font_size: int = 15, color: Color = PAPER, title: bool = false) -> Label:
	var node := Label.new()
	node.text = text
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_size_override("font_size", clampi(font_size,10,22))
	node.add_theme_color_override("font_color", color)
	if title:
		node.add_theme_font_override("font", _title_face)
	return node


func _button(text: String, callback: Callable, height: int = 36, variation: String = "") -> Button:
	var node := Button.new()
	node.text = text
	node.custom_minimum_size.y = height
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if not variation.is_empty():
		node.theme_type_variation = variation
	if callback.is_valid():
		node.pressed.connect(callback)
	return node


func _wrap(text: String, font_size: int = 15, color: Color = PAPER) -> Label:
	var node := _label(text, font_size, color)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node


func _box_column(gap: int = 8) -> VBoxContainer:
	var node := VBoxContainer.new()
	node.add_theme_constant_override("separation", gap)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


func _box_row(gap: int = 8) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.add_theme_constant_override("separation", gap)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


func _texture() -> TextureRect:
	var node := TextureRect.new()
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


func _scroll() -> FeedScroll:
	var node := FeedScroll.new()
	node.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	node.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return node


func _build_menu() -> void:
	_menu = Control.new()
	add_child(_menu)
	_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.mouse_filter = Control.MOUSE_FILTER_STOP
	var backdrop := TextureRect.new()
	_title_backdrop=backdrop
	backdrop.texture=preload("res://assets/ui/title_vale.png")
	backdrop.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_menu.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_shade = TextureRect.new()
	_menu_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_menu_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu.add_child(_menu_shade)
	_menu_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_caption = _label("◇   VILA DO VALE", 22, GOLD, true)
	_menu.add_child(_menu_caption)
	_editor_scroll = _scroll()
	_editor_scroll.capture_allowed = func(): return not is_modal_open()
	_editor_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_editor_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_menu.add_child(_editor_scroll)
	_editor_body = _box_column(12)
	_editor_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_editor_scroll.add_child(_editor_body)
	_editor_body.add_child(_wrap("✧   BRUMAVALE     ·     RPG OFFLINE", 12, GOLD))
	var title_block := _box_column(2)
	_editor_body.add_child(title_block)
	title_block.add_child(_button("‹  Voltar ao menu", _show_front, 33))
	_menu_title = _label("Forje seu destino", 36, PAPER, true)
	_menu_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	title_block.add_child(_menu_title)
	title_block.add_child(_wrap("CONTEÚDO "+Content.CONTENT_VERSION+" · CRÔNICAS DO VALE",12,GOLD))
	title_block.add_child(_wrap("Escolha sua raça, classe e traços. Cada raça tem cidade natal, dom e magias próprias.", 15, QUIET))
	var page := PanelContainer.new()
	page.add_theme_stylebox_override("panel", _box(Color("1a232aed"), BORDER, 1, 5, 14))
	_editor_body.add_child(page)
	var form := _box_column(9)
	page.add_child(form)
	var heading := _box_row(8)
	form.add_child(heading)
	var portrait_frame := PanelContainer.new()
	portrait_frame.custom_minimum_size = Vector2(148, 168)
	portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	portrait_frame.add_theme_stylebox_override("panel", _box(Color("#26323c"), Color("#9a8057"), 2, 5, 5))
	heading.add_child(portrait_frame)
	_hero_preview = _texture()
	_hero_preview.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	portrait_frame.add_child(_hero_preview)
	var name_box := _box_column(5)
	name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(name_box)
	name_box.add_child(_wrap("Seu personagem",18,PAPER))
	_creator_identity=_wrap("",13,GOLD)
	name_box.add_child(_creator_identity)
	var turn_row:=_box_row(4)
	name_box.add_child(turn_row)
	turn_row.add_child(_button("‹ Girar",_turn_portrait.bind(-1),32))
	turn_row.add_child(_button("Girar ›",_turn_portrait.bind(1),32))
	form.add_child(_label("NOME DO AVENTUREIRO",11,GOLD))
	_name_field = LineEdit.new()
	_name_field.placeholder_text = "Nome do aventureiro"
	_name_field.max_length = 18
	_name_field.text = _avatar.name
	_name_field.custom_minimum_size.y = 38
	_name_field.text_submitted.connect(func(_text: String): _submit_character())
	form.add_child(_name_field)
	form.add_child(_wrap("1 · ESCOLHA SEU POVO",13,GOLD))
	form.add_child(_wrap("Selecione uma das 12 ancestralidades. A raça determina atributos e a classe define as habilidades e armas.",12,QUIET))
	var race_row: HBoxContainer
	var index:=0
	for id in Living.RACES:
		if index%3==0:
			race_row=_box_row(5)
			form.add_child(race_row)
		var ancestry: Dictionary=Living.RACES[id]
		var option:=_character_card(ancestry.name,Ancestry.power(id).short,_select_race.bind(id),_race_card_art,id,Color(ancestry.color))
		_race_buttons[id]=option
		race_row.add_child(option)
		index+=1
	_race_description=_wrap("",13,QUIET)
	form.add_child(_race_description)
	form.add_child(_wrap("2 · CLASSE", 13, GOLD))
	var choices := _box_row(5)
	form.add_child(choices)
	for class_id in ["guardian", "scout", "mystic"]:
		var option := _character_card(Content.CLASSES[class_id].name,["Corpo a corpo","À distância","Canalizador"][["guardian","scout","mystic"].find(class_id)],_select_class.bind(class_id),_class_card_art,class_id,GOLD)
		_class_buttons[class_id] = option
		choices.add_child(option)
	_class_description = _wrap("", 13, QUIET)
	_class_description.custom_minimum_size.y = 22
	form.add_child(_class_description)
	var arcane_weapons:=_box_row(4)
	form.add_child(arcane_weapons)
	arcane_weapons.add_child(_button("Mago · Cajado",_select_arcane_weapon.bind("staff"),32))
	arcane_weapons.add_child(_button("Mago · Varinha",_select_arcane_weapon.bind("wand_starter"),32))
	form.add_child(_wrap("3 · PERSONALIZE SUA APARÊNCIA",13,GOLD))
	form.add_child(_wrap("Modelo corporal, porte, traços e vestes não alteram os atributos.",12,QUIET))
	_gender_option=OptionButton.new()
	_gender_option.custom_minimum_size.y=38
	_gender_option.add_item("Masculino")
	_gender_option.add_item("Feminino")
	_gender_option.item_selected.connect(func(index:int):_select_color("gender",["male","female"][index]))
	form.add_child(_label("MODELO DO PERSONAGEM",11,GOLD))
	form.add_child(_gender_option)
	var live:=_box_row(8)
	form.add_child(live)
	_appearance_preview=_texture()
	_appearance_preview.custom_minimum_size=Vector2(114,126)
	live.add_child(_appearance_preview)
	var live_controls:=_box_column(6)
	live_controls.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	live.add_child(live_controls)
	live_controls.add_child(_wrap("Prévia em jogo",15,GOLD))
	live_controls.add_child(_button("‹ Girar",_turn_portrait.bind(-1),30))
	live_controls.add_child(_button("Girar ›",_turn_portrait.bind(1),30))
	var body_row:=_box_row(8)
	form.add_child(body_row)
	body_row.add_child(_label("PORTE FÍSICO",11,GOLD))
	_body_option=OptionButton.new()
	_body_option.custom_minimum_size.y=38
	_body_option.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for name in ["Esguio","Equilibrado","Robusto"]:_body_option.add_item(name)
	_body_option.item_selected.connect(func(index:int):_select_color("bodyType",str(index)))
	body_row.add_child(_body_option)
	var styles:HBoxContainer
	var style_index:=0
	for key in APPEARANCE_CHOICES:
		if style_index%2==0:
			styles=_box_row(8)
			form.add_child(styles)
		style_index+=1
		var column := _box_column(5)
		column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		styles.add_child(column)
		column.add_child(_label(STYLE_LABELS[key],11,GOLD))
		var option:=OptionButton.new()
		option.custom_minimum_size.y=38
		column.add_child(option)
		for entry in APPEARANCE_CHOICES[key]: option.add_item(entry[1])
		option.item_selected.connect(_select_style.bind(key))
		_style_options[key]=option
	var racial_style:=_box_column(6)
	form.add_child(racial_style)
	for i in 2:
		var column:=_box_column(5)
		column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		racial_style.add_child(column)
		column.add_child(_label("PELE / ESCAMAS" if i==0 else "TRAÇOS RACIAIS",11,GOLD))
		var option:=OptionButton.new()
		option.custom_minimum_size.y=38
		column.add_child(option)
		if i==0:
			_skin_option=option
			option.item_selected.connect(func(index:int): _select_color("skin",str(_skin_option.get_item_metadata(index))))
		else:
			_heritage_option=option
			option.item_selected.connect(func(index:int): _select_color("heritage",str(index)))
	form.add_child(_button("✧  Sortear aparência",_randomize_appearance,34))
	var palettes := HFlowContainer.new()
	palettes.add_theme_constant_override("h_separation", 12)
	palettes.add_theme_constant_override("v_separation", 7)
	form.add_child(palettes)
	for palette in PALETTES:
		if palette[0]=="skin":continue
		var group := _box_column(5)
		palettes.add_child(group)
		group.add_child(_label(palette[1], 11, GOLD))
		var row := _box_row(4)
		group.add_child(row)
		var swatch_index:int=0
		for swatch in palette[2]:
			if swatch_index>0 and swatch_index%6==0:
				row=_box_row(4)
				group.add_child(row)
			swatch_index+=1
			var color := Color.html(swatch[0])
			var option := _button("", _select_color.bind(palette[0], swatch[0]), 27)
			option.custom_minimum_size.x = 27
			option.toggle_mode = true
			option.tooltip_text = swatch[1]
			option.add_theme_stylebox_override("normal", _box(color, BORDER, 1, 2, 0))
			option.add_theme_stylebox_override("hover", _box(color.lightened(0.1), GOLD, 1, 2, 0))
			option.add_theme_stylebox_override("pressed", _box(color, GOLD, 3, 2, 0))
			_swatches.append({"button": option, "key": palette[0], "hex": swatch[0]})
			row.add_child(option)
		var picker:=ColorPickerButton.new()
		picker.edit_alpha=false
		picker.text="Cor livre"
		picker.custom_minimum_size.y=30
		picker.color=Color(_avatar[palette[0]])
		var color_key:String=palette[0]
		picker.color_changed.connect(func(color:Color):
			_avatar[color_key]="#"+color.to_html(false)
			_update_hero_preview())
		picker.popup_closed.connect(func():_select_color(color_key,"#"+picker.color.to_html(false)))
		group.add_child(picker)
		_custom_pickers[color_key]=picker
	_start_button = _button("Começar aventura   ✦", _submit_character, 45, "GoldButton")
	form.add_child(_start_button)
	_message = _wrap("", 13, GOLD)
	form.add_child(_message)
	_build_front()
	_update_creator()


func _character_card(title:String,subtitle:String,action:Callable,art:Dictionary,id:String,accent:Color)->Button:
	var card:=_button("",action,104)
	card.toggle_mode=true
	card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	card.tooltip_text=title+" · "+subtitle
	card.add_theme_stylebox_override("normal",_box(Color("#18232d"),accent.darkened(.45),1,5,2))
	card.add_theme_stylebox_override("pressed",_box(Color("#34414a"),accent.lightened(.2),2,5,2))
	var body:=_box_column(1)
	body.mouse_filter=Control.MOUSE_FILTER_IGNORE
	card.add_child(body)
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.offset_left=3;body.offset_right=-3;body.offset_top=4;body.offset_bottom=-4
	var pic:=_texture()
	pic.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	pic.custom_minimum_size.y=55
	pic.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_child(pic)
	art[id]=pic
	var title_label:=_label(title,12,PAPER,true)
	title_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	title_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_child(title_label)
	var sub:=_label(subtitle,10,accent)
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	sub.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_child(sub)
	return card

func _build_front() -> void:
	_front = _box_column(7)
	_front.alignment=BoxContainer.ALIGNMENT_CENTER
	_menu.add_child(_front)
	var crest:=_label("◇    OS NOVE SELOS    ◇",13,GOLD)
	crest.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_front.add_child(crest)
	_front_title=_label("BRUMAVALE",54,PAPER,true)
	_front_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_front_title.add_theme_color_override("font_shadow_color",Color("#101620"))
	_front_title.add_theme_constant_override("shadow_offset_x",2)
	_front_title.add_theme_constant_override("shadow_offset_y",3)
	_front.add_child(_front_title)
	var subtitle:=_label("A JORNADA DO VALE",17,GOLD,true)
	subtitle.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_front.add_child(subtitle)
	var divider:=HSeparator.new()
	_front.add_child(divider)
	_prompt=_label("Toque na tela para começar",20,PAPER,true)
	_prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_front.add_child(_prompt)
	_front_actions=_box_column(6)
	_front.add_child(_front_actions)
	var slot_row:=_box_row(6)
	_front_actions.add_child(slot_row)
	for i in 2:
		var slot:=_button("Save %d\nVazio"%(i+1),_command.bind("select_save_slot",i),46)
		slot.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		slot.toggle_mode=true
		_slot_buttons.append(slot)
		slot_row.add_child(slot)
	_front_continue=_button("Continuar aventura   ›",_command.bind("continue"),42,"GoldButton")
	_front_actions.add_child(_front_continue)
	_front_actions.add_child(_button("Nova aventura   ✦",_show_creator,42,"GoldButton"))
	_front_actions.add_child(_button("Importar progresso",_command.bind("import_save"),35))
	if OS.has_feature("android"):
		_front_actions.add_child(_button("Copiar diagnóstico",_command.bind("copy_diagnostics"),32))
	_front_status=_label("",13,QUIET)
	_front_status.clip_text=true
	_front_status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_front_actions.add_child(_front_status)
	var version_label:=_label("RPG OFFLINE  ·  "+Content.CONTENT_VERSION,11,QUIET)
	version_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_front.add_child(version_label)
	_splash=_button("",_show_front)
	for key in ["normal","hover","pressed","focus"]: _splash.add_theme_stylebox_override(key,StyleBoxEmpty.new())
	_menu.add_child(_splash)
	_splash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_splash.hide()


func _select_style(index: int, key: String) -> void:
	_avatar[key]=APPEARANCE_CHOICES[key][index][0]
	_update_creator()


func _randomize_appearance() -> void:
	for palette in PALETTES:
		_avatar[palette[0]]=palette[2].pick_random()[0]
	for key in APPEARANCE_CHOICES:
		_avatar[key]=APPEARANCE_CHOICES[key].pick_random()[0]
	_avatar.skin=Ancestry.look(_avatar.race)[1].pick_random()
	_avatar.heritage=str(randi_range(0,2))
	_avatar.bodyType=str(randi_range(0,2))
	_update_creator()


func _select_race(id: String) -> void:
	_avatar.race=id
	var look:Array=Ancestry.look(id)
	_avatar.skin=look[1][0]
	_avatar.hair=look[3]
	_avatar.eyes=look[4]
	_avatar.heritage="0"
	_avatar.bodyType="1"
	_avatar.tunic=Living.RACES[id].color
	_avatar.accent="#"+Color(Living.RACES[id].color).darkened(.3).to_html(false)
	_update_creator()


func _select_class(id: String) -> void:
	_avatar.classId = id
	_avatar.starterWeapon=Lineages.STARTER_WEAPONS[id]
	_update_creator()


func _select_arcane_weapon(id:String)->void:
	_avatar.classId="mystic"
	_avatar.starterWeapon=id
	_update_creator()

func _select_color(key: String, hex: String) -> void:
	_avatar[key] = hex
	_update_creator()


func _turn_portrait(delta:int)->void:
	var directions:=["down","right","up","left"]
	_preview_facing=directions[posmod(directions.find(_preview_facing)+delta,4)]
	_update_hero_preview()

func _update_hero_preview()->void:
	var preview:=_avatar.duplicate()
	preview["vocationMode"]=true
	preview["_previewFacing"]=_preview_facing
	_set_portrait(_hero_preview,preview)
	if is_instance_valid(_appearance_preview):_appearance_preview.texture=_hero_preview.texture

# 36 actual cropped portraits from the approved concept sheet.
# The customizable in-world hero keeps its directional equipment layers.
const VOCATION_PORTRAITS=preload("res://assets/ui/vocation_portraits.webp")
const VOCATION_RACE_ORDER=["human","sylvan","forgekin","veiled","tideborn","astral","orc","goblin","troll","undead","dragonkin","demon"]
static func _vocation_portrait(race:String,class_id:String)->AtlasTexture:
	var race_index:int=maxi(0,VOCATION_RACE_ORDER.find(race))
	var class_index:int=maxi(0,["guardian","scout","mystic"].find(class_id))
	var atlas:=AtlasTexture.new()
	atlas.atlas=VOCATION_PORTRAITS
	atlas.region=Rect2(Vector2((posmod(race_index,3)*3+class_index)*96,floori(float(race_index)/3.0)*96),Vector2(96,96))
	atlas.filter_clip=true
	return atlas

func _update_creator() -> void:
	if _preview_race!=_avatar.race:
		_preview_race=_avatar.race
		_skin_option.clear()
		_heritage_option.clear()
		for e in Ancestry.palette(_avatar.race):
			var swatch:=Image.create(20,20,false,Image.FORMAT_RGBA8)
			swatch.fill(Color(e[0]))
			_skin_option.add_icon_item(ImageTexture.create_from_image(swatch),e[1])
			_skin_option.set_item_metadata(_skin_option.item_count-1,e[0])
		for e in Ancestry.variants(_avatar.race):_heritage_option.add_item(e[1])
	for i in _skin_option.item_count:
		if _skin_option.get_item_metadata(i)==_avatar.skin:_skin_option.select(i)
	_heritage_option.select(int(_avatar.get("heritage","0")))
	_body_option.select(int(_avatar.get("bodyType","1")))
	_gender_option.select(1 if _avatar.get("gender","male")=="female" else 0)
	_creator_identity.text=Living.RACES[_avatar.race].name+" · "+Lineages.WEAPON_NAMES[_avatar.classId]+"\n"+Content.MAPS[Content.HOMELANDS.city_for(_avatar.race)].name+"\n✧ "+Lineages.tradition(_avatar.race)
	var card_key:String=_avatar.classId+":"+str(_avatar.get("gender","male"))
	if _creator_cache_class!=card_key:
		_creator_cache_class=card_key
		for id in _race_card_art:
			var look:Array=Ancestry.look(id)
			var preview:Dictionary={"race":id,"classId":_avatar.classId,"skin":look[1][0],"hair":look[3],"eyes":look[4],"heritage":"0","bodyType":"1","tunic":Living.RACES[id].color,"accent":"#aa9770"}
			preview.gender=_avatar.gender
			preview.vocationMode=true
			_set_portrait(_race_card_art[id],preview)
	var portrait_key:=str(_avatar)
	if _creator_portrait_key!=portrait_key:
		_creator_portrait_key=portrait_key
		for id in _class_card_art:
			var preview:Dictionary=_avatar.duplicate()
			preview.classId=id
			preview.vocationMode=true
			_set_portrait(_class_card_art[id],preview)
	for key in _style_options:
		for i in APPEARANCE_CHOICES[key].size():
			if APPEARANCE_CHOICES[key][i][0]==_avatar[key]: _style_options[key].select(i)
	for id in _race_buttons: _race_buttons[id].set_pressed_no_signal(id==_avatar.race)
	var power:=Ancestry.power(_avatar.race)
	var ratings:Dictionary=Model.Vocations.attributes(_avatar.race)
	_race_description.text=Living.RACES[_avatar.race].description+"\nCidade natal: "+Content.MAPS[Content.HOMELANDS.city_for(_avatar.race)].name+"\nVida %d/5 · Força %d/5 · Magia %d/5 · Agilidade %d/5 · Resistência %d/5"%[ratings.vida,ratings.forca,ratings.magia,ratings.agilidade,ratings.resistencia]+"\nTradição ancestral: "+power.name+". As habilidades disponíveis dependem da classe."
	for id in _class_buttons:
		_class_buttons[id].set_pressed_no_signal(id == _avatar.classId)
	for swatch in _swatches:
		swatch.button.set_pressed_no_signal(_avatar[swatch.key] == swatch.hex)
	var profile:Dictionary=Content.CLASSES[_avatar.classId]
	var preview_hp:int=roundi(profile.hp*(1.0+(int(ratings.vida)-3)*.10))
	var preview_mana:int=roundi(profile.mana*(1.0+(int(ratings.magia)-3)*.08))
	var names:PackedStringArray=[]
	for spell in Model.Vocations.skills(_avatar.race,_avatar.classId):
		names.append("Nv.%d · %s%s"%[spell.level,spell.name,"" if Model.VocationCombat.supports(spell) else " (em desenvolvimento)"])
	_class_description.text = "%s | PV: %d · Mana: %d | %s\n%s" % [profile.name,preview_hp,preview_mana,profile.description+(" · Varinha inicial" if _avatar.starterWeapon=="wand_starter" else ""), "\n".join(names)]
	for key in _custom_pickers:_custom_pickers[key].color=Color(_avatar[key])
	_update_hero_preview()


func _submit_character() -> void:
	var hero_name := _name_field.text.strip_edges()
	if hero_name.is_empty():
		show_toast("Digite um nome para sua aventura.")
		_name_field.grab_focus()
		return
	_avatar.name = hero_name
	_avatar.vocationMode=true
	_name_field.release_focus()
	_command("start", _avatar.duplicate())


func _set_portrait(node: TextureRect, avatar: Dictionary) -> void:
	if avatar_texture_provider.is_valid():
		var portrait: Variant = avatar_texture_provider.call(avatar)
		if portrait is Texture2D:
			node.texture = portrait


func _build_play() -> void:
	_play = Control.new()
	_play.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_play)
	_play.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# A full-width, opaque footer owns the objective and action controls.
	# Its background blocks clicks that land between buttons too.
	_action_dock = ColorRect.new()
	_action_dock.name = "FaixaDeAcoes"
	_action_dock.color = Color("#161f28")
	_action_dock.mouse_filter = Control.MOUSE_FILTER_STOP
	_play.add_child(_action_dock)
	_dock_divider = ColorRect.new()
	_dock_divider.color = COPPER
	_dock_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_action_dock.add_child(_dock_divider)
	_player_card = PanelContainer.new()
	_player_card.add_theme_stylebox_override("panel", _metal_frame(Color("172129f0"), COPPER, 7, true))
	_play.add_child(_player_card)
	var status := _box_row(8)
	_player_card.add_child(status)
	_player_portrait = _texture()
	_player_portrait.custom_minimum_size = Vector2(50, 56)
	status.add_child(_player_portrait)
	var health_column := _box_column(3)
	health_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.add_child(health_column)
	_player_name = _label("Andarilho", 15, PAPER, true)
	_player_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	health_column.add_child(_player_name)
	_player_class = _label("", 11, QUIET)
	health_column.add_child(_player_class)
	for meter in [["hp", Color("a14e46")], ["mana", Color("4974a4")], ["xp", Color("947437")]]:
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size.y = 14
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_theme_stylebox_override("background", _box(INK, BORDER, 1, 2, 0))
		bar.add_theme_stylebox_override("fill", _box(meter[1], Color.TRANSPARENT, 0, 2, 0))
		health_column.add_child(bar)
		var caption := _label("", 10, PAPER)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		caption.add_theme_color_override("font_outline_color", Color("1b1712"))
		caption.add_theme_constant_override("outline_size", 3)
		bar.add_child(caption)
		caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_bars[meter[0]] = bar
		_meter_labels[meter[0]] = caption
	_tab_row = _box_row(3)
	_play.add_child(_tab_row)
	for tab in [["inventory", "Mochila"], ["journal", "Diário"], ["map", "Mapa\nmúndi"], ["settings", "Menu"]]:
		var control := _button(tab[1], toggle_panel.bind(tab[0]), 48)
		control.toggle_mode = true
		control.add_theme_font_size_override("font_size", 11)
		control.clip_text = true
		control.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_tabs[tab[0]] = control
		_tab_row.add_child(control)
	_location = _placard(Color("172129f0"), 7, COPPER, true)
	_location_label = _label("◇  Vila do Vale", 15, GOLD, true)
	_location_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_location_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_location.add_child(_location_label)
	_play.add_child(_location)
	_target = _placard(Color("382820ef"), 6)
	_target_label = _label("", 13, Color("f4c38c"))
	_target_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_target_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_target_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_target_label.max_lines_visible=2
	_target.add_child(_target_label)
	_play.add_child(_target)
	_target.hide()
	_status = _placard(Color("#392e2eee"),5)
	_status_label = _wrap("",11,Color("#f2d2a9"))
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.max_lines_visible=3
	_status_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_status.add_child(_status_label)
	_play.add_child(_status)
	_status.hide()
	_objective = _placard(Color("161e26f0"), 6, COPPER, true)
	var objective_stack := _box_column(3)
	_objective.add_child(objective_stack)
	_money = _label("", 12, GOLD, true)
	_money.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objective_stack.add_child(_money)
	_objective_label = _wrap("", 13)
	_objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective_label.max_lines_visible=2
	_objective_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	objective_stack.add_child(_objective_label)
	_keyboard_tip = _label("Clique no inimigo para atacar · 1–6 poderes · 8 cura", 11, QUIET)
	_keyboard_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objective_stack.add_child(_keyboard_tip)
	_play.add_child(_objective)
	_toast = _placard(Color("302619f4"), 6)
	_toast_label = _wrap("", 14, GOLD)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_child(_toast_label)
	_play.add_child(_toast)
	_toast.hide()
	_build_controls()
	_build_panel()


func _placard(background: Color, pad: int, rim: Color = BORDER, engraved := false) -> PanelContainer:
	var item := PanelContainer.new()
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.add_theme_stylebox_override("panel", _metal_frame(background, rim, pad, engraved))
	return item


func _icon_button(text: String, icon_name: String, callback: Callable, height: int) -> Button:
	var button := _button(text, callback, height, "SlotButton")
	button.icon = ICONS[icon_name]
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 22)
	button.add_theme_font_size_override("font_size", 11)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.custom_minimum_size.x = 0
	return button


func _build_controls() -> void:
	_hotbar_plate = Panel.new()
	_hotbar_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hotbar_plate.add_theme_stylebox_override("panel", _metal_frame(Color("111820e8"), COPPER, 0, true))
	_play.add_child(_hotbar_plate)
	_extra_combat = _box_row(4)
	_play.add_child(_extra_combat)
	for i in range(6):
		var button:=_icon_button("Magia","power",_class_slot.bind(i),55)
		_hotbar["class"+str(i)]=button
		_extra_combat.add_child(button)
	var racial:=_icon_button("Dom","power",_racial_slot,55)
	_hotbar["racial"]=racial
	_extra_combat.add_child(racial)
	_combat = _box_row(4)
	_play.add_child(_combat)
	for spec in [["heal","Cura","heal"],["health","Vida","potion"],["mana","Mana","mana"],["rune","Runa","rune"],["torch","Tocha","tool"]]:
		var button := _icon_button(spec[1],spec[2],_hotbar_action.bind(spec[0]),54)
		_hotbar[spec[0]] = button
		_combat.add_child(button)
	var supreme:=_icon_button("Ascensão","power",_ascendance_slot,54)
	_hotbar["ascendance"]=supreme
	_combat.add_child(supreme)

func _ascendance_slot()->void:
	var spec:Dictionary=Evolution.signature(_state.get("player",{}))
	if not spec.is_empty():_command("class_skill",spec.id)

func _racial_slot()->void:
	var race:String=_state.get("player",{}).get("avatar",{}).get("race","human")
	_command("class_skill",Ancestry.power(race).id)

func _vocation_mode(player:Dictionary)->bool:
	return bool(player.get("avatar",{}).get("vocationMode",false))

func _class_spell_list(player:Dictionary)->Array:
	var avatar:Dictionary=player.get("avatar",{})
	if _vocation_mode(player):return Model.Vocations.skills(str(avatar.get("race","human")),str(avatar.get("classId","guardian")))
	return Lineages.skills(str(avatar.get("race","human")))

func _class_spell_data(player:Dictionary,base:Dictionary)->Dictionary:
	if not _vocation_mode(player):return Evolution.ability(player,base.id)
	var spec:Dictionary=base.duplicate(true)
	spec.short=str(spec.name).split(" ")[0].left(12)
	var shapes:Dictionary={"target":"Alvo único","self":"Pessoal","self_circle":"Área ao redor","target_circle":"Área no alvo","line":"Linha","cone":"Cone","chain":"Corrente"}
	spec.desc=str(shapes.get(spec.shape,""))+" · "+str(Rules.ELEMENTS.get(spec.element,Rules.ELEMENTS.physical).name)
	if not Model.VocationCombat.supports(spec):spec.desc+=" · Em desenvolvimento"
	return spec

func _class_slot(index:int)->void:
	var player:Dictionary=_state.get("player",{})
	var list:Array=_class_spell_list(player)
	if index<list.size():_command("class_skill",list[index].id)


func _hotbar_action(slot: String) -> void:
	var player: Dictionary = _state.get("player",{})
	match slot:
		"heal": _command("class_skill",Evolution.HEAL_ID)
		"health": _command("quick_potion",true)
		"mana": _command("quick_potion",false)
		"rune":
			var selected: String = player.get("selectedRune","rune_fire")
			if not player.get("inventory",{}).has(selected) or int(player.get("level",1))<int(Content.ITEMS.get(selected,{}).get("level",1)):
				toggle_panel("inventory")
				_select_inventory_category("rune")
			else: _command("cast_rune")
		_: _command(slot)


func _update_hotbar(player: Dictionary,state: Dictionary) -> void:
	var wound:Dictionary=player.get("injury",{})
	if float(wound.get("left",0))>0:
		_hotbar.health.tooltip_text=("Fratura" if wound.get("kind")=="fracture" else "Trauma")+" · %ds"%ceili(float(wound.left))
	var cds:Dictionary=state.get("cooldowns",{})
	var guest:bool=state.get("network",{}).get("mode")=="client"
	var list:Array=_class_spell_list(player)
	for i in range(6):
		var button:Button=_hotbar["class"+str(i)]
		button.visible=i<list.size()
		if i>=list.size():continue
		var spec:Dictionary=_class_spell_data(player,list[i])
		if button.get_meta("vocation_icon","")!=str(spec.id):
			button.set_meta("vocation_icon",str(spec.id))
			var art:Texture2D=VocationArt.icon(str(spec.id))
			button.icon=art if art!=null else ICONS.power
		var locked:bool=player.level<spec.level
		var cooldown:float=float(state.get("classCooldowns",{}).get(spec.id,0))
		button.text="Nv.%d"%spec.level if locked else ("%s %.0fs"%[spec.short,ceilf(cooldown)] if cooldown>0 else spec.short)
		button.tooltip_text="%s · Nível %d · %d mana · %s"%[spec.name,spec.level,spec.cost,spec.desc]
		button.disabled=locked or cooldown>0 or float(cds.get("skill",0))>0 or player.mana<spec.cost or player.get("afflictions",{}).has("shock")
		if spec.has("heal"):button.disabled=button.disabled or (player.hp>=player.maxHp and not (spec.get("cleanse",false) and (player.get("afflictions",{}).has("burn") or player.get("afflictions",{}).has("venom"))))
		if spec.has("manaGain"):button.disabled=button.disabled or player.mana>=player.maxMana
		if _vocation_mode(player):button.disabled=button.disabled or not Model.VocationCombat.supports(spec)
	var racial:Dictionary=Evolution.ability(player,"racial_"+Evolution.race_of(player))
	var racial_cd:float=float(state.get("classCooldowns",{}).get(racial.id,0))
	var rb:Button=_hotbar.racial
	rb.visible=not _vocation_mode(player)
	rb.text=("%.0fs"%ceilf(racial_cd)) if racial_cd>0 else racial.short
	rb.tooltip_text=racial.name+" · Dom racial · "+racial.desc
	rb.modulate=Color(Living.RACES[player.avatar.get("race","human")].color).lightened(.25)
	rb.disabled=racial_cd>0 or float(cds.get("skill",0))>0 or player.mana<racial.cost or player.get("afflictions",{}).has("shock")
	if racial.has("heal"):rb.disabled=rb.disabled or (player.hp>=player.maxHp and not (racial.get("cleanse",false) and (player.get("afflictions",{}).has("burn") or player.get("afflictions",{}).has("venom"))))
	if racial.has("manaGain"):rb.disabled=rb.disabled or player.mana>=player.maxMana
	var supreme:Button=_hotbar.ascendance
	supreme.visible=not _vocation_mode(player)
	var ascendance:Dictionary=Evolution.signature(player)
	var degree:int=Evolution.rank(player)
	supreme.modulate=Color(Living.RACES[Evolution.race_of(player)].color).lightened(.35)
	if ascendance.is_empty():
		supreme.text="Ascensão"
		supreme.disabled=true
		supreme.tooltip_text="Magia suprema · escolha um caminho na cidade natal. Grau II: nível 30 e 80 conjurações em combate."
	else:
		var cd:float=float(state.get("classCooldowns",{}).get(ascendance.id,0))
		supreme.text="%.0fs"%ceilf(cd) if cd>0 else ascendance.short
		supreme.tooltip_text=ascendance.name+" · Grau "+str(degree)+" · %d mana · %.0fs · "%[ascendance.cost,ascendance.delay]+ascendance.desc
		supreme.disabled=cd>0 or float(cds.get("skill",0))>0 or player.mana<ascendance.cost or player.get("afflictions",{}).has("shock")
		if ascendance.has("heal"):supreme.disabled=supreme.disabled or (player.hp>=player.maxHp and not (ascendance.get("cleanse",false) and (player.get("afflictions",{}).has("burn") or player.get("afflictions",{}).has("venom"))))
	var inv: Dictionary = player.get("inventory",{})
	for slot in ["health","mana"]:
		var num: int = int(inv.get(slot,0))+int(inv.get("greater_"+slot,0))
		var cd: float = float(cds.get("healthPotion" if slot=="health" else "manaPotion",0))
		var label: String = ("Vida" if slot=="health" else "Mana")+" ×%d" % num
		_hotbar[slot].text = "%.1fs" % cd if cd>0 else label
		_hotbar[slot].disabled = guest or cd>0 or num<=0 or player.get("hp" if slot=="health" else "mana",0)>=player.get("maxHp" if slot=="health" else "maxMana",1)
	var rune_id: String = player.get("selectedRune","rune_fire")
	var rune: Dictionary = Content.ITEMS.get(rune_id,{})
	var count: int = int(inv.get(rune_id,0))
	var rune_cd: float = float(cds.get("rune",0))
	var eligible: bool = count>0 and int(player.get("level",1))>=int(rune.get("level",1))
	var element: String = str(rune.get("rune_element","fire"))
	var short: String = "Prot." if element=="ward" else str(Rules.ELEMENTS.get(element,Rules.ELEMENTS.fire).short)
	_hotbar.rune.text = ("%.1fs" % rune_cd if rune_cd>0 else "%s ×%d" % [short,count]) if eligible else "Runas +"
	if _hotbar.rune.get_meta("rune_id","")!=rune_id:
		_hotbar.rune.set_meta("rune_id",rune_id)
		_hotbar.rune.icon = Visuals.item_texture(rune_id,rune) if not rune.is_empty() else ICONS.rune
	_hotbar.rune.disabled = guest or (eligible and (rune_cd>0 or int(player.get("mana",0))<maxi(1,int(rune.get("mana_cost",0))-int(LootRules.artifact_value(player,Content.ITEMS,"rune_cost"))) or player.get("afflictions",{}).has("shock")))
	_hotbar.rune.tooltip_text = str(rune.get("name","Runas"))+" · "+str(rune.get("description","Selecione uma runa na mochila."))
	var left: float = float(player.get("torchTime",0))
	_hotbar.torch.text = "Tocha %ds" % ceili(left) if player.get("torchLit",false) else ("Acender" if left>0 else "Tocha ×%d" % int(inv.get("torch",0)))
	_hotbar.torch.disabled = guest or (left<=0 and int(inv.get("torch",0))<=0)
	_hotbar.torch.tooltip_text = "Ilumina cavernas e noites. Toque de novo para apagar e conservar a tocha."
	var heal:Dictionary=Evolution.ability(player,Evolution.HEAL_ID)
	var heal_cd:float=float(state.get("classCooldowns",{}).get(Evolution.HEAL_ID,0))
	_hotbar.heal.text="Cura %.0fs"%ceilf(heal_cd) if heal_cd>0 else "Cura"
	_hotbar.heal.disabled=heal_cd>0 or float(cds.get("skill",0))>0 or player.mana<heal.cost or player.hp>=player.maxHp or player.get("afflictions",{}).has("shock")
	_hotbar.heal.tooltip_text="Cura universal (8) · %d PV · %d mana · %.0fs de recarga"%( [roundi(player.maxHp*float(heal.heal)),heal.cost,heal.delay])


func _build_panel() -> void:
	_inventory_shade = ColorRect.new()
	_inventory_shade.color = Color("#080d0bda")
	_inventory_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_play.add_child(_inventory_shade)
	_inventory_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_inventory_shade.hide()
	_panel = PanelContainer.new()
	_play.add_child(_panel)
	var body := _box_column(8)
	_panel.add_child(body)
	var header := _box_row(8)
	body.add_child(header)
	_panel_title = _label("Mochila", 23, GOLD, true)
	_panel_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_panel_title)
	header.add_child(_button("×", _close_panel, 36))
	_inventory_status = _wrap("JOGO PAUSADO",12,Color("#b6d5a7"))
	body.add_child(_inventory_status)
	_inventory_status.hide()
	_inventory_tabs = GridContainer.new()
	_inventory_tabs.columns = 5
	_inventory_tabs.add_theme_constant_override("h_separation",4)
	_inventory_tabs.add_theme_constant_override("v_separation",4)
	body.add_child(_inventory_tabs)
	for category in INVENTORY_CATEGORIES:
		var button := _icon_button(category[1],category[0],_select_inventory_category.bind(category[0]),48)
		button.toggle_mode=true
		_inventory_buttons[category[0]]=button
		_inventory_tabs.add_child(button)
	_inventory_tabs.hide()
	_panel_scroll = _scroll()
	_panel_scroll.capture_allowed = func(): return not is_modal_open()
	body.add_child(_panel_scroll)
	_panel_body = _box_column(11)
	_panel_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel_scroll.add_child(_panel_body)
	_panel.hide()


func _build_dialog() -> void:
	_modal = ColorRect.new()
	_modal.color = Color("090d0ac3")
	_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_modal)
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dialog = PanelContainer.new()
	_dialog.add_theme_stylebox_override("panel", _box(PANEL, Color("8c7c55"), 1, 5, 14))
	_modal.add_child(_dialog)
	var layout := _box_column(11)
	_dialog.add_child(layout)
	var header := _box_row(8)
	layout.add_child(header)
	_dialog_title = _label("Conversa", 24, GOLD, true)
	_dialog_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_dialog_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_dialog_title)
	header.add_child(_button("×", _close_notice, 36))
	_dialog_scroll = _scroll()
	layout.add_child(_dialog_scroll)
	_dialog_body = _box_column(11)
	_dialog_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dialog_scroll.add_child(_dialog_body)
	_modal.hide()


func _command(name: String, payload: Variant = null) -> void:
	action.emit(name, payload)


func _set_meter(id: String, heading: String, amount: float, limit: float) -> void:
	var bar: ProgressBar = _bars[id]
	bar.max_value = maxf(1.0, limit)
	bar.value = amount
	_meter_labels[id].text = "%s %d/%d" % [heading, ceili(amount), int(limit)]


func _close_panel() -> void:
	_active_panel = ""
	_pane_signature = ""
	if is_instance_valid(_inventory_shade):
		_inventory_shade.hide()
		_inventory_tabs.hide()
		_inventory_status.hide()
	_panel.hide()
	if OS.has_feature("android") or ProjectSettings.get_setting("brumavale/safe_mode",false):
		# Large atlas/journal trees should not remain resident while playing.
		_panel_scroll.reset_gesture()
		_clear_children(_panel_body)
	for id in _tabs:
		_tabs[id].set_pressed_no_signal(false)


func _close_notice() -> void:
	if is_instance_valid(_rescue_screen) and _rescue_screen.visible:
		_rescue_screen.hide()
		_notice={}
		_command("close_notice")
		return
	if is_modal_open():
		_notice = {}
		_modal.hide()
		_command("close_notice")


func _clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


func _list_card(accent: Color = Color("899678")) -> PanelContainer:
	var card := PanelContainer.new()
	card.mouse_filter=Control.MOUSE_FILTER_PASS
	card.add_theme_stylebox_override("panel",_box(Color("293640"),accent,2,8,10))
	return card



func _entry_body(parent: Container, accent: Color = Color("899678")) -> VBoxContainer:
	var card := _list_card(accent)
	parent.add_child(card)
	var body := _box_column(6)
	card.add_child(body)
	return body


func _item_card(id: String, count: int, player: Dictionary, kind: String) -> PanelContainer:
	var item: Dictionary = Content.ITEMS[id]
	var inventory: Dictionary = player.get("inventory", {})
	var worn: bool = id in player.get("equipment", {}).values()
	var accent:=Color(LootRules.COLORS[LootRules.rarity(item)])
	var card := _list_card(GOLD if worn and kind=="use" else accent)
	card.set_meta("item_id",id)
	var body := _box_column(6)
	card.add_child(body)
	var title := str(item.name)
	if kind=="guide" and item.kind=="rune": title += " · Não possui"
	var quality: int = int(player.get("quality",{}).get(id,0))
	var refinement: int = int(player.get("refinements",{}).get(id,0))
	if kind != "buy" and item.kind == "equipment":
		if quality>0: title += " · "+["","Fina","Excepcional","Perfeita"][quality]
		if refinement>0: title += " +%d" % refinement
	if count > 1:
		title += " ×%d" % count
	var heading := _box_row(8)
	body.add_child(heading)
	var icon_frame := PanelContainer.new()
	icon_frame.custom_minimum_size=Vector2(64,64)
	icon_frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	icon_frame.add_theme_stylebox_override("panel",_box(Color("152029"),GOLD if worn and kind=="use" else Color("68767e"),1,6,7))
	heading.add_child(icon_frame)
	var icon := _texture()
	icon.texture = Visuals.display_item_texture(id,item)
	icon.custom_minimum_size=Vector2(48,48)
	if item.has("regional_tint") and item.kind!="equipment":icon.modulate=Color.WHITE.lerp(Color(item.regional_tint),.55)
	if item.has("spoils"):
		if not item.get("unique",false) and item.kind!="equipment": icon.modulate=Color.WHITE.lerp(Color(item.tint),0.45)
		icon_frame.add_theme_stylebox_override("panel",_box(Color("152029"),accent,2,6,7))
	icon_frame.add_child(icon)
	var name_label:=_wrap(title,17,GOLD if worn and kind=="use" else PAPER)
	name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_child(name_label)
	var tags := PackedStringArray()
	if worn:
		tags.append("Equipado")
	if kind != "buy" and item.kind == "equipment" and (quality>0 or refinement>0):
		tags.append("Bônus +%d %s" % [(quality+refinement)*2,"ataque" if item.slot=="weapon" else "defesa"])
	if item.has("attack"):
		tags.append("+%d ataque" % item.attack)
	if item.has("defense"):
		tags.append("+%d defesa" % item.defense)
	if item.has("rarity"):
		tags.append(item.rarity)
	if item.kind=="equipment": tags.append(str(Content.GEAR_SLOTS.get(item.slot,item.slot)))
	if item.kind=="equipment" and item.slot=="weapon":
		var profile:=GearIdentity.profile(id,item)
		var branch:Dictionary=Content.BRANCHES[item.branch]
		var base:Dictionary=Content.CLASSES[branch.get("combatClass",{"sword":"guardian","bow":"scout","staff":"mystic"}.get(item.branch,"guardian"))]
		tags.append("Alcance %d · %.2fs/golpe"%[int(branch.get("range",base.range))+int(profile.reach),float(branch.get("attackDelay",base.attackDelay))*float(profile.delay)])
		if not str(profile["trait"]).is_empty():body.add_child(_wrap("✦ "+str(profile.name)+" · "+str(profile.text)+" Recarga: %.1fs."%float(profile.cd),14,accent))
	if item.has("level"):
		if item.kind=="rune": tags.append("Nv. %d · %d mana · 5,5s" % [item.level,maxi(1,int(item.mana_cost)-int(LootRules.artifact_value(player,Content.ITEMS,"rune_cost")))])
		else: tags.append("Nv. %d · Maestria %d" % [item.level,item.get("mastery",0)])
	if item.has("element"): tags.append("Elemento: "+Rules.element_name(Rules.weapon_element(item.element)))
	if id.begins_with("frontier_"):
		body.add_child(_wrap("Espólio exclusivo dos vigias da fronteira.",12,GOLD))
	for species in Rules.RESIST_LOOT:
		if Rules.RESIST_LOOT[species]==id: body.add_child(_wrap("Espólio raro: "+Content.ENEMY_TYPES[species].name,12,GOLD))
	for element in item.get("resists",{}):
		tags.append("Resiste %s %d%%" % [Rules.element_name(element),roundi(float(item.resists[element])*100)])
	if not tags.is_empty():
		body.add_child(_wrap(" · ".join(tags), 12, GOLD))
	body.add_child(_wrap(str(item.get("description", "")), 13, QUIET))
	if item.has("spoils"): body.add_child(_wrap("Origem: "+Biomes.FAMILIES[item.spoils].name,12,accent))
	if item.has("regional_origin"):body.add_child(_wrap("Tradição de "+Content.MAPS[item.regional_origin].name,12,Color(item.regional_tint)))
	if item.get("unique",false):
		body.add_child(_wrap("✦ "+item.artifact_hint,14,Color("#e7b5f3")))
		body.add_child(_wrap("Artefato único · amuleto · não vendável nem refinável",12,GOLD))
	if kind!="buy" and item.kind=="equipment":
		for affix in Lore.normalize_affixes(player.get("affixes",{}).get(id,[]),item):
			body.add_child(_wrap("✦ "+Lore.affix_text(affix),13,Color("#cdb1ed")))
	if Content.SETS.has(item.get("set","")):
		var set_id: String=item.set
		body.add_child(_wrap("Conjunto "+Content.SETS[set_id].name+" · %d peças equipadas" % int(player.get("setCounts",{}).get(set_id,0)),12,Color("#a8ddc6")))
	for species in Content.HUNT_DROPS:
		if Content.HUNT_DROPS[species].item==id:
			body.add_child(_wrap("Espólio exclusivo: "+Content.ENEMY_TYPES[species].name,12,GOLD))
	var choice: Button
	if kind == "buy":
		var price: int=Lore.buy_price(str(_notice.get("merchant","")),id,item,player)
		choice = _button("Comprar · %d moedas" % price, _command.bind("buy", id), 34)
		choice.disabled = player.get("gold", 0) < price
	elif kind == "sell" and item.has("sell"):
		choice = _button("Vender · %d moedas" % Lore.sell_price(str(_notice.get("merchant","")),id,item), _command.bind("sell", id), 34)
		choice.disabled = (worn and int(inventory.get(id, 0)) <= 1) or _quest_reserved(id)
		if _quest_reserved(id): choice.text="Reservado à missão"
	elif kind == "use" and item.kind == "consumable":
		choice = _button("Usar", _command.bind("use_item", id), 34)
		choice.disabled = float(_state.get("cooldowns",{}).get("antidote" if item.get("cleanse",false) else ("healthPotion" if item.has("heal") else "manaPotion"),0))>0
	elif kind=="use" and item.kind=="rune":
		choice = _button("✓ Runa preparada" if player.get("selectedRune")==id else "Preparar no atalho",_command.bind("select_rune",id),34)
		choice.disabled=player.get("selectedRune")==id or int(player.level)<int(item.level)
		if int(player.level)<int(item.level): choice.text="Requer nível %d" % item.level
	elif kind == "use" and id == "torch":
		choice = _button("Acender tocha",_command.bind("torch"),34)
		choice.disabled = bool(player.get("torchLit",false))
	elif kind == "use" and item.kind == "equipment" and not worn:
		choice = _button("Equipar", _command.bind("use_item", id), 34)
		choice.disabled = int(player.get("level", 1)) < int(item.get("level",1)) or int(player.get("mastery",{}).get(item.get("branch",""),0)) < int(item.get("mastery",0))
	if is_instance_valid(choice):
		choice.custom_minimum_size.y=42
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(choice)
	if kind == "use" and item.kind == "equipment" and refinement < 10 and not item.get("unique",false):
		var cost: int = 25*(refinement+1)
		var fragments: int = refinement/3+1
		var forge := _button("Refinar +%d · %d mo · %d runa(s)" % [refinement+1,cost,fragments],_command.bind("refine",id),36)
		forge.add_theme_font_size_override("font_size",13)
		forge.disabled = not _town_here() or player.gold<cost or int(inventory.get("rune_fragment",0))<fragments
		body.add_child(forge)
	return card


func _refresh_panel() -> void:
	if _active_panel.is_empty() or _panel_scroll.gesture_active():
		return
	var player: Dictionary = _state.get("player", {})
	var quest: Dictionary = _state.get("quest", {})
	var log: Array = _state.get("log", [])
	var signature := _active_panel
	match _active_panel:
		"inventory":
			signature += str([player.get("inventory"), player.get("equipment"), player.get("gold"),player.get("refinements"),player.get("quality"),player.get("affixes"),player.get("setCounts"),_state.mapId,_inventory_filter,player.get("selectedRune"),player.get("afflictions"),player.get("torchLit"),ceili(float(player.get("torchTime",0))),ceili(float(_state.get("cooldowns",{}).get("healthPotion",0))),ceili(float(_state.get("cooldowns",{}).get("manaPotion",0)))])
		"journal":
			signature += str([quest, log, _state.get("mapId"), player.get("inventory"),player.get("exploration"),player.get("sideQuests"),player.get("localReputation"),_adventure_signature(player),player.get("adventure",{}).get("history"),player.get("trackedQuest"),player.get("level"),player.get("discovered"),player.get("residentRequests"),_journal_filter])
		"adventures":
			signature += str([_adventure_signature(player),player.get("adventure",{}).get("history"),player.get("adventure",{}).get("regions"),_state.mapId,player.get("trackedQuest")])
		"identity":
			signature += str([player.get("avatar"),player.get("raceChosen"),player.get("level"),player.get("localReputation"),_state.mapId])
		"skills":
			signature += str([player.get("level"),player.get("mastery"),player.get("masteryPractice"),player.get("techniquePractice"),player.get("advancedPractice"),player.get("passivePractice"),player.get("skills"),player.get("equipment"),player.get("selectedSkill"),player.get("passives"),player.get("advancedRanks"),player.get("advancedBranch"),player.get("disciplines"),player.get("discipline"),player.get("lineageMastery"),player.get("exploration",{}).get("flags"),ceili(float(_state.get("cooldowns",{}).get("formReady",0))),_state.mapId,_state.get("classCooldowns",{}).values().any(func(cd):return float(cd)>0),float(_state.get("cooldowns",{}).get("combat",0))>0])
		"map":
			signature += str([_state.mapId,player.x,player.y,player.get("exploration"),_state.get("adventureSites"),player.get("trackedQuest"),quest,player.get("inventory"),player.get("sideQuests"),player.get("cityQuests"),player.get("residentRequests"),player.get("level")])
		"professions":
			signature += str([_state.mapId,player.get("professions"),player.get("inventory"),player.get("gold"),_recipe_filter])
		"factions":
			signature += str([player.get("faction"),player.get("reputation"),player.get("factionReward"),player.get("factionService"),player.get("inventory"),player.get("exploration",{}).get("flags"),player.get("localReputation"),player.get("adventure",{}).get("regions"),_state.mapId])
		"coop":
			signature += str(_state.get("network",{}))
		"commerce":
			signature += str([player.get("gold"),player.get("bank"),player.get("inventory"),player.get("contracts"),_state.mapId,floori(Time.get_unix_time_from_system()/86400.0)])
		"companions":
			signature += str([player.get("gold"),player.get("pet"),player.get("mount"),player.get("pets"),player.get("mounts"),player.get("avatar"),player.get("allies"),player.get("activeAlly"),player.get("level"),player.get("inventory"),_state.mapId])
		"property":
			signature += str([player.get("gold"),player.get("house"),player.get("farm"),player.get("inventory"),_state.mapId,floori(Time.get_unix_time_from_system()) if not player.get("farm",{}).is_empty() else 0])
		"chronicles":
			signature += str([_state.mapId,player.get("discovered"),player.get("exploration",{}).get("flags",{})])
		"civilizations":
			signature+=str([player.get("exploration",{}).get("flags",{}),player.get("bestiary"),_state.mapId])
		"trials":
			var trial:Dictionary=_state.get("trial",{})
			signature+=str([player.get("trials"),player.level,trial.get("id"),trial.get("wave"),ceili(float(trial.get("left",0)))])
		"legendary":
			signature+=str([player.get("legendary",{}).get("records"),player.get("level"),_state.mapId,_legendary_ui_now()/60])
		"mysteries":
			signature+=str([player.get("exploration",{}).get("flags"),player.get("mysteryLocks"),_state.mapId,Mysteries.now(player)])
		"world":
			signature += str([Calendar.slot(player),_state.mapId,player.get("discovered"),player.get("chronicle"),player.get("politics"),player.get("era"),player.get("residentRequests"),int(float(player.get("worldMinutes",480))/60),Age.chapter(player)])
		"relics":
			signature += str([player.get("lootDiscoveries"),player.get("inventory"),player.get("equipment"),player.get("exploration"),player.get("level")])
		"bestiary":
			signature += str([player.get("bestiary"),player.get("achievements"),player.get("level"),player.get("discovered"),player.get("refinements"),quest.get("expeditions"),player.get("rareDefeats")])
		"combat":
			signature += str([player.get("level"),player.get("equipment"),player.get("inventory"),player.get("selectedRune"),player.get("avatar"),player.get("affixes"),player.get("bonusResists"),ceili(float(player.get("wardTime",0)))])
		"hunt":
			var report: Dictionary=player.get("huntReport",{}).duplicate(true)
			report.seconds=floori(float(report.get("seconds",0)))
			signature += str(report)
		"appearance":
			signature += str([player.get("avatar"),_state.mapId])
		"settings":
			signature += str([_state.get("muted",false),player.get("autoLoot",true),_state.get("artMode","modern"),_state.get("zoomIndex",1)])
	if signature == _pane_signature:
		return
	_pane_signature = signature
	var scroll := _panel_scroll.scroll_vertical
	_clear_children(_panel_body)
	match _active_panel:
		"inventory":
			_render_inventory(player)
		"skills":
			_render_skills(player)
		"adventures":
			_render_adventures(player)
		"journal":
			_render_journey_journal(player)
		"map":
			_render_map(player)
		"professions":
			_render_professions(player)
		"factions":
			_render_factions(player)
		"coop":
			_render_coop()
		"commerce":
			_render_commerce(player)
		"companions":
			_render_companions(player)
		"property":
			_render_property(player)
		"chronicles":
			_render_chronicles(player)
		"bestiary":
			_render_bestiary(player)
		"civilizations":
			_render_civilizations(player)
		"trials":
			_render_trials(player)
		"legendary":
			_render_legendary(player)
		"mysteries":
			_render_mysteries(player)
		"world":
			_render_world_calendar(player)
		"relics":
			_render_relics(player)
		"combat":
			_render_combat(player)
		"hunt":
			_render_hunt(player)
		"identity":
			_render_identity(player)
		"appearance":
			_render_appearance(player)
		"settings":
			_panel_body.add_child(_label("Versão de conteúdo "+Content.CONTENT_VERSION,15,GOLD,true))
			_panel_body.add_child(_label("Apresentação gráfica",14,GOLD,true))
			var art_mode:String=str(_state.get("artMode","modern"))
			var current:int=maxi(0,ArtDirection.MODES.find(art_mode))
			var next_art:String=ArtDirection.MODES[(current+1)%ArtDirection.MODES.size()]
			_panel_body.add_child(_button("Arte: "+str(ArtDirection.MODE_LABELS.get(art_mode,"Detalhada")),_command.bind("graphics_art",next_art)))
			var zoom:int=clampi(int(_state.get("zoomIndex",1)),0,2)
			_panel_body.add_child(_button("Câmera: "+str(ArtDirection.ZOOM_LABELS[zoom]),_command.bind("graphics_zoom",(zoom+1)%3)))
			_panel_body.add_child(_wrap("Nova arte na Vila do Vale e na Mina do Breu. Econômica reduz a resolução do terreno; Clássica restaura a apresentação anterior. Não altera seu personagem nem seu progresso.",12,QUIET))
			_panel_body.add_child(_button("Saque automático: ATIVADO" if player.get("autoLoot",true) else "Saque automático: DESATIVADO",_command.bind("toggle_auto_loot")))
			_panel_body.add_child(_wrap("Ouro e itens de monstros derrotados vão direto para a mochila quando ativado.",13,QUIET))
			_panel_body.add_child(_button("Talentos e maestrias",toggle_panel.bind("skills")))
			_panel_body.add_child(_button("Mundo Vivo e clima",toggle_panel.bind("world")))
			_panel_body.add_child(_button("◇ Crônicas de aventura",toggle_panel.bind("adventures")))
			_panel_body.add_child(_button("✧ Mistérios do Vale",toggle_panel.bind("mysteries")))
			_panel_body.add_child(_button("✦ Caçadas Lendárias",toggle_panel.bind("legendary")))
			_panel_body.add_child(_button("◇ Provações do Vale",toggle_panel.bind("trials")))
			_panel_body.add_child(_button("⚑ Civilizações e territórios",toggle_panel.bind("civilizations")))
			_panel_body.add_child(_button("✦ Crônicas dos Nove Selos",toggle_panel.bind("chronicles")))
			_panel_body.add_child(_button("✧ Ficha do personagem",toggle_panel.bind("identity")))
			_panel_body.add_child(_button("✧ Aparência",toggle_panel.bind("appearance")))
			_panel_body.add_child(_button("◇ Guia da Cidade e Atlas" if _state.mapId=="village" else "◇ Atlas e mapa local",toggle_panel.bind("map")))
			_panel_body.add_child(_button("◆ Profissões e fabricação",toggle_panel.bind("professions")))
			_panel_body.add_child(_button("⚑ Facções e reputação",toggle_panel.bind("factions")))
			_panel_body.add_child(_button("◈ Banco e contratos",toggle_panel.bind("commerce")))
			_panel_body.add_child(_button("⚔ Registro de caçada",toggle_panel.bind("hunt")))
			_panel_body.add_child(_button("♞ Companheiros e montarias",toggle_panel.bind("companions")))
			_panel_body.add_child(_button("⌂ Propriedade e cultivo",toggle_panel.bind("property")))
			_panel_body.add_child(_button("✦ Combate elemental",toggle_panel.bind("combat")))
			_panel_body.add_child(_button("✦ Relicário e espólios",toggle_panel.bind("relics")))
			_panel_body.add_child(_button("☷ Bestiário",toggle_panel.bind("bestiary")))
			_panel_body.add_child(_button("◎ Grupo online",toggle_panel.bind("coop")))
			_panel_body.add_child(_button("Ativar som" if _state.get("muted",false) else "Silenciar som",_command.bind("sound")))
			_panel_body.add_child(_wrap("Toque no chão para andar. Toque em alguém para conversar, num monstro para atacar ou num prêmio para coletar."))
			_panel_body.add_child(_wrap("Teclado · WASD ou setas para andar, clique no inimigo para atacar, 1–6 para magias raciais, 7 para a magia suprema, 8 para curar, clique nos objetos e NPCs para interagir, B para a mochila, J para o diário, H/N para poções e U para a runa.", 13, QUIET))
			_panel_body.add_child(_button("Salvar progresso", _command.bind("save")))
			_panel_body.add_child(_button("Exportar save", _command.bind("export_save")))
			if OS.has_feature("android"):
				_panel_body.add_child(_button("Copiar diagnóstico",_command.bind("copy_diagnostics")))
			_panel_body.add_child(_button("Salvar e voltar ao início", _command.bind("return_menu")))
	if _active_panel in ["journal","map","relics","world","commerce","factions","mysteries","legendary","trials","civilizations"]:
		_fit_planner_width(_panel_body)
	# Recalculate after the previous panel minimum size is released.
	_layout.call_deferred()
	_panel_scroll.set_deferred("scroll_vertical", scroll)


func _fit_planner_width(parent:Node)->void:
	# Display long place names and headings on multiple lines. Buttons keep a
	# compact minimum width regardless of the system font or Android safe area.
	for child in parent.get_children():
		if child is Label:
			child.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		elif child is Button:
			child.clip_text=true
			child.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			child.tooltip_text=child.text
		_fit_planner_width(child)


func _practice_bar(parent: Container, amount: int, required: int, label: String, complete: bool = false) -> void:
	parent.add_child(_wrap(label+" · "+("Máximo" if complete else "%d/%d" % [amount,required]),12,QUIET))
	var bar := ProgressBar.new()
	bar.custom_minimum_size.y=12
	bar.max_value=maxi(1,required)
	bar.value=required if complete else amount
	bar.show_percentage=false
	bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background",_box(Color("152029"),Color("56644b"),1,3,0))
	bar.add_theme_stylebox_override("fill",_box(Color("a7b66f"),Color("d9d998"),1,3,0))
	parent.add_child(bar)


func _render_skills(player: Dictionary) -> void:
	var level: int = int(player.get("level",1))
	var mastery: Dictionary = player.get("mastery",{})
	var skills: Dictionary = player.get("skills",{})
	var weapon: String = Content.ITEMS[player.equipment.weapon].get("branch","sword")
	var race:String=player.avatar.get("race","human")
	_panel_body.add_child(_label(Living.RACES[race].name+" · "+Lineages.tradition(race),20,GOLD,true))
	_panel_body.add_child(_wrap("Toque no inimigo para atacar. As habilidades da combinação de raça e classe são liberadas por nível." if _vocation_mode(player) else "Toque no inimigo para atacar com a arma equipada. Toque no chão para andar sem perder o alvo. As magias são próprias da raça e liberadas por nível, independentemente da arma.",13,QUIET))
	var heal:Dictionary=Evolution.ability(player,Evolution.HEAL_ID)
	var magic:=_entry_body(_panel_body,Color("#91cfa1"))
	magic.add_child(_wrap("Cura universal · nível 1",16,GOLD))
	magic.add_child(_wrap("Restaura %d PV (%d%% da vida) · %d mana · %.0fs de recarga. Arcanismo: %d · Maestria de cajado: %d. Canalização: +%d%% de potência mágica com a arma atual."%[roundi(player.maxHp*float(heal.heal)),roundi(heal.heal*100),heal.cost,heal.delay,player.passives.get("arcane",0),mastery.get("staff",0),roundi((Evolution.magic_multiplier(player)-1.0)*100)],13,QUIET))
	magic.add_child(_wrap("Cajado e arcanismo fortalecem a cura e magias elementais. A prática efetiva durante combate desenvolve a aptidão.",12,QUIET))
	if not _vocation_mode(player):
		_render_lineage_evolution(player)
		_panel_body.add_child(_wrap("Adotar a nova vocação é opcional e permanente. Seus equipamentos antigos continuam na mochila; a classe escolhida limita o que pode equipar.",13,QUIET))
		var adopt:=_button("Adotar nova vocação",_command.bind("adopt_vocation",null),42)
		adopt.disabled=not _town_here() or float(_state.get("cooldowns",{}).get("combat",0))>0 or _state.get("network",{}).get("mode") in ["host","client","joining"]
		_panel_body.add_child(adopt)
	_panel_body.add_child(_label("Habilidades da classe" if _vocation_mode(player) else "Magias da raça",18,GOLD,true))
	for base in _class_spell_list(player):
		var spec:Dictionary=_class_spell_data(player,base)
		var card:=_entry_body(_panel_body,GOLD if level>=spec.level else Color("899678"))
		card.add_child(_wrap(("%s · "%("✓" if level>=spec.level else "Nv.%d"%spec.level))+spec.name,15,GOLD))
		card.add_child(_wrap("%s · %d mana · %.1fs de recarga"%[spec.desc,spec.cost,spec.delay],13,QUIET))
	var racial:Dictionary=Evolution.ability(player,"racial_"+race)
	_panel_body.add_child(_label("Dom inato · "+Living.RACES[player.avatar.race].name,18,GOLD,true))
	_panel_body.add_child(_wrap(racial.name+" · "+racial.desc+" · %d mana · %.0fs de recarga"%[racial.cost,racial.delay],14,GOLD))
	_panel_body.add_child(_label("Maestria de equipamentos",18,GOLD,true))
	_panel_body.add_child(_wrap("As maestrias e especializações antigas são preservadas. Os acertos com a arma e suas técnicas treinam a maestria. As magias raciais evoluem pelo nível.",13,QUIET))
	var active_discipline:Dictionary=player.get("discipline",{})
	_panel_body.add_child(_wrap("Especialização atual: "+("Neutra" if active_discipline.is_empty() else Model.Discipline.name_of(active_discipline.branch,active_discipline.path))+". Mude apenas fora de combate, após as recargas. A evolução começa no nível 10 e maestria 5.",13,GOLD))
	var neutral:=_button("✓ Postura neutra" if active_discipline.is_empty() else "Voltar à postura neutra",_command.bind("select_discipline",{"branch":"","path":""}),34)
	neutral.disabled=active_discipline.is_empty()
	_panel_body.add_child(neutral)
	for id in Content.BRANCHES:
		var spec: Dictionary = Content.BRANCHES[id]
		var rank: int = int(skills.get(id,0))
		var m: int = int(mastery.get(id,0))
		var compatible: bool = id == weapon or (id=="shield" and weapon=="sword" and player.equipment.has("shield"))
		var body := _entry_body(_panel_body,GOLD if compatible else Color("899678"))
		body.add_child(_wrap("%s · Maestria %d%s" % [spec.name,m," · Em uso" if compatible else ""],16,GOLD))
		body.add_child(_wrap("Aumenta "+("a defesa com escudo. Receba golpes ou use suas técnicas." if id=="shield" else "o ataque com a arma. Acerte inimigos para evoluir."),13,QUIET))
		_practice_bar(body,int(player.get("masteryPractice",{}).get(id,0)),Model.mastery_required(m),"Prática até a próxima maestria",m>=Model.MASTERY_CAP)
		body.add_child(_wrap("%s · %s" % [spec.skill,"Grau %d/10" % rank if rank else "Bloqueada"],14,GOLD))
		body.add_child(_wrap(spec.description,12,QUIET))
		if rank:
			_practice_bar(body,int(player.get("techniquePractice",{}).get(id,0)),Model.technique_required(rank),"Usos da técnica",rank>=Model.TECHNIQUE_CAP)

		else:
			body.add_child(_wrap("Liberação automática: nível %d/10 · maestria %d/5." % [mini(level,10),mini(m,5)],12,QUIET))
		var adv: Dictionary = Content.ADVANCED[id]
		var advanced_rank: int = int(player.get("advancedRanks",{}).get(id,0))
		body.add_child(_wrap("✧ %s · %s" % [adv.name,"Grau %d/5" % advanced_rank if advanced_rank else "Bloqueada"],14,GOLD))
		body.add_child(_wrap(adv.desc,12,QUIET))
		if advanced_rank:
			_practice_bar(body,int(player.get("advancedPractice",{}).get(id,0)),Model.advanced_required(advanced_rank),"Usos da técnica avançada",advanced_rank>=Model.ADVANCED_CAP)

		else:
			body.add_child(_wrap("Liberação automática: nível %d/20 · maestria %d/10 · técnica %d/3." % [mini(level,20),mini(m,10),mini(rank,3)],12,QUIET))
		body.add_child(_wrap("Especializações · "+("golpes recebidos de inimigos" if id=="shield" else "ataques básicos acertados")+" / técnicas da arma",14,GOLD))
		for path in Model.Discipline.PATHS:
			var degree:int=Model.Discipline.rank(player,id,path)
			var count:int=Model.Discipline.count(player,id,path)
			var next:int=mini(2,degree+1)
			var picked:bool=active_discipline.get("branch","")==id and active_discipline.get("path","")==path
			body.add_child(_wrap(Model.Discipline.name_of(id,path)+" · Grau %d/2"%degree,14,GOLD))
			body.add_child(_wrap(Model.Discipline.description(path,maxi(1,degree)),12,QUIET))
			_practice_bar(body,count,Model.Discipline.requirements(path,next),"Ações confirmadas",degree==2)
			if degree<2:
				body.add_child(_wrap("Próximo grau: nível %d · maestria %d · técnica %d." % [Model.Discipline.LEVEL[next-1],Model.Discipline.MASTERY[next-1],Model.Discipline.TECHNIQUE[next-1]],12,QUIET))
			var choose:=_button("✓ Especialização ativa" if picked else "Adotar especialização",_command.bind("select_discipline",{"branch":id,"path":path}),32)
			choose.disabled=not compatible or degree==0 or picked
			body.add_child(choose)
	_panel_body.add_child(_label("Talentos passivos",18,GOLD,true))
	for id in Content.PASSIVES:
		var spec: Dictionary = Content.PASSIVES[id]
		var rank: int = int(player.passives.get(id,0))
		var entry := _entry_body(_panel_body)
		entry.add_child(_wrap("%s · %d/%d" % [spec.name,rank,spec.max],15,GOLD))
		entry.add_child(_wrap(spec.description+" "+spec.practice,13))
		_practice_bar(entry,int(player.get("passivePractice",{}).get(id,0)),Model.passive_required(rank),"Prática",rank>=spec.max)


func _set_journal_filter(id:String)->void:
	_journal_filter=id
	_pane_signature=""
	_panel_scroll.scroll_vertical=0
	_refresh_panel()


func _follow_tracked()->void:
	_close_panel()
	_command("follow_quest")


func _render_tracking_card(parent:Container)->void:
	var selected:Dictionary=Tracker.current(_state)
	if selected.is_empty():
		parent.add_child(_wrap("Escolha Rastrear no Diário para fixar um objetivo no HUD e no Atlas.",13,QUIET))
		return
	var card:=_entry_body(parent,Color("#d9bd84"))
	card.add_child(_label("◇  JORNADA RASTREADA",12,GOLD,true))
	card.add_child(_wrap(selected.title,17,PAPER))
	card.add_child(_wrap(selected.hint,14,QUIET))
	if selected.has("detail"): card.add_child(_wrap(selected.detail,13,QUIET))
	if selected.status in ["active","available"]:
		var plan:Dictionary=Tracker.plan(_state,selected)
		if not selected.map.is_empty():
			card.add_child(_wrap("Destino: "+_floor_name(Content.MAPS[selected.map]),13,GOLD))
		card.add_child(_wrap(plan.note,13,QUIET))
		if not plan.steps.is_empty():
			var route:PackedStringArray=[Content.MAPS[_state.mapId].name]
			for step in plan.steps: route.append(Content.MAPS[step.to].name)
			card.add_child(_wrap(" → ".join(route),13,GOLD))
			var needed:int=0
			for step in plan.steps:
				needed=maxi(needed,int(Content.MAPS[step.to].min_level))
				if not str(step.block).is_empty():
					card.add_child(_wrap("Requisito em "+Content.MAPS[step.from].name+": "+str(step.block),13,Color("#e5ac87")))
			if int(_state.player.level)<needed:
				card.add_child(_wrap("Atenção: a rota atravessa áreas recomendadas para o nível %d ou superior." % needed,13,Color("#e5ac87")))
		var next:Dictionary=plan.next
		if not next.is_empty():
			var point:Vector2i=next.point
			card.add_child(_wrap("%s · %d, %d" % [next.name,point.x+1,point.y+1],13,QUIET))
			var follow:=_button("Ir à próxima passagem" if next.kind in ["gate","passage"] else "Ir ao objetivo",_follow_tracked,42,"GoldButton")
			follow.disabled=not str(next.block).is_empty() or _state.get("network",{}).get("mode","offline")=="client"
			card.add_child(follow)
			card.add_child(_wrap("Sem teleporte ou combate automático. Toque no objetivo para interagir.",12,QUIET))
	else:
		card.add_child(_wrap("Jornada "+Tracker.STATUS[selected.status].to_lower()+". Selecione outra.",13,GOLD))
	card.add_child(_button("Parar de rastrear",_command.bind("track_quest",""),34))


func _render_journey_journal(player:Dictionary)->void:
	var entries:Array[Dictionary]=Tracker.catalog(_state)
	var counts:Dictionary={"active":0,"available":0,"complete":0,"locked":0,"all":entries.size()}
	for e in entries: counts[e.status]+=1
	_panel_body.add_child(_label("Diário de jornadas",19,GOLD,true))
	_panel_body.add_child(_wrap("%d em curso · %d disponíveis · %d concluídas" % [counts.active,counts.available,counts.complete],13,QUIET))
	_render_tracking_card(_panel_body)
	var filters:=GridContainer.new()
	filters.columns=2
	filters.add_theme_constant_override("h_separation",5)
	filters.add_theme_constant_override("v_separation",5)
	_panel_body.add_child(filters)
	for filter in ["active","available","complete","all"]:
		var label:String="Todas" if filter=="all" else Tracker.STATUS[filter]
		var button:=_button("%s · %d" % [label,counts[filter]],_set_journal_filter.bind(filter),34)
		button.toggle_mode=true
		button.set_pressed_no_signal(_journal_filter==filter)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		filters.add_child(button)
	var found:=0
	for e in entries:
		if _journal_filter!="all" and e.status!=_journal_filter: continue
		found+=1
		var selected:bool=e.id==player.get("trackedQuest","")
		var card:=_entry_body(_panel_body,GOLD if selected else (Color("#9bceae") if e.status=="complete" else BORDER))
		card.add_child(_wrap(e.category.to_upper()+" · "+Tracker.STATUS[e.status],12,GOLD if selected else QUIET))
		card.add_child(_wrap(e.title,16,GOLD))
		if not e.map.is_empty(): card.add_child(_wrap(_floor_name(Content.MAPS[e.map])+" · Nv. %d" % e.level,12,QUIET))
		card.add_child(_wrap(e.hint,14,PAPER))
		if e.has("detail"): card.add_child(_wrap(e.detail,12,GOLD))
		if e.status in ["active","available"] and not selected:
			var track:=_button("◇ Rastrear jornada",_command.bind("track_quest",e.id),34)
			track.disabled=_state.get("network",{}).get("mode","offline")=="client"
			card.add_child(track)
		elif selected: card.add_child(_wrap("Rastreada",12,GOLD))
	if found==0: _panel_body.add_child(_wrap("Nenhuma jornada nesta categoria.",14,QUIET))
	_panel_body.add_child(_button("Abrir Atlas",toggle_panel.bind("map"),38))
	_panel_body.add_child(_button("Crônicas e consequências",toggle_panel.bind("adventures"),38))
	_panel_body.add_child(_label("Últimos acontecimentos",17,GOLD,true))
	for event in _state.get("log",[]): _panel_body.add_child(_wrap(str(event.get("text","")),13,QUIET))


func _render_map(player: Dictionary) -> void:
	_panel_body.add_child(_wrap(_floor_name(Content.MAPS[_state.mapId]),18,GOLD))
	var current_map: Dictionary=Content.MAPS[_state.mapId]
	_panel_body.add_child(_wrap("MAPA-MÚNDI · sua posição, rotas conhecidas e destino rastreado",14,GOLD))
	var guidance:Dictionary=Tracker.guidance(_state)
	var route_map:=MapView.new()
	route_map.setup(_state,true,false,guidance)
	_panel_body.add_child(route_map)
	_panel_body.add_child(_wrap("Anel branco: você · losango dourado: objetivo · linha dourada: rota da missão. Selecione uma missão no Diário para alterar o destino.",12,QUIET))
	if not guidance.is_empty():
		_panel_body.add_child(_wrap("Você está em "+current_map.name+" · Destino: "+(Content.MAPS[guidance.map].name if Content.MAPS.has(guidance.map) else "Reunir materiais"),14,GOLD))
		if guidance.id!=player.get("trackedQuest",""):
			_panel_body.add_child(_wrap("Missão sugerida: "+guidance.title+" · "+guidance.hint,13,QUIET))
			var pin:=_button("Rastrear esta missão",_command.bind("track_quest",guidance.id),38,"GoldButton")
			pin.disabled=_state.get("network",{}).get("mode","offline")=="client"
			_panel_body.add_child(pin)
	_render_tracking_card(_panel_body)
	_panel_body.add_child(_button("Escolher missão no Diário",toggle_panel.bind("journal"),38))
	_panel_body.add_child(_button("Escolher destino de viagem",_scroll_to_destinations,38))
	_panel_body.add_child(_wrap(current_map.history,14,QUIET))
	if current_map.has("culture"):_panel_body.add_child(_wrap("Cultura · "+current_map.culture,15,GOLD))
	if current_map.has("city_quests"):
		_panel_body.add_child(_label("Lugares e missões exclusivos",17,GOLD,true))
		for site in current_map.local_sites:
			_panel_body.add_child(_wrap(site.name+" · %d, %d"%[site.x+1,site.y+1],13,QUIET))
		for q in current_map.city_quests:
			var e:=Tracker.entry(_state,"city:"+q.id)
			var card:=_entry_body(_panel_body)
			card.add_child(_wrap(q.title+" · "+Tracker.STATUS[e.status],14,GOLD))
			if e.status!="complete":card.add_child(_button("Rastrear missão local",_choose_travel.bind(e.id),34))
	if current_map.has("regional_market"):
		var market:Dictionary=current_map.regional_market
		_panel_body.add_child(_wrap("Economia: "+market.title+" · "+market.material_name,14,GOLD))
		_panel_body.add_child(_wrap("Coleta em "+Content.MAPS[market.source].name+" · "+Content.ITEMS[market.gear[0]].name+" e "+Content.ITEMS[market.gear[1]].name,13,QUIET))
	if current_map.has("regional_resources"):
		var goods:=PackedStringArray()
		for id in current_map.regional_resources:goods.append(Content.ITEMS[id].name)
		_panel_body.add_child(_wrap("Recursos regionais: "+", ".join(goods),13,GOLD))
	if current_map.has("dominant_race"):
		_panel_body.add_child(_wrap("Povo predominante: "+Living.RACES[current_map.dominant_race].name+" · "+current_map.architecture_material,14,GOLD))
		var fauna:PackedStringArray=[]
		for id in current_map.local_fauna: fauna.append(Content.ENEMY_TYPES[id].name)
		if not fauna.is_empty(): _panel_body.add_child(_wrap("Criaturas da região: "+", ".join(fauna),13,QUIET))
		if not current_map.get("town",false): _panel_body.add_child(_wrap("Estradas de pedra ligam as saídas e cidades. Viajantes abaixo do nível regional podem percorrê-las sem iniciar combate; fora delas, as criaturas são perigosas.",13,QUIET))
	_panel_body.add_child(_button("História e desafios",toggle_panel.bind("chronicles"),40))
	_panel_body.add_child(_wrap("%d × %d quadrículas · %d setores novos" % [current_map.width,current_map.height,current_map.zones.size()],13,QUIET))
	_panel_body.add_child(_label("Mapa geral",15,GOLD,true))
	var local := MapView.new()
	local.setup(_state)
	_panel_body.add_child(local)
	_panel_body.add_child(_label("Nas proximidades",15,GOLD,true))
	var detail := MapView.new()
	detail.setup(_state,false,true)
	_panel_body.add_child(detail)
	_panel_body.add_child(_wrap("Branco: você · Dourado: passagem · Laranja: baú · Vermelho: armadilha · Verde: mecanismos · Azul: marco · Violeta: aventura · Anel dourado: jornada rastreada · Losango colorido: desafio dos selos",12,QUIET))
	for gate in Content.MAPS[_state.mapId].exits:
		_panel_body.add_child(_wrap("→ %s · %d, %d" % [Content.MAPS[gate.to].name,gate.x+1,gate.y+1],13,QUIET))
	if _state.mapId=="village":
		_panel_body.add_child(_label("Guia da Cidade",18,GOLD,true))
		_panel_body.add_child(_wrap("Escolha um estabelecimento para caminhar automaticamente até ele. Os pontos coloridos indicam artesãos e serviços no mapa.",13,QUIET))
		for id in Content.CITY.SHOPS:
			var shop: Dictionary=Content.CITY.SHOPS[id]
			var entry:=_entry_body(_panel_body,Color(shop.color))
			entry.add_child(_wrap(shop.title+" · "+shop.role,15,GOLD))
			entry.add_child(_wrap("%s · %d, %d" % [shop.name,shop.x+1,shop.y+1],13,QUIET))
			entry.add_child(_button("Ir até "+shop.name,_visit_city_shop.bind(id),40))
	_render_exploration(player)
	_destinations_heading=_label("Regiões da superfície e entradas",17,GOLD,true)
	_panel_body.add_child(_destinations_heading)
	_panel_body.add_child(_wrap("Quadrados coloridos: cidades dos povos · círculos: regiões de fronteira · linhas: estradas terrestres.",13,QUIET))
	var index := 0
	for id in MapView.atlas_ids():
		var m: Dictionary = Content.MAPS[id]
		index += 1
		var card:=_entry_body(_panel_body, GOLD if id == _state.mapId else Color("899678"))
		card.add_child(_wrap("%02d · %s · Nv. %d–%d · %s" % [index,m.name,m.min_level,m.max_level,"explorada" if player.discovered.has(id) else "desconhecida"],13,GOLD if id == _state.mapId else QUIET))
		_travel_button(card,id)

	_panel_body.add_child(_label("Cidades e territórios dos povos",17,GOLD,true))
	for id in Content.HOMELANDS.BIRTHPLACES:
		var city: String=Content.HOMELANDS.city_for(id)
		var card:=_entry_body(_panel_body,Color(Living.RACES[id].color))
		card.add_child(_wrap(Living.RACES[id].name+" · "+Content.MAPS[city].name+" · Cidade segura · "+Content.MAPS[Content.MAPS[city].get("root_region",city)].name,14,GOLD))
		_travel_button(card,city)
	var caravan:=_entry_body(_panel_body)
	caravan.add_child(_wrap(Content.MAPS[Content.HOMELANDS.HUB].name+" · Arredores do Vale",14,GOLD))
	_travel_button(caravan,Content.HOMELANDS.HUB)
	_panel_body.add_child(_label("Andares descobertos",17,GOLD,true))
	for id in Content.MAPS:
		var m: Dictionary = Content.MAPS[id]
		if m.has("root_region") and not m.get("public_city",false) and player.discovered.has(id):
			var card:=_entry_body(_panel_body)
			card.add_child(_wrap("%s · Nv. %d–%d" % [_floor_name(m),m.min_level,m.max_level],13,GOLD if id==_state.mapId else QUIET))
			_travel_button(card,id)


func _scroll_to_destinations()->void:
	if is_instance_valid(_destinations_heading):
		_panel_scroll.ensure_control_visible(_destinations_heading)


func _travel_button(card:Container,id:String)->void:
	var e:Dictionary=Tracker.entry(_state,"travel:"+id)
	if e.status!="available": return
	var selected:bool=_state.player.get("trackedQuest","")==e.id
	var button:=_button("✓ Rota traçada" if selected else "◇ Traçar rota",_choose_travel.bind(e.id),34)
	button.disabled=selected or _state.get("network",{}).get("mode","offline")=="client"
	card.add_child(button)


func _choose_travel(id:String)->void:
	_command("track_quest",id)
	_panel_scroll.scroll_vertical=0
	_panel_scroll.set_deferred("scroll_vertical",0)


func _visit_city_shop(id: String) -> void:
	_close_panel()
	_command("city_visit",id)


func _floor_name(map: Dictionary) -> String:
	var floor: int = int(map.get("floor",0))
	return str(map.get("city_name",map.get("name","Brumavale"))) + (" · Piso %+d" % floor if floor!=0 else "")


func _render_exploration(player: Dictionary) -> void:
	var flags: Dictionary = player.get("exploration",{}).get("flags",{})
	var total := 0
	var found := 0
	var chests := 0
	var opened := 0
	for id in Content.MAPS:
		var m: Dictionary = Content.MAPS[id]
		if m.has("root_region") and not m.get("public_city",false):
			total += 1
			if player.discovered.has(id): found += 1
		for f in m.get("features",[]):
			if f.kind in ["chest","buried"]:
				chests += 1
				if flags.get(f.id,false): opened += 1
	_panel_body.add_child(_label("Exploração em profundidade",17,GOLD,true))
	_panel_body.add_child(_wrap("Andares %d/%d · Baús %d/%d" % [found,total,opened,chests],14,GOLD))
	_panel_body.add_child(_wrap("Toque diretamente em escadas, poços, fendas e mecanismos. Corda e pá são reutilizáveis: compre na loja ou procure suprimentos na mina. Chaves não são consumidas. Passagens de retorno não exigem ferramentas.",13,QUIET))
	_panel_body.add_child(_wrap("Tesouros enterrados: procure marcas de terra remexida, use a pá e resolva o enigma. Os marcos de exploração dão pistas.",13,QUIET))
	var map: Dictionary = Content.MAPS[_state.mapId]
	_render_surveys(player,map)
	for f in map.get("features",[]):
		if f.kind!="passage": continue
		if f.get("secret",false) and not flags.get(f.id,false):
			_panel_body.add_child(_wrap("Pista: observe rachaduras e marcas no chão.",13,QUIET))
			continue
		var requirement := ""
		for key in ["tool","key"]:
			if f.has(key): requirement = " · "+Content.ITEMS[f[key]].name+(" ✓" if player.inventory.has(f[key]) else " (falta)")
		if f.has("flag"): requirement = " · "+("Aberta" if flags.get(f.flag,false) else "Enigma pendente")
		var discovered: bool = player.discovered.has(f.to)
		var entry := _entry_body(_panel_body)
		entry.add_child(_wrap("%s → %s" % [f.name,_floor_name(Content.MAPS[f.to]) if discovered or f.get("public",false) else "Local desconhecido"],14,GOLD))
		entry.add_child(_wrap("%d, %d%s" % [f.x+1,f.y+1,requirement],13,QUIET))


func _render_surveys(player: Dictionary,map: Dictionary) -> void:
	var flags: Dictionary=player.get("exploration",{}).get("flags",{})
	var done:=0
	var marks:=0
	for id in Content.MAPS:
		var other: Dictionary=Content.MAPS[id]
		if flags.get(other.survey.treasure,false): done+=1
		for zone in other.zones:
			if flags.get(zone.marker,false): marks+=1
	_panel_body.add_child(_label("Fronteiras · missões de exploração",17,GOLD,true))
	_panel_body.add_child(_wrap("Missões %d/%d · Marcos %d/%d" % [done,Content.MAPS.size(),marks,Content.MAPS.size()*5],14,GOLD))
	var entry:=_entry_body(_panel_body)
	entry.add_child(_wrap(map.survey.name,15,GOLD))
	var directions: Array=["Leste próximo","Leste distante","Sul","Sudeste próximo","Sudeste distante"]
	var count:=0
	for i in map.zones.size():
		var zone: Dictionary=map.zones[i]
		var found: bool=flags.get(zone.marker,false)
		var visited: bool=player.get("discovered",{}).get(map.id,{}).has("%d,%d" % [floori(zone.center.x/6.0),floori(zone.center.y/6.0)])
		if found: count+=1
		entry.add_child(_wrap(("%s · %s" % ["✓" if found else "○",zone.name]) if found or visited else ("○ · "+str(directions[i])+" · desconhecido"),13,GOLD if found else QUIET))
	var elite: String=map.survey.elite
	var elite_ok: bool=elite.is_empty() or flags.get("defeat:"+elite,false)
	entry.add_child(_wrap("%d/5 marcos · %s" % [count,"Vigia vencido" if elite_ok and not elite.is_empty() else ("Sem combate" if elite.is_empty() else "Vigia pendente")],14,QUIET))
	entry.add_child(_wrap("Concluída — relíquia coletada." if flags.get(map.survey.treasure,false) else ("Relíquia liberada no último setor." if count==5 and elite_ok else "Toque nos cinco marcos e, se houver, derrote o vigia. Depois procure a relíquia no último setor."),13,GOLD))
	if not elite.is_empty():
		for sp in map.enemies:
			if sp.id==elite:
				entry.add_child(_wrap("Espólio exclusivo do vigia: "+Content.ITEMS[sp.rare_loot].name,12,QUIET))
				break


func _render_professions(player: Dictionary) -> void:
	_panel_body.add_child(_wrap("Toque em árvores, minérios, ervas e pontos de pesca para coletar. Recursos renascem; os graus superiores exigem experiência.",13,QUIET))
	for id in Content.PROFESSIONS:
		var spec: Dictionary = Content.PROFESSIONS[id]
		var progress: Dictionary = player.professions[id]
		var entry:=_entry_body(_panel_body,Color(spec.color))
		entry.add_child(_wrap("%s  %s · Nv. %d · %s" % [spec.icon,spec.name,progress.level,Trade.profession_rank(progress.level)],15,Color(spec.color)))
		entry.add_child(_wrap("%d/%d XP de profissão%s" % [progress.xp,progress.level*24,(" · +%d recurso por coleta" % Trade.yield_bonus(progress.level)) if not spec.materials.is_empty() else ""],13,QUIET))
	_panel_body.add_child(_label("Receitas",18,GOLD,true))
	var filters:Dictionary={"all":"Todas","smithing":"Forja","alchemy":"Alquimia","ready":"Prontas"}
	var row:=_box_row(4)
	_panel_body.add_child(row)
	for key in filters:
		var b:=_button(filters[key],_select_recipe_filter.bind(key),36,"GoldButton" if key==_recipe_filter else "")
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",11)
		row.add_child(b)
	var town: bool = Content.MAPS[_state.mapId].get("town",_state.mapId=="village")
	if not town:
		_panel_body.add_child(_wrap("A fabricação está disponível na Vila, no Porto ou na Vigília de Aurora.",13,QUIET))
	var shown:=0
	for id in Content.RECIPES:
		var recipe:Dictionary=Content.RECIPES[id]
		if _recipe_filter not in ["all","ready",recipe.profession]: continue
		if _recipe_filter=="ready" and not _recipe_ready(recipe,player,town): continue
		_render_recipe(_panel_body,id,player,town)
		shown+=1
	if shown==0: _panel_body.add_child(_wrap("Nenhuma receita disponível neste filtro.",14,QUIET))


func _select_recipe_filter(key:String)->void:
	_recipe_filter=key
	_pane_signature=""
	_refresh_panel()


func _recipe_ready(recipe:Dictionary,player:Dictionary,town:bool)->bool:
	if not town or recipe.get("region",_state.mapId)!=_state.mapId or player.professions[recipe.profession].level<recipe.level or player.gold<recipe.gold: return false
	for material in recipe.materials:
		if _quest_reserved(material) or int(player.inventory.get(material,0))<recipe.materials[material]: return false
	return true


func _render_recipe(parent: Container,id: String,player: Dictionary,town: bool) -> void:
	var recipe: Dictionary = Content.RECIPES[id]
	var spec: Dictionary = Content.ITEMS[recipe.item]
	var can: bool = town and recipe.get("region",_state.mapId)==_state.mapId and player.professions[recipe.profession].level >= recipe.level and player.gold >= recipe.gold
	var materials := PackedStringArray()
	for material in recipe.materials:
		var own: int = player.inventory.get(material,0)
		materials.append("%s %d/%d" % [Content.ITEMS[material].name,own,recipe.materials[material]])
		can = can and own >= recipe.materials[material] and not _quest_reserved(material)
	var entry := _entry_body(parent)
	entry.add_child(_wrap("%s ×%d" % [spec.name,recipe.quantity],15,GOLD))
	if recipe.has("region"):entry.add_child(_wrap("Oficina exclusiva: "+Content.MAPS[recipe.region].name,12,GOLD))
	entry.add_child(_wrap("%s Nv. %d · %s · %d moedas" % [Content.PROFESSIONS[recipe.profession].name,recipe.level,", ".join(materials),recipe.gold],13,QUIET))
	var button := _button("Fabricar",_command.bind("craft",id),36)
	button.disabled = not can
	entry.add_child(button)


func _render_factions(player: Dictionary) -> void:
	_panel_body.add_child(_wrap("Aliste-se na Vigília de Aurora. A escolha é permanente; seus atos nas regiões continuam independentes da sua facção. Os benefícios originais permanecem.",14,QUIET))
	for id in Content.FACTIONS:
		var spec:Dictionary=Content.FACTIONS[id]
		var entry:=_entry_body(_panel_body,Color(spec.color))
		entry.add_child(_wrap(spec.name,18,Color(spec.color)))
		entry.add_child(_wrap(spec.description+"\n"+spec.benefit,13,QUIET))
		if player.faction==id:
			var rank:int=Factions.rank(player.reputation)
			entry.add_child(_wrap("PATENTE · "+Factions.TITLES[id][rank],16,GOLD))
			entry.add_child(_wrap("Reputação: %d  ·  Grau %d/5"%[player.reputation,rank],14))
			if rank<Factions.RANKS.size()-1:
				var base:int=Factions.RANKS[rank]
				var next:int=Factions.RANKS[rank+1]
				_practice_bar(entry,player.reputation-base,next-base,"Próxima: "+Factions.TITLES[id][rank+1])
			else: entry.add_child(_wrap("Patente máxima alcançada.",13,GOLD))
			entry.add_child(_wrap("Prêmio do grau 2: "+Content.ITEMS[spec.reward].name,13,QUIET))
			var claim:=_button("Prêmio recebido" if player.factionReward else "Receber prêmio do grau 2",_command.bind("claim_faction"))
			claim.disabled=player.factionReward or player.reputation<50 or _state.mapId!="capital"
			entry.add_child(claim)
			_render_faction_service(entry,player,id)
		elif player.faction.is_empty():
			var join:=_button("Alistar-se permanentemente",_command.bind("join_faction",id))
			join.disabled=_state.mapId!="capital"
			entry.add_child(join)
		else: entry.add_child(_wrap("Não afiliado",12,QUIET))
	_panel_body.add_child(_wrap("REPUTAÇÃO REGIONAL",17,GOLD))
	_panel_body.add_child(_wrap("Missões locais e histórias emergentes podem mudar a confiança. A confiança e os serviços locais influenciam descontos nos mercados, independentemente da facção.",13,QUIET))
	for region in Trade.MARKETS:
		var card:=_entry_body(_panel_body)
		var rep:int=player.get("localReputation",{}).get(region,0)
		var memory:Dictionary=player.get("adventure",{}).get("regions",{}).get(region,{})
		var trust:int=memory.get("trust",0)
		var danger:int=memory.get("danger",0)
		var discount:float=minf(0.15,floori(float(rep)/5)*0.03)+minf(0.05,maxi(0,trust)/4.0*0.01)
		card.add_child(_wrap(Content.MAPS[region].name,15,GOLD))
		card.add_child(_wrap("Serviços: %d · Confiança: %d · Perigo: %d"%[rep,trust,danger],13))
		card.add_child(_wrap("Desconto por reputação/confiança: até %.1f%% (sujeito ao preço mínimo)."%[discount*100],12,QUIET))


func _render_faction_service(entry:Container,player:Dictionary,id:String)->void:
	var service:Dictionary=player.get("factionService",{})
	var index:int=service.get("completed",0)
	var list:Array=Factions.MISSIONS[id]
	entry.add_child(_wrap("CADEIA DE SERVIÇOS · %d/%d"%[index,list.size()],15,GOLD))
	entry.add_child(_wrap("Quatro missões únicas. Sem XP adicional nem bônus cumulativo de combate.",12,QUIET))
	for i in list.size():
		var mission:Dictionary=list[i]
		if i<index:
			entry.add_child(_wrap("✓ "+mission.title+" · Concluído",13,QUIET))
		elif i>index:
			entry.add_child(_wrap("◇ "+mission.title+" · Requer serviço anterior e %d reputação"%Factions.REQUIREMENTS[i],12,QUIET))
		else:
			var active:bool=service.get("active",false)
			var count:int=Factions.progress(mission,player) if active else 0
			entry.add_child(_wrap(mission.title,16,GOLD))
			entry.add_child(_wrap(mission.story,13))
			match mission.kind:
				"hunt":
					entry.add_child(_wrap("%s · %s · %d derrotas após aceitar"%[Content.MAPS[mission.map].name,Content.ENEMY_TYPES[mission.species].name,mission.count],13))
				"rank":
					entry.add_child(_wrap(Content.MAPS[mission.map].name+" · Derrote um General após aceitar",13))
				"deliver":
					for material in mission.materials:
						entry.add_child(_wrap("%s · %d/%d"%[Content.ITEMS[material].name,mini(int(player.inventory.get(material,0)),int(mission.materials[material])),mission.materials[material]],13))
				"survey":
					for zone in Content.MAPS[mission.map].zones:
						if zone.marker in mission.markers: entry.add_child(_wrap(("✓ " if player.exploration.flags.get(zone.marker,false) else "◇ ")+zone.name,13))
			entry.add_child(_wrap("Recompensa: +%d reputação · %d× %s"%[mission.rep,mission.quantity,Content.ITEMS[mission.gift].name],13,GOLD))
			if active:
				_practice_bar(entry,count,mission.count,"Objetivo",count>=mission.count)
				var finish:=_button("Entregar serviço em Aurora",_command.bind("claim_faction_service"))
				finish.disabled=count<mission.count or _state.mapId!="capital"
				entry.add_child(finish)
			else:
				var accept:=_button("Aceitar serviço · %d reputação"%Factions.REQUIREMENTS[i],_command.bind("accept_faction_service"))
				accept.disabled=player.reputation<Factions.REQUIREMENTS[i] or _state.mapId!="capital"
				entry.add_child(accept)


var _coop_relay_draft:=""
var _coop_code_draft:=""
var _coop_ip_draft:=""

func _render_coop() -> void:
	var net:Dictionary=_state.get("network",{})
	_panel_body.add_child(_wrap("Aventuras cooperativas · até 4 pessoas",21,GOLD))
	_panel_body.add_child(_wrap("A campanha avança no save do anfitrião. Visitantes mantêm a própria aparência, mas usam uma ficha temporária equilibrada ao anfitrião; os saves solo ficam intactos. Sem PvP.",14,QUIET))
	_panel_body.add_child(_wrap(str(net.get("status","Desconectado")),15,GOLD))
	if net.get("mode","offline")=="offline":
		_panel_body.add_child(_wrap("Pela internet · sala privada",17,GOLD))
		_panel_body.add_child(_wrap("Crie uma sala e compartilhe seu código com amigos. Não é preciso abrir portas no roteador. Todos precisam da mesma versão e do mesmo servidor.",13,QUIET))
		var relay:=LineEdit.new()
		relay.placeholder_text="wss://servidor.example/ws"
		relay.text=_coop_relay_draft if not _coop_relay_draft.is_empty() else str(net.get("relay",""))
		relay.text_changed.connect(func(value):_coop_relay_draft=value)
		relay.max_length=240
		_panel_body.add_child(relay)
		if relay.text.is_empty():_panel_body.add_child(_wrap("Servidor público: aguardando configuração ou consulta. Informe um relay Brumavale ou use a conexão direta abaixo.",13,QUIET))
		_panel_body.add_child(_button("Criar sala online",func():_command("host_online",relay.text.strip_edges())))
		var code:=LineEdit.new()
		code.placeholder_text="Código da sala (XXXXX-XXXXX)"
		code.max_length=16
		code.text=_coop_code_draft
		code.text_changed.connect(func(value):_coop_code_draft=value)
		_panel_body.add_child(code)
		_panel_body.add_child(_button("Entrar por código",func():_command("join_online",{"relay":relay.text.strip_edges(),"code":code.text.strip_edges()})))
		_panel_body.add_child(_wrap("Rede local / IP direto",17,GOLD))
		_panel_body.add_child(_wrap("Alternativa sem servidor externo, na mesma rede Wi-Fi ou via encaminhamento UDP 24520.",13,QUIET))
		_panel_body.add_child(_button("Hospedar por IP",_command.bind("host")))
		var ip:=LineEdit.new()
		ip.placeholder_text="IP do anfitrião (ex.: 192.168.1.10)"
		ip.max_length=128
		ip.text=_coop_ip_draft
		ip.text_changed.connect(func(value):_coop_ip_draft=value)
		_panel_body.add_child(ip)
		_panel_body.add_child(_button("Entrar por IP",func():_command("join",ip.text.strip_edges())))
	else:
		if net.get("transport")=="online" and net.get("ready",false):
			var room:=str(net.get("code",""))
			if room.length()==10:
				_panel_body.add_child(_wrap(room.left(5)+"-"+room.right(5),27,GOLD))
				_panel_body.add_child(_button("Copiar código da sala",_command.bind("coop_copy")))
			_panel_body.add_child(_wrap("%d/4 jogadores no grupo"%int(net.get("count",1)),15,QUIET))
		elif net.get("transport")=="online":
			_panel_body.add_child(_wrap("O servidor gratuito pode demorar para despertar. Aguarde ou cancele.",14,QUIET))
		_panel_body.add_child(_button("Sair do grupo / cancelar",_command.bind("disconnect")))


func _refresh_dialog() -> void:
	if _notice.is_empty() or _dialog_scroll.gesture_active():
		return
	var player: Dictionary = _state.get("player", {})
	var shop: bool = _notice.get("kind") == "shop"
	var signature := str(_notice)
	if shop:
		signature += str([player.get("inventory"), player.get("equipment"), player.get("gold"), _state.get("quest",{}),player.get("localReputation"),_city_shop_tab,Trade.day(),Chronicle.day(player),player.get("professions"),player.get("refinements"),player.get("hp"),player.get("mana"),floori(float(player.get("stamina",0)))])
	if signature == _shop_signature:
		return
	_shop_signature = signature
	var scroll := _dialog_scroll.scroll_vertical
	_clear_children(_dialog_body)
	if _notice.has("npc_id") and Content.MAPS.has(_state.get("mapId","")):
		for npc in _state.get("npcs",Content.MAPS[_state.mapId].npcs):
			if npc.id!=_notice.npc_id or not npc.has("appearance"):continue
			var card:=_entry_body(_dialog_body,Color(Living.RACES[npc.race].color))
			var row:=_box_row(8)
			card.add_child(row)
			var portrait:=_texture()
			portrait.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
			portrait.custom_minimum_size=Vector2(58,70)
			row.add_child(portrait)
			var npc_preview:Dictionary=npc.appearance.duplicate()
			npc_preview["_npcPortrait"]={"id":npc.id,"city_role":npc.get("city_role",""),"kind":npc.get("kind",""),"race":npc.race}
			_set_portrait(portrait,npc_preview)
			var text:=_box_column(3)
			text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			row.add_child(text)
			text.add_child(_wrap(npc.name,17,GOLD))
			text.add_child(_wrap(npc.get("bio",npc.get("occupation","Morador")),12,QUIET))
			if npc.has("routine"):text.add_child(_wrap(npc.routine,12,Color("#a4ccb3")))
			break
	_dialog_body.add_child(_wrap(str(_notice.get("text", "")), 16))
	if shop:
		_dialog_body.add_child(_label("%d moedas na bolsa" % player.get("gold", 0), 13, QUIET))
		var merchant: String=str(_notice.get("merchant",""))
		if Content.CITY.SHOPS.has(merchant):
			_render_city_shop(player,merchant)
		elif not Content.REGIONAL.profile(merchant).is_empty():
			_render_regional_shop(player,merchant)
		else:
			_dialog_body.add_child(_label("Comprar", 18, GOLD, true))
			var avatar: Dictionary = player.get("avatar", {})
			for id in Lore.shop_items(str(_notice.get("merchant","")),Content.SHOP_ITEMS):
				var item: Dictionary = Content.ITEMS[id]
				if not item.has("classId") or item.classId == avatar.get("classId"):
					_dialog_body.add_child(_item_card(id, 0, player, "buy"))
			_dialog_body.add_child(_label("Vender", 18, GOLD, true))
			var inventory: Dictionary = player.get("inventory", {})
			for id in inventory:
				if Content.ITEMS.has(id) and Content.ITEMS[id].has("sell") and int(inventory[id]) > 0:
					_dialog_body.add_child(_item_card(id, inventory[id], player, "sell"))
	elif _notice.has("choices"):
		for option in _notice.choices:
			var entry:=_entry_body(_dialog_body,Color("#a8b5a0"))
			entry.add_child(_wrap(option.text,15,GOLD))
			var choice_button:=_button("Concluir missão" if option.id=="finish" else "Escolher",_command.bind("dialogue_choice",option.id),43,"GoldButton")
			choice_button.disabled=bool(option.get("disabled",false))
			entry.add_child(choice_button)
		_dialog_body.add_child(_button("Voltar",_close_notice,40))
	else:
		_dialog_body.add_child(_button("Continuar", _close_notice, 43, "GoldButton"))
	_dialog_scroll.set_deferred("scroll_vertical", scroll)
	_layout_dialog()
	_layout_rescue_screen()


func _select_city_shop_tab(tab: String) -> void:
	_city_shop_tab=tab
	_shop_signature=""
	_dialog_scroll.scroll_vertical=0
	_refresh_dialog()


func _render_regional_shop(player:Dictionary,merchant:String)->void:
	var market:Dictionary=Content.REGIONAL.profile(merchant)
	var spec:Dictionary=Content.REGIONAL.CULTURES[market.region]
	var order:Dictionary=Trade.order(market.region,Trade.day(),Content.ITEMS)
	var entry:=_entry_body(_dialog_body,Color(spec.tint))
	entry.add_child(_wrap("Produção local · "+spec.material_name,16,GOLD))
	entry.add_child(_wrap(Chronicle.market_text(market.region,player),13,GOLD))
	entry.add_child(_wrap("Coleta: "+Content.MAPS[spec.source].name+" · Reputação "+str(player.localReputation.get(market.region,0)),13,QUIET))
	entry.add_child(_wrap("Encomenda de hoje: "+Content.ITEMS[order.id].name+" ×"+str(order.count)+" · "+str(order.gold)+" moedas",13,PAPER))
	var done:bool=int(player.contracts.get(order.key,-1))==Trade.day()
	var deliver:=_button("Entregue hoje" if done else "Entregar encomenda",_command.bind("regional_order",market.region),34)
	deliver.disabled=done or int(player.inventory.get(order.id,0))<order.count or _quest_reserved(order.id)
	entry.add_child(deliver)
	var tabs:Dictionary={"buy":"Comprar","sell":"Vender","craft":"Oficina"}
	var row:=_box_row(4)
	_dialog_body.add_child(row)
	if not tabs.has(_city_shop_tab):_city_shop_tab="buy"
	for id in tabs:
		var b:=_button(tabs[id],_select_city_shop_tab.bind(id),36)
		b.toggle_mode=true
		b.set_pressed_no_signal(_city_shop_tab==id)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(b)
	match _city_shop_tab:
		"buy":
			_dialog_body.add_child(_wrap("Equipamentos típicos",16,GOLD))
			for id in spec.gear:_dialog_body.add_child(_item_card(id,0,player,"buy"))
			_dialog_body.add_child(_wrap("Suprimentos",16,GOLD))
			for id in Lore.shop_items(merchant,Content.SHOP_ITEMS):
				if not id in spec.gear:_dialog_body.add_child(_item_card(id,0,player,"buy"))
		"sell":
			for id in player.inventory:
				if Content.ITEMS[id].has("sell"):_dialog_body.add_child(_item_card(id,player.inventory[id],player,"sell"))
		"craft":
			_dialog_body.add_child(_wrap("Receitas exclusivas desta cidade",16,GOLD))
			for id in spec.gear:_render_recipe(_dialog_body,id,player,true)

func _render_city_shop(player: Dictionary,merchant: String) -> void:
	var shop: Dictionary=Content.CITY.SHOPS[merchant]
	var tabs: Dictionary={"buy":"Comprar","sell":"Vender"}
	if "craft" in shop.services: tabs["craft"]="Fabricar"
	if "refine" in shop.services: tabs["refine"]="Refinar"
	if not tabs.has(_city_shop_tab): _city_shop_tab="buy"
	var row:=_box_row(5)
	_dialog_body.add_child(row)
	for tab in tabs:
		var button:=_button(tabs[tab],_select_city_shop_tab.bind(tab),39,"GoldButton" if tab==_city_shop_tab else "")
		button.add_theme_font_size_override("font_size",12)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(button)
	if "rest" in shop.services:
		var rest:=_button("Descansar · 6 moedas",_command.bind("city_rest"),42,"GoldButton")
		rest.disabled=player.get("gold",0)<Content.CITY.REST_PRICE or (player.get("hp")==player.get("maxHp") and player.get("mana")==player.get("maxMana") and player.get("stamina",100)>=100)
		_dialog_body.add_child(rest)
	var inventory: Dictionary=player.get("inventory",{})
	var shown:=0
	match _city_shop_tab:
		"buy":
			for id in shop.stock:
				_dialog_body.add_child(_item_card(id,0,player,"buy"))
				shown+=1
		"sell":
			for id in inventory:
				if Content.ITEMS.has(id) and Content.ITEMS[id].has("sell") and Content.CITY.matches(merchant,id,Content.ITEMS[id]):
					_dialog_body.add_child(_item_card(id,inventory[id],player,"sell"))
					shown+=1
		"craft":
			for id in Content.CITY.recipe_ids(merchant,Content.RECIPES,Content.ITEMS):
				_render_recipe(_dialog_body,id,player,true)
				shown+=1
		"refine":
			for id in inventory:
				if Content.ITEMS.has(id) and Content.CITY.can_refine(merchant,id,Content.ITEMS[id]):
					var rank: int=int(player.get("refinements",{}).get(id,0))
					var entry:=_entry_body(_dialog_body)
					entry.add_child(_wrap(Content.ITEMS[id].name+" +%d" % rank,16,GOLD))
					if rank>=10:
						entry.add_child(_wrap("Refinamento máximo",13,QUIET))
					else:
						var cost: int=25*(rank+1)
						var fragments: int=rank/3+1
						var button:=_button("Refinar +%d · %d mo · %d runa(s)" % [rank+1,cost,fragments],_command.bind("refine",id),42)
						button.disabled=player.get("gold",0)<cost or inventory.get("rune_fragment",0)<fragments
						entry.add_child(button)
					shown+=1
	if shown==0: _dialog_body.add_child(_wrap("Nenhum item disponível nesta categoria.",14,QUIET))


func _relayout_inventory() -> void:
	if _active_panel in ["inventory","journal","map","relics","world","factions","mysteries","legendary","trials","civilizations"]:
		_layout.call_deferred()


func _layout() -> void:
	if not is_instance_valid(_menu):
		return
	var screen := size
	var portrait := screen.x < 660.0 or screen.y > screen.x
	var narrow := screen.x < 620.0
	var margin := 10.0 if narrow else 16.0
	var menu_left := 14.0 if portrait else clampf(screen.x * 0.045, 24.0, 62.0)
	var menu_top := 15.0 if portrait else clampf(screen.y * 0.033, 16.0, 26.0)
	var menu_width := minf(screen.x - menu_left * 2.0, 455.0)
	if portrait:
		menu_left = (screen.x - menu_width) * 0.5
	_menu_title.add_theme_font_size_override("font_size", 25 if screen.x < 380 else 30)
	var vertical:=screen.y>screen.x
	_title_backdrop.texture=preload("res://assets/ui/title_vale_vertical.png") if vertical else preload("res://assets/ui/title_vale.png")
	_front_title.add_theme_font_size_override("font_size", 33 if screen.x<390 else (39 if portrait else 48))
	var front_width:=minf(screen.x-28,440.0)
	var front_x:float=(screen.x-front_width)*0.5 if portrait else clampf(screen.x*0.075,22.0,100.0)
	var front_top:=screen.y*0.22 if vertical else 6.0
	_place(_front,Vector2(front_x,front_top),Vector2(front_width,screen.y-front_top-6.0))
	_place(_editor_scroll, Vector2(menu_left, menu_top), Vector2(menu_width, maxf(120.0, screen.y - menu_top - 12.0)))
	_menu_caption.visible = not portrait and _menu_stage=="creator"
	_menu_caption.position = Vector2(screen.x - 220, screen.y - 57)
	_set_menu_shade(portrait)
	_player_portrait.visible = not narrow
	for id in _tabs:
		_tabs[id].custom_minimum_size.x = 54 if narrow else 72
	var tab_width := _tab_row.get_combined_minimum_size().x
	var player_width := minf(screen.x * 0.5, 248.0)
	if narrow:
		player_width = minf(player_width, screen.x - tab_width - margin * 2.0 - 7.0)
	_place(_player_card, Vector2(margin, margin), Vector2(player_width, 0))
	_place(_tab_row, Vector2(screen.x - tab_width - margin, margin), Vector2(tab_width, 48))
	var location_top := 105.0 if narrow else margin
	_center_top(_location, minf(325.0, screen.x - 2.0 * margin) if narrow else minf(325.0, maxf(204.0, screen.x - tab_width - player_width - margin * 4.0)), location_top)
	_center_top(_target, minf(300, screen.x - margin * 2), location_top + 40)
	var status_width: float = minf(tab_width,220.0)
	_place(_status, Vector2(screen.x-margin-status_width,margin+51),Vector2(status_width,0))
	var compact := screen.y < 480.0
	var row_height := 45.0 if compact else 55.0
	var bars_width := minf(screen.x-margin*2.0,640.0)
	var bars_left := (screen.x-bars_width)*0.5
	for row in [_extra_combat,_combat]:
		for button in row.get_children():
			button.custom_minimum_size.y = row_height
			button.add_theme_font_size_override("font_size",10 if narrow or compact else 12)
			button.add_theme_constant_override("icon_max_width",18 if compact else 22)
	var bottom_row_top := screen.y-margin-row_height
	var upper_row_top := bottom_row_top-row_height-5.0
	_place(_extra_combat,Vector2(bars_left,upper_row_top),Vector2(bars_width,row_height))
	_place(_combat,Vector2(bars_left,bottom_row_top),Vector2(bars_width,row_height))
	_place(_hotbar_plate,Vector2(bars_left-5.0,upper_row_top-5.0),Vector2(bars_width+10.0,row_height*2.0+15.0))
	_keyboard_tip.visible = false
	var objective_width := minf(510.0,screen.x-margin*2.0)
	var objective_height := 59.0 if compact else 68.0
	var objective_top := upper_row_top-objective_height-7.0
	_objective_label.add_theme_font_size_override("font_size",12 if compact else 13)
	_place(_objective,Vector2((screen.x-objective_width)*0.5,objective_top),Vector2(objective_width,objective_height))
	_center_top(_toast,minf(420.0,screen.x-margin*2),objective_top-48.0)
	# Keep the dock a few pixels above the objective and fill even the
	# Android safe-area inset below the controls. Use viewport coordinates
	# so the input gate and camera share the exact same map boundary.
	var dock_top := maxf(0.0,objective_top-8.0)
	var full := get_viewport_rect()
	var ui_origin := global_position
	_place(_action_dock,Vector2(full.position.x-ui_origin.x,dock_top),Vector2(full.size.x,maxf(0.0,full.end.y-ui_origin.y-dock_top)))
	_place(_dock_divider,Vector2.ZERO,Vector2(_action_dock.size.x,2.0))
	var playfield := Rect2(ui_origin,Vector2(screen.x,dock_top)).intersection(full)
	if playfield != _playfield_rect:
		_playfield_rect = playfield
		playfield_changed.emit(playfield)
	if _active_panel in ["inventory","journal","map","relics","world","factions","mysteries","legendary","trials","civilizations"]:
		var panel_width := minf(screen.x-margin*2,640.0)
		var panel_height := minf(screen.y-margin*2,710.0)
		_place(_panel,Vector2((screen.x-panel_width)*0.5,(screen.y-panel_height)*0.5),Vector2(panel_width,panel_height))
	else:
		var panel_width := minf(screen.x-margin*2.0,354.0)
		var panel_top := 149.0 if narrow else margin+57.0
		var panel_bottom := 200.0
		_place(_panel,Vector2(screen.x-margin-panel_width,panel_top),Vector2(panel_width,maxf(95.0,screen.y-panel_top-panel_bottom)))
	_layout_dialog()
	_layout_rescue_screen()


func _set_menu_shade(portrait: bool) -> void:
	if _menu_shade.has_meta("portrait") and _menu_shade.get_meta("portrait") == portrait:
		return
	_menu_shade.set_meta("portrait", portrait)
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.25, 0.62, 1.0]) if portrait else PackedFloat32Array([0.0, 0.32, 0.59, 1.0])
	gradient.colors = PackedColorArray([Color("10171130"), Color("101711b8"), Color("101711e8"), INK]) if portrait else PackedColorArray([INK, Color("101711ef"), Color("10171166"), Color("10171105")])
	var mask := GradientTexture2D.new()
	mask.gradient = gradient
	mask.width = 256
	mask.height = 256
	mask.fill_from = Vector2.ZERO
	mask.fill_to = Vector2.DOWN if portrait else Vector2.RIGHT
	_menu_shade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_menu_shade.texture = mask


func _layout_dialog() -> void:
	if not is_instance_valid(_dialog):
		return
	var width := minf(470.0, size.x - 24.0)
	var shop: bool = _notice.get("kind") == "shop"
	var height := minf(size.y - 40.0, 525.0 if shop else (455.0 if _notice.has("choices") else 310.0))
	_place(_dialog, Vector2((size.x - width) * 0.5, (size.y - height) * 0.5), Vector2(width, height))


func _center_top(node: Control, width: float, top: float) -> void:
	_place(node, Vector2((size.x - width) * 0.5, top), Vector2(width, 0.0))


func _place(node: Control, origin: Vector2, dimensions: Vector2) -> void:
	node.position = origin
	node.size = dimensions

func _town_here() -> bool:
	return Content.MAPS[_state.get("mapId","village")].get("town",_state.get("mapId")=="village")


func _render_commerce(p: Dictionary) -> void:
	var town: bool = _town_here()
	_panel_body.add_child(_wrap("Guarde moedas para não perdê-las ao desmaiar. Banco e contratos dos mercadores ficam disponíveis nas cidades.",13,QUIET))
	_panel_body.add_child(_label("Bolsa %d · Banco %d" % [p.gold,p.bank],18,GOLD,true))
	for amount in [10,100,1000]:
		var row := _box_row()
		_panel_body.add_child(row)
		var dep := _button("Guardar %d" % amount,_command.bind("bank_move",amount))
		dep.disabled = not town or p.gold<amount
		row.add_child(dep)
		var ret := _button("Sacar %d" % amount,_command.bind("bank_move",-amount))
		ret.disabled = not town or p.bank<amount
		row.add_child(ret)
	_panel_body.add_child(_wrap("Mercados regionais · encomendas",18,GOLD))
	for region in Trade.MARKETS:
		var order:Dictionary=Trade.order(region,Trade.day(),Content.ITEMS)
		var entry:=_entry_body(_panel_body)
		var redeemed:bool=int(p.contracts.get(order.key,-1))==Trade.day()
		entry.add_child(_wrap(Content.MAPS[region].name+" · "+Trade.MARKETS[region].name,16,GOLD))
		entry.add_child(_wrap("Demanda de hoje: "+Content.ITEMS[order.id].name+" · "+str(order.count)+" unidades · "+str(order.gold)+" moedas. O comerciante também paga mais por esse recurso.",13,QUIET))
		var b:=_button("Entregue hoje" if redeemed else "Entregar encomenda",_command.bind("regional_order",region),38)
		b.disabled=redeemed or _state.mapId!=region or int(p.inventory.get(order.id,0))<order.count or _quest_reserved(order.id)
		entry.add_child(b)
	_panel_body.add_child(_label("Contratos diários",18,GOLD,true))
	var day: int = floori(Time.get_unix_time_from_system()/86400.0)
	for id in Content.CONTRACTS:
		var c: Dictionary = Content.CONTRACTS[id]
		var mats := PackedStringArray()
		var can: bool = town
		for item in c.materials:
			var own: int = p.inventory.get(item,0)
			mats.append("%s %d/%d" % [Content.ITEMS[item].name,own,c.materials[item]])
			can = can and own>=c.materials[item]
		var redeemed: bool = int(p.contracts.get(id,-1))==day
		var entry := _entry_body(_panel_body)
		entry.add_child(_wrap(c.name,15,GOLD))
		entry.add_child(_wrap(", ".join(mats)+" · %d moedas, %d XP" % [c.gold,c.xp],13))
		var take := _button("Entregue hoje" if redeemed else "Entregar contrato",_command.bind("contract",id),34)
		take.disabled = redeemed or not can
		entry.add_child(take)


func _render_appearance(p: Dictionary) -> void:
	_panel_body.add_child(_wrap("Personalize a aparência em uma cidade segura. Não altera raça, atributos, experiência ou equipamentos.",14,QUIET))
	var preview:=_texture()
	preview.custom_minimum_size=Vector2(100,112)
	_panel_body.add_child(preview)
	_set_portrait(preview,p.avatar)
	var models:=_entry_body(_panel_body)
	models.add_child(_label("Modelo corporal",15,GOLD,true))
	var model_row:=_box_row(6)
	models.add_child(model_row)
	for entry in [["male","Masculino"],["female","Feminino"]]:
		var button:=_button(entry[1],_command.bind("customize",{"key":"gender","value":entry[0]}),38)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.disabled=not _town_here() or p.avatar.get("gender","legacy")==entry[0]
		model_row.add_child(button)
	for key in APPEARANCE_CHOICES:
		var card:=_entry_body(_panel_body)
		card.add_child(_label(STYLE_LABELS[key],15,GOLD,true))
		for entry in APPEARANCE_CHOICES[key]:
			var button:=_button(("✓ " if p.avatar.get(key)==entry[0] else "")+entry[1],_command.bind("customize",{"key":key,"value":entry[0]}),32)
			button.disabled=not _town_here() or p.avatar.get(key)==entry[0]
			card.add_child(button)
	var ancestry_card:=_entry_body(_panel_body)
	ancestry_card.add_child(_label("Traços raciais",15,GOLD,true))
	_panel_body.add_child(_label("Porte físico",15,GOLD))
	for i in 3:
		var b:=_button(["Esguio","Equilibrado","Robusto"][i],_command.bind("customize",{"key":"bodyType","value":str(i)}),38)
		b.disabled=not _town_here() or p.avatar.get("bodyType","1")==str(i)
		_panel_body.add_child(b)
	for entry in Ancestry.variants(p.avatar.race):
		var option:=_button(entry[1],_command.bind("customize",{"key":"heritage","value":entry[0]}),32)
		option.disabled=not _town_here() or p.avatar.get("heritage","0")==entry[0]
		ancestry_card.add_child(option)
	for palette in PALETTES:
		if palette[0]=="tunic": continue
		var card:=_entry_body(_panel_body)
		card.add_child(_label(palette[1],14,GOLD))
		var row:=HFlowContainer.new()
		card.add_child(row)
		for swatch in (Ancestry.palette(p.avatar.race) if palette[0]=="skin" else palette[2]):
			var button:=_button(swatch[1],_command.bind("customize",{"key":palette[0],"value":swatch[0]}),34)
			button.add_theme_color_override("font_color",Color(swatch[0]).lightened(0.25))
			button.disabled=not _town_here() or p.avatar.get(palette[0])==swatch[0]
			row.add_child(button)
		if palette[0]!="skin":
			var picker:=ColorPickerButton.new()
			picker.edit_alpha=false
			picker.text="Cor livre"
			picker.custom_minimum_size.y=32
			picker.color=Color(p.avatar.get(palette[0],"#ffffff"))
			picker.disabled=not _town_here()
			var key:String=palette[0]
			picker.popup_closed.connect(func():_command("customize",{"key":key,"value":"#"+picker.color.to_html(false)}))
			card.add_child(picker)
	_panel_body.add_child(_button("Tingir túnica · Vestuário",toggle_panel.bind("companions")))


func _render_companions(p: Dictionary) -> void:
	_panel_body.add_child(_label("Aliados de expedição",18,GOLD,true))
	_panel_body.add_child(_wrap("Recrute aliados e leve apenas um por expedição. Ele segue você, mas só auxilia se estiver próximo e no modo Apoiar combate. Vigor e ferimentos persistem; descanse nas cidades. Mascotes e montarias continuam separados.",13,QUIET))
	var owned_allies:Dictionary=p.get("allies",{})
	var current:String=p.get("activeAlly","")
	for id in Model.Allies.ALLIES:
		var spec:Dictionary=Model.Allies.ALLIES[id]
		var entry:=_entry_body(_panel_body,GOLD if current==id else Color("899678"))
		entry.add_child(_wrap(spec.name+" · "+spec.role+(" · Em expedição" if current==id else ""),16,GOLD))
		entry.add_child(_wrap(spec.text,13,QUIET))
		if not owned_allies.has(id):
			entry.add_child(_wrap("Recrutamento: "+Content.MAPS[spec.town].name+" · Nv. %d · %d moedas."%[spec.level,spec.cost],13))
			var recruit:=_button("Recrutar",_command.bind("ally",{"id":id,"command":"recruit"}),35)
			recruit.disabled=_state.mapId!=spec.town or p.gold<spec.cost or p.level<spec.level
			entry.add_child(recruit)
			continue
		var r:Dictionary=owned_allies[id]
		entry.add_child(_wrap("Nível %d · PV %d/%d · Vigor %d/%d%s"%[r.level,r.hp,Model.Allies.max_hp(id,r),r.vigor,Model.Allies.VIGOR," · Ferido" if r.hp==0 else ""],13,GOLD))
		_practice_bar(entry,r.xp,Model.Allies.threshold(r.level),"Experiência do aliado",r.level>=Model.Allies.CAP)
		if current==id:
			for mode in Model.Allies.MODES:
				var pick:=_button(("✓ " if r.mode==mode else "")+Model.Allies.MODES[mode],_command.bind("ally",{"id":id,"command":"mode","value":mode}),32)
				pick.disabled=r.mode==mode
				entry.add_child(pick)
		var choose:=_button("Dispensar" if current==id else "Selecionar para expedição",_command.bind("ally",{"id":id,"command":"dismiss" if current==id else "select"}),34)
		choose.disabled=not _town_here()
		entry.add_child(choose)
		var rest:=_button("Recuperar aliado · %d moedas"%Model.Allies.rest_cost(r),_command.bind("ally",{"id":id,"command":"rest"}),34)
		rest.disabled=not _town_here() or p.gold<Model.Allies.rest_cost(r) or (r.hp==Model.Allies.max_hp(id,r) and r.vigor==Model.Allies.VIGOR)
		entry.add_child(rest)
		for slot in ["weapon","armor"]:
			var rank:int=r[slot]
			var price:Dictionary=Model.Allies.gear_cost(rank)
			var title:String=("Arma de serviço" if slot=="weapon" else "Armadura")+" · Grau %d/2"%rank
			var upgrade:=_button(title+(" · Máximo" if rank==2 else " · %d moedas + %d ferro"%[price.gold,price.ore]),_command.bind("ally",{"id":id,"command":"upgrade","value":slot}),34)
			upgrade.disabled=not _town_here() or rank>=2 or r.level<3+rank*3 or p.gold<price.gold or int(p.inventory.get("iron_ore",0))<price.ore
			entry.add_child(upgrade)
			if rank<2: entry.add_child(_wrap("Melhoria disponível no nível %d do aliado."%(3+rank*3),12,QUIET))
	_panel_body.add_child(_label("Mascotes e montarias",18,GOLD,true))
	_panel_body.add_child(_wrap("Adquira companheiros nas cidades. Cada mascote fornece uma vantagem; a montaria acelera viagens fora de combate.",13,QUIET))
	for kind in ["pet","mount"]:
		var catalog: Dictionary = Content.PETS if kind=="pet" else Content.MOUNTS
		var owned: Dictionary = p.pets if kind=="pet" else p.mounts
		_panel_body.add_child(_label("Mascotes" if kind=="pet" else "Montarias",18,GOLD,true))
		for id in catalog:
			var item: Dictionary = catalog[id]
			var entry := _entry_body(_panel_body)
			entry.add_child(_wrap(item.name,15,GOLD))
			entry.add_child(_wrap(str(item.get("bonus","Velocidade de viagem +%d%%" % int((0.15/float(item.get("speed",0.15))-1)*100))),13))
			var active: bool = p.get(kind)==id
			var button := _button("✓ Acompanhando" if active else ("Selecionar" if owned.has(id) else "Adquirir · %d moedas" % item.cost),_command.bind("companion",{"id":id,"kind":kind}),35)
			button.disabled = active or (not owned.has(id) and (not _town_here() or p.gold<item.cost))
			entry.add_child(button)
		var unsummon := _button("Dispensar",_command.bind("companion",{"id":"","kind":kind}),32)
		unsummon.disabled = str(p.get(kind,"")).is_empty()
		_panel_body.add_child(unsummon)

	_panel_body.add_child(_label("Vestuário",18,GOLD,true))
	_panel_body.add_child(_wrap("Tinja a túnica nas cidades por 20 moedas.",13,QUIET))
	for dye in [["#4c8a77","Verde"],["#9e574d","Vermelha"],["#6c83ac","Azul"],["#a98249","Ocre"],["#8165a2","Violeta"],["#c1c9c0","Prata"],["#353d49","Grafite"],["#c27c49","Cobre"],["#e5dec9","Marfim"],["#765038","Marrom"],["#909598","Cinza"],["#c6a04c","Ouro"],["#277b80","Turquesa"],["#992d47","Carmesim"]]:
		var tint := _button("Túnica "+dye[1],_command.bind("dye_tunic",dye[0]),34)
		tint.add_theme_color_override("font_color",Color(dye[0]).lightened(0.35))
		tint.disabled = p.avatar.tunic==dye[0] or p.gold<20 or not _town_here()
		_panel_body.add_child(tint)


func _render_property(p: Dictionary) -> void:
	_panel_body.add_child(_wrap("Adquira o Refúgio do Vale por 750 moedas. Uma propriedade segura com área de cultivo, acesso pela Vigília de Aurora e fabricação.",14,QUIET))
	if not p.house:
		var buy := _button("Adquirir propriedade · 750 moedas",_command.bind("buy_house"))
		buy.disabled = not _town_here() or p.gold<750
		_panel_body.add_child(buy)
		return
	_panel_body.add_child(_label("Sua propriedade",18,GOLD,true))
	var visit := _button("Visitar refúgio",_command.bind("visit_home"))
	visit.disabled = _state.mapId!="capital"
	_panel_body.add_child(visit)
	if _state.mapId!="home":
		_panel_body.add_child(_wrap("Entre pela Vigília de Aurora para plantar e colher.",13,QUIET))
		return
	for plot in 4:
		var key := str(plot)
		var entry := _entry_body(_panel_body)
		entry.add_child(_label("Canteiro %d" % (plot+1),15,GOLD))
		if p.farm.has(key):
			var crop: Dictionary = p.farm[key]
			var wait: int = maxi(0,ceili(float(crop.ready)-Time.get_unix_time_from_system()))
			entry.add_child(_wrap(Content.ITEMS[crop.crop].name+" · "+("%d s" % wait if wait>0 else "Pronto"),13))
			var button := _button("Colher 4 recursos",_command.bind("harvest",plot))
			button.disabled = wait>0
			entry.add_child(button)
		else:
			var row := _box_row()
			entry.add_child(row)
			for crop in ["herb","wood"]:
				var button := _button("Plantar erva" if crop=="herb" else "Plantar muda",_command.bind("plant",{"plot":plot,"crop":crop}),36)
				button.disabled = p.gold<5 or p.inventory.get(crop,0)<1
				row.add_child(button)
			entry.add_child(_wrap("Custo: 1 recurso + 5 moedas. Cresce em 1 minuto.",12,QUIET))


func _render_hunt(player: Dictionary) -> void:
	var report: Dictionary=player.get("huntReport",{})
	var active: bool=bool(report.get("active",false))
	var seconds: int=int(report.get("seconds",0))
	_panel_body.add_child(_label("Caçada em andamento" if active else "Última caçada",18,GOLD,true))
	_panel_body.add_child(_wrap("Acompanhe o XP de combate, moedas e valor estimado dos itens coletados. O registro é salvo ao sair.",13,QUIET))
	var gold: int=int(report.get("gold",0))
	var value: int=int(report.get("value",0))
	var spent: int=int(report.get("supplies",0))
	var losses: int=int(report.get("loss",0))
	for line in ["Duração: %02d:%02d:%02d" % [seconds/3600,(seconds/60)%60,seconds%60],"Criaturas derrotadas: %d" % report.get("kills",0),"XP de combate: %d" % report.get("xp",0),"Moedas coletadas: %d" % gold,"Valor estimado dos itens: %d mo" % value,"Suprimentos consumidos: %d mo" % spent,"Perdas ao desmaiar: %d mo" % losses,"Saldo estimado: %+d mo" % (gold+value-spent-losses)]:
		_entry_body(_panel_body).add_child(_wrap(line,14,PAPER))
	var button:=_button("Encerrar caçada" if active else "Começar nova caçada",_command.bind("end_hunt" if active else "begin_hunt"),42,"GoldButton")
	_panel_body.add_child(button)
	if not report.get("species",{}).is_empty():
		_panel_body.add_child(_label("Criaturas derrotadas",17,GOLD,true))
		for id in report.species:
			_entry_body(_panel_body).add_child(_wrap("%s ×%d" % [Content.ENEMY_TYPES[id].name,report.species[id]],14))
	if not report.get("items",{}).is_empty():
		_panel_body.add_child(_label("Espólios coletados",17,GOLD,true))
		for id in report.items:
			_entry_body(_panel_body).add_child(_wrap("%s ×%d" % [Content.ITEMS[id].name,report.items[id]],14))


func _render_chronicles(p: Dictionary) -> void:
	_panel_body.add_child(_label("A Era dos Nove Selos",21,GOLD,true))
	_panel_body.add_child(_wrap(Biomes.WORLD_STORY,15))
	_panel_body.add_child(_label("História do mundo",18,GOLD,true))
	for chapter in Biomes.CHRONOLOGY:
		var record:=_entry_body(_panel_body,Color("#b9aa84"))
		record.add_child(_wrap(chapter.era,16,GOLD))
		record.add_child(_wrap(chapter.text,14,PAPER))
	_panel_body.add_child(_wrap("Toque diretamente na criatura para desafiá-la. Os encontros especiais e os vigias opcionais não atacam antes de sofrer dano; você pode evitá-los ou fugir.",14,QUIET))
	_panel_body.add_child(_label("Hierarquia",18,GOLD,true))
	var current: Dictionary=Content.MAPS[_state.mapId]
	for rank in Biomes.RANKS:
		var data: Dictionary=Biomes.RANKS[rank]
		var text:String
		if rank=="minion":
			var pool:Array=Biomes.MINION_SPAWNS.get(current.id,{}).values()
			text="Minion · %d–%d PV nesta região · ameaça baixa"%[pool.min(),pool.max()] if not pool.is_empty() else "Minion · criaturas fracas próximas às cidades e em trilhas iniciais"
		else:text="%s · %dx PV · %d PV nesta região"%[data.name,int(data.hp),int(current.pawn_hp)*int(data.hp)]
		_entry_body(_panel_body,Color(data.color)).add_child(_wrap(text,15,Color(data.color)))
	_panel_body.add_child(_label("Seu local • "+current.name,18,GOLD,true))
	_panel_body.add_child(_wrap(current.history,14,PAPER))
	var flags: Dictionary=p.get("exploration",{}).get("flags",{})
	for spawn in current.enemies:
		if not spawn.get("elite",false): continue
		var entry:=_entry_body(_panel_body,Color("#d2a3ef"))
		entry.add_child(_wrap("Vigia da fronteira · resistência de comandante",15,Color("#d2a3ef")))
		entry.add_child(_wrap("%s · %d PV · %s"%[spawn.elite_name,Biomes.spawn_hp(current,spawn,Content.ENEMY_TYPES[spawn.type]),"Derrotado" if flags.get("defeat:"+spawn.id,false) else "Opcional"],13,QUIET))
	for e in current.encounters:
		var entry:=_entry_body(_panel_body,Biomes.color(e))
		entry.add_child(_wrap(Biomes.rank_name(e)+" · "+e.encounter_name,15,Biomes.color(e)))
		entry.add_child(_wrap("%d PV · %s · posição %d, %d"%[int(current.pawn_hp)*int(Biomes.RANKS[e.rank].hp),"Derrotado" if flags.get("defeat:"+e.id,false) else "Não enfrentado",e.x+1,e.y+1],13,QUIET))
	_panel_body.add_child(_label("Os nove guardiões lendários",19,GOLD,true))
	for id in Biomes.FAMILIES:
		var f: Dictionary=Biomes.FAMILIES[id]
		var map: Dictionary=Content.MAPS[f.host]
		var defeated: bool=flags.get("defeat:biome-"+str(f.host)+"-elite",false)
		var entry:=_entry_body(_panel_body,Color("#d2ad69"))
		entry.add_child(_wrap(f.name+" · "+f.elite,16,GOLD))
		entry.add_child(_wrap(f.story,14))
		entry.add_child(_wrap(f.lore,13,QUIET))
		entry.add_child(_wrap(map.name+" · "+("%d PV · relíquia %s"%[map.pawn_hp*400,f.trophy]),13,GOLD))
		entry.add_child(_wrap("Derrotado" if defeated else "Lenda ainda não vencida",13,Color("#a6d8b6") if defeated else QUIET))
	_panel_body.add_child(_label("História dos locais visitados",18,GOLD,true))
	for id in Content.MAPS:
		if not id in p.get("discovered",[]): continue
		var map: Dictionary=Content.MAPS[id]
		var entry:=_entry_body(_panel_body)
		entry.add_child(_wrap(map.name,15,GOLD))
		entry.add_child(_wrap(map.history,13))
		if Biomes.REGIONS.has(id) and not Biomes.REGIONS[id].species.is_empty():
			var names:=PackedStringArray()
			for species in Biomes.REGIONS[id].species: names.append(Content.ENEMY_TYPES[species].name)
			entry.add_child(_wrap("Fauna: "+", ".join(names),13,QUIET))

func _render_relics(player:Dictionary)->void:
	var discoveries:Dictionary=player.get("lootDiscoveries",{})
	var inventory:Dictionary=player.get("inventory",{})
	var artifacts:=0
	for family in Biomes.FAMILIES:
		if discoveries.has(LootRules.id_for(family,"elite")): artifacts+=1
	_panel_body.add_child(_label("Relicário dos Nove Selos",20,GOLD,true))
	_panel_body.add_child(_wrap("%d/36 espólios descobertos · %d/9 artefatos" % [discoveries.size(),artifacts],15,GOLD))
	_panel_body.add_child(_wrap("O catálogo registra descobertas mesmo depois de vender um item. Derrote inimigos locais e escolha desafios opcionais. Cada artefato equipa no espaço de amuleto: apenas um poder único ativo de cada vez.",13,QUIET))
	for family in Biomes.FAMILIES:
		var region:Dictionary=Biomes.FAMILIES[family]
		_panel_body.add_child(_label(region.name,18,GOLD,true))
		var map:Dictionary=Content.MAPS[region.host]
		_panel_body.add_child(_wrap("Sede dos desafios: "+map.name+" · Nv. %d–%d" % [map.min_level,map.max_level],13,QUIET))
		for rank in ["general","commander","boss","elite"]:
			var id:String=LootRules.id_for(family,rank)
			var item:Dictionary=Content.ITEMS[id]
			var owned:bool=inventory.has(id)
			var card:=_item_card(id,int(inventory.get(id,0)),player,"guide")
			var body:VBoxContainer=card.get_child(0)
			body.add_child(_wrap(("✓ Equipado" if id in player.get("equipment",{}).values() else "✓ Na mochila") if owned else ("✓ Já descoberto" if discoveries.has(id) else "○ Ainda não descoberto"),13,Color("#a8ddc6") if discoveries.has(id) else QUIET))
			body.add_child(_wrap(LootRules.source(item),12,QUIET))
			if rank=="elite": body.add_child(_wrap("Guardião: "+region.elite,13,GOLD))
			_panel_body.add_child(card)


func _render_bestiary(p: Dictionary) -> void:
	_panel_body.add_child(_button("Civilizações e territórios",toggle_panel.bind("civilizations"),40))
	_panel_body.add_child(_button("Hierarquia e crônicas dos Nove Selos",toggle_panel.bind("chronicles"),40))
	var bestiary: Dictionary = p.get("bestiary",{})
	_panel_body.add_child(_label("Criaturas raras",18,GOLD,true))
	var rare: Dictionary=p.get("rareDefeats",{})
	_panel_body.add_child(_wrap("%d/%d variantes descobertas. Algumas criaturas retornam mais fortes; seus espólios podem ter dois encantamentos e relíquias exclusivas." % [rare.size(),Living.RARE.size()],13,QUIET))
	for id in rare:
		if Living.RARE.has(id):
			_entry_body(_panel_body,Color("#bd91de")).add_child(_wrap("%s · %d derrotada(s)" % [Living.RARE[id].name,rare[id]],14,Color("#e2baf5")))
	_panel_body.add_child(_label("Conquistas",18,GOLD,true))
	for id in Content.ACHIEVEMENTS:
		var goal: Dictionary = Content.ACHIEVEMENTS[id]
		var amount: int = 0
		match goal.type:
			"maps": amount = p.discovered.size()
			"kills":
				for n in bestiary.values(): amount += int(n)
			"quests":
				for q in _state.quest.expeditions.values():
					if q.stage=="complete": amount+=1
			"level": amount = int(p.level)
			"refine":
				for n in p.refinements.values(): amount=maxi(amount,int(n))
		var entry := _entry_body(_panel_body)
		entry.add_child(_wrap(goal.name+" · %d/%d" % [mini(amount,goal.count),goal.count],14))
		var claimed: bool = p.achievements.has(id)
		var button := _button("Recebido" if claimed else "Resgatar · %d mo + %d runas" % [goal.gold,goal.runes],_command.bind("claim_achievement",id),32)
		button.disabled = claimed or amount<goal.count
		entry.add_child(button)
	_panel_body.add_child(_label("%d/%d criaturas registradas" % [bestiary.size(),Content.ENEMY_TYPES.size()],18,GOLD,true))
	_panel_body.add_child(_wrap("Derrote criaturas para registrar seus nomes, fraquezas, resistências e tipo de ataque. Leia o comportamento e saia das quadrículas vermelhas ou de disparos anunciados.",13,QUIET))
	for id in Content.ENEMY_TYPES:
		var spec: Dictionary = Content.ENEMY_TYPES[id]
		if bestiary.has(id):
			var entry:=_entry_body(_panel_body)
			entry.add_child(_wrap("%s · %d derrotado(s) · %d+ PV base · %d XP base" % [spec.name,bestiary[id],maxi(400,roundi(float(spec.hp)*2.0)) if Biomes.legacy_boss(id,spec) else maxi(400,roundi(float(spec.hp)*1.8)),spec.xp],14,GOLD if spec.get("boss",false) else PAPER))
			entry.add_child(_wrap("Família: "+Rules.family_name(id),13,GOLD))
			entry.add_child(_wrap("Fraquezas: "+Rules.affinity_text(id,true),13,Color("#afe0a3")))
			entry.add_child(_wrap("Resistências: "+Rules.affinity_text(id,false),13,Color("#b7c4d9")))
			entry.add_child(_wrap("Ataque: "+Rules.element_name(Rules.attack_element(id))+(" · À distância (%d passos)" % Rules.reach(id) if Rules.reach(id)>1 else " · Corpo a corpo"),12,QUIET))
			entry.add_child(_wrap("Comportamento: "+AI.description(id),13,Color("#e6c397")))
			if Rules.RESIST_LOOT.has(id): entry.add_child(_wrap("Joia rara: "+Content.ITEMS[Rules.RESIST_LOOT[id]].name,12,QUIET))
			if Content.HUNT_DROPS.has(id): entry.add_child(_wrap("Espólio raro: "+Content.ITEMS[Content.HUNT_DROPS[id].item].name,12,QUIET))
		else:
			_entry_body(_panel_body,Color("546252")).add_child(_wrap("??? · "+Rules.family_name(id)+" · não encontrada",13,QUIET))

func _category_for(item: Dictionary) -> String:
	match item.kind:
		"equipment":
			match item.get("slot",""):
				"weapon": return "weapon"
				"armor","head","legs","boots": return "armor"
				_: return "shield"
		"consumable": return "potion"
		"rune": return "rune"
		"quest": return "quest"
		"tool": return "tool"
		_: return "material"


func _quest_reserved(id: String) -> bool:
	var quest: Dictionary = _state.get("quest",{})
	if id=="relic": return quest.get("stage")!="complete"
	for map_id in Content.QUESTS:
		if Content.QUESTS[map_id].token==id and quest.get("expeditions",{}).get(map_id,{}).get("stage")!="complete":
			return true
	return false


func _select_inventory_category(id: String) -> void:
	_panel_scroll.reset_gesture()
	_inventory_filter = id
	_pane_signature = ""
	_panel_scroll.scroll_vertical = 0
	_refresh_panel()


func _equipment_portrait_slot(slot:String,player:Dictionary)->PanelContainer:
	var id:String=str(player.get("equipment",{}).get(slot,""))
	var item:Dictionary=Content.ITEMS.get(id,{})
	var rim:Color=Color("#6e6255") if item.is_empty() else Color(LootRules.COLORS[LootRules.rarity(item)])
	var frame:=PanelContainer.new()
	frame.name="Gear_"+slot
	frame.custom_minimum_size=Vector2(72,77)
	frame.add_theme_stylebox_override("panel",_metal_frame(Color("#211b24"),rim,4,true))
	var stack:=_box_column(2)
	frame.add_child(stack)
	var icon:=_texture()
	icon.custom_minimum_size=Vector2(48,48)
	stack.add_child(icon)
	if not item.is_empty():
		icon.texture=Visuals.display_item_texture(id,item)
		frame.tooltip_text=str(item.name)
	else:
		var empty_icon:=AtlasTexture.new()
		empty_icon.atlas=Visuals.ITEMS
		empty_icon.region=Visuals.icon_region("sword" if slot=="weapon" else slot)
		icon.texture=empty_icon
		icon.modulate=Color(0.7,0.7,0.7,0.22)
	var caption:=_label(str(Content.GEAR_SLOTS[slot]),11,PAPER)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(caption)
	var status:=_label("◇" if item.is_empty() else str(LootRules.rarity(item)),10,rim)
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(status)
	return frame

func _equipment_portrait(player:Dictionary)->PanelContainer:
	var panel:=PanelContainer.new()
	panel.name="EquipmentPortrait"
	panel.add_theme_stylebox_override("panel",_metal_frame(Color("#191922"),COPPER,8,true))
	var body:=_box_column(7)
	panel.add_child(body)
	var heading:=_label("◇  EQUIPAMENTOS  ◇",17,GOLD,true)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(heading)
	var columns:=_box_row(5)
	body.add_child(columns)
	var left:=_box_column(4)
	columns.add_child(left)
	for slot in ["head","weapon","legs","boots"]:left.add_child(_equipment_portrait_slot(slot,player))
	var middle:=_box_column(6)
	middle.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	middle.custom_minimum_size.x=82
	columns.add_child(middle)
	var identity:=_wrap(str(player.avatar.name),16,GOLD)
	identity.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	middle.add_child(identity)
	var klass:=_wrap(str(Content.CLASSES[player.avatar.classId].name)+" · Nv. "+str(player.level),12,QUIET)
	klass.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	middle.add_child(klass)
	var portrait:=_texture()
	portrait.custom_minimum_size=Vector2(80,152)
	_set_portrait(portrait,player.avatar)
	middle.add_child(portrait)
	for value in ["PV %d/%d"%[player.hp,player.maxHp],"PM %d/%d"%[player.mana,player.maxMana],"Ataque %d"%player.attack,"Defesa %d"%player.defense]:
		var stat:=_label(value,12,PAPER)
		stat.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		middle.add_child(stat)
	var right:=_box_column(4)
	columns.add_child(right)
	for slot in ["accessory","shield","armor","ring"]:right.add_child(_equipment_portrait_slot(slot,player))
	return panel

func _render_equipped(player: Dictionary) -> void:
	_panel_body.add_child(_equipment_portrait(player))
	_panel_body.add_child(_wrap("Seu equipamento · alterações mantêm os objetos na mochila.",13,QUIET))
	for set_id in player.get("setCounts",{}):
		_panel_body.add_child(_wrap("Conjunto ativo: %s · %d peça(s)" % [Content.SETS[set_id].name,player.setCounts[set_id]],13,Color("#a8ddc6")))
	_panel_body.add_child(_wrap("Bônus crítico +%.1f%% · Roubo de vida %.1f%%" % [100.0*float(player.get("critBonus",0)),100.0*float(player.get("leech",0))],13,GOLD))
	for slot in Content.GEAR_SLOTS:
		var id: String = str(player.get("equipment",{}).get(slot,""))
		if id.is_empty():
			continue
		var card := _item_card(id,int(player.inventory.get(id,1)),player,"use")
		_panel_body.add_child(card)
		var body: VBoxContainer=card.get_child(0)
		if slot=="shield" and Content.ITEMS[player.equipment.weapon].get("branch")!="sword":
			body.add_child(_wrap("Escudo equipado, mas inativo com a arma atual.",12,QUIET))
		if not slot in ["weapon","armor"]:
			body.add_child(_button("Remover "+Content.GEAR_SLOTS[slot],_command.bind("unequip",slot),36))


func _render_inventory(player: Dictionary) -> void:
	for id in _inventory_buttons:
		_inventory_buttons[id].set_pressed_no_signal(id==_inventory_filter)
	_panel_body.add_child(_wrap("%d moedas  ·  Ataque %d  ·  Defesa %d" % [player.get("gold",0),player.get("attack",0),player.get("defense",0)],14,GOLD))
	if _inventory_filter=="equipped":
		_render_equipped(player)
		return
	var inventory: Dictionary = player.get("inventory",{})
	if _inventory_filter in ["all","tool"] and float(player.get("torchTime",0))>0:
		var remaining: int = ceili(float(player.torchTime))
		_panel_body.add_child(_wrap("Tocha %s · %ds restantes" % ["acesa" if player.get("torchLit",false) else "apagada",remaining],14,GOLD))
		_panel_body.add_child(_button("Apagar tocha" if player.get("torchLit",false) else "Reacender tocha",_command.bind("torch"),36))
	var keys: Array = inventory.keys()
	keys.sort_custom(func(a,b): return str(Content.ITEMS.get(a,{}).get("name",a))<str(Content.ITEMS.get(b,{}).get("name",b)))
	var shown := 0
	for id in keys:
		if not Content.ITEMS.has(id) or int(inventory[id])<=0: continue
		var item: Dictionary = Content.ITEMS[id]
		if _inventory_filter!="all" and _category_for(item)!=_inventory_filter: continue
		if shown==0:
			_panel_body.add_child(_wrap("Deslize para rolar · toque no botão para usar",12,QUIET))
		_panel_body.add_child(_item_card(id,inventory[id],player,"use"))
		shown+=1
	if shown==0:
		_panel_body.add_child(_wrap("Nenhum item nesta categoria.",15,QUIET))


func _render_combat(player: Dictionary) -> void:
	_panel_body.add_child(_wrap("No celular, toque em quadrículas livres para sair dos ataques marcados. No teclado, Espaço permite esquivar até três passos; com direção + Espaço, escolha o rumo. Escapar de um ataque marcado abre uma brecha de 2,5s para um ataque básico com +15% de dano. Escudos e armaduras continuam protegendo. Impactos pesados podem provocar fratura (movimento reduzido) ou trauma (ataque reduzido), recuperáveis com tempo, poções ou descanso. Reações: fogo + gelo, gelo → raio, veneno → fogo e sombra → luz. Duas magias em até 4s causam +15% no segundo impacto, com 6s de intervalo por inimigo.",13,GOLD))
	_panel_body.add_child(_wrap("Escolha o elemento adequado ao inimigo: ↑ indica fraqueza; ↓ indica resistência. Nenhuma criatura é imune. O ataque básico usa o elemento da arma. Runas podem ser usadas com qualquer arma.",14,QUIET))
	_panel_body.add_child(_label("Sua proteção",18,GOLD,true))
	for element in Rules.ELEMENTS:
		if element=="physical": continue
		var amount: int = roundi(Rules.resistance(player,element,Content.ITEMS)*100)
		_entry_body(_panel_body).add_child(_wrap("%s · %d%%" % [Rules.element_name(element),amount],14,Color(Rules.ELEMENTS[element].color)))
	_panel_body.add_child(_label("Runas de combate",18,GOLD,true))
	_panel_body.add_child(_wrap("Compre nas lojas, fabrique em Alquimia ou recolha espólios. Prepare uma runa na Mochila → Runas e use o botão Runa (tecla U). Cada uso consome 1 runa e mana; a recarga do grupo é de 5,5s. Nível e arcanismo fortalecem as runas, e maestria de cajado também.",13,QUIET))
	for id in Content.SHOP_ITEMS:
		var item: Dictionary = Content.ITEMS[id]
		if item.kind!="rune": continue
		_panel_body.add_child(_item_card(id,int(player.inventory.get(id,0)),player,"use" if player.inventory.has(id) else "guide"))
	_panel_body.add_child(_label("Efeitos de estado",18,GOLD,true))
	for text in ["Queimadura e veneno: dano periódico; antídoto remove ambos.","Congelamento: intervalo entre passos 50% maior.","Choque: bloqueia técnicas e runas temporariamente.","Proteção elemental: 30% de redução por 12s; máximo acumulado de 60%."]:
		_entry_body(_panel_body).add_child(_wrap(text,13,QUIET))
	_panel_body.add_child(_button("Consultar bestiário",toggle_panel.bind("bestiary")))


func _render_identity(player: Dictionary) -> void:
	var ancestry: Dictionary=Lore.race(player.avatar)
	_panel_body.add_child(_label(ancestry.symbol+"  "+ancestry.name,24,Color(ancestry.color),true))
	_panel_body.add_child(_wrap(ancestry.description,15,QUIET))
	_panel_body.add_child(_wrap("Cidade natal: "+Content.MAPS[player.get("birthplace","village")].name,14,GOLD))
	_panel_body.add_child(_wrap("Nível %d · %s · Ataque %d · Defesa %d" % [player.level,Lineages.tradition(player.avatar.race),player.attack,player.defense],14,GOLD))
	var racial:=Ancestry.power(player.avatar.race)
	_panel_body.add_child(_wrap("Dom inato: "+racial.name+" · "+racial.desc,14,GOLD))
	_panel_body.add_child(_label("Testes de aventura · d20",18,GOLD,true))
	for key in Lore.CHECKS:
		_entry_body(_panel_body).add_child(_wrap("%s · d20 + %d" % [Lore.CHECKS[key],Lore.check_bonus(player,key)],15,PAPER))
	_panel_body.add_child(_wrap("O resultado do dado mais o bônus deve atingir a dificuldade do desafio. Uma falha não impede terminar a missão; o sucesso concede reputação extra.",13,QUIET))
	_panel_body.add_child(_label("Reputação regional",18,GOLD,true))
	for id in Trade.MARKETS:
		var rep: int=int(player.get("localReputation",{}).get(id,0))
		_entry_body(_panel_body).add_child(_wrap("%s · %d pontos · %d%% de desconto" % [Content.MAPS[id].name,rep,mini(15,(rep/5)*3)],14,GOLD))
	if not player.get("raceChosen",true):
		_panel_body.add_child(_label("Escolha de ancestralidade",18,GOLD,true))
		_panel_body.add_child(_wrap("Seu save antigo permite uma escolha permanente, sem perder nível, armas ou habilidades. Escolha dentro de uma cidade.",14,QUIET))
		for id in Living.RACES:
			var spec: Dictionary=Living.RACES[id]
			var entry:=_entry_body(_panel_body,Color(spec.color))
			entry.add_child(_wrap(spec.symbol+" "+spec.name,16,Color(spec.color)))
			entry.add_child(_wrap(spec.description,13,QUIET))
			var button:=_button("Definir "+spec.name+" permanentemente",_command.bind("ancestry",id),43)
			button.disabled=not _town_here()
			entry.add_child(button)


func _adventure_card(a: Dictionary) -> void:
	var scene: Dictionary=Adventure.SCENES[a.kind]
	var marker: Dictionary=Adventure.marker(a)
	var entry:=_entry_body(_panel_body,Color("#c5a6ee"))
	entry.add_child(_wrap(scene.title+" · "+Adventure.stage_title(a),17,Color("#d6bef3")))
	entry.add_child(_wrap("%s · %s (%d, %d)" % [Content.MAPS[a.map].name,marker.name,marker.x+1,marker.y+1],13,GOLD))
	var detail: String=""
	match a.stage:
		"offer": detail=Adventure.fill(scene.intro,a)
		"site": detail="Procure "+scene.site+" seguindo o marcador violeta no Atlas."
		"combat": detail="Vença a ameaça que surgiu no local. Você pode partir e voltar."
		"detour": detail=scene.failure+" Procure "+scene.detour+"."
		"return": detail="Retorne a "+a.name+" e decida o destino do achado."
	entry.add_child(_wrap(detail,14,QUIET))
	if _state.player.get("trackedQuest","")!="adventure":
		entry.add_child(_button("◇ Rastrear esta aventura",_command.bind("track_quest","adventure"),34))
	if a.get("prepared",false): entry.add_child(_wrap("Você ofereceu suprimentos: +2 no teste de aventura.",12,Color("#a9dfbe")))
	if not a.get("roll",{}).is_empty():
		var roll: Dictionary=a.roll
		entry.add_child(_wrap("D20 %d + %d / CD %d · %s" % [roll.die,roll.bonus,roll.dc,"Sucesso" if roll.success else "Falha"],13,GOLD))


func _render_adventures(player: Dictionary) -> void:
	var data: Dictionary=player.get("adventure",{})
	var a: Dictionary=data.get("active",{})
	_panel_body.add_child(_wrap("Acontecimentos raros surgem quando você explora locais diferentes. Cada região tem histórias próprias; histórias já vistas não se repetem em outro lugar. Algumas decisões podem trazer consequências mais tarde. Você pode recusar sem punição. Funciona sem internet.",14,QUIET))
	_panel_body.add_child(_wrap("%d concluída(s) · %d deixada(s) para trás" % [data.get("completed",0),data.get("abandoned",0)],14,GOLD))
	if not a.is_empty():
		_adventure_card(a)
		_panel_body.add_child(_button("Ver Atlas",toggle_panel.bind("map"),40))
		_panel_body.add_child(_wrap("Você pode seguir viagem. Se já assumiu a situação, deixar a história sem resolução pode ter consequências locais.",12,Color("#dfaa8d")))
		_panel_body.add_child(_button("Abandonar e seguir viagem",_command.bind("abandon_adventure"),44))
	else:
		_panel_body.add_child(_wrap("Nenhuma aventura em andamento. Explore novas regiões: acontecimentos locais são limitados e não reaparecem indefinidamente.",14,GOLD))
	_panel_body.add_child(_label("Memória das regiões",18,GOLD,true))
	var regions: Dictionary=data.get("regions",{})
	if regions.is_empty(): _panel_body.add_child(_wrap("Ainda não há consequências registradas.",13,QUIET))
	for id in regions:
		if not Content.MAPS.has(id): continue
		var mem: Dictionary=regions[id]
		var entry:=_entry_body(_panel_body,Color("#9cb69a") if mem.trust>=0 else Color("#b97d7a"))
		entry.add_child(_wrap(Content.MAPS[id].name,15,GOLD))
		entry.add_child(_wrap("Confiança %d / 20 · Perigo %d / 20" % [mem.trust,mem.peril],13,QUIET))
		if mem.trust>=4 and id in ["village","harbor","capital"]:
			entry.add_child(_wrap("Seu nome favorece as negociações: até 5% de desconto adicional.",12,Color("#a9dfbe")))
		if not mem.pending.is_empty():
			entry.add_child(_wrap("Há novos rumores ligados a uma de suas decisões.",12,Color("#c9afe9")))
	_panel_body.add_child(_label("Histórias que você viveu",18,GOLD,true))
	for h in data.get("history",[]):
		var entry:=_entry_body(_panel_body,Color("#94c8a5") if h.result=="good" else Color("#c98c85"))
		var result: String={"good":"Ajudou","profit":"Benefício próprio","lost":"Sem solução"}.get(h.result,"")
		entry.add_child(_wrap(h.title+" · "+result,15,GOLD))
		entry.add_child(_wrap(h.name+" · "+Content.MAPS[h.map].name,12,QUIET))
		entry.add_child(_wrap(h.text,13,PAPER))
		if Adventure.SCENES[h.kind].tone=="followup": entry.add_child(_wrap("Ligada a: "+str(h.get("past","")),12,Color("#c9afe9")))
		var roll: Dictionary=h.get("roll",{})
		if not roll.is_empty(): entry.add_child(_wrap("D20 %d + %d / CD %d" % [roll.die,roll.bonus,roll.dc],12,GOLD))
	if data.get("history",[]).is_empty(): _panel_body.add_child(_wrap("Sua história ainda está por ser escrita.",13,QUIET))


func _adventure_signature(player: Dictionary) -> Array:
	var a: Dictionary=player.get("adventure",{}).get("active",{})
	return [a.get("id"),a.get("stage"),a.get("prepared"),a.get("roll"),a.get("method")]


func playfield_rect() -> Rect2:
	return _playfield_rect


func accepts_map_input(point: Vector2) -> bool:
	return _play.visible and _playfield_rect.has_area() and _playfield_rect.has_point(point)

func _render_world_calendar(player:Dictionary)->void:
	var map:Dictionary=Content.MAPS[_state.mapId]
	_panel_body.add_child(_wrap(Calendar.period_name(player)+" · "+map.name,19,GOLD))
	_panel_body.add_child(_wrap("As frentes climáticas mudam a cada seis horas do jogo. Tempo de exploração, descanso e escolhas da aventura avançam o calendário; ficar offline não muda o clima.",13,QUIET))
	for offset in range(4):
		var body:=_entry_body(_panel_body,GOLD if offset==0 else Color("899678"))
		body.add_child(_wrap(("AGORA · " if offset==0 else "")+Calendar.period_name(player,offset),14,GOLD))
		body.add_child(_wrap(Calendar.summary(map,player,offset),14))
	if Residents.settlement(map):
		_panel_body.add_child(_wrap("VIDA DA CIDADE",16,GOLD))
		_panel_body.add_child(_wrap(Residents.news(map,player),14))
		var clock:=int(player.get("worldMinutes",480))
		_panel_body.add_child(_wrap("Hora local: %02d:%02d"%[clock/60,clock%60],14,GOLD))
		for npc in _state.get("npcs",map.npcs):
			if npc.get("kind")!="merchant":continue
			_panel_body.add_child(_wrap(npc.name+" · "+("Aberto" if Residents.shop_open(npc,player) else "Fechado")+" · "+Residents.shop_hours(npc),13,QUIET))
		var request:=Residents.active(player,Content.MAPS)
		if not request.is_empty():
			var card:=_entry_body(_panel_body,GOLD)
			card.add_child(_wrap(request.title+" · "+Content.MAPS[request.map].name,16,GOLD))
			card.add_child(_wrap(Residents.hint(request,player,Content.ITEMS),14))
			card.add_child(_button("Rastrear pedido",_command.bind("track_quest","resident"),34))
		elif int(player.get("residentRequests",{}).get("done",{}).get(map.id,0))==int(player.worldDay):
			_panel_body.add_child(_wrap("Pedido comunitário de hoje concluído.",13,QUIET))
		else:
			_panel_body.add_child(_wrap("Procure moradores com ! dourado para ajudar a comunidade. Os pedidos são renovados ao amanhecer.",13,QUIET))
	_panel_body.add_child(_wrap("LEGADO · TERRAS ALÉM-MAR",16,GOLD))
	var chapter:int=Age.chapter(player)
	var progress:Array=["Nível 45 necessário para embarcar no Porto.","Vença os guardiões de Aurélia e Saffra.","Derrote o Oráculo no Conclave das Âncoras.","Escolha o destino das âncoras na Mesa do Tratado.","Legado concluído."]
	_panel_body.add_child(_wrap(progress[chapter],14))
	if chapter==4:
		var finale:Dictionary=Age.ENDINGS[player.era.ending]
		_panel_body.add_child(_wrap(finale.name+" · "+finale.text,14,GOLD))
	_panel_body.add_child(_wrap("Vínculos registrados: %d"%player.get("era",{}).get("bonds",{}).size(),13,QUIET))
	_panel_body.add_child(_wrap("FRONTEIRAS E GUERRAS",16,GOLD))
	for id in Politics.Fronts:
		var spec:Dictionary=Politics.Fronts[id]
		var record:Dictionary=player.get("politics",{}).get(id,{})
		if record.is_empty():continue
		var card:=_entry_body(_panel_body,Color("af7665") if Politics.active(player,id) else GOLD)
		card.add_child(_wrap(spec.name+" · "+spec.people[int(record.owner)],15,GOLD))
		card.add_child(_wrap("Disputa: "+spec.people[0]+" × "+spec.people[1],13))
		if Politics.active(player,id):
			card.add_child(_wrap("CERCO EM "+Content.MAPS[spec.cities[record.owner]].name+" · %d/3 invasores expulsos"%record.defeated.size(),13,Color("efb492")))
		elif not str(record.last).is_empty():card.add_child(_wrap(record.last,13,QUIET))
		card.add_child(_wrap("Defesas pessoais: %d · domínio afeta comércio"%record.victories,12,QUIET))
	_panel_body.add_child(_wrap("ALERTAS REGIONAIS",16,GOLD))
	var chronicle:Dictionary=player.get("chronicle",{})
	var active:Dictionary=chronicle.get("active",{})
	if not active.is_empty() and Calendar.slot(player)<=int(active.expires):
		var spec:Dictionary=Chronicle.REGIONS[active.region]
		var alert:=_entry_body(_panel_body,GOLD)
		alert.add_child(_wrap(spec.title,16,GOLD))
		alert.add_child(_wrap("%d/%d criaturas · prazo: %s"%[active.progress,spec.target,Calendar.period_name(player,int(active.expires)-Calendar.slot(player))],13))
		var claim:=_button("Receber %d moedas"%spec.reward,_command.bind("claim_regional_alert"),38)
		claim.disabled=int(active.progress)<int(spec.target)
		alert.add_child(claim)
	else:
		for id in Chronicle.REGIONS:
			if not player.get("discovered",{}).has(id):continue
			var spec:Dictionary=Chronicle.REGIONS[id]
			var alert:=_entry_body(_panel_body,Color("899678"))
			alert.add_child(_wrap(spec.title,15,GOLD))
			alert.add_child(_wrap("Derrote %d criaturas na região · %d moedas · prazo de quatro turnos climáticos."%[spec.target,spec.reward],13))
			var claimed:bool=int(chronicle.get("done",{}).get(id,0))==Chronicle.day(player)
			var accept:=_button("Concluído hoje" if claimed else "Aceitar alerta",_command.bind("accept_regional_alert",id),36)
			accept.disabled=claimed
			alert.add_child(accept)
	_panel_body.add_child(_wrap("CLIMA EM REGIÕES DESCOBERTAS",16,GOLD))
	for id in Content.MAPS:
		if id==_state.mapId or not id in player.get("discovered",{}): continue
		var other:Dictionary=Content.MAPS[id]
		var body:=_entry_body(_panel_body,Color("899678"))
		body.add_child(_wrap(other.name,15,GOLD))
		body.add_child(_wrap(Calendar.summary(other,player),13))
	_panel_body.add_child(_wrap("Névoa, tempestade, neve e cinzas favorecem o reaparecimento de criaturas raras. O clima não altera vida, dano, XP ou passagens. As oportunidades de coleta são opcionais e não substituem as graduações profissionais.",12,QUIET))

func _render_mysteries(player:Dictionary)->void:
	var flags:Dictionary=player.get("exploration",{}).get("flags",{})
	var solved:=0
	var found:=0
	for id in Mysteries.CASES:
		if Mysteries.known(id,flags): found+=1
		if flags.get(Mysteries.site_id(id,2),false): solved+=1
	_panel_body.add_child(_wrap("CADERNO DE INVESTIGAÇÕES",18,GOLD))
	_panel_body.add_child(_wrap("%d/%d mistérios encontrados · %d desvendados"%[found,Mysteries.CASES.size(),solved],14,GOLD))
	_panel_body.add_child(_wrap("Procure inscrições em setores esquecidos. Cada história tem duas pistas e um selo. Somente descobertas registradas aparecem no Atlas. A resposta errada bloqueia novas tentativas por uma hora do mundo; nenhuma investigação é obrigatória.",13,QUIET))
	for id in Mysteries.CASES:
		if not Mysteries.known(id,flags): continue
		var spec:Dictionary=Mysteries.CASES[id]
		var complete:bool=flags.get(Mysteries.site_id(id,2),false)
		var card:=_entry_body(_panel_body,GOLD if complete else Color("#a495b5"))
		card.add_child(_wrap(("✓ " if complete else "◇ ")+spec.title,17,GOLD))
		for i in range(2):
			var loc:Dictionary=Content.MAPS[spec.sites[i][0]]
			var zone:Dictionary=loc.zones[spec.sites[i][1]]
			var read:bool=flags.get(Mysteries.site_id(id,i),false)
			card.add_child(_wrap(("✓ " if read else "◇ ")+"Inscrição %d · %s · %s"%[i+1,loc.name,zone.name],13,GOLD))
			if read: card.add_child(_wrap(spec.clues[i],13))
		var seal:Dictionary=Content.MAPS[spec.sites[2][0]]
		card.add_child(_wrap("Selo · "+seal.name+" · "+seal.zones[spec.sites[2][1]].name,13,GOLD))
		if complete: card.add_child(_wrap(spec.ending,14))
		else:
			var remaining:int=int(player.get("mysteryLocks",{}).get(id,0))-Mysteries.now(player)
			if remaining>0: card.add_child(_wrap("Nova tentativa em %d minutos do mundo."%remaining,13,QUIET))
			elif Mysteries.clue_count(id,flags)==2: card.add_child(_wrap("Pistas completas. Procure o selo.",13,GOLD))
	if found==0: _panel_body.add_child(_wrap("Nenhuma inscrição registrada. Explore o Vale, especialmente os setores mais afastados das estradas.",14,QUIET))


func _legendary_ui_now()->int:
	return maxi(int(_state.get("legendaryNow",0)),int(Time.get_unix_time_from_system()))

func _render_legendary(player:Dictionary)->void:
	_panel_body.add_child(_wrap("EVENTOS POR TEMPO LIMITADO",18,GOLD))
	_panel_body.add_child(_wrap("Cada edição dura dez dias reais, com início e encerramento iguais para todos. As pistas e o covil desaparecem no fim do prazo. Troféus e vitórias ficam no seu histórico. A campanha não depende destes desafios.",13,QUIET))
	var now:int=_legendary_ui_now()
	var records:Dictionary=player.get("legendary",{}).get("records",{})
	for id in Model.Legends.EVENTS:
		var spec:Dictionary=Model.Legends.EVENTS[id]
		var record:Dictionary=records.get(id,Model.Legends.fresh())
		var phase:String=Model.Legends.status(id,now)
		var card:=_entry_body(_panel_body,GOLD if phase=="active" or record.completed else Color("#899678"))
		var status:String="CONCLUÍDA" if record.completed else ("ATIVA" if phase=="active" else ("EM BREVE" if phase=="upcoming" else "ENCERRADA"))
		card.add_child(_wrap(status+" · "+spec.title,17,GOLD))
		card.add_child(_wrap(spec.period,13,QUIET))
		if phase=="upcoming":
			card.add_child(_wrap("Começa em "+Model.Legends.remaining(spec.start-now),14,QUIET))
		elif phase=="active":
			card.add_child(_wrap("Encerra em "+Model.Legends.remaining(spec.end-now),14,GOLD))
		card.add_child(_wrap(spec.intro,13))
		card.add_child(_wrap("Nível mínimo %d · %d PV · recompensa única: %s."%[spec.level,spec.hp,Content.ITEMS[spec.trophy].name],13,GOLD))
		if record.completed:
			card.add_child(_wrap("✓ Vitória registrada. Troféu exclusivo preservado.",14,GOLD))
			continue
		_practice_bar(card,record.clues.size(),spec.clues.size(),"Vestígios registrados")
		if phase=="active":
			for i in spec.clues.size():
				var loc:Dictionary=spec.clues[i]
				var found:bool=i in record.clues
				card.add_child(_wrap(("✓ " if found else "◇ ")+Content.MAPS[loc.map].name+" · "+loc.zone,13,GOLD))
				if found: card.add_child(_wrap(loc.text,13))
			if record.clues.size()==spec.clues.size():
				card.add_child(_wrap("Covil revelado · "+Content.MAPS[spec.arena.map].name+" · "+spec.arena.zone,14,GOLD))
			if player.level<spec.level: card.add_child(_wrap("Alcance o nível mínimo antes de investigar os vestígios.",13,QUIET))
		elif phase=="expired":
			card.add_child(_wrap("Esta edição terminou. Nenhum novo troféu pode ser obtido.",13,QUIET))

func _render_trials(player:Dictionary)->void:
	_panel_body.add_child(_wrap("DESAFIOS PERMANENTES",18,GOLD))
	_panel_body.add_child(_wrap("Toque no selo azul para enfrentar três adversários sucessivos. O tempo avança durante a exploração e o combate. Fique a até 12 passos do selo. Abandonar o círculo, cair ou recarregar reinicia a tentativa. A recompensa é entregue uma única vez, ao concluir as três ondas.",13,QUIET))
	var active:Dictionary=_state.get("trial",{})
	for id in Trials.TRIALS:
		var spec:Dictionary=Trials.TRIALS[id]
		var record:Dictionary=player.get("trials",{}).get(id,Trials.fresh())
		var status:String="CONCLUÍDA" if record.complete else ("EM COMBATE" if active.get("id")==id else ("DISPONÍVEL" if player.level>=spec.level else "BLOQUEADA"))
		var card:=_entry_body(_panel_body,GOLD if record.complete else Color("#63a7ae"))
		card.add_child(_wrap(status+" · "+spec.name,17,GOLD))
		card.add_child(_wrap(Content.MAPS[spec.map].name+" · "+spec.zone,14))
		card.add_child(_wrap("Nível %d+ · %s · %d tentativa(s)"%[spec.level,Trials.clock(spec.seconds),record.attempts],13,QUIET))
		card.add_child(_wrap(spec.intro,13))
		for i in spec.waves.size():
			var wave:Array=spec.waves[i]
			card.add_child(_wrap("%d. %s · %d PV"%[i+1,wave[3],wave[1]],13))
		card.add_child(_wrap("Troféu: "+Content.ITEMS[spec.trophy].name+" · %d moedas · %d XP"%[spec.gold,spec.xp],13,GOLD))
		if record.complete:card.add_child(_wrap("✓ Vitória registrada · "+Trials.clock(record.remaining)+" restantes.",14,GOLD))
		elif active.get("id")==id:card.add_child(_wrap("Onda %d/3 · %s restantes"%[int(active.wave)+1,Trials.clock(active.left)],14,GOLD))
		elif player.level<spec.level:card.add_child(_wrap("Alcance o nível indicado para tentar.",13,QUIET))

func _render_civilizations(player:Dictionary)->void:
	_panel_body.add_child(_wrap("TERRITÓRIOS DO VALE",18,GOLD))
	_panel_body.add_child(_wrap("Explore seis núcleos independentes. Seus líderes são desafios opcionais. Leia o marco para registrar a descoberta; a primeira vitória concede um troféu único. Os registros não determinam alianças ou governantes.",13,QUIET))
	var rules=Content.CIVILIZATIONS
	for id in rules.SITES:
		var spec:Dictionary=rules.SITES[id]
		var found:bool=rules.discovered(player,id)
		var won:bool=rules.defeated(player,id)
		var card:=_entry_body(_panel_body,Color(spec.color))
		card.add_child(_wrap(spec.name+" · "+spec.family,17,GOLD))
		card.add_child(_wrap(Content.MAPS[spec.map].name+" · "+spec.zone,14))
		card.add_child(_wrap("Nível regional "+str(Content.MAPS[spec.map].min_level)+"+ · líder: "+Biomes.RANKS[spec.rank].name,13,QUIET))
		card.add_child(_wrap(("✓ Território registrado" if found else "◇ Marco não registrado")+" · "+("✓ Líder vencido" if won else "Líder não vencido"),13,GOLD))
		for i in spec.roles.size():
			var role:Array=spec.roles[i]
			var hp:int=Biomes.spawn_hp(Content.MAPS[spec.map],{"type":role[0],"rank":spec.rank,"optional_encounter":true} if i==2 else {"type":role[0]},Content.ENEMY_TYPES[role[0]])
			card.add_child(_wrap(role[1]+" · %d PV · "%hp+Rules.element_name(Rules.attack_element(role[0])),13))
		card.add_child(_wrap("Troféu: "+Content.ITEMS[spec.trophy].name,13,GOLD))

func _render_lineage_evolution(player:Dictionary)->void:
	var race:String=Evolution.race_of(player)
	var degree:int=Evolution.rank(player)
	var uses:int=Evolution.practice(player)
	var selected:String=Evolution.selected(player)
	var home:String=Content.HOMELANDS.city_for(race)
	var home_name:String=Content.MAPS[home].name
	_panel_body.add_child(_label("✧ Despertar ancestral",20,GOLD,true))
	var status_card:=_entry_body(_panel_body,Color(Living.RACES[race].color))
	status_card.add_child(_wrap("Grau %d/3 · %s"%[degree,"Sem caminho" if selected.is_empty() else Evolution.active(player).name],16,GOLD))
	status_card.add_child(_wrap("Evolua com magias raciais em combate, sem pactos ou gasto de XP. Escolha um caminho em "+home_name+". Troque de caminho na cidade natal, fora de combate e sem recargas.",13,QUIET))
	status_card.add_child(_wrap("Segredo ancestral · %d/2 selos desvendados + grau III."%mini(2,Evolution.solved_mysteries(player)),13,GOLD))
	if Evolution.awakened(player):
		status_card.add_child(_wrap("Despertar completo: suprema custa 5 mana a menos; aura ancestral visível.",13,GOLD))
		var form:Dictionary=Evolution.form(player)
		status_card.add_child(_wrap("Forma: "+form.name+" · 18s / 30 mana. Elementos próprios recebem bônus; cada raça tem um aspecto físico e atributos específicos.",14,GOLD))
		var cd:float=float(_state.get("cooldowns",{}).get("formReady",0))
		var transform:=_button("Transformar (X)" if cd<=0 else "Recarga · %ds"%ceili(cd),_activate_form,39)
		transform.disabled=cd>0 or int(player.get("mana",0))<30
		status_card.add_child(transform)
	var next:int=mini(2,degree)
	_practice_bar(status_card,mini(uses,Evolution.PRACTICE[next]),Evolution.PRACTICE[next],"Conjurações confirmadas",degree>=3)
	status_card.add_child(_wrap("Grau I: Nv. 20 / 30 usos · Grau II: Nv. 30 / 80 usos · Grau III: Nv. 40 / 160 usos.",12,QUIET))
	if degree>=1:
		status_card.add_child(_wrap("Poderes do caminho: +%d%% de força/duração (controle e lacaios têm limites próprios)."%[degree*8]+(" Suprema aprimorada." if degree>=3 else ""),13,GOLD))
	var cds:Dictionary=_state.get("cooldowns",{})
	var can_change:bool=degree>=1 and _state.get("mapId")==home and not _state.get("classCooldowns",{}).values().any(func(cd):return float(cd)>0)
	for key in ["combat","attack","skill","advanced","guard","evade"]:
		if float(cds.get(key,0))>0:can_change=false
	for id in Evolution.options(race):
		var path:Dictionary=Evolution.options(race)[id]
		var active:bool=selected==id
		var card:=_entry_body(_panel_body,GOLD if active else Color("899678"))
		card.add_child(_wrap(("✓ " if active else "")+path.name,17,GOLD))
		card.add_child(_wrap("Aprimora: "+Evolution.boosted_names(race,path)+".",13,QUIET))
		card.add_child(_wrap("Suprema · Grau II: "+path.signature.name,15,GOLD))
		card.add_child(_wrap(path.signature.desc+" · %d mana · %.0fs de recarga."%[path.signature.cost,path.signature.delay],13,QUIET))
		var pick:=_button("✓ Caminho ativo" if active else ("Escolher caminho" if can_change else "Bloqueado · Grau I / Cidade natal"),_command.bind("select_lineage",id),35)
		pick.disabled=active or not can_change
		card.add_child(pick)


func _activate_form()->void:
	_command("activate_form")
	_close_panel()

func _build_rescue_screen()->void:
	_rescue_screen=ColorRect.new()
	_rescue_screen.color=Color("#111319")
	_rescue_screen.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(_rescue_screen)
	_rescue_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rescue_image=TextureRect.new()
	_rescue_image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_rescue_image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_rescue_image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_rescue_screen.add_child(_rescue_image)
	# Static dependency: Godot must import and export the approved raster.
	_rescue_image.texture=preload("res://assets/ui/rescue_vertical.jpg")
	_rescue_image.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	_rescue_has_art=_rescue_image.texture!=null
	if not _rescue_has_art:
		_rescue_image.texture=preload("res://assets/ui/title_vale_vertical.png")
		_rescue_image.modulate=Color(.45,.43,.40)
		var message:=_wrap("Resgatado\nVocê foi resgatado e levado aos curandeiros da cidade mais próxima.",21,GOLD)
		message.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		_rescue_screen.add_child(message)
		message.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		message.offset_left=-155;message.offset_right=155
		message.offset_top=-100;message.offset_bottom=100
	_rescue_status=_label("Recuperando...",18,PAPER,true)
	_rescue_status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_rescue_screen.add_child(_rescue_status)
	_rescue_progress=ProgressBar.new()
	_rescue_progress.show_percentage=false
	_rescue_progress.max_value=100
	_rescue_progress.add_theme_stylebox_override("background",_box(Color("#171b23"),GOLD,1,5,0))
	_rescue_progress.add_theme_stylebox_override("fill",_box(Color("#cfa65d"),Color("#f6db96"),1,5,0))
	_rescue_screen.add_child(_rescue_progress)
	_rescue_screen.hide()

func _layout_rescue_screen()->void:
	if not is_instance_valid(_rescue_screen):return
	var image_height:=minf(size.y,size.x*854.0/480.0)
	var image_width:=image_height*480.0/854.0
	var origin:=(size-Vector2(image_width,image_height))*.5
	_place(_rescue_image,origin,Vector2(image_width,image_height))
	var bar_width:=image_width*(.704 if _rescue_has_art else .72)
	var bar_top:=origin.y+image_height*(.861 if _rescue_has_art else .86)
	var bar_left:=origin.x+(image_width-bar_width)*.5
	var bar_height:=maxf(5.0,image_height*(.014 if _rescue_has_art else .028))
	var status_top:=origin.y+image_height*.886 if _rescue_has_art else bar_top-38.0
	_rescue_status.add_theme_font_size_override("font_size",clampi(roundi(image_width*.035),10,18))
	_place(_rescue_status,Vector2(origin.x,status_top),Vector2(image_width,maxf(16.0,image_height*.022)))
	_place(_rescue_progress,Vector2(bar_left,bar_top),Vector2(bar_width,bar_height))
