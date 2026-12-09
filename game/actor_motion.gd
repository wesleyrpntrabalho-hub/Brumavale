extends RefCounted
## Presentation-only animation. All travel, HP, warnings and attack timing
## belong to the model; these samples never modify actors or the grid.
const Creature=preload("res://game/creature_identity.gd")
const TRAVEL_TIME:=0.14
const HIT_TIME:=0.20
const MAX_OFFSET:=4.0

static func travel(move:Dictionary,now:float)->Vector2:
	var progress:=travel_progress(move,now)
	# Mostly linear travel with eased starts/stops; a chain starts at its
	# currently displayed position rather than snapping to the last tile.
	var t:=lerpf(progress,progress*progress*(3.0-2.0*progress),0.35)
	return Vector2(move.from).lerp(Vector2(move.tile),t)

static func travel_progress(move:Dictionary,now:float)->float:
	if move.is_empty() or move.from==move.tile:return 1.0
	return clampf((now-float(move.since))/TRAVEL_TIME,0.0,1.0)

static func facing_vector(facing:String)->Vector2:
	match facing:
		"up":return Vector2.UP
		"left":return Vector2.LEFT
		"right":return Vector2.RIGHT
	return Vector2.DOWN

static func effect_index(effects:Array)->Dictionary:
	# One pass per rendered frame; latest action and hit win independently.
	var indexed:Dictionary={}
	for e in effects:
		var actor:String=str(e.get("motionActor",""))
		var duration:float=float(e.get("motionDuration",0))
		if not actor.is_empty() and duration>0 and float(e.get("ttl",0))>0:
			if not indexed.has(actor):indexed[actor]={}
			indexed[actor].action=e
		var victim:String=str(e.get("hurtActor",""))
		if not victim.is_empty() and float(e.get("ttl",0))>0.84-HIT_TIME:
			if not indexed.has(victim):indexed[victim]={}
			indexed[victim].hit=e
	return indexed

static func sample(actor:Dictionary,key:String,now:float,progress:float,stride:int,cues:Dictionary,enemy:bool=false)->Dictionary:
	var origin:=Vector2(float(actor.get("x",0)),float(actor.get("y",0)))
	var facing:=facing_vector(str(actor.get("facing","down")))
	var clock:=now+float(posmod(key.hash(),97))*.073
	var moving:=progress<1.0
	var offset:=Vector2.ZERO
	var squash:=Vector2.ONE
	var angle:=0.0
	var flash:=0.0
	var charge:=0.0
	var gesture:=0.0
	var torso:=Vector2.ZERO
	var grip:=Vector2.ZERO
	var off_grip:=Vector2.ZERO
	var frame:=1+stride if enemy and stride>0 else stride
	var action:String=""
	var weapon:String=""
	var action_phase:=0.0
	var species_motion:String=Creature.motion(str(actor.get("type",""))) if enemy else "walk"
	# Avoid fractional shimmer in feet; only the torso breathes while idle.
	if moving:
		var step:=sin(progress*PI)
		offset.y=-step*(1.25 if enemy else .84)
		squash=Vector2(1.0+.025*step,1.0-.025*step)
		angle=facing.x*.09*step
	else:
		var breath:=sin(clock*(2.6 if enemy else 2.9))
		squash.y=1.0+breath*(.032 if enemy else .025)
		if enemy:frame=int(clock*3.0)%2
	if enemy:
		var wave:=sin(clock*4.2)
		match species_motion:
			"flight":
				offset.y-=2.2+wave*1.15
				squash=Vector2(1.0+wave*.07,1.0-wave*.045)
				frame=posmod(int(clock*7.0),3)
			"float":
				offset.y-=1.8+sin(clock*2.7)*1.1
				squash=Vector2(1.0-wave*.025,1.0+wave*.055)
			"crawl":
				offset.x+=wave*.55 if moving else 0.0
				squash.y=1.0+wave*.025
				if moving:frame=1+posmod(int(clock*9.0),2)
			"coil":
				squash=Vector2(1.0+wave*.055,1.0-wave*.045)
				offset.x+=wave*.70
			"leap":
				if moving:
					offset.y-=sin(progress*PI)*1.3
					squash=Vector2(1.07,0.95)
			"heavy":
				squash=Vector2(1.0,1.0+sin(clock*1.5)*.018)
				if moving:offset.y=-sin(progress*PI)*.65
			"wing":
				squash=Vector2(1.0+sin(clock*2.6)*.045,1.0-sin(clock*2.6)*.035)

	# Telegraphs are tied to the existing fixed warning tiles, never extended.
	if enemy:
		var remaining:=float(actor.get("warning",0))
		var total:=float(actor.get("warningTotal",1.4))
		var target:=Vector2(float(actor.get("warningX",origin.x)),float(actor.get("warningY",origin.y)))
		var ranged:=false
		if remaining<=0:
			remaining=float(actor.get("shotTimer",0))
			total=.85
			target=Vector2(float(actor.get("shotX",origin.x)),float(actor.get("shotY",origin.y)))
			ranged=remaining>0
		if remaining<=0:
			remaining=float(actor.get("aiCastTime",0))
			total=float(actor.get("aiCastTotal",1.4))
			target=origin
			ranged=remaining>0
		if remaining>0:
			charge=clampf(1.0-remaining/maxf(total,.01),0,1)
			var aim:=origin.direction_to(target)
			if aim==Vector2.ZERO:aim=facing
			offset-=aim*(.75+charge*1.7)
			squash=Vector2(1.0+.07*charge,1.0+(-.09 if not ranged else .06)*charge)
			frame=1
	var cue:Dictionary=cues.get(key,{})
	var active:Dictionary=cue.get("action",{})
	if not active.is_empty():
		action=str(active.get("motionAction","strike"))
		weapon=str(active.get("motionWeapon",""))
		var phase:=clampf(1.0-float(active.ttl)/maxf(.01,float(active.motionDuration)),0,1)
		action_phase=phase
		var aim:=Vector2(float(active.get("motionDX",facing.x)),float(active.get("motionDY",facing.y))).normalized()
		if aim==Vector2.ZERO:aim=facing
		# Sharp follow-through and easing back to the actual tile.
		gesture=sin(PI*pow(phase,.72))
		var side:=1.0 if facing.x>=0 else -1.0
		match action:
			"dodge":
				offset+=aim*gesture*3.0
				squash=Vector2(1.13,1.0-.24*gesture)
				angle=side*.4*gesture
			"pounce":
				offset+=aim*gesture*3.5
				offset.y-=gesture*1.8
				squash=Vector2(1.0+.19*gesture,1.0-.20*gesture)
				angle=.4*gesture*facing.x
			"cast","heal":
				offset.y-=gesture*1.8
				squash=Vector2(1.0+.05*gesture,1.0+.07*gesture)
				angle=-.85*gesture*(1 if facing.x>=0 else -1)
			"shot":
				offset-=aim*(gesture*1.8)
				squash=Vector2(1.0+.05*gesture,1.0-.045*gesture)
				angle=-.45*gesture*side
				if weapon=="crossbow":
					offset-=aim*gesture*1.6
					angle=-.24*gesture*side
				elif weapon=="bow":
					offset-=aim*sin(phase*PI)*.8
					angle=-.65*gesture*side
			_:
				offset+=aim*(gesture*(3.4 if enemy else 2.7))
				squash=Vector2(1.0+.10*gesture,1.0-.07*gesture)
				angle=1.05*gesture*side
				if not enemy:
					match weapon:
						"dagger":
							var jab:=absf(sin(phase*TAU))
							offset=aim*(jab*2.8)
							angle=(.5 if phase<.5 else -.7)*jab*side
						"spear":
							offset=aim*gesture*3.9
							angle=.18*gesture*side
							squash=Vector2(1.0+.12*gesture,1.0-.04*gesture)
						"axe":
							offset=aim*gesture*2.2
							angle=side*lerpf(-1.0,1.8,smoothstep(.0,.65,phase))*sin(phase*PI)
							squash.y-=.12*gesture
						"greatsword":
							offset=aim*(smoothstep(.25,.7,phase)*sin(phase*PI)*3.8)
							angle=side*lerpf(-1.25,2.05,smoothstep(.12,.7,phase))*sin(phase*PI)
							squash.y-=.08*gesture
		if enemy:frame=3 if phase<.55 else 2
		else:frame=1 if phase<.55 else 2
	var hit:Dictionary=cue.get("hit",{})
	if not hit.is_empty():
		var age:=clampf((.84-float(hit.ttl))/HIT_TIME,0,1)
		flash=(1.0-age)*.72
		offset-=facing*sin(age*PI)*1.8
		squash.y-=sin(age*PI)*.09
	# Independent upper-body movement, anchored at the feet. Presentation only.
	if not enemy:
		if moving:
			var swing:=sin(progress*PI)*(1.0 if stride==1 else -1.0)
			torso=facing.orthogonal()*swing*.65+facing*.35*sin(progress*PI)
			grip=facing*swing*1.2+Vector2(0,-absf(swing)*.7)
			off_grip=-facing*swing*.9
		else:
			torso=Vector2(0,sin(clock*2.9)*.35)
		if not active.is_empty():
			var direction:=Vector2(float(active.get("motionDX",facing.x)),float(active.get("motionDY",facing.y))).normalized()
			if direction==Vector2.ZERO:direction=facing
			match action:
				"cast","heal":
					torso=Vector2(0,-gesture*.8)
					grip=Vector2(direction.x*gesture*1.3,-gesture*3.0)
					off_grip=Vector2(-direction.x*gesture,-gesture*1.7)
				"shot":
					torso=-direction*gesture*.7
					grip=-direction*gesture*1.7
					off_grip=direction*gesture*1.5
				"dodge":
					torso=direction*gesture*1.2
					grip=-direction*gesture
					off_grip=-direction*gesture
				_:
					torso=direction*gesture*.9
					grip=direction*gesture*(2.4 if weapon in ["spear","greatsword"] else 1.7)
					off_grip=-direction*gesture*.9
		if not active.is_empty():
			# Six independently authored limb key poses: anticipation, lift,
			# extension, impact, follow-through and return. These are not
			# new hit windows; they sample only the existing visual cue.
			var key_pose:=arm_keyframe(action,action_phase,weapon)
			var aim:=Vector2(float(active.get("motionDX",facing.x)),float(active.get("motionDY",facing.y))).normalized()
			if aim==Vector2.ZERO:aim=facing
			var key_main:Vector2=key_pose[0]
			var key_off:Vector2=key_pose[1]
			grip=aim*key_main.x+Vector2(0,key_main.y)
			off_grip=aim*key_off.x+Vector2(0,key_off.y)
			if absf(facing.x)>.5:
				grip=grip.limit_length(4.0)
				off_grip=off_grip.limit_length(3.0)
		if not hit.is_empty():
			torso-=facing*flash*1.4
		grip+=torso
		off_grip+=torso
	# Quantize to half a logical pixel. No actor can visually cross a cell.
	offset=offset.limit_length(MAX_OFFSET)
	offset=(offset*2.0).round()/2.0
	return {"offset":offset,"scale":squash,"weapon":angle,"flash":flash,"charge":charge,"gesture":gesture,"action":action,"action_phase":action_phase,"frame":frame,"progress":progress,"facing":facing,"torso":torso,"grip":grip,"off_grip":off_grip}

static func arm_keyframe(action:String,phase:float,weapon:String="")->Array[Vector2]:
	var primary:Array[Vector2]=[Vector2.ZERO,Vector2(-2,-2),Vector2(-2,-5),Vector2(5,-2),Vector2(4,1),Vector2.ZERO]
	var secondary:Array[Vector2]=[Vector2.ZERO,Vector2(-1,-1),Vector2(-1,-2),Vector2(-2,-1),Vector2(-1,0),Vector2.ZERO]
	match action:
		"cast","heal":
			primary=[Vector2.ZERO,Vector2(1,-2),Vector2(2,-6),Vector2(3,-6),Vector2(1,-3),Vector2.ZERO]
			secondary=[Vector2.ZERO,Vector2(-1,-2),Vector2(0,-4),Vector2(2,-4),Vector2(1,-2),Vector2.ZERO]
		"shot":
			primary=[Vector2.ZERO,Vector2(-1,-1),Vector2(-3,-3),Vector2(-4,-2),Vector2(1,-1),Vector2.ZERO]
			secondary=[Vector2.ZERO,Vector2(1,-1),Vector2(3,-2),Vector2(4,-2),Vector2(2,-1),Vector2.ZERO]
		"dodge":
			primary=[Vector2.ZERO,Vector2(-2,-1),Vector2(-3,-2),Vector2(-3,-2),Vector2(-1,-1),Vector2.ZERO]
			secondary=primary.duplicate()
		_:
			if weapon in ["greatsword","spear","axe"]:
				secondary=[Vector2.ZERO,Vector2(-1,-2),Vector2(-2,-3),Vector2(3,-2),Vector2(2,1),Vector2.ZERO]
	var at:=clampf(phase,0,1)*5.0
	var i:=mini(floori(at),4)
	var t:=at-float(i)
	return [primary[i].lerp(primary[i+1],t),secondary[i].lerp(secondary[i+1],t)]
