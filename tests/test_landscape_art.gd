extends SceneTree
const Art=preload("res://game/art_direction.gd")
const C=preload("res://game/content.gd")
func _initialize()->void:
	var failures:=0
	for id in ["village","cave","forest"]:
		var m:Dictionary=C.MAPS[id]
		var area:=Rect2i(2,2,6,4)
		var full:=Art.paint(m,area)
		var left:=Art.paint(m,Rect2i(2,2,3,4))
		var right:=Art.paint(m,Rect2i(5,2,3,4))
		if full.get_region(Rect2i(0,0,96,128)).get_data()!=left.get_data() or full.get_region(Rect2i(96,0,96,128)).get_data()!=right.get_data():
			push_error("Landscape chunk seam: "+id)
			failures+=1
		if full.get_data()!=Art.paint(m,area).get_data():
			push_error("Landscape is not deterministic: "+id)
			failures+=1
	quit(0 if failures==0 else 1)
