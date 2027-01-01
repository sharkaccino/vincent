extends Node

var coverage = {}

func _ready() -> void:
	var fallback_locale_code = ProjectSettings.get_setting("internationalization/locale/fallback")
	
	var translations = TranslationServer.get_translations()
	if (translations.size() == 0): 
		var test_file_count := DirAccess.get_files_at("res://locale/")
		if (test_file_count.size() == 0):
			push_error("no localization files found, this should never happen!")
		return
	
	var default_lang = TranslationServer.find_translations(fallback_locale_code, true)[0]
	var defined_keys = []
	
	for key in default_lang.get_message_list():
		var untranslated = key
		var p = key.find("\u0004")
		if p > -1:
			untranslated = key.substr(p + 1)
		defined_keys.append(untranslated)
		
	for translation in translations:
		var found = 0.0
		
		for key in translation.get_message_list():
			var untranslated = key
			var p = key.find("\u0004")
			if p > -1:
				untranslated = key.substr(p + 1)
			
			if defined_keys.has(untranslated):
				found += 1
		
		coverage[translation.locale] = found / defined_keys.size()
