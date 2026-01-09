extends CanvasLayer

@onready var title_label = $ContentMargin/MainContainer/Header/TitleLabel
@onready var close_button = $ContentMargin/MainContainer/Header/CloseButton
@onready var video_list = $ContentMargin/MainContainer/SplitContainer/VideoListScroll/VideoList
@onready var video_player = $ContentMargin/MainContainer/SplitContainer/PlayerContainer/VideoPlayer
@onready var play_button = $ContentMargin/MainContainer/SplitContainer/PlayerContainer/Controls/PlayButton
@onready var pause_button = $ContentMargin/MainContainer/SplitContainer/PlayerContainer/Controls/PauseButton
@onready var stop_button = $ContentMargin/MainContainer/SplitContainer/PlayerContainer/Controls/StopButton

var current_video_files = []

func _ready():
	# Hide overlay saat start
	visible = false
	
	# Connect buttons
	close_button.pressed.connect(_on_close_pressed)
	play_button.pressed.connect(_on_play_pressed)
	pause_button.pressed.connect(_on_pause_pressed)
	stop_button.pressed.connect(_on_stop_pressed)
	
	# Connect video player events
	video_player.finished.connect(_on_video_finished)

func show_videos(file_list: Array):
	# Clear previous list
	for child in video_list.get_children():
		child.queue_free()
	
	# Save file list
	current_video_files = file_list
	
	# Show overlay
	visible = true
	
	# Populate video list
	load_video_list(file_list)

func load_video_list(file_list: Array):
	if file_list.is_empty():
		var label = Label.new()
		label.text = "Tidak ada video di folder ini"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		video_list.add_child(label)
		return
	
	for i in range(file_list.size()):
		var file_path = file_list[i]
		var button = Button.new()
		
		# Extract filename
		var file_name = file_path.get_file().get_basename()
		button.text = "%d. %s" % [i + 1, file_name]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		
		# Style button
		button.add_theme_font_size_override("font_size", 16)
		button.custom_minimum_size = Vector2(0, 40)
		
		# Connect click
		button.pressed.connect(func(): play_video(file_path))
		
		video_list.add_child(button)

func play_video(path: String):
	# Load video stream
	var stream = load(path)
	
	if stream == null:
		print("ERROR: Tidak bisa load video: ", path)
		return
	
	video_player.stream = stream
	video_player.play()
	print("Playing: ", path.get_file())

func _on_play_pressed():
	if video_player.stream:
		video_player.play()

func _on_pause_pressed():
	video_player.paused = !video_player.paused

func _on_stop_pressed():
	video_player.stop()

func _on_video_finished():
	print("Video selesai")

func _on_close_pressed():
	video_player.stop()
	visible = false
