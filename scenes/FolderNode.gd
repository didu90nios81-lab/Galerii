extends Area2D

# =====================================================
#      EXPORTED VARIABLES (Inspector)
# =====================================================
@export var folder_id: String = "fotobersama"
@export var folder_name: String = "Foto Bersama"
@export var folder_type: String = "photo"  # "photo" atau "video"
@export var folder_color: Color = Color(1.0, 0.6, 0.8)

# =====================================================
#      SIGNALS
# =====================================================
signal folder_opened(folder_id: String, folder_type: String, file_list: Array)

# =====================================================
#      STATE
# =====================================================
var player_nearby: bool = false

# =====================================================
#      NODE REFERENCES
# =====================================================
@onready var glow_sprite = $GlowSprite
@onready var icon_label = $IconLabel
@onready var name_label = $NameLabel
@onready var prompt_label = $PromptLabel

# =====================================================
#      READY
# =====================================================
func _ready():
	# Setup visual awal
	glow_sprite.modulate = folder_color
	name_label.text = ""
	prompt_label.visible = false
	
	# Set icon berdasarkan tipe folder
	if folder_type == "video":
		icon_label.text = "🎬"
	else:
		icon_label.text = "📸"
	
	# Connect Area2D signals
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Animasi glow
	create_glow_animation()

# =====================================================
#      GLOW ANIMATION
# =====================================================
func create_glow_animation():
	var tween = create_tween().set_loops()
	tween.tween_property(glow_sprite, "scale", Vector2(1.2, 1.2), 1.0)
	tween.tween_property(glow_sprite, "scale", Vector2(1.0, 1.0), 1.0)

# =====================================================
#      PLAYER DETECTION
# =====================================================
func _on_body_entered(body):
	if body.is_in_group("player"):
		player_nearby = true
		name_label.text = folder_name
		prompt_label.visible = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_nearby = false
		name_label.text = ""
		prompt_label.visible = false

# =====================================================
#      INPUT CHECK
# =====================================================
func _process(_delta):
	if player_nearby and Input.is_action_just_pressed("interact"):
		open_folder()

# =====================================================
#      OPEN FOLDER
# =====================================================
func open_folder():
	print("🔓 Opening folder: ", folder_name)
	
	# Visual feedback (blink glow)
	var tween = create_tween()
	tween.tween_property(glow_sprite, "modulate:a", 0.5, 0.2)
	tween.tween_property(glow_sprite, "modulate:a", 1.0, 0.2)
	
	# Load files
	var file_list = load_files_from_folder()
	
	# Emit signal ke UI / Gallery
	folder_opened.emit(folder_id, folder_type, file_list)
	
	# Hitung hanya sekali (untuk companion / quest)
	if not has_meta("already_counted"):
		get_tree().call_group("companion", "on_folder_opened")
		set_meta("already_counted", true)

# =====================================================
#      AUTO LOAD FILES FROM FOLDER
# =====================================================
func load_files_from_folder() -> Array:
	var files = []
	var folder_path = "res://assets/" + folder_id + "/"
	
	print("📁 Scanning folder: ", folder_path)
	
	# Cek folder
	if not DirAccess.dir_exists_absolute(folder_path):
		print("❌ Folder tidak ditemukan: ", folder_path)
		return files
	
	var dir = DirAccess.open(folder_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		
		while file_name != "":
			if not dir.current_is_dir():
				
				# -------------------------------------
				# SKIP FILE .import (Godot metadata)
				# -------------------------------------
				if file_name.ends_with(".import"):
					file_name = dir.get_next()
					continue
				
				# Filter media valid
				if is_valid_media_file(file_name):
					var full_path = folder_path + file_name
					files.append(full_path)
					print("  ✓ Found: ", file_name)
				else:
					print("  ✗ Skipped: ", file_name)
			
			file_name = dir.get_next()
		
		dir.list_dir_end()
	
	print("📊 Total files loaded: ", files.size())
	return files

# =====================================================
#      MEDIA VALIDATION
# =====================================================
func is_valid_media_file(file_name: String) -> bool:
	var valid_extensions: Array = []
	
	if folder_type == "photo":
		valid_extensions = [".jpg", ".jpeg", ".png", ".webp", ".bmp"]
	elif folder_type == "video":
		valid_extensions = [".mp4", ".webm", ".ogv"]
	
	for ext in valid_extensions:
		if file_name.to_lower().ends_with(ext):
			return true
	
	return false
