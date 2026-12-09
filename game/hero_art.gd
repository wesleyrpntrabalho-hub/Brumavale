extends RefCounted
## 1.67: original racial adventurers, independent of worn equipment.
## Four small pages, six independent poses per ancestry and clothing model.
const RACES=["human","sylvan","forgekin","veiled","tideborn","astral","orc","goblin","troll","undead","dragonkin","demon"]
const CELL=112
const CLASS_BODIES=preload("res://assets/world/art_v177/class_bodies.webp")
const BODY_CLASSES=["guardian","scout","mystic"]
static var _class_sheet:Image
static var _pages:Dictionary={}
static func _page(group:int,variant:int)->Image:
	var key:=group*2+variant
	if not _pages.has(key):
		var path:="res://assets/world/art_v167/hero%d_%d.png"%[group,variant]
		if not ResourceLoader.exists(path):return null
		var texture:=load(path) as Texture2D
		if texture==null:return null
		var source:=texture.get_image()
		source.convert(Image.FORMAT_RGBA8)
		_pages[key]=source
	return _pages[key]

static func raw(race:String,silhouette:String,facing:String,phase:int)->Image:
	var index:=RACES.find(race)
	if index<0:index=0
	var source:=_page(index/6,1 if silhouette=="graceful" else 0)
	if source==null:return null
	var motion:=int(phase>0)
	var column:=int({"down":0,"right":2,"left":2,"up":4}.get(facing,0))+motion
	var im:=source.get_region(Rect2i(column*CELL,index%6*CELL,CELL,CELL))
	if facing=="left" or (phase==2 and facing in ["down","up"]):im.flip_x()
	return im

static func _color(a:Dictionary,key:String,fallback:String)->Color:
	return Color.from_string(str(a.get(key,fallback)),Color(fallback))

static func _pigment(target:Color,source:Color,weight:float=.85)->Color:
	# Recolour hue/saturation while retaining source lighting and brushwork.
	# Never replace a shadow with a flat dark RGB or blow out highlights.
	var value:=clampf(source.v*(.78+target.v*.36)+maxf(0,target.v-.70)*.07,0,1)
	var sat:=lerpf(source.s,target.s,.64)
	var tint:=Color.from_hsv(target.h,sat,value,source.a)
	return Color(source.lerp(tint,weight*.78),source.a)

static func _put(im:Image,p:Vector2i,color:Color,inside:bool=true)->void:
	if Rect2i(0,0,CELL,CELL).has_point(p) and (not inside or im.get_pixelv(p).a>.5):im.set_pixelv(p,color)

static func _bead(im:Image,p:Vector2i,color:Color,radius:int=2,inside:bool=true)->void:
	for y in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			if x*x+y*y<=radius*radius+1:
				var shade:=color.darkened(.36 if y>0 or x>0 else .08).lightened(.2 if x<0 and y<0 else 0.0)
				_put(im,p+Vector2i(x,y),shade,inside)

# 288 individually extracted directional images from the approved master art.
# The sheet stores race rows and class/model/direction columns. Walking is
# a small procedural stride from the directional body, not a second painted pose.
static func class_raw(a:Dictionary,facing:String,phase:int)->Image:
	var ri:int=RACES.find(str(a.get("race","human")))
	var ci:int=BODY_CLASSES.find(str(a.get("classId","guardian")))
	var gi:int=["male","female"].find(str(a.get("gender","legacy")))
	var di:int=["down","up","left","right"].find(facing)
	if ri<0 or ci<0 or gi<0 or di<0:return null
	if _class_sheet==null:
		_class_sheet=CLASS_BODIES.get_image()
		_class_sheet.convert(Image.FORMAT_RGBA8)
	var tile:Image=_class_sheet.get_region(Rect2i((ci*8+gi*4+di)*48,ri*64,48,64))
	if not tile.get_used_rect().has_area():return null
	tile.resize(84,112,Image.INTERPOLATE_NEAREST)
	var frame:=Image.create(CELL,CELL,false,Image.FORMAT_RGBA8)
	frame.blit_rect(tile,Rect2i(0,0,84,112),Vector2i(14,0))
	if phase>0:
		var moving:=Image.create(CELL,CELL,false,Image.FORMAT_RGBA8)
		var box:Rect2i=frame.get_used_rect()
		var cut:int=box.position.y+roundi(box.size.y*.78)
		moving.blit_rect(frame,Rect2i(0,0,CELL,cut),Vector2i(0,-1))
		var mid:int=box.get_center().x
		var step:int=1 if phase==1 else -1
		for x in range(box.position.x,box.end.x):
			for y in range(cut,mini(CELL,box.end.y)):
				var c:Color=frame.get_pixel(x,y)
				if c.a<.1:continue
				var dy:int=-2 if (x<mid)==(step>0) else 0
				var dx:int=step if facing in ["left","right"] else (step if x<mid else -step)
				_put(moving,Vector2i(x+dx,y+dy),c,false)
		frame=moving
	return frame

static func body_model(a:Dictionary)->String:
	match str(a.get("gender","legacy")):
		"male":return "rugged"
		"female":return "graceful"
		_:return str(a.get("silhouette","rugged"))

static func avatar(a:Dictionary,facing:String,phase:int)->Image:
	var race:String=str(a.get("race","human"))
	var silhouette:String=body_model(a)
	var im:Image=class_raw(a,facing,phase)
	var painted:bool=im!=null
	if im==null:im=raw(race,silhouette,facing,phase)
	if im==null:return null
	var box:=im.get_used_rect()
	if not box.has_area():return im
	var skin:=_color(a,"skin","#c78662")
	var hair:=_color(a,"hair","#382a29")
	var cloth:=_color(a,"tunic","#4c8a77")
	var accent:=_color(a,"accent","#c69a62")
	var eyes:=_color(a,"eyes","#b5c9b5")
	var style:String=str(a.get("hairStyle","classic"))
	var detail:String=str(a.get("detail","none"))
	var trim:String=str(a.get("trimStyle","plain"))
	var heritage:String=str(a.get("heritage","0"))
	var width:=float(box.size.x)
	var height:=float(box.size.y)
	# The head bounds are sampled from each source frame, including racial
	# snouts and horns. The same colour rules apply in every direction.
	var h_end:=box.position.y+roundi(height*.25)
	var head:=im.get_region(Rect2i(0,box.position.y,CELL,maxi(1,h_end-box.position.y))).get_used_rect()
	head.position.y+=box.position.y
	var head_center:=head.get_center()
	var front:=facing!="up"
	var side:=facing in ["left","right"]
	var face_sign:=-1 if facing=="left" or (facing=="down" and phase==2) else 1
	var face:=Vector2i(head_center.x+roundi(float(head.size.x)*(.26 if side else .13)*face_sign),head.position.y+roundi(height*.12))
	var cool_skin:=race in ["veiled","tideborn","astral","troll","dragonkin","forgekin"]
	for y in range(box.position.y,box.end.y):
		var fy:=float(y-box.position.y)/height
		for x in range(box.position.x,box.end.x):
			var source:=im.get_pixel(x,y)
			if source.a<.5:continue
			var fx:=float(x-box.position.x)/width
			var head_zone:=fy<.27
			var arms:=fy>.35 and fy<.68 and (fx<.29 or fx>.71 or side)
			var skin_zone:=head_zone or arms or (race in ["dragonkin","demon"] and fy>.68 and (fx<.18 or fx>.82))
			var brown:=source.h>.015 and source.h<.125 and source.s>.22
			var hair_pixel:=fy<.39 and brown and source.v<.64 and (not cool_skin or source.s>.32)
			if race in ["undead","dragonkin"] and source.s<.27:hair_pixel=false
			var skin_pixel:=false
			if skin_zone and (front or not head_zone):
				match race:
					"orc","goblin":skin_pixel=source.h>.115 and source.h<.30 and source.s>.15
					"troll","tideborn":skin_pixel=source.h>.30 and source.h<.60 and source.s>.11 and source.v>.28
					"dragonkin","veiled","astral":skin_pixel=(source.h>.51 or source.s<.18) and source.v>.32
					"forgekin","undead":skin_pixel=source.s<.26 and source.v>.38 or (race=="undead" and source.h>.07 and source.h<.15 and source.v>.65)
					"demon":skin_pixel=(source.h<.075 or source.h>.92) and source.s>.25 and source.v>.43
					_:skin_pixel=brown and source.v>.46 and source.s<.67
			var textile:=fy>.24 and fy<.88 and source.g>source.r*.92 and source.b>source.r*.82 and source.s>.035
			if painted:
				# Painted armor/cloth retain luminance and metallic rims. Dye only
				# torso and lower garment, never the face or exposed hands.
				var crown:bool=fy<.16 and source.v>.18 and absf(fx-.5)<.40
				if crown:
					hair_pixel=true
					skin_pixel=false
				if fy>.30 and fy<.90 and absf(fx-.5)<(.40 if side else .30) and source.v>.15:
					textile=true
					skin_pixel=false
			if skin_pixel and (head_zone or not textile or race in ["troll","tideborn","dragonkin"] and arms and (fx<.25 or fx>.75)):
				im.set_pixel(x,y,_pigment(skin,source,.78))
			elif hair_pixel and (head_zone or (not front or fx<.30 or side) and fy<.36):
				var short_cut:=style in ["cropped","bald","shaved"]
				if style=="bald" and head_zone:
					if fy>.13 and absf(x-head_center.x)>head.size.x*.34 and race not in ["demon","dragonkin","orc","goblin","tideborn"]:
						im.set_pixel(x,y,Color.TRANSPARENT)
					else:im.set_pixel(x,y,_pigment(skin,source,.90))
				elif style=="cropped" and head_zone:
					if fy>.14 and absf(x-head_center.x)>head.size.x*.30 and race not in ["dragonkin","demon","tideborn","goblin"]:
						im.set_pixel(x,y,Color.TRANSPARENT)
					else:im.set_pixel(x,y,_pigment(hair.darkened(.18),source,.95))
				elif short_cut and fy>.15 and (not front or fx<.40 or side):
					im.set_pixel(x,y,_pigment(cloth,source,.70))
				elif style=="shaved" and head_zone and absf(x-head_center.x)>float(head.size.x)*.20:
					im.set_pixel(x,y,_pigment(skin,source,.85))
				else:im.set_pixel(x,y,_pigment(hair,source,.82))
			elif textile:
				var target:=cloth
				if detail=="cloak" and fy<.67 and (fx<.47 or not front):target=accent.darkened(.36)
				elif trim=="contrast" and fy>.57 and fy<.72:target=cloth.lerp(accent,.55)
				elif trim=="embroidered" and fy>.40 and fy<.82 and posmod(x+y,9)==0:target=cloth.lerp(accent,.40)
				im.set_pixel(x,y,_pigment(target,source,1.0 if painted else .90))
			elif fy>.27 and fy<.88 and source.h>.055 and source.h<.17 and source.s>.24 and source.v>.54:
				im.set_pixel(x,y,_pigment(accent,source,.32))
	# Small shaded accessories retain the hand-drawn face; never replace the
	# whole head with a generic sprite. Braid/crest are genuine silhouette edits.
	var back_x:=head_center.x-face_sign*maxi(3,head.size.x/4)
	if not side:back_x=head_center.x-maxi(3,head.size.x/4)
	if style in ["long","braid","tied"]:
		var origin:=Vector2i(back_x,head.position.y+roundi(height*.17))
		var length:=roundi(height*(.18 if style=="long" else .14 if style=="braid" else .07))
		for i in length:
			var p:=origin+Vector2i(roundi(sin(float(i)*.7)*1.3),i)
			_bead(im,p,hair,2 if style=="long" else 1,style!="long")
			if style=="braid" and i%4==0:_put(im,p+Vector2i(1,0),accent.darkened(.22))
	elif style=="crest":
		for i in range(-3,4):
			_bead(im,Vector2i(head_center.x+i,head.position.y+2+absi(i)/2),hair,2,false)
	if front:
		# Find the nearest existing dark eye pixel instead of drawing over the face.
		var eye:=face
		var score:=INF
		for dy in range(-4,4):
			for dx in range(-4,5):
				var p:=face+Vector2i(dx,dy)
				if not Rect2i(0,0,CELL,CELL).has_point(p):continue
				var c:=im.get_pixelv(p)
				if c.a<.8:continue
				var cost:=c.get_luminance()*12+Vector2(dx,dy).length()*.5
				if cost<score:score=cost;eye=p
		_put(im,eye,eyes.lightened(.25))
		match detail:
			"beard":
				for i in range(-3,4):_bead(im,face+Vector2i(i,6+absi(i)/2),hair.darkened(.13),1)
			"scar":
				for i in 5:_put(im,face+Vector2i(i/2,3+i),skin.darkened(.52))
			"mark":
				for i in 4:_put(im,face+Vector2i(-4+i,4+i/2),accent.lightened(.12))
			"earring":
				var ear:=face+Vector2i(-face_sign*3,3)
				var closest:=INF
				for dy in range(-3,4):
					for dx in range(-5,6):
						var point:=ear+Vector2i(dx,dy)
						if not Rect2i(0,0,CELL,CELL).has_point(point) or im.get_pixelv(point).a<.5:continue
						var distance:=Vector2(dx,dy).length_squared()
						if distance<closest:closest=distance;ear=point
				_bead(im,ear,accent.lightened(.25),2)
	if detail=="circlet":
		for i in range(-maxi(2,head.size.x/3),maxi(3,head.size.x/3)):
			_put(im,Vector2i(head_center.x+i,face.y-5+absi(i)/4),accent.lightened(.25))
	elif detail=="brooch":_bead(im,Vector2i(head_center.x+3,box.position.y+roundi(height*.34)),accent.lightened(.25),3)
	elif detail=="cloak":
		for y in range(roundi(height*.30),roundi(height*.75)):
			var xx:=head_center.x-face_sign*(head.size.x/2+2+roundi(float(y)*.04))
			for dx in range(-2,3):_put(im,Vector2i(xx+dx,box.position.y+y),accent.darkened(.41+absf(dx)*.09))
	if heritage!="0":
		var mark:=Vector2i(face.x-2,face.y-4) if front else Vector2i(head_center.x,box.position.y+roundi(height*.34))
		if heritage=="1":
			_put(im,mark,accent.lightened(.45));_put(im,mark+Vector2i(0,1),accent)
		else:
			for offset in [Vector2i.ZERO,Vector2i(1,1),Vector2i(-1,1),Vector2i(0,2)]:_put(im,mark+offset,accent.lightened(.23))
	if a.get("vocationMode",false) and not painted:_vocation_clothing(im,a,box,facing)
	if str(a.get("gender","legacy")) in ["male","female"]:_garment_cut(im,a,box)
	if painted:
		# Hair and trim stay editable even on painted helmets, horns and hoods.
		# Use shaded details in the original silhouette instead of flat fills.
		if style in ["cropped","shaved","bald"]:
			var cap:Color=skin if style=="bald" else hair.darkened(.25 if style=="cropped" else .5)
			var y:int=head.position.y+maxi(2,roundi(head.size.y*.25))
			for x in range(head_center.x-4,head_center.x+5):_put(im,Vector2i(x,y),cap)
		if trim!="plain":
			var seam:int=box.position.y+roundi(height*.72)
			for x in range(box.position.x+2,box.end.x-2):
				if trim=="contrast" or x%4==0:_put(im,Vector2i(x,seam),accent.darkened(.18))
	var scale:float=.88 if str(a.get("bodyType","1"))=="0" else (1.13 if str(a.get("bodyType","1"))=="2" else 1.0)
	if scale!=1.0:
		var size:=roundi(CELL*scale)
		im.resize(size,CELL,Image.INTERPOLATE_NEAREST)
		var frame:=Image.create(CELL,CELL,false,Image.FORMAT_RGBA8)
		var span:=mini(size,CELL)
		frame.blit_rect(im,Rect2i(maxi(0,(size-CELL)/2),0,span,CELL),Vector2i(maxi(0,(CELL-size)/2),0))
		im=frame
	return im

# Class-specific garment patterns are composed onto the painted directional
# racial frames before body scaling; face, hand anchors and customization stay.
static func _vocation_clothing(im:Image,a:Dictionary,box:Rect2i,facing:String)->void:
	var class_id:String=str(a.get("classId","guardian"))
	var race:String=str(a.get("race","human"))
	var width:float=float(box.size.x)
	var height:float=float(box.size.y)
	var side:bool=facing in ["left","right"]
	var back:bool=facing=="up"
	var accent:Color=_color(a,"accent","#c69a62")
	var cloth:Color=_color(a,"tunic","#4c8a77")
	var palette:Dictionary={"human":"#b9c7de","sylvan":"#a4b67b","forgekin":"#c99b62","veiled":"#a897c3","tideborn":"#71c0d7","astral":"#d5c6f5","orc":"#ad9967","goblin":"#a9af7c","troll":"#9bafba","undead":"#d0c9b6","dragonkin":"#e0a663","demon":"#c57968"}
	var metal:Color=Color(palette.get(race,"#b9c7de")).lerp(accent,.2)
	for y in range(box.position.y,box.end.y):
		var fy:float=float(y-box.position.y)/height
		if fy<.29 or fy>.86:continue
		for x in range(box.position.x,box.end.x):
			var source:Color=im.get_pixel(x,y)
			if source.a<.75:continue
			var fx:float=float(x-box.position.x)/width
			var center:float=absf(fx-.5)
			# Avoid arms and face: existing hand-pixel anchors remain intact.
			if center>(.29 if side else .31):continue
			var target:Color=source
			var blend:float=0.0
			match class_id:
				"guardian":
					# Segmented breastplate, shoulder plates and embossed rims.
					var plate:bool=fy>.31 and fy<.61 and (center<.25 or fy<.40)
					if plate:
						target=metal.darkened(.18 if back else .08)
						blend=.64
						if posmod(y,7)==0 or center>.21:target=metal.darkened(.38)
						elif posmod(y,7)==1:target=metal.lightened(.22)
					elif fy>.62 and fy<.78 and center<.22 and posmod(x,6)<2:
						target=metal.darkened(.25)
						blend=.54
				"scout":
					# Leather harness and diagonal strap on the cloak.
					var strap:float=.38+(fy-.30)*(.42 if facing!="left" else -.30)
					if absf(fx-strap)<.035 or (fy>.59 and fy<.64):
						target=accent.darkened(.38)
						blend=.76
					elif fy<.47 and center>.13:
						target=cloth.darkened(.38)
						blend=.48
					if back and fy>.32 and fy<.68 and absf(fx-.60)<.07:
						target=Color("#76543a").lerp(accent,.3)
						blend=.73
				"mystic":
					# Long embroidered robe with clasp and double vertical piping.
					if fy>.42 and center<.26:
						target=cloth.darkened(.17)
						blend=.39
					if absf(center-.18)<.025 or (fy>.76 and fy<.81):
						target=metal.lightened(.18)
						blend=.78
					if not back and fy>.32 and fy<.38 and center<.07:
						target=metal.lightened(.36)
						blend=.85
			if blend>0:
				im.set_pixel(x,y,Color(source.lerp(_pigment(target,source,.9),blend),source.a))

# Garment choice is independent of the body atlas; preserve face and hands.
static func _garment_cut(im:Image,a:Dictionary,box:Rect2i)->void:
	var graceful:bool=a.get("silhouette","rugged")=="graceful"
	var color:Color=_color(a,"accent","#c69a62")
	var center:int=box.get_center().x
	var waist:int=box.position.y+roundi(box.size.y*.58)
	var radius:int=maxi(2,roundi(box.size.x*.18))
	for x in range(center-radius,center+radius+1):
		for y in range(waist,waist+3):
			_put(im,Vector2i(x,y),color.darkened(.15 if y==waist else .4))
	if graceful:
		for y in range(waist+4,box.position.y+roundi(box.size.y*.81)):
			var width:int=maxi(2,roundi(radius*(.7+(y-waist)*.018)))
			_put(im,Vector2i(center-width,y),color.darkened(.18))
			_put(im,Vector2i(center+width,y),color.darkened(.18))
	else:
		for x in range(center-radius,center+radius+1,3):
			_put(im,Vector2i(x,waist+4),color.lightened(.16))

static func height_factor(race:String)->float:
	return float({"goblin":.76,"forgekin":.82,"troll":1.12,"orc":1.06,"dragonkin":1.08,"sylvan":1.02}.get(race,1.0))

# Measured anchor candidates from the four painted v167 pages. These use the
# original 112x112 cell coordinates (not the weapon image bounding box).
static func hand_pixel(a:Dictionary,facing:String,phase:int,offhand:bool=false)->Vector2:
	var race:String=str(a.get("race","human"))
	var graceful:bool=body_model(a)=="graceful"
	var moving:=phase>0
	var side:=facing in ["left","right"]
	var p:=Vector2(76,65)
	if graceful:p=Vector2(78,68)
	if facing=="up":p=Vector2(76,68) if not graceful else Vector2(74,69)
	if moving and facing in ["down","up"]:p+=Vector2(2,-2)
	if race in ["forgekin","troll"]:
		p.x+=7
		p.y+=3
	elif race in ["orc","dragonkin"]:p.x+=3
	elif race in ["goblin","undead"]:p.x-=5
	if offhand:p.x=112.0-p.x
	if side:
		p=Vector2(56,65) if not moving else Vector2(65,63)
		if graceful:p=Vector2(61,69) if not moving else Vector2(65,65)
		if race in ["forgekin","troll"]:p+=Vector2(3,6)
		if offhand:p.x-=8
	if facing=="left" or (phase==2 and facing in ["up","down"]):p.x=111.0-p.x
	var body_scale:=.88 if str(a.get("bodyType","1"))=="0" else (1.13 if str(a.get("bodyType","1"))=="2" else 1.0)
	p.x=56.0+(p.x-56.0)*body_scale
	return p

static func weapon_pivot(branch:String)->Vector2:
	match branch:
		"dagger":return Vector2(.75,.23)
		"bow":return Vector2(.51,.51)
		"crossbow":return Vector2(.5,.57)
		"staff","spear":return Vector2(.50,.62)
		"axe":return Vector2(.51,.73)
		_:return Vector2(.50,.82)

# Alpha-preserving contrast refinement for cached actor portraits. Unlike a
# global sharpening filter, never samples transparent RGB or invents halos.
static func refine_readability(im:Image)->Image:
	if im==null or im.is_empty():return im
	var result:=im.duplicate() as Image
	var box:=im.get_used_rect()
	var limit:=Rect2i(Vector2i.ZERO,im.get_size())
	for y in range(box.position.y,box.end.y):
		for x in range(box.position.x,box.end.x):
			var p:=Vector2i(x,y)
			var c:=im.get_pixelv(p)
			if c.a<.85:continue
			var total:=0.0
			var count:=0
			for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var q:Vector2i=p+d
				if not limit.has_point(q):continue
				var n:=im.get_pixelv(q)
				if n.a<.85:continue
				total+=n.get_luminance()
				count+=1
			if count<3:continue
			var contrast:=clampf((c.get_luminance()-total/float(count))*.42,-.055,.055)
			result.set_pixelv(p,Color(clampf(c.r+contrast,0,1),clampf(c.g+contrast,0,1),clampf(c.b+contrast,0,1),c.a))
	return result

# Localized articulation in normalized original sprite coordinates.
# Exactly the same hand positions are used for the equipment and the mesh.
# The original painted textures, race and customization remain authoritative.
static func torso_offset(uv:Vector2,pose:Dictionary)->Vector2:
	var influence:=1.0 if uv.y<=.55 else clampf((1.0-uv.y)/.45,0,1)
	return Vector2(pose.get("torso",Vector2.ZERO))*influence

static func articulated_offset(a:Dictionary,facing:String,frame:int,uv:Vector2,pose:Dictionary)->Vector2:
	var base:=torso_offset(uv,pose)
	var primary:=hand_pixel(a,facing,frame,false)/112.0
	var secondary:=hand_pixel(a,facing,frame,true)/112.0
	var g:=Vector2(pose.get("grip",Vector2.ZERO))
	var o:=Vector2(pose.get("off_grip",Vector2.ZERO))
	var dp:=uv.distance_to(primary)
	var ds:=uv.distance_to(secondary)
	if dp<.0001:return g
	if ds<.0001:return o
	var pw:=pow(maxf(0.0,1.0-dp/.29),2)
	var sw:=pow(maxf(0.0,1.0-ds/.29),2)
	if pw+sw<.00001:return base
	var delta:=(g-torso_offset(primary,pose))*pw+(o-torso_offset(secondary,pose))*sw
	return base+delta/maxf(1.0,pw+sw)
