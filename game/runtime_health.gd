extends RefCounted
## Local diagnostic breadcrumbs. Never sends data or stores names / inventory.
const LIVE_PATH:="user://brumavale-runtime.json"
const LAST_PATH:="user://brumavale-last-session.json"
const LIMIT:=8192
var live_path:=LIVE_PATH
var last_path:=LAST_PATH
var last_report:Dictionary={}
var active:=false
var interrupted:=false
var started_msec:=0
var _sample:Dictionary={}

func recover() -> bool:
	var prior:=_read(live_path)
	interrupted=prior.get("active",false)==true
	if interrupted:
		prior["interrupted"]=true
		_write(last_path,prior)
	last_report=_read(last_path)
	# Mark the old session as consumed so reopening the menu does not create
	# repeat crash reports. A fresh play session sets active=true again.
	if interrupted:
		prior["active"]=false
		_write(live_path,prior)
	return interrupted

func begin() -> void:
	active=true
	started_msec=Time.get_ticks_msec()
	_sample={}

func sample(stage:String, details:Dictionary={}) -> void:
	if not active:return
	for key in details:
		_sample[key]=details[key]
	_sample["stage"]=stage
	_sample["active"]=true
	_sample["seconds"]=int((Time.get_ticks_msec()-started_msec)/1000)
	_sample["engine"]=str(Engine.get_version_info().get("string",""))
	_sample["android"]=OS.get_name()+" "+OS.get_version()
	_sample["time"]=Time.get_datetime_string_from_system(true)
	_write(live_path,_sample)

func finish(stage:String) -> void:
	if not active:return
	sample(stage)
	active=false
	_sample["active"]=false
	_write(live_path,_sample)

func report() -> String:
	if not last_report.is_empty():
		# Preserve the original failure and the current profile for comparison.
		return JSON.stringify({"last_interruption":last_report,"current_session":_sample},"  ")
	if not _sample.is_empty():
		return JSON.stringify(_sample,"  ")
	return "Nenhuma sessão interrompida registrada nesta versão do Brumavale."

func _read(path:String)->Dictionary:
	var file:=FileAccess.open(path,FileAccess.READ)
	if file==null or file.get_length()>LIMIT:return {}
	var data:Variant=JSON.parse_string(file.get_as_text())
	return data if data is Dictionary else {}

func _write(path:String,data:Dictionary)->void:
	var content:=JSON.stringify(data)
	if content.to_utf8_buffer().size()>LIMIT:return
	# Atomic replace keeps the last completed sample if a process is killed
	# while writing. No access to the actual campaign save.
	var temp:=path+".tmp"
	var file:=FileAccess.open(temp,FileAccess.WRITE)
	if file==null:return
	file.store_string(content)
	file.flush()
	var ok:=file.get_error()==OK
	file.close()
	if ok:DirAccess.rename_absolute(temp,path)
