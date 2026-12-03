extends RefCounted
## Simulação do RPG em quadrículas. A interface cuida dos controles e dos arquivos de save.

const Content = preload("res://game/content.gd")
const DIRECTIONS = [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT]
const NO_TILE = Vector2i(-1, -1)
const SAVE_VERSION = 2
const GRID_STEP = 0.15
const QUEST_TITLE = "O selo da bruma"

var state: Dictionary = {}
var terrain_override: Callable
var _worlds: Dictionary = {}
var _terrain: Dictionary = {}
var _player: Dictionary = {}
var _quest: Dictionary = {}
var _action: Dictionary = {}
var _movement_wait: float
var _route_wait: float
var _ambient_time: float
var _next_loot_id: int


func start(avatar: Dictionary) -> void:
	var hero: Dictionary = _normalize_avatar(avatar)
	var spec: Dictionary = Content.CLASSES[hero.classId]
	var spawn: Dictionary = Content.MAPS.village.start
	var player: Dictionary = {
		"avatar": hero, "x": spawn.x, "y": spawn.y, "facing": "down",
		"hp": spec.hp, "maxHp": spec.hp, "mana": spec.mana, "maxMana": spec.mana,
		"level": 1, "xp": 0, "nextXp": _level_threshold(1), "gold": 14,
		"inventory": {spec.weapon: 1, "vest": 1, "health": 3, "mana": 1},
		"equipment": {"weapon": spec.weapon, "armor": "vest"},
		"points": 0, "mastery": {"sword": 0, "bow": 0, "staff": 0, "shield": 0}, "skills": {}, "selectedSkill": "basic",
	}
	var worlds: Dictionary = {}
	for id in Content.MAPS:
		worlds[id] = {"enemies": _map_spawns(Content.MAPS[id]), "loot": []}
	_load_state({
		"mapId": "village", "player": player, "worlds": worlds, "nextLootId": 1,
		"quest": {"title": QUEST_TITLE, "stage": "available", "kills": 0, "bossDefeated": false, "expeditions": {}},
		"log": [{"text": "Você chegou a Brumavale.", "kind": "info"}],
	})


func tick(seconds: float) -> void:
	if state.is_empty():
		return
	var dt: float = clampf(seconds, 0, 0.12)
	state.time += dt
	if not state.effects.is_empty():
		for visual in state.effects:
			visual.ttl -= dt
		state.effects = state.effects.filter(func(visual): return visual.ttl > 0)
	if state.notice != null:
		return
	_movement_wait = maxf(0, _movement_wait - dt)
	_route_wait = maxf(0, _route_wait - dt)
	state.cooldowns.attack = maxf(0, state.cooldowns.attack - dt)
	state.cooldowns.skill = maxf(0, state.cooldowns.skill - dt)
	_follow_action()
	if not state.path.is_empty() and _movement_wait <= 0:
		var next: Vector2i = state.path.pop_front()
		_movement_wait = GRID_STEP
		if not _take_step(next):
			state.path.clear()
			_route_wait = 0
		_follow_action()
	if state.notice != null:
		return
	_ambient_time += dt
	if _ambient_time >= 1:
		_ambient_time -= 1
		var danger: bool = not _nearest_enemy(5).is_empty()
		_player.mana = mini(_player.maxMana, _player.mana + (1 if danger else 3))
		if not danger:
			_player.hp = mini(_player.maxHp, _player.hp + 3)
	var active_map: String = state.mapId
	for enemy in state.enemies:
		_update_enemy(enemy, dt)
		if state.mapId != active_map or state.notice != null:
			break


func move(dx: int, dy: int) -> bool:
	var delta = Vector2i(dx, dy)
	if state.is_empty() or state.notice != null or not delta in DIRECTIONS:
		return false
	_clear_action()
	if _movement_wait > 0:
		return false
	_movement_wait = GRID_STEP
	return _take_step(_point(_player) + delta)


func go_to(point: Vector2i) -> bool:
	if state.is_empty() or state.notice != null or not _walkable(point):
		return false
	_clear_action()
	_action = {"kind": "walk", "point": point}
	_follow_action()
	return not _action.is_empty()


func talk(npc_id: String) -> bool:
	if state.is_empty() or state.notice != null or _find_id(_terrain.npcs, npc_id).is_empty():
		return false
	_clear_action()
	_action = {"kind": "talk", "id": npc_id}
	_follow_action()
	return true


func interact(point: Vector2i = NO_TILE) -> bool:
	if state.is_empty() or state.notice != null:
		return false
	var on_tile: bool = point != NO_TILE
	var candidate: Vector2i = point if on_tile else _point(_player)
	var reach: int = 0 if on_tile else 1
	for npc in _terrain.npcs:
		if _distance(candidate, _point(npc)) <= reach:
			return talk(npc.id)
	for enemy in state.enemies:
		if enemy.alive and _distance(candidate, _point(enemy)) <= reach:
			return _target_enemy(enemy)
	for loot in state.loot:
		if _distance(candidate, _point(loot)) <= reach:
			_clear_action()
			_action = {"kind": "loot", "id": loot.id}
			_follow_action()
			return true
	return on_tile and go_to(point)


func attack() -> bool:
	if state.is_empty() or state.notice != null:
		return false
	var enemy: Dictionary = _target_or_nearest()
	return not enemy.is_empty() and _target_enemy(enemy)


func skill() -> bool:
	if state.is_empty() or state.notice != null or state.cooldowns.skill > 0:
		return false
	var ability: Dictionary = _player.ability
	if _player.mana < ability.cost:
		_record("Mana insuficiente.")
		return false
	var enemy: Dictionary = _target_or_nearest()
	if enemy.is_empty() or not _within_range(_point(_player), _point(enemy), ability.reach):
		_record("Aproxime-se de um alvo para usar a habilidade.")
		return false
	_face(_player, _point(enemy))
	_player.mana -= ability.cost
	state.cooldowns.skill = ability.delay
	state.cooldowns.attack = maxf(state.cooldowns.attack, 0.25)
	var rank: int = ability.rank
	var damage: int = _player.attack * 2 + 4 + rank * 6
	match ability.branch:
		"sword", "shield":
			enemy.stun = 2.0 + rank * 0.12
		"bow":
			enemy.slow = 3.0
		"staff":
			pass
	if ability.branch == "staff" or (ability.branch == "bow" and rank > 0):
		for other in state.enemies:
			if other.id != enemy.id and other.alive and _within_range(_point(enemy), _point(other), 2):
				_damage_enemy(other, _player.attack + 4 + rank * 4, "skill")
	_strike_effect(enemy, "ability")
	_damage_enemy(enemy, damage, "skill")
	if enemy.alive:
		_target_enemy(enemy)
	return true


func train(branch: String) -> bool:
	if state.is_empty() or not Content.BRANCHES.has(branch) or _player.points < 1:
		return false
	_player.points -= 1
	_player.mastery[branch] += 1
	_update_stats()
	_record("Maestria em %s: %d." % [Content.BRANCHES[branch].name, _player.mastery[branch]], "reward")
	return true


func upgrade_skill(branch: String) -> bool:
	if state.is_empty() or not Content.BRANCHES.has(branch) or _player.level < 10 or _player.mastery[branch] < 5:
		return false
	var rank: int = int(_player.skills.get(branch, 0))
	var cost: int = 2 + rank
	if _player.points < cost or rank >= 10:
		return false
	_player.points -= cost
	_player.skills[branch] = rank + 1
	if _skill_compatible(branch):
		_player.selectedSkill = branch
	_update_stats()
	_record("%s · graduação %d." % [Content.BRANCHES[branch].skill, rank + 1], "reward")
	return true


func select_skill(branch: String) -> bool:
	if state.is_empty() or (branch != "basic" and (int(_player.skills.get(branch, 0)) == 0 or not _skill_compatible(branch))):
		return false
	_player.selectedSkill = branch
	_update_stats()
	return true


func _weapon_branch() -> String:
	return Content.ITEMS[_player.equipment.weapon].get("branch", "sword")


func _skill_compatible(branch: String) -> bool:
	return branch == _weapon_branch() or (branch == "shield" and _weapon_branch() == "sword" and _player.equipment.has("shield"))


func _can_equip(item: Dictionary) -> bool:
	return _player.level >= item.get("level", 1) and int(_player.mastery.get(item.get("branch", ""), 0)) >= item.get("mastery", 0)


func use_item(id: String) -> bool:
	if state.is_empty() or not _player.inventory.has(id):
		return false
	var item: Dictionary = Content.ITEMS[id]
	if item.kind == "equipment":
		if not _can_equip(item):
			_record("É preciso atingir o nível e a maestria exigidos.")
			return false
		if _player.equipment.get(item.slot) == id:
			return false
		_player.equipment[item.slot] = id
		_update_stats()
		_record("%s equipado." % item.name, "loot")
		return true
	if item.kind != "consumable":
		return false
	var heals: bool = item.has("heal")
	var attribute: String = "hp" if heals else "mana"
	var limit: int = _player.maxHp if heals else _player.maxMana
	if _player[attribute] == limit:
		_record("Sua vida já está cheia." if heals else "Sua mana já está cheia.")
		return false
	_remove_item(id)
	var recovered: int = mini(limit - _player[attribute], item.heal if heals else item.mana)
	_player[attribute] += recovered
	_effect("heal", _player, "+%d" % recovered)
	_record("%s usada." % item.name, "loot")
	return true


func buy(id: String) -> bool:
	if state.is_empty() or state.notice == null or state.notice.kind != "shop" or not id in Content.SHOP_ITEMS:
		return false
	var item: Dictionary = Content.ITEMS[id]
	if _player.gold < item.buy:
		_record("Você precisa de mais moedas.")
		return false
	_player.gold -= item.buy
	_add_item(id, 1)
	_record("Você comprou %s." % item.name.to_lower(), "loot")
	return true


func sell(id: String) -> bool:
	if state.is_empty() or state.notice == null or state.notice.kind != "shop" or not _player.inventory.has(id):
		return false
	var item: Dictionary = Content.ITEMS[id]
	if not item.has("sell") or (id in _player.equipment.values() and _player.inventory[id] <= 1):
		return false
	_remove_item(id)
	_player.gold += item.sell
	_record("Você vendeu %s por %d moedas." % [item.name.to_lower(), item.sell], "loot")
	return true


func dismiss_notice() -> void:
	if not state.is_empty():
		state.notice = null


func save() -> Dictionary:
	if state.is_empty():
		return {}
	return {
		"version": SAVE_VERSION, "mapId": state.mapId, "player": _player, "quest": _quest,
		"worlds": _worlds, "log": state.log, "nextLootId": _next_loot_id,
	}.duplicate(true)


func restore(value: Variant) -> bool:
	var saved = value
	if value is String:
		var json = JSON.new()
		if json.parse(value) != OK:
			return false
		saved = json.data
	if not saved is Dictionary or (saved.get("version") != 1 and saved.get("version") != SAVE_VERSION):
		return false
	saved = saved.duplicate(true)
	# Preserve original characters and award unspent points for all prior levels.
	if saved.get("version") == 1 and saved.get("player") is Dictionary and saved.get("worlds") is Dictionary and saved.get("quest") is Dictionary:
		var old_player: Dictionary = saved.player
		old_player.points = maxi(0, (int(old_player.get("level", 1)) - 1) * 3)
		old_player.mastery = {"sword": 0, "bow": 0, "staff": 0, "shield": 0}
		old_player.skills = {}
		old_player.selectedSkill = "basic"
		saved.quest.expeditions = {}
		for id in Content.MAPS:
			if not saved.worlds.has(id):
				saved.worlds[id] = {"enemies": _map_spawns(Content.MAPS[id]), "loot": []}
		saved.version = SAVE_VERSION
	var map_id = saved.get("mapId")
	if not Content.MAPS.has(map_id) or not _valid_player(Content.MAPS[map_id], saved.get("player")):
		return false
	var quest = saved.get("quest")
	if not quest is Dictionary or not quest.get("stage") in ["available", "hunt", "warden", "complete"]:
		return false
	if not _nonnegative_integer(quest.get("kills")) or quest.kills > 3 or not quest.get("bossDefeated") is bool:
		return false
	if not quest.get("expeditions") is Dictionary:
		return false
	for id in quest.expeditions:
		var progress = quest.expeditions[id]
		if not Content.QUESTS.has(id) or not progress is Dictionary or not progress.get("stage") in ["hunt", "complete"] or not _nonnegative_integer(progress.get("kills")) or progress.kills > Content.QUESTS[id].count:
			return false
	var log = saved.get("log")
	if not log is Array or log.size() > 10 or not _nonnegative_integer(saved.get("nextLootId")) or saved.nextLootId < 1:
		return false
	for entry in log:
		if not entry is Dictionary or not entry.get("text") is String or not entry.get("kind") is String:
			return false
	if not saved.get("worlds") is Dictionary:
		return false
	for id in Content.MAPS:
		if not _valid_world(Content.MAPS[id], saved.worlds.get(id)):
			return false
	saved = saved.duplicate(true)
	saved.player.avatar = _normalize_avatar(saved.player.avatar)
	saved.player.facing = _valid_facing(saved.player.get("facing"))
	saved.quest.title = QUEST_TITLE
	_load_state(saved)
	return true


func _load_state(saved: Dictionary) -> void:
	_worlds = saved.worlds
	_terrain = Content.MAPS[saved.mapId]
	_player = saved.player
	_quest = saved.quest
	_next_loot_id = saved.nextLootId
	state = {
		"mapId": saved.mapId, "player": _player, "quest": _quest,
		"time": 0.0, "effects": [], "notice": null, "path": [], "targetId": null,
		"log": saved.log, "cooldowns": {"attack": 0.0, "skill": 0.0},
		"enemies": _worlds[saved.mapId].enemies, "loot": _worlds[saved.mapId].loot,
	}
	_movement_wait = 0
	_ambient_time = 0
	_clear_action()
	_update_stats()
	_update_quest()


func _normalize_avatar(avatar: Dictionary) -> Dictionary:
	var class_id = avatar.get("classId")
	var hero_name: String = str(avatar.get("name", "")).strip_edges().left(20)
	return {
		"name": "Andarilho" if hero_name.is_empty() else hero_name,
		"classId": class_id if Content.CLASSES.has(class_id) else "guardian",
		"skin": _color(avatar.get("skin"), "#c78662"),
		"hair": _color(avatar.get("hair"), "#3b2630"),
		"tunic": _color(avatar.get("tunic"), "#527d73"),
	}


func _color(value: Variant, fallback: String) -> String:
	if value is Color:
		return "#" + value.to_html(false)
	if value is String and value.begins_with("#") and value.length() == 7 and Color.html_is_valid(value):
		return value
	return fallback


func _map_spawns(map: Dictionary) -> Array:
	var enemies: Array = []
	for spawn in map.enemies:
		var spec: Dictionary = Content.ENEMY_TYPES[spawn.type]
		enemies.append({
			"id": spawn.id, "type": spawn.type, "x": spawn.x, "y": spawn.y, "homeX": spawn.x, "homeY": spawn.y,
			"hp": spec.hp, "maxHp": spec.hp, "alive": true, "facing": "down",
			"moveWait": 0.25 + (enemies.size() % 3) * 0.13, "attackWait": 0.8, "stun": 0.0, "slow": 0.0, "respawn": 0.0,
		})
	return enemies


func _walkable(point: Vector2i) -> bool:
	return _walkable_on(_terrain, point)


func _walkable_on(map: Dictionary, point: Vector2i) -> bool:
	if point.x < 0 or point.y < 0 or point.x >= map.width or point.y >= map.height:
		return false
	if terrain_override.is_valid():
		return terrain_override.call(map.id, point.x, point.y)
	return not Content.BLOCKED_TILES.contains(map.tiles[point.y][point.x])


func _occupied(point: Vector2i, ignored_id: String = "") -> bool:
	for npc in _terrain.npcs:
		if _point(npc) == point:
			return true
	for enemy in state.enemies:
		if enemy.alive and enemy.id != ignored_id and _point(enemy) == point:
			return true
	return false


func _point(entity: Dictionary) -> Vector2i:
	return Vector2i(int(entity.x), int(entity.y))


func _distance(first: Vector2i, second: Vector2i) -> int:
	var difference: Vector2i = (first - second).abs()
	return difference.x + difference.y


func _find_id(entries: Array, id: Variant) -> Dictionary:
	for entry in entries:
		if entry.id == id:
			return entry
	return {}


func _record(message: String, kind: String = "info") -> void:
	state.log.push_front({"text": message, "kind": kind})
	if state.log.size() > 10:
		state.log.pop_back()


func _effect(kind: String, position: Dictionary, value: Variant = "") -> void:
	state.effects.append({"kind": kind, "x": position.x, "y": position.y, "text": str(value), "ttl": 0.84})


func _strike_effect(enemy: Dictionary, kind: String) -> void:
	state.effects.append({
		"kind": kind, "x": enemy.x, "y": enemy.y, "text": "", "ttl": 0.25,
		"originX": _player.x, "originY": _player.y, "classId": _player.combatClass,
	})


func _update_stats() -> void:
	var spec: Dictionary = Content.CLASSES[_player.avatar.classId]
	var branch: String = _weapon_branch()
	var mastery: int = int(_player.mastery[branch])
	var combat_class: String = {"sword": "guardian", "bow": "scout", "staff": "mystic"}[branch]
	var combat: Dictionary = Content.CLASSES[combat_class]
	_player.attack = combat.damage + (int(_player.level) - 1) * 2 + Content.ITEMS[_player.equipment.weapon].attack + mastery * 2
	_player.defense = spec.armor + floori((int(_player.level) - 1) * 0.5) + Content.ITEMS[_player.equipment.armor].defense
	if branch == "sword" and _player.equipment.has("shield"):
		_player.defense += Content.ITEMS[_player.equipment.shield].defense + int(_player.mastery.shield)
	_player.range = combat.range
	_player.attackDelay = combat.attackDelay
	_player.combatClass = combat_class
	var selected: String = _player.selectedSkill
	if selected != "basic" and (not _skill_compatible(selected) or int(_player.skills.get(selected, 0)) < 1):
		selected = "basic"
		_player.selectedSkill = selected
	if selected == "basic":
		_player.ability = {"name":combat.skillName,"short":{"sword":"Escudo","bow":"Tiro","staff":"Pulso"}[branch],"description":combat.skillDescription,"branch":branch,"cost":combat.skillCost,"delay":combat.skillDelay,"reach":1 if combat.range == 1 else 5,"rank":0}
	else:
		var ability: Dictionary = Content.BRANCHES[selected]
		_player.ability = {"name":ability.skill,"short":ability.short,"description":ability.description,"branch":selected,"cost":ability.cost,"delay":ability.delay,"reach":ability.reach,"rank":int(_player.skills[selected])}


func _update_quest() -> void:
	match _quest.stage:
		"available":
			_quest.objective = "Fale com a anciã em Brumavale."
		"hunt":
			if _quest.kills >= 3:
				_quest.objective = "Volte à anciã para receber sua recompensa."
			elif state.mapId == "village":
				_quest.objective = "Derrote 3 criaturas na mina a nordeste (%d/3)." % _quest.kills
			else:
				_quest.objective = "Derrote criaturas da bruma (%d/3)." % _quest.kills
		"warden":
			if _player.inventory.has("relic"):
				_quest.objective = "Leve o selo à anciã em Brumavale."
			elif _quest.bossDefeated:
				_quest.objective = "Recolha o selo no espólio do guardião."
			else:
				_quest.objective = "Encontre o Guardião da Bruma na Mina do Breu."
		"complete":
			_quest.objective = "O selo está a salvo. Explore o Bosque da Névoa ao sul da vila."
	if Content.QUESTS.has(state.mapId):
		var task: Dictionary = Content.QUESTS[state.mapId]
		var progress: Dictionary = _quest.expeditions.get(state.mapId, {})
		if progress.is_empty():
			_quest.objective = "Encontre %s e aceite a missão." % Content.MAPS[state.mapId].npcs[0].name
		elif progress.stage == "complete":
			_quest.objective = "Missão concluída: %s." % task.title
		else:
			_quest.objective = "%s · %d/%d derrotados · Troféu %s" % [task.title, progress.kills, task.count, "obtido" if _player.inventory.has(task.token) else "pendente"]


func _add_item(id: String, amount: int) -> void:
	_player.inventory[id] = int(_player.inventory.get(id, 0)) + amount


func _remove_item(id: String) -> void:
	_player.inventory[id] -= 1
	if _player.inventory[id] <= 0:
		_player.inventory.erase(id)


func _level_threshold(level: int) -> int:
	return 44 + (level - 1) * 22


func _award_xp(amount: int) -> void:
	_player.xp += amount
	while _player.xp >= _player.nextXp:
		_player.xp -= _player.nextXp
		_player.level += 1
		_player.points += 3
		_player.nextXp = _level_threshold(_player.level)
		_player.maxHp += 13
		_player.maxMana += 7
		_player.hp = _player.maxHp
		_player.mana = _player.maxMana
		_update_stats()
		_effect("level", _player, "Nível %d" % _player.level)
		_record("Você alcançou o nível %d. +3 pontos de habilidade." % _player.level, "reward")


func _clear_action() -> void:
	_action = {}
	state.targetId = null
	state.path = []
	_route_wait = 0


func _destination(id: String, spawn: Dictionary) -> void:
	state.mapId = id
	_terrain = Content.MAPS[id]
	state.enemies = _worlds[id].enemies
	state.loot = _worlds[id].loot
	_player.x = spawn.x
	_player.y = spawn.y
	state.effects = []
	_clear_action()
	_update_quest()
	_record("Você chegou a %s." % _terrain.name)


func _open_notice(kind: String, title: String, message: String) -> void:
	state.notice = {"kind": kind, "title": title, "text": message}


func _open_npc(npc: Dictionary) -> void:
	if npc.id == "merchant":
		_open_notice("shop", npc.name, "Escolha o que comprar ou vender com suas moedas.")
		return
	if npc.id != "elder":
		if Content.QUESTS.has(state.mapId) and Content.QUESTS[state.mapId].npc == npc.id:
			_open_expedition(npc)
			return
		_open_notice("dialog", npc.name, npc.get("dialogue", "Tome cuidado com as criaturas, viajante."))
		return
	var dialogue: String
	match _quest.stage:
		"available":
			_quest.stage = "hunt"
			dialogue = "A névoa trouxe criaturas à Mina do Breu. Atravesse a ponte a leste e siga para o norte. Derrote três delas e volte para conversar comigo."
			_record("Missão aceita · %s" % QUEST_TITLE, "quest")
		"hunt":
			if _quest.kills >= 3:
				_quest.stage = "warden"
				_player.gold += 24
				_add_item("health", 2)
				_award_xp(30)
				dialogue = "A trilha está mais segura. A Mina do Breu guarda o selo da vila. Enfrente o Guardião da Bruma e traga o selo de volta."
				_record("Recompensa da missão · 24 moedas, 2 poções e 30 XP.", "reward")
			else:
				dialogue = "Você derrotou %d de 3 criaturas. Procure na mina, a nordeste da vila." % _quest.kills
		"warden":
			if _player.inventory.has("relic"):
				_quest.stage = "complete"
				_remove_item("relic")
				_player.gold += 75
				_award_xp(80)
				dialogue = "O selo voltou para casa. As trilhas de Brumavale estão livres da bruma, graças a você."
				_record("Missão concluída · 75 moedas e 80 XP.", "reward")
			else:
				dialogue = "Siga pela trilha até a Mina do Breu. O selo está com o Guardião da Bruma."
		"complete":
			dialogue = "Brumavale se lembra de quem trouxe o selo de volta."
	_update_quest()
	_open_notice("quest", npc.name, dialogue)


func _open_expedition(npc: Dictionary) -> void:
	var task: Dictionary = Content.QUESTS[state.mapId]
	var progress: Dictionary = _quest.expeditions.get(state.mapId, {})
	var dialogue: String
	if progress.is_empty():
		if _player.level < task.level:
			dialogue = "Volte ao atingir o nível %d. Explore com cautela." % task.level
		else:
			_quest.expeditions[state.mapId] = {"stage":"hunt","kills":0}
			dialogue = task.description
			_record("Missão aceita · " + task.title, "quest")
	elif progress.stage == "complete":
		dialogue = "Sua bravura será lembrada nesta região."
	elif progress.kills >= task.count and _player.inventory.has(task.token):
		progress.stage = "complete"
		_remove_item(task.token)
		_player.gold += task.gold
		_award_xp(task.xp)
		dialogue = "Você cumpriu a missão! Recompensa: %d XP e %d moedas." % [task.xp, task.gold]
		_record("Missão concluída · " + task.title, "reward")
	else:
		dialogue = "%s (%d/%d). %s" % [task.description, progress.kills, task.count, "Troféu obtido." if _player.inventory.has(task.token) else "Derrote o chefe e recolha o troféu."]
	_update_quest()
	_open_notice("quest", npc.name, dialogue)


func _pickup(loot: Dictionary) -> void:
	if not loot in state.loot:
		return
	state.loot.erase(loot)
	_player.gold += loot.gold
	var names: PackedStringArray = []
	if loot.gold:
		names.append("%d moedas" % loot.gold)
	for id in loot.items:
		var amount: int = loot.items[id]
		var item_name: String = Content.ITEMS[id].name.to_lower()
		_add_item(id, amount)
		names.append("%d× %s" % [amount, item_name] if amount > 1 else item_name)
	_effect("loot", loot, "+%d moedas" % loot.gold)
	_record("Você recolheu %s." % ", ".join(names), "loot")
	_update_quest()


func _take_step(point: Vector2i) -> bool:
	if not _walkable(point) or _occupied(point):
		return false
	_face(_player, point)
	_player.x = point.x
	_player.y = point.y
	for exit in _terrain.exits:
		if _point(exit) == point:
			_destination(exit.to, exit.spawn)
			return true
	for loot in state.loot.duplicate():
		if _point(loot) == point:
			_pickup(loot)
	return true


func _find_path(goal: Callable) -> Variant:
	var first: Vector2i = _point(_player)
	var previous: Dictionary = {first: first}
	var queue: Array[Vector2i] = [first]
	var exits: Dictionary = {}
	var obstacles: Dictionary = {}
	for exit in _terrain.exits:
		exits[_point(exit)] = true
	for npc in _terrain.npcs:
		obstacles[_point(npc)] = true
	for enemy in state.enemies:
		if enemy.alive:
			obstacles[_point(enemy)] = true
	var head: int = 0
	while head < queue.size():
		var point: Vector2i = queue[head]
		head += 1
		if goal.call(point):
			var path: Array[Vector2i] = []
			while point != first:
				path.append(point)
				point = previous[point]
			path.reverse()
			return path
		if point != first and exits.has(point):
			continue
		for delta in DIRECTIONS:
			var next: Vector2i = point + delta
			if _walkable(next) and not previous.has(next) and not obstacles.has(next):
				previous[next] = point
				queue.append(next)
	return null


func _line_of_sight(first: Vector2i, second: Vector2i) -> bool:
	var point: Vector2i = first
	var dx: int = absi(second.x - point.x)
	var dy: int = -absi(second.y - point.y)
	var sx: int = 1 if point.x < second.x else -1
	var sy: int = 1 if point.y < second.y else -1
	var error: int = dx + dy
	while point != second:
		var twice: int = 2 * error
		if twice >= dy:
			error += dy
			point.x += sx
		if twice <= dx:
			error += dx
			point.y += sy
		if not _walkable(point):
			return false
	return true


func _within_range(first: Vector2i, second: Vector2i, reach: int) -> bool:
	return _distance(first, second) <= reach and _line_of_sight(first, second)


func _face(actor: Dictionary, to: Vector2i) -> void:
	var delta: Vector2i = to - _point(actor)
	if absi(delta.x) > absi(delta.y):
		actor.facing = "right" if delta.x > 0 else "left"
	elif delta.y != 0:
		actor.facing = "down" if delta.y > 0 else "up"


func _defeat_enemy(enemy: Dictionary) -> void:
	var spec: Dictionary = Content.ENEMY_TYPES[enemy.type]
	enemy.alive = false
	enemy.respawn = spec.respawn
	var items: Dictionary = {spec.drop: 1}
	if enemy.type == "sentinel" or randf() < 0.18:
		items.health = 1
	if enemy.type == "warden":
		items.shard = 2
	var tier: int = {"cave": 1, "forest": 1, "ruins": 2, "crypt": 3}.get(state.mapId, 1)
	var boss: bool = enemy.type in ["warden", "treant", "colossus", "eclipse_lord"]
	if boss or randf() < 0.17:
		if boss and state.mapId == "crypt" and randf() < 0.25:
			tier = 4
		var branch: String = ["sword", "bow", "staff", "shield"].pick_random()
		items["%s_%d" % [branch, tier]] = 1
	state.loot.append({"id": "loot-%d" % _next_loot_id, "x": enemy.x, "y": enemy.y, "items": items, "gold": spec.gold})
	_next_loot_id += 1
	_record("%s derrotado · +%d XP." % [spec.name, spec.xp], "combat")
	_award_xp(spec.xp)
	if state.mapId == "cave" and _quest.stage == "hunt" and _quest.kills < 3:
		_quest.kills += 1
		if _quest.kills == 3:
			_record("Caçada concluída. Fale com a anciã.", "quest")
	if Content.QUESTS.has(state.mapId) and _quest.expeditions.has(state.mapId):
		var task: Dictionary = Content.QUESTS[state.mapId]
		var progress: Dictionary = _quest.expeditions[state.mapId]
		if progress.stage == "hunt" and enemy.type == task.kill_type:
			progress.kills = mini(task.count, int(progress.kills) + 1)
			if progress.kills == task.count:
				_record("Caçada concluída. Reúna o troféu e volte ao guia.", "quest")
	if enemy.type == "warden":
		_quest.bossDefeated = true
		_record("Recolha o selo no espólio do guardião e volte à vila.", "quest")
	_update_quest()
	if state.targetId == enemy.id:
		_clear_action()


func _damage_enemy(enemy: Dictionary, amount: int, kind: String) -> void:
	enemy.hp = maxi(0, enemy.hp - amount)
	_effect(kind, enemy, amount)
	enemy.attackWait = minf(enemy.attackWait, 0.8)
	if enemy.hp == 0:
		_defeat_enemy(enemy)


func _basic_attack(enemy: Dictionary) -> void:
	if state.cooldowns.attack > 0:
		return
	_face(_player, _point(enemy))
	state.cooldowns.attack = _player.attackDelay
	_strike_effect(enemy, "strike")
	_damage_enemy(enemy, _player.attack + randi_range(0, 3), "damage")


func _nearest_enemy(radius: int = 8) -> Dictionary:
	var best: Dictionary = {}
	var smallest: int = radius + 1
	var origin: Vector2i = _point(_player)
	for enemy in state.enemies:
		var distance: int = _distance(origin, _point(enemy))
		if enemy.alive and distance < smallest:
			best = enemy
			smallest = distance
	return best


func _target_or_nearest() -> Dictionary:
	var target: Dictionary = _find_id(state.enemies, state.targetId)
	return target if not target.is_empty() and target.alive else _nearest_enemy()


func _target_enemy(enemy: Dictionary) -> bool:
	if not enemy.alive:
		return false
	state.targetId = enemy.id
	_action = {"kind": "attack", "id": enemy.id}
	state.path = []
	_route_wait = 0
	_follow_action()
	return true


func _follow_action() -> void:
	if _action.is_empty() or state.notice != null:
		return
	var kind: String = _action.kind
	var origin: Vector2i = _point(_player)
	var goal: Callable
	match kind:
		"attack":
			var enemy: Dictionary = _find_id(state.enemies, _action.id)
			if enemy.is_empty() or not enemy.alive:
				_clear_action()
				return
			var point: Vector2i = _point(enemy)
			if _within_range(origin, point, _player.range):
				state.path = []
				_basic_attack(enemy)
				return
			goal = func(next: Vector2i): return _within_range(next, point, _player.range)
		"talk", "loot":
			var entity: Dictionary = _find_id(_terrain.npcs if kind == "talk" else state.loot, _action.id)
			if entity.is_empty():
				_clear_action()
				return
			var point: Vector2i = _point(entity)
			if _distance(origin, point) <= 1:
				_clear_action()
				_face(_player, point)
				if kind == "talk":
					_open_npc(entity)
				else:
					_pickup(entity)
				return
			goal = func(next: Vector2i): return _distance(next, point) <= 1
		_:
			var point: Vector2i = _action.point
			if origin == point:
				_clear_action()
				return
			goal = func(next: Vector2i): return next == point
	if _route_wait > 0:
		return
	_route_wait = 0.26 if kind == "attack" else 0.45
	var path = _find_path(goal)
	if path == null and kind != "attack":
		_record("Não há caminho até ali.")
		_clear_action()
		return
	state.path = [] if path == null else path


func _lose_fight() -> void:
	var loss: int = mini(_player.gold, ceili(_player.gold * 0.1))
	_player.gold -= loss
	_player.hp = _player.maxHp
	_player.mana = _player.maxMana
	_player.facing = "down"
	state.cooldowns.attack = 0.0
	state.cooldowns.skill = 0.0
	_destination("village", Content.MAPS.village.start)
	_record("Você desmaiou e perdeu %d moedas." % loss if loss > 0 else "Você desmaiou e voltou à vila.")
	var message = "Você recuperou vida e mana. Perdeu %d moedas na fuga." % loss if loss > 0 else "Você recuperou vida e mana ao voltar à vila."
	_open_notice("dialog", "De volta à vila", message)


func _update_enemy(enemy: Dictionary, dt: float) -> void:
	var spec: Dictionary = Content.ENEMY_TYPES[enemy.type]
	var home: Vector2i = Vector2i(int(enemy.homeX), int(enemy.homeY))
	var origin: Vector2i = _point(enemy)
	var player_pos: Vector2i = _point(_player)
	if not enemy.alive:
		if spec.respawn <= 0:
			return
		enemy.respawn -= dt
		if enemy.respawn <= 0 and _distance(player_pos, home) > 2 and not _occupied(home, enemy.id):
			enemy.x = home.x
			enemy.y = home.y
			enemy.hp = enemy.maxHp
			enemy.alive = true
			enemy.stun = 0.0
			enemy.slow = 0.0
		return
	enemy.stun = maxf(0, enemy.stun - dt)
	enemy.slow = maxf(0, enemy.slow - dt)
	enemy.moveWait -= dt
	enemy.attackWait -= dt
	if enemy.stun > 0:
		return
	var distance: int = _distance(player_pos, origin)
	if distance == 1:
		if enemy.attackWait <= 0:
			enemy.attackWait = 1.12
			_face(enemy, player_pos)
			var damage: int = maxi(2, spec.damage + randi_range(0, 2) - _player.defense)
			_player.hp = maxi(0, _player.hp - damage)
			_effect("hurt", _player, -damage)
			if _player.hp == 0:
				_lose_fight()
		return
	if enemy.moveWait > 0:
		return
	enemy.moveWait = spec.speed * (1.8 if enemy.slow > 0 else 1.0)
	var home_distance: int = _distance(origin, home)
	var chase: bool = distance <= spec.radius and home_distance < spec.radius + 3 and _line_of_sight(origin, player_pos)
	if not chase and home_distance < 2:
		return
	var goal: Vector2i = player_pos if chase else home
	var best: Vector2i = origin
	var minimum: int = _distance(origin, goal)
	for delta in DIRECTIONS:
		var next: Vector2i = origin + delta
		var next_distance: int = _distance(next, goal)
		if next_distance >= minimum or next == player_pos or not _walkable(next) or _occupied(next, enemy.id):
			continue
		if _terrain.exits.any(func(exit): return _point(exit) == next):
			continue
		best = next
		minimum = next_distance
	if best != origin:
		_face(enemy, best)
		enemy.x = best.x
		enemy.y = best.y


func _nonnegative_integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= 1000000000 and value == floor(value)


func _valid_position(map: Dictionary, value: Variant) -> bool:
	return value is Dictionary and _nonnegative_integer(value.get("x")) and _nonnegative_integer(value.get("y")) and _walkable_on(map, _point(value))


func _valid_inventory(inventory: Variant) -> bool:
	if not inventory is Dictionary:
		return false
	for id in inventory:
		if not Content.ITEMS.has(id) or not _nonnegative_integer(inventory[id]) or inventory[id] <= 0:
			return false
	return true


func _valid_facing(facing: Variant) -> String:
	return str(facing) if facing in ["up", "down", "left", "right"] else "down"


func _valid_player(map: Dictionary, player: Variant) -> bool:
	if not _valid_position(map, player) or not player.get("avatar") is Dictionary or not _valid_inventory(player.get("inventory")):
		return false
	for key in ["hp", "maxHp", "mana", "maxMana", "level", "xp", "nextXp", "gold"]:
		if not _nonnegative_integer(player.get(key)):
			return false
	if player.hp < 1 or player.hp > player.maxHp or player.mana > player.maxMana or player.level < 1 or player.xp >= player.nextXp or player.nextXp != _level_threshold(player.level):
		return false
	if not player.get("equipment") is Dictionary:
		return false
	for slot in ["weapon", "armor"]:
		var id = player.equipment.get(slot)
		if not player.inventory.has(id) or Content.ITEMS[id].get("slot") != slot:
			return false
	if player.equipment.has("shield"):
		var shield = player.equipment.shield
		if not player.inventory.has(shield) or Content.ITEMS[shield].get("slot") != "shield":
			return false
	if not _nonnegative_integer(player.get("points")) or not player.get("mastery") is Dictionary or not player.get("skills") is Dictionary:
		return false
	for branch in Content.BRANCHES:
		if not _nonnegative_integer(player.mastery.get(branch)) or not _nonnegative_integer(player.skills.get(branch, 0)) or player.skills.get(branch, 0) > 10:
			return false
	return player.get("selectedSkill") == "basic" or Content.BRANCHES.has(player.get("selectedSkill"))


func _valid_world(map: Dictionary, world: Variant) -> bool:
	if not world is Dictionary or not world.get("enemies") is Array or not world.get("loot") is Array:
		return false
	var spawns: Array = _map_spawns(map)
	if world.enemies.size() != spawns.size():
		return false
	for i in spawns.size():
		var spawn: Dictionary = spawns[i]
		var enemy = world.enemies[i]
		if not _valid_position(map, enemy) or not _nonnegative_integer(enemy.get("hp")) or enemy.hp > spawn.maxHp or enemy.get("alive") != (enemy.hp > 0):
			return false
		for key in ["id", "type", "homeX", "homeY", "maxHp"]:
			if enemy.get(key) != spawn[key]:
				return false
		for key in ["moveWait", "attackWait", "stun", "slow", "respawn"]:
			var value = enemy.get(key)
			if not (value is int or value is float) or not is_finite(float(value)):
				return false
	for loot in world.loot:
		if not _valid_position(map, loot) or not loot.get("id") is String or not _nonnegative_integer(loot.get("gold")) or not _valid_inventory(loot.get("items")):
			return false
	return true
