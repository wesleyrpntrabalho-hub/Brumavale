extends RefCounted
## Artwork extracted from the approved concept sheets.
const ICONS=preload("res://assets/ui/vocation_skill_icons.webp")
const AREAS=preload("res://assets/ui/vocation_area_frames.webp")
const RACES=["human","sylvan","forgekin","veiled","tideborn","astral","orc","goblin","troll","undead","dragonkin","demon"]
const CLASSES=["guardian","scout","mystic"]
static func icon(id:String)->AtlasTexture:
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
	return texture
static func draw_area(canvas:CanvasItem,center:Vector2,id:String,age:float,size:float)->void:
	var parts:PackedStringArray=id.split("_")
	if parts.size()!=4 or parts[0]!="vocation":return
	var race:int=RACES.find(parts[1])
	if race<0:return
	var frame:int=clampi(floori(age*5.0),0,4)
	var region:=Rect2(frame*48,race*48,48,48)
	canvas.draw_texture_rect_region(AREAS,Rect2(center-Vector2(size*.5,size*.77),Vector2.ONE*size),region,Color(1,1,1,1.0-smoothstep(.76,1.0,age)))
