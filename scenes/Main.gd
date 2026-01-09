extends Node2D

# =====================================================
#      REFERENCES
# =====================================================
var gallery_overlay = null
var video_gallery = null   # ← VIDEO GALLERY

# =====================================================
#      READY
# =====================================================
func _ready():
	
	print("\n=== TESTING VIDEO FILES ===")
	test_video_files()
	# Cari GalleryOverlay
	gallery_overlay = get_node_or_null("GalleryOverlay")
	if gallery_overlay == null:
		print("❌ ERROR: GalleryOverlay tidak ditemukan!")
		print("Pastikan GalleryOverlay sudah di-instance di Main scene")
		return
	
	# Cari VideoGallery
	video_gallery = get_node_or_null("VideoGallery")
	if video_gallery == null:
		print("❌ ERROR: VideoGallery tidak ditemukan!")
		print("Pastikan VideoGallery sudah di-instance di Main scene")
		return
	
	# Connect semua folder
	var folders = get_tree().get_nodes_in_group("folders")
	print("📁 Total folders found: ", folders.size())
	
	for folder in folders:
		if folder.has_signal("folder_opened"):
			folder.folder_opened.connect(_on_folder_opened)
			print("🔗 Connected folder: ", folder.name)

# =====================================================
#      FOLDER OPEN HANDLER
# =====================================================
func _on_folder_opened(folder_id: String, folder_type: String, file_list: Array):
	print("📂 Folder opened:", folder_id, "| Files:", file_list.size())
	
	# Safety check
	if gallery_overlay == null or video_gallery == null:
		print("❌ ERROR: Overlay reference null!")
		return
	
	if folder_type == "photo":
		# Buka gallery foto
		var folder_name = get_folder_name_by_id(folder_id)
		gallery_overlay.show_gallery(folder_name, file_list)
	
	elif folder_type == "video":
		# Buka gallery video
		video_gallery.show_videos(file_list)

# =====================================================
#      FOLDER NAME MAPPING
# =====================================================
func get_folder_name_by_id(id: String) -> String:
	match id:
		"fotobersama":
			return "Foto Bersama"
		"gambarsendiri":
			return "Foto Sendiri"
		"masak":
			return "Masak"
		"gambar":
			return "Lain-Lain"
		"video":
			return "Video"
		_:
			return "Unknown"
			

func test_video_files():
	var video_path = "res://assets/video/"
	
	# Check if folder exists
	print("Checking folder: ", video_path)
	if DirAccess.dir_exists_absolute(video_path):
		print("✓ Folder exists!")
	else:
		print("✗ Folder NOT found!")
		return
	
	# Open and list files
	var dir = DirAccess.open(video_path)
	if dir:
		print("✓ Folder opened!")
		dir.list_dir_begin()
		var file_name = dir.get_next()
		var count = 0
		
		while file_name != "":
			if not dir.current_is_dir():
				count += 1
				print("  File #", count, ": ", file_name)
				
				# Try to load
				var full_path = video_path + file_name
				if file_name.ends_with(".webm"):
					var test_load = load(full_path)
					if test_load:
						print("    ✓ Load successful!")
					else:
						print("    ✗ Load failed!")
			
			file_name = dir.get_next()
		
		dir.list_dir_end()
		print("Total files found: ", count)
	else:
		print("✗ Cannot open folder!")
	
	print("=== TEST COMPLETE ===\n")
