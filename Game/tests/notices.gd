extends SceneTree
## Copy the license and third-party notices reported by the local Godot runtime.
func _initialize() -> void:
	var target:=ProjectSettings.globalize_path("res://../Builds/Windows/Godot-LICENSE.txt")
	var f=FileAccess.open(target,FileAccess.WRITE)
	if not f:
		quit(1)
		return
	f.store_line(Engine.get_license_text())
	f.store_line("\n--- Third-party components included in Godot ---\n")
	for part in Engine.get_copyright_info():
		f.store_line(part.name)
		for unit in part.parts:
			f.store_line("Files: "+", ".join(unit.files))
			for holder in unit.copyright:
				f.store_line("Copyright "+holder)
			f.store_line("License: "+unit.license+"\n")
	var licenses=Engine.get_license_info()
	for key in licenses:
		f.store_line(key+"\n"+licenses[key]+"\n")
	f.close()
	quit(0)
