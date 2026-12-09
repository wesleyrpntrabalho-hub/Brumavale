extends RefCounted
## The approved spell concept, decomposed into independently animated
## pixel-art bursts. Only rendering; the model remains authoritative.
const TEXTURE=preload("res://assets/world/art_v165/magic.png")
const PHASES=preload("res://assets/world/art_v166/magic_phases.png")
const DETAIL=preload("res://assets/world/art_v174/elemental_frames.svg")
const INDEX={"fire":0,"ice":1,"lightning":2,"necromancy":3,"possess":4,"light":5,"heal":5,"poison":6,"shadow":7,"earth":8}
const HUES={"fire":Color("#ff9836"),"ice":Color("#90e9ff"),"lightning":Color("#8daeff"),"necromancy":Color("#89edb5"),"possess":Color("#e477dc"),"light":Color("#ffe49e"),"heal":Color("#ffe49e"),"poison":Color("#a7da65"),"shadow":Color("#aa78e9"),"earth":Color("#e2bf89"),"physical":Color("#e5c48a")}
static func hue(kind:String)->Color:
	return HUES.get(kind,Color.WHITE)
static func supported(kind:String)->bool:
	return INDEX.has(kind)
static func region(kind:String)->Rect2:
	var index:int=INDEX.get(kind,7)
	return Rect2(Vector2(index%3*192,index/3*192),Vector2(192,192))
static func phase_region(kind:String,phase:int)->Rect2:
	var index:int=int(INDEX.get(kind,7))*4+clampi(phase,0,3)
	return Rect2(index%6*144,index/6*144,144,144)
static func detail_region(kind:String,phase:int)->Rect2:
	return Rect2(clampi(phase,0,7)*96,int(INDEX.get(kind,7))*96,96,96)

static func signature(id:String)->int:
	return posmod(hash(id),2147483647) if not id.is_empty() else 0
static func ring(canvas:CanvasItem,center:Vector2,radius:float,shade:Color,alpha:float,spin:float)->void:
	var outline:=PackedVector2Array()
	var inside:=PackedVector2Array()
	for i in 37:
		var angle:=i*TAU/36
		outline.append(center+Vector2(cos(angle),sin(angle)*.57)*radius)
		inside.append(center+Vector2(cos(angle),sin(angle)*.57)*radius*.79)
	canvas.draw_polyline(outline,Color(shade,alpha*.85),1.2)
	canvas.draw_polyline(inside,Color(shade,alpha*.45),.65)
	for i in 8:
		var angle:=i*TAU/8+spin
		var dir:=Vector2(cos(angle),sin(angle)*.57)
		var side:=Vector2(-sin(angle),cos(angle)*.57)
		var p:=center+dir*radius*.9
		canvas.draw_line(p-dir*2,p+dir*2,Color(shade.lightened(.3),alpha),1)
		canvas.draw_line(p-dir*1.2,p+side*2,Color(shade,alpha*.8),.8)
# An ID-specific constellation of runes plus a moving geometric motif.
# Uses the same drawn elemental stages, with distinct visual choreography.
static func motif(canvas:CanvasItem,center:Vector2,wide:float,shade:Color,strength:float,a:float,design:int,economy:bool)->void:
	var shape:=posmod(design,8)
	var spin:=float(posmod(design/8,31))*.19+a*1.6
	var count:=5 if economy else 8
	for i in count:
		var angle:=float(i)*TAU/count+spin
		var r:=wide*(.26+.17*a)
		var dir:=Vector2(cos(angle),sin(angle)*.58)
		var tangent:=Vector2(-sin(angle),cos(angle)*.58)
		var p:=center+dir*r
		var color:=Color(shade.lightened(.4),strength*.68)
		match shape:
			0:canvas.draw_line(p-dir*4,p+tangent*5,color,1.0)
			1:canvas.draw_polyline(PackedVector2Array([p-dir*4,p+tangent*3,p+dir*4,p-tangent*3,p-dir*4]),color,1.0)
			2:canvas.draw_line(p-dir*5,p+dir*5,color,1.0)
			3:canvas.draw_line(p-tangent*4,p+tangent*4,color,1.0)
			4:canvas.draw_arc(p,3,0,TAU,8,color,1.0)
			5:canvas.draw_line(p-Vector2(3,7),p+Vector2(1,2),color,1.2)
			6:
				canvas.draw_line(p-dir*3,p+dir*3,color,1.0)
				canvas.draw_line(p-tangent*3,p+tangent*3,color,1.0)
			7:canvas.draw_line(p,center+Vector2(cos(angle+TAU/count),sin(angle+TAU/count)*.58)*r,color,.65)
		var mark:=int((design >> (i*3)) & 7)
		for bit in 3:
			if (mark & (1<<bit))!=0:canvas.draw_rect(Rect2((p+tangent*(bit-1)*2+dir*7).round(),Vector2.ONE),color)
static func burst(canvas:CanvasItem,halo:Texture2D,center:Vector2,kind:String,age:float,area:int,economy:bool,spell_id:String="")->void:
	if not supported(kind):return
	var a:=clampf(age,0,1)
	var strength:=smoothstep(0,.13,a)*(1.0-smoothstep(.67,1,a))
	if strength<=.01:return
	var shade:=hue(kind)
	var design:=signature(spell_id)
	var wide:float=40.0+float(design%5)*1.5+minf(float(area)*14,42)+a*9.0
	if kind in ["light","heal","necromancy","possess"]:wide*=1.14
	var light_size:=Vector2(wide*1.9,wide*1.3)
	canvas.draw_texture_rect(halo,Rect2(center-light_size*.5,light_size),false,Color(shade,strength*.28))
	ring(canvas,center+Vector2(0,3),wide*.43,shade,strength*.78,a*.25+float(design%13)*.069)
	var size:=Vector2(wide,wide)*(.82+.18*sin(a*PI))
	var dest:=Rect2(center-Vector2(size.x*.5,size.y*.78),size)
	var phase:=clampi(int(a*4),0,3)
	# Keep the original painted core, then render independently authored silhouettes.
	canvas.draw_texture_rect_region(PHASES,dest,phase_region(kind,phase),Color(1,1,1,strength*.86))
	var detail_size:=Vector2.ONE*wide*1.42
	var detail_dest:=Rect2(center-Vector2(detail_size.x*.5,detail_size.y*.81),detail_size)
	canvas.draw_texture_rect_region(DETAIL,detail_dest,detail_region(kind,int(a*8)),Color(1,1,1,strength*.93))
	if design>0:
		motif(canvas,center+Vector2(0,3),wide,shade,strength,a,design,economy)
		var extra:=float(design%7)*.10
		ring(canvas,center+Vector2(0,3),wide*(.24+extra*.15),shade,strength*.48,a+extra)
	var count:=6 if economy else 14
	for i in count:
		var angle:=i*2.39996+float(design%19)*.21+a*(2.3 if kind in ["shadow","possess","necromancy"] else .27)
		var radial:=Vector2(cos(angle),sin(angle)*.65)
		var distance:=wide*(.15+a*.37+float(i%3)*.035)
		var rising:=a*(6+float(i%5)*3)
		var p:Vector2=(center+radial*distance-Vector2(0,rising)).round()
		var bright:=shade.lightened(.5 if i%3==0 else .15)
		var pixel:=2.0 if i%4==0 else 1.0
		canvas.draw_rect(Rect2(p,Vector2(pixel,pixel)),Color(bright,strength*(.62+float(i%3)*.12)))
		if kind=="fire" or kind=="lightning":canvas.draw_line(p-radial*3,p,Color(bright,strength*.65),1)
static func cast(canvas:CanvasItem,halo:Texture2D,source:Vector2,target:Vector2,kind:String,age:float,area:int,economy:bool,spell_id:String="")->void:
	var shade:=hue(kind)
	var a:=clampf(age,0,1)
	var alpha:=1.0-smoothstep(.55,1,a)
	var travel:=source.lerp(target,minf(1,a/.4))
	var direction:=source.direction_to(target)
	var length:=source.distance_to(travel)
	if length>1 and kind=="lightning":
		var points:=PackedVector2Array([source])
		for i in range(1,8):
			var t:=float(i)/8.0
			points.append(source.lerp(travel,t)+direction.orthogonal()*sin(float(i)*5.8+a*14.0)*minf(6.0,length*.12))
		points.append(travel)
		canvas.draw_polyline(points,Color(shade.darkened(.4),alpha*.55),5.0)
		canvas.draw_polyline(points,Color(shade,alpha*.92),2.3)
		canvas.draw_polyline(points,Color("#f2f8ff",alpha),1.0)
		if not economy:
			for i in [2,5]:
				var branch:=points[i]+direction.orthogonal()*(6 if i==2 else -8)
				canvas.draw_polyline(PackedVector2Array([points[i],branch,branch+direction*5]),Color(shade,alpha*.8),1.2)
	elif length>1 and kind!="physical":
		for i in (4 if economy else 9):
			var t:=float(i)/float(4 if economy else 9)
			var pos:=travel-direction*minf(length,t*32.0)+direction.orthogonal()*sin(a*15+t*5)*t*5
			var width:=lerpf(14.0,4.0,t)
			canvas.draw_texture_rect(halo,Rect2(pos-Vector2.ONE*width*.5,Vector2.ONE*width),false,Color(shade,alpha*(1-t)*.7))
			if kind=="fire":canvas.draw_rect(Rect2(pos.round(),Vector2(2,2)),Color("#ffe0a0",alpha*(1-t)))
	if a<.55 and source.distance_to(target)>3:
		ring(canvas,source+Vector2(0,11),13.0,shade,alpha*.5,a*.5)
	var impact_age:float=clampf((a-.23)/.77,0,1)
	if area>0:
		# Diamond footprint matches Manhattan reach; decorative only.
		var reach:int=clampi(area,1,3)
		for y in range(-reach,reach+1):
			for x in range(-reach,reach+1):
				var distance:int=absi(x)+absi(y)
				if distance==0 or distance>reach:continue
				var local_age:float=clampf((impact_age-float(distance)*.09)/.82,0,1)
				var glow:float=smoothstep(0,.16,local_age)*(1.0-smoothstep(.65,1,local_age))
				if glow<=.02:continue
				var spot:Vector2=target+Vector2(x,y)*16.0
				var tile_size:float=22.0 if economy else 27.0
				var rect:=Rect2(spot-Vector2(tile_size*.5,tile_size*.68),Vector2.ONE*tile_size)
				canvas.draw_texture_rect_region(DETAIL,rect,detail_region(kind,int(local_age*8)),Color(1,1,1,glow*.94))
				canvas.draw_rect(Rect2(spot+Vector2(-6,4),Vector2(12,4)),Color(shade,glow*.12))
	burst(canvas,halo,target,kind,impact_age,area,economy,spell_id)
