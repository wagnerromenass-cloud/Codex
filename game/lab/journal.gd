extends RefCounted

var path: String
var section := 0
var midpoint := false
var found := {}
var shards := 0
var finished := false
var failed := false

func _init(file: String) -> void:
	path = file
	if path.is_empty():
		return
	for candidate in [path,path+".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var data = JSON.parse_string(FileAccess.get_file_as_string(candidate))
		if data is Dictionary and data.get("version")==1 and data.get("found") is Dictionary and typeof(data.get("section")) in [TYPE_FLOAT,TYPE_INT] and typeof(data.get("shards")) in [TYPE_FLOAT,TYPE_INT]:
			if data.section >= 0 and data.section < preload("res://lab/route.gd").PATHS.size():
				section = int(data.section)
				found = data.found
				shards = maxi(0,int(data.shards))
				midpoint = data.get("midpoint")==true
				finished = data.get("finished")==true
				return
		failed = true

func has(key: String) -> bool:
	return found.has("%d/%s" % [section,key])

func mark(key: String, amount := 0) -> void:
	if not has(key):
		found["%d/%s" % [section,key]] = true
		shards += amount
		save()

func save() -> void:
	if path.is_empty():
		return
	failed = true
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file:
		return
	file.store_string(JSON.stringify({"version":1,"section":section,"found":found,
		"shards":shards,"midpoint":midpoint,"finished":finished}))
	file.flush()
	if file.get_error()!=OK:
		return
	file.close()
	if FileAccess.file_exists(path) and DirAccess.rename_absolute(path,path+".bak")!=OK:
		return
	failed = DirAccess.rename_absolute(path+".tmp",path)!=OK
