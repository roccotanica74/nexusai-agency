class_name SaveSystem
extends RefCounted

## Salvataggio locale in JSON dentro user:// con scrittura atomica
## (file temporaneo + rename) per ridurre il rischio di salvataggi corrotti.

const PATH := "user://historiakids_save.json"
const PATH_TMP := "user://historiakids_save.json.tmp"


static func exists() -> bool:
	return FileAccess.file_exists(PATH)


static func write(data: Dictionary) -> bool:
	var f := FileAccess.open(PATH_TMP, FileAccess.WRITE)
	if f == null:
		push_error("SaveSystem: impossibile aprire il file temporaneo di salvataggio")
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.flush()
	f.close()
	var abs_tmp := ProjectSettings.globalize_path(PATH_TMP)
	var abs_final := ProjectSettings.globalize_path(PATH)
	var err := DirAccess.rename_absolute(abs_tmp, abs_final)
	if err != OK:
		# fallback: scrittura diretta
		var f2 := FileAccess.open(PATH, FileAccess.WRITE)
		if f2 == null:
			push_error("SaveSystem: impossibile scrivere il salvataggio")
			return false
		f2.store_string(JSON.stringify(data, "\t"))
		f2.close()
		DirAccess.remove_absolute(abs_tmp)
	return true


static func read() -> Dictionary:
	if not exists():
		return {}
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return {}
	var txt := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


static func erase() -> void:
	if exists():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	var tmp := ProjectSettings.globalize_path(PATH_TMP)
	if FileAccess.file_exists(PATH_TMP):
		DirAccess.remove_absolute(tmp)
