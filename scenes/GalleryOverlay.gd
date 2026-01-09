extends CanvasLayer

@onready var title_label = $ContentMargin/MainContainer/Header/TitleLabel
@onready var close_button = $ContentMargin/MainContainer/Header/CloseButton
@onready var photo_grid = $ContentMargin/MainContainer/PhotoScroll/PhotoGrid

func _ready():
	# Hide overlay saat start
	visible = false
	
	# Connect close button
	close_button.pressed.connect(_on_close_pressed)

func show_gallery(folder_name: String, file_list: Array):
	print("📂 Opening gallery: ", folder_name)
	
	# Clear previous photos
	for child in photo_grid.get_children():
		child.queue_free()
	
	# Set title
	title_label.text = folder_name
	
	# Show overlay
	visible = true
	
	# Load photos
	load_photos(file_list)

func load_photos(file_list: Array):
	print("🖼️ Loading ", file_list.size(), " photos...")
	
	var loaded_count = 0
	
	for file_path in file_list:
		print("  Trying to load: ", file_path)
		
		# PENTING: Cek apakah file benar-benar ada
		if not FileAccess.file_exists(file_path):
			print("    ❌ File not found!")
			continue
		
		# Load texture
		var texture = load(file_path) as Texture2D
		
		if texture == null:
			print("    ❌ Failed to load texture")
			continue
		
		print("    ✓ Loaded successfully")
		create_photo_button(texture, file_path)
		loaded_count += 1
	
	print("✅ Successfully loaded ", loaded_count, "/", file_list.size(), " photos")
	
	# Kalau tidak ada foto yang berhasil dimuat
	if loaded_count == 0:
		show_no_photos_message()

func show_no_photos_message():
	var label = Label.new()
	label.text = "Tidak ada foto ditemukan di folder ini"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color.WHITE)
	photo_grid.add_child(label)

func create_photo_button(texture: Texture2D, path: String):
	# Buat container untuk foto
	var container = PanelContainer.new()
	container.custom_minimum_size = Vector2(250, 250)
	
	# Style panel
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.2, 0.2, 0.8)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(1, 1, 1, 0.3)
	container.add_theme_stylebox_override("panel", style)
	
	# Texture rect untuk gambar
	var texture_rect = TextureRect.new()
	texture_rect.texture = texture
	texture_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_rect.custom_minimum_size = Vector2(246, 246)
	
	container.add_child(texture_rect)
	
	# Bikin clickable dengan Button transparan
	var button = Button.new()
	button.flat = true
	button.modulate = Color(1, 1, 1, 0)  # Invisible
	button.set_anchors_preset(Control.PRESET_FULL_RECT)
	button.pressed.connect(func(): show_fullscreen(texture, path))
	
	container.add_child(button)
	
	# Add ke grid
	photo_grid.add_child(container)

func show_fullscreen(texture: Texture2D, path: String):
	# Buat fullscreen overlay
	var modal = ColorRect.new()
	modal.color = Color(0, 0, 0, 0.95)
	modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	# Gambar fullscreen
	var texture_rect = TextureRect.new()
	texture_rect.texture = texture
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	# Label nama file
	var label = Label.new()
	label.text = path.get_file()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	label.offset_top = -50
	
	modal.add_child(texture_rect)
	modal.add_child(label)
	
	# Click untuk close
	modal.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed:
			modal.queue_free()
	)
	
	add_child(modal)

func _on_close_pressed():
	visible = false
