@tool
extends EditorPlugin

# TODO: auto-load translation files

# TODO: create variants of the OS.execute commands specifically for windows systems

var fs: EditorFileSystem
var template_path := "res://resources/strings_template.pot"
var template_path_absolute := ProjectSettings.globalize_path(template_path)
var locale_dir := "res://locale/"
var default_locale_path := str(
	locale_dir, 
	ProjectSettings.get_setting("internationalization/locale/fallback"),
	".po"
)
var default_locale_path_absolute := ProjectSettings.globalize_path(default_locale_path)
var last_modified_time := 0

func on_fs_changed() -> void:
	if (FileAccess.file_exists(template_path) == false):
		push_error("cannot find translation template at ", template_path)
		return
		
	fs.update_file(template_path)
	
	var update_time = FileAccess.get_modified_time(template_path)
	if (update_time <= last_modified_time): return
	
	print("pot file updated")
	last_modified_time = update_time
	
	var all_files = DirAccess.get_files_at(locale_dir)
	
	# filter to ensure only .po files are included
	var po_files = []
	for file in all_files:
		if (file.ends_with(".po")):
			po_files.append(file)
	
	# update all .po files 
	# (except default, which is handled later)
	for file in po_files:
		var absolute_po_path = ProjectSettings.globalize_path(
			str(locale_dir, file)
		)
		
		if (absolute_po_path == default_locale_path_absolute):
			continue
		
		var merge_output = []
		var merge_exit_code = OS.execute("msgmerge", [
			"--update", 
			"--backup=none", 
			str("\"", absolute_po_path, "\""),
			str("\"", template_path_absolute, "\"")
		], merge_output)
		
		if (merge_exit_code != 0):
			push_error("failed to update localization file \"", file, "\" (exit code ", merge_exit_code, "): ", merge_output)
			push_error(merge_output)
	
	# delete default locale .po file
	# otherwise next step will error out
	var rm_output = []
	var rm_exit_code = OS.execute("rm", ["-f", default_locale_path_absolute], rm_output)
	if (rm_exit_code != 0):
		push_error("failed to remove default locale (exit code ", rm_exit_code, "): ", rm_output)
		return
	
	# create new .po file from template
	var init_output = []
	var init_exit_code = OS.execute("msginit", [
		"--no-translator",
		str("--input=\"", template_path_absolute, "\""),
		str("--locale=\"", ProjectSettings.get_setting("internationalization/locale/fallback"), ".po\""),
		str("--output-file=\"", default_locale_path_absolute, "\"")
	])
	if (init_exit_code != 0):
		push_error("failed to initialize default locale (exit code ", init_exit_code, "): ", init_output)

func _enter_tree() -> void:
	if (FileAccess.file_exists(template_path) == false):
		push_error("cannot find translation template at ", template_path)
		return
	
	var update_time = FileAccess.get_modified_time(template_path)
	last_modified_time = update_time
	
	fs = EditorInterface.get_resource_filesystem()
	fs.update_file(template_path)
	fs.filesystem_changed.connect(on_fs_changed)

func _exit_tree() -> void:
	# Clean-up of the plugin goes here.
	pass
