extends Node

# TODO: docs

# TODO: option to import/export config file with options

# TODO: function to reset to all defaults

var _config_path = "user://config.ini"
var _debug_config_path = "user://debug_config.ini"

var default_config = ConfigFile.new()

var needs_restart = false
var _saved_config: ConfigFile
var _volatile_config: ConfigFile

signal config_updated
signal volatile_config_updated
signal restart_required

func has_changes() -> bool:
	for section in _saved_config.get_sections():
		for key in _saved_config.get_section_keys(section):
			var saved_value = _saved_config.get_value(section, key)
			var volatile_value = _volatile_config.get_value(section, key)
			
			if typeof(saved_value) != typeof(volatile_value):
				return true
			
			if typeof(saved_value) == TYPE_ARRAY:
				if saved_value.size() != volatile_value.size():
					return true
				
				for item in saved_value:
					if volatile_value.has(item) == false:
						return true
				
				for item in volatile_value:
					if saved_value.has(item) == false:
						return true
			
			# TODO: iterate over dictionaries
			
			if saved_value != volatile_value:
				return true
	return false

func set_volatile_value(section: String, key: String, value: Variant) -> Error:
	# new keys should *not* be added via this method.
	# if there isn't a default value for it, we dont want it.
	if (not _saved_config.has_section_key(section, key)):
		printerr("Attempted to set config value for nonexistent key \"", key, "\" in section \"", section, "\"")
		return ERR_CANT_CREATE
	
	if (get_volatile_value(section, key) == value):
		# TODO: should this return ERR_ALREADY_EXISTS instead?
		return OK
		
	_volatile_config.set_value(section, key, value)
	volatile_config_updated.emit()
	return OK

func save_config() -> Error:
	var result = _volatile_config.save(_config_path)
	if (result == OK):
		_saved_config = duplicate_config(_volatile_config)
		
		config_updated.emit(_saved_config)
	return result

func reset_volatile_config() -> void:
	_volatile_config = duplicate_config(_saved_config)
	volatile_config_updated.emit()

func get_full_config() -> ConfigFile:
	return _saved_config

func get_value(section: String, key: String, default: Variant = null) -> Variant:
	return _saved_config.get_value(section, key, default)

func get_volatile_value(section: String, key: String, default: Variant = null) -> Variant:
	return _volatile_config.get_value(section, key, default)

func duplicate_config(input_config: ConfigFile) -> ConfigFile:
	var new_config = ConfigFile.new()
	new_config.parse(input_config.encode_to_text())
	return new_config

func set_requires_restart() -> void:
	needs_restart = true
	restart_required.emit()

## This function is reserved for future use.
## 
## As of now, it has no purpose, and will simply return the given config as-is.
func upgrade_config_format(old_config: ConfigFile) -> ConfigFile:
	return old_config

func _ready() -> void:
	default_config.load("res://resources/default_config.ini")
	_saved_config = default_config
	
	if (OS.is_debug_build()):
		print("loading debug config")
		_config_path = _debug_config_path
	
	_config_path = ProjectSettings.globalize_path(_config_path)
	
	if (FileAccess.file_exists(_config_path)):
		var user_config = ConfigFile.new()
		var result = user_config.load(_config_path)
		
		if (result != OK):
			# TODO: alert user
			push_error("Could not load configuration file: ", error_string(result))
		else:
			_saved_config = user_config
			print("user config successfully loaded")
	else:
		# user config does not exist, save default to disk
		var result = default_config.save(_config_path)
		if (result != OK):
			push_error("Could not write default configuration file: ", error_string(result))
			
		print("default config loaded")
	
	_volatile_config = duplicate_config(_saved_config)
