extends RefCounted

static func save_file(name: String, data: Dictionary) -> bool:
	var path = "user://"+name
	var f = FileAccess.open(path+".tmp", FileAccess.WRITE)
	if not f:
		push_error("Cannot write "+name)
		return false
	f.store_string(JSON.stringify(data))
	var error = f.get_error()
	f.close()
	if error!=OK or DirAccess.rename_absolute(path+".tmp",path)!=OK:
		push_error("Cannot commit "+name)
		return false
	return true

static func reset_profile() -> bool:
	# Empty local saves prevent fallback to pre-rename desktop profiles.
	return (save_file("settings.json",{"introduced":false})
		and save_file("run.json",{})
		and save_file("tools.json",{"tools":[true,false,false]})
		and save_file("progress.json",{"run":{}}))

static func load_file(name: String) -> Dictionary:
	var file = "user://" + name
	# Old desktop saves live in sibling directories named after the previous titles.
	# Prefer current saves and leave the original files untouched.
	if not FileAccess.file_exists(file) and name in ["settings.json","tools.json","run.json"]:
		for title in ["Loch gehabt!", "Losglück"]:
			file = OS.get_user_data_dir().get_base_dir().path_join(title).path_join(name)
			if FileAccess.file_exists(file): break
	if FileAccess.file_exists(file):
		var data = JSON.parse_string(FileAccess.get_file_as_string(file))
		if data is Dictionary:
			return data
	return {}
