extends SceneTree
# uso: godot --headless -s png-para-jpg.gd -- <pasta>  (cada .png da pasta → .jpg qualidade 0,85; o .png é apagado)
func _init() -> void:
	var pasta: String = OS.get_cmdline_user_args()[0]
	for f in DirAccess.get_files_at(pasta):
		if f.ends_with(".png"):
			var img := Image.load_from_file(pasta.path_join(f))
			img.save_jpg(pasta.path_join(f.get_basename() + ".jpg"), 0.85)
			DirAccess.remove_absolute(pasta.path_join(f))
	quit()
