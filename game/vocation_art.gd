extends RefCounted
## Artwork extracted from the approved concept sheets.
const ICONS=preload("res://assets/ui/vocation_skill_icons.webp")
const AREAS=preload("res://assets/ui/vocation_area_frames.webp")
const RACES=["human","sylvan","forgekin","veiled","tideborn","astral","orc","goblin","troll","undead","dragonkin","demon"]
const CLASSES=["guardian","scout","mystic"]
static var _icons:Dictionary={}
static func icon(id:String)->AtlasTexture:
	if _icons.has(id):return _icons[id]
	var parts:PackedStringArray=id.split("_")
	if parts.size()!=4 or parts[0]!="vocation":return null
	var race:int=RACES.find(parts[1])
	var cls:int=CLASSES.find(parts[2])
	var rank:int=int(parts[3])-1
	if race<0 or cls<0 or rank<0 or rank>=5:return null
	var texture:=AtlasTexture.new()
	texture.atlas=ICONS
	texture.region=Rect2((cls*5+rank)*32,race*32,32,32)
	texture.filter_clip=true
	_icons[id]=texture
	return texture
static func draw_area(canvas:CanvasItem,center:Vector2,id:String,age:float,size:float)->void:
	var parts:PackedStringArray=id.split("_")
	if parts.size()!=4 or parts[0]!="vocation":return
	var race:int=RACES.find(parts[1])
	if race<0:return
	var frame:int=clampi(floori(age*5.0),0,4)
	var region:=Rect2(frame*48,race*48,48,48)
	canvas.draw_texture_rect_region(AREAS,Rect2(center-Vector2(size*.5,size*.77),Vector2.ONE*size),region,Color(1,1,1,1.0-smoothstep(.76,1.0,age)))

# Signature effects are drawn on the actual world canvas. Each spell has a
# unique icon and timing profile; movement follows its class and behavior.
const V=preload("res://game/vocation_rules.gd")
static var _specs:Dictionary={}
static func profile(id:String)->Dictionary:
	if _specs.is_empty():
		for race in V.CATALOG:
			for cls in V.CLASSES:
				for spec in V.skills(race,cls):_specs[spec.id]=spec
	return _specs.get(id,{})
static func draw_signature(canvas:CanvasItem,id:String,source:Vector2,target:Vector2,age:float,hue:Color,economy:bool)->void:
	var spec:Dictionary=profile(id)
	if spec.is_empty():return
	var t:float=clampf(age,0.0,1.0)
	var alpha:float=1.0-smoothstep(.52,1.0,t)
	var d:Vector2=source.direction_to(target)
	if d==Vector2.ZERO:d=Vector2.UP
	var side:Vector2=d.orthogonal()
	var rank:int=int(id.get_slice("_",3))
	var behavior:String=str(spec.behavior)
	var extent:float=8.0+rank*1.4
	var head:Vector2=source.lerp(target,minf(1.0,t*2.5))
	var ink:Color=Color(hue,alpha)
	var shine:Color=Color(hue.lightened(.55),alpha)
	var n:int=4 if economy else 7
	if behavior in ["heal","leech","elixir","sacrifice"]:
		for k in n:
			var p:Vector2=target+Vector2.from_angle(k*TAU/n+t*3)*extent*Vector2(1,.55)-Vector2(0,t*15)
			canvas.draw_line(p,p+Vector2(0,-5),ink,2)
			canvas.draw_line(p-Vector2(2,2),p+Vector2(2,-2),shine,1)
	elif behavior in ["guard","wall","form","evade","rage"]:
		for k in range(3 if economy else 5):
			var a:float=k*TAU/5+t*.8
			var p:Vector2=target+Vector2.from_angle(a)*extent
			var q:Vector2=target+Vector2.from_angle(a+.7)*extent
			canvas.draw_line(p,q,ink,2)
			canvas.draw_line(p,p-Vector2(0,6+rank),shine,1)
	elif behavior.begins_with("summon_") or behavior=="spectral_volley":
		for k in n:
			var p:Vector2=target+Vector2.from_angle(k*TAU/n)*extent
			canvas.draw_line(p,p-Vector2(0,t*20),ink,2)
			canvas.draw_circle(p-Vector2(0,t*20),2,shine)
	elif behavior in ["possess","gravity_zone","pull","chain"]:
		for k in n:
			var a:float=k*TAU/n+t*5
			var p:Vector2=target+Vector2.from_angle(a)*extent*(1.0-t*.65)
			canvas.draw_line(p,target+Vector2.from_angle(a+.9)*extent*.5,ink,1.5)
	elif behavior in ["stun","shock","root","root_dash","bleed","poison","burn","slow","mark"]:
		for k in n:
			var a:float=k*TAU/n
			var p:Vector2=target+Vector2.from_angle(a)*extent*t
			var q:Vector2=p+Vector2.from_angle(a+.6)*4-Vector2(0,rank)
			canvas.draw_line(p,q,ink,2)
			canvas.draw_rect(Rect2(q.round(),Vector2(2,2)),shine)
	elif str(spec.get("class",""))=="scout":
		var arrows:int=mini(n,rank) if spec.shape in ["cone","line","target_circle"] else 1
		for k in arrows:
			var p:Vector2=head+side*(k-(arrows-1)*.5)*5
			canvas.draw_line(p-d*(6+rank*2),p,ink,2)
			canvas.draw_colored_polygon(PackedVector2Array([p+d*3,p-d*2+side*2,p-d*2-side*2]),shine)
	elif str(spec.get("class",""))=="guardian":
		for k in range(1+int(rank/2)):
			var angle:float=d.angle()-.9+t*1.8+k*.18
			canvas.draw_arc(target,extent+k*2,angle-.7,angle+.7,12,ink,2)
			canvas.draw_arc(target,extent+k*2+1,angle-.5,angle+.5,12,shine,1)
	else:
		for k in n:
			var p:Vector2=target+Vector2.from_angle(k*TAU/n+t*rank)*extent*t
			canvas.draw_line(head,p,Color(hue,alpha*.50),1)
			canvas.draw_rect(Rect2(p.round(),Vector2(2,2)),shine)
	# The individual approved icon supplies a spell-specific glyph on impact,
	# not a floating UI badge: small, translucent and only during the burst.
	var glyph:AtlasTexture=icon(id)
	if glyph!=null and t>.25:
		var size:float=12.0+rank*2.0
		canvas.draw_texture_rect_region(ICONS,Rect2(target-Vector2(size*.5,size*.75),Vector2.ONE*size),glyph.region,Color(1,1,1,alpha*.65))
