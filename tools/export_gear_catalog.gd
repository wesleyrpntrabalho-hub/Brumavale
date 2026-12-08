extends SceneTree
const C=preload("res://game/content.gd")
func _initialize()->void:
	var catalog:Dictionary={}
	for id in C.ITEMS:
		if C.ITEMS[id].kind=="equipment" and not C.ITEMS[id].get("unique",false):
			catalog[id]=C.ITEMS[id]
	var file:=FileAccess.open("user://gear-catalog.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(catalog))
	print(ProjectSettings.globalize_path("user://gear-catalog.json"))
	quit()
