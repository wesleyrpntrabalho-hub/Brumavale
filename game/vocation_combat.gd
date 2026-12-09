extends RefCounted
## Deterministic combat planning. World mutations are owned by the model.
const V=preload("res://game/vocation_rules.gd")
const MAX_HITS=5
const MAX_CHAIN=3
static func point(actor:Dictionary)->Vector2i:
	return Vector2i(int(actor.get("x",0)),int(actor.get("y",0)))
static func _ordered(candidates:Array,center:Vector2i)->Array:
	var result:Array=candidates.duplicate()
	result.sort_custom(func(a,b):
		var da:int=V.distance(center,point(a))
		var db:int=V.distance(center,point(b))
		return str(a.id)<str(b.id) if da==db else da<db)
	return result

# Eligibility and visibility are supplied by the authoritative world model.
static func targets(spec:Dictionary,origin:Vector2i,aim:Vector2i,actors:Array,eligible:Callable,visible:Callable,primary_id:String="")->Array:
	var shape:String=str(spec.get("shape",""))
	var reach:int=int(spec.get("reach",0))
	var radius:int=int(spec.get("radius",0))
	if shape=="self":return []
	if shape!="self_circle" and (aim==origin or V.distance(origin,aim)>reach or not visible.call(origin,aim)):return []
	var candidates:Array=actors.filter(func(a):return bool(a.get("alive",false)) and not str(a.get("id","")).is_empty() and eligible.call(a))
	var result:Array=[]
	if shape=="chain":
		var first:Dictionary={}
		for actor in _ordered(candidates,aim):
			if point(actor)==aim and (primary_id.is_empty() or str(actor.id)==primary_id):
				first=actor
				break
		if first.is_empty():return []
		result.append(first)
		while result.size()<MAX_CHAIN:
			var previous:Vector2i=point(result[-1])
			var next:Dictionary={}
			for actor in _ordered(candidates,previous):
				if result.any(func(hit):return hit.id==actor.id):continue
				if V.distance(previous,point(actor))<=radius and visible.call(previous,point(actor)):
					next=actor
					break
			if next.is_empty():break
			result.append(next)
		return result
	var center:Vector2i=origin if shape=="self_circle" else aim
	for actor in _ordered(candidates,center):
		var cell:Vector2i=point(actor)
		if cell==origin:continue
		if shape=="target" and not primary_id.is_empty() and str(actor.id)!=primary_id:continue
		var covered:bool=V.covers(spec,origin,aim,cell) or (shape=="cone" and cell==aim)
		if not covered or not visible.call(origin,cell):continue
		if shape=="target_circle" and not visible.call(center,cell):continue
		if result.any(func(hit):return hit.id==actor.id):continue
		result.append(actor)
		if shape=="target" or result.size()>=MAX_HITS:break
	return result

static func damage_factor(spec:Dictionary,index:int,hp_fraction:float=1.0)->float:
	var base:float=float(spec.get("factor",0))
	var behavior:String=str(spec.get("behavior",""))
	var shape:String=str(spec.get("shape",""))
	if behavior=="execute" and hp_fraction<=.25:base*=1.18
	if shape=="chain":base*=pow(.70,index)
	elif index>0 and shape!="target":base*=.50
	return base

static func boss_factor(factor:float,control_factor:float)->float:
	# Elite / boss encounters keep meaningful burst resistance, never nerf ordinary mobs.
	return factor*lerpf(.78,1.0,clampf(control_factor,0.0,1.0))

static func modifiers(spec:Dictionary)->Dictionary:
	match str(spec.get("behavior","")):
		"slow":return {"slow":3.0}
		"root":return {"slow":4.0,"stun":.5}
		"stun":return {"stun":.8}
		"leech":return {"leech":.30}
		"guard":return {"guard":5.0}
		"evade":return {"evade":1.8}
		"heal":return {"heal":.20}
		"shock":return {"stun":.35}
		_:return {}

# Same supported-behavior contract for input and UI; unsupported moves remain locked.
const SUPPORTED=["damage","heavy","precise","burn","poison","slow","root","stun","shock","leech","chain","guard","evade","heal","execute","charged","pierce","rage","form","elixir","sacrifice","summon_skeleton","summon_wood","summon_golem","summon_clone","summon_machine","summon_infernal","possess","knockback","pull","wave","dash","root_dash","dash_push","bleed","mark","zone","gravity_zone","storm","spectral_volley","summon_army","projection","wall","teleport","trap"]
static func supports(spec:Dictionary)->bool:
	return str(spec.get("behavior","")) in SUPPORTED
