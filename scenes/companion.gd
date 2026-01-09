extends CharacterBody2D

# Reference ke player
var player = null

# Pengaturan follow
var follow_distance = 80.0
var follow_speed = 180.0

# Status follow
var is_following = false

# Pengaturan warna (3 STATE + LIMIT)
var color_black = Color(0.1, 0.1, 0.1)      # Hitam (awal)
var color_blue = Color(0.56, 0.77, 0.99)    # Biru terang (following)
var color_brown = Color(0.55, 0.27, 0.07)   # Coklat (unfollowed)

# Color state management
enum ColorState { BLACK, TRANSITIONING_TO_BLUE, BLUE, TRANSITIONING_TO_BROWN, BROWN, LOCKED_BROWN }
var current_state = ColorState.BLACK

# Progress untuk transisi
var color_progress = 0.0  # 0.0 = start color, 1.0 = target color

# Timer untuk perubahan warna
var transition_timer = 0.0
var to_blue_duration = 0.5      # 5 detik untuk hitam/coklat → biru
var to_brown_duration = 0.2     # 2 detik untuk biru → coklat (lebih cepat!)

# Limit perubahan ke biru (hanya 2x)
var can_turn_blue_count = 2

# Reference ke visual nodes
var body_node = null
var head_node = null

func _ready():
	add_to_group("companion")
	await get_tree().process_frame
	
	player = get_tree().get_first_node_in_group("player")
	
	if player == null:
		print("WARNING: Player tidak ditemukan!")
	
	# Cari visual nodes
	body_node = get_node_or_null("Body")
	head_node = get_node_or_null("Head")
	
	# Set warna awal hitam
	update_visual_color()

func _physics_process(delta):
	if player == null:
		return
	
	# Follow logic
	if is_following:
		var distance = global_position.distance_to(player.global_position)
		
		if distance > follow_distance:
			var direction = global_position.direction_to(player.global_position)
			velocity = direction * follow_speed
			move_and_slide()
		else:
			velocity = Vector2.ZERO
		
		# Update transisi warna (hanya kalau state TRANSITIONING)
		if current_state == ColorState.TRANSITIONING_TO_BLUE:
			transition_timer += delta
			
			if transition_timer >= to_blue_duration:
				transition_timer = 0.0
				color_progress += 0.1  # 10% per interval
				
				if color_progress >= 1.0:
					color_progress = 1.0
					current_state = ColorState.BLUE
					print("Companion: Sepenuhnya biru! (Sisa kesempatan: ", can_turn_blue_count, ")")
				
				update_visual_color()
	else:
		velocity = Vector2.ZERO
		
		# Update transisi ke coklat (kalau state TRANSITIONING_TO_BROWN)
		if current_state == ColorState.TRANSITIONING_TO_BROWN:
			transition_timer += delta
			
			if transition_timer >= to_brown_duration:
				transition_timer = 0.0
				color_progress += 0.2  # 20% per interval (lebih cepat!)
				
				if color_progress >= 1.0:
					color_progress = 1.0
					
					# Cek apakah ini unfollow terakhir
					if can_turn_blue_count <= 0:
						current_state = ColorState.LOCKED_BROWN
						print("Companion: Coklat permanen! Tidak bisa biru lagi.")
					else:
						current_state = ColorState.BROWN
						print("Companion: Coklat (masih bisa biru lagi)")
				
				update_visual_color()

func toggle_follow():
	is_following = not is_following
	
	if is_following:
		# FOLLOW
		print("Companion: Aku ikut!")
		
		# Cek apakah bisa berubah biru
		if current_state == ColorState.BLACK and can_turn_blue_count > 0:
			# Dari hitam → biru (follow pertama)
			current_state = ColorState.TRANSITIONING_TO_BLUE
			color_progress = 0.0
			transition_timer = 0.0
			can_turn_blue_count -= 1
			print("Transisi: Hitam → Biru (Sisa: ", can_turn_blue_count, " kali)")
		
		elif current_state == ColorState.BROWN and can_turn_blue_count > 0:
			# Dari coklat → biru (follow kedua)
			current_state = ColorState.TRANSITIONING_TO_BLUE
			color_progress = 0.0
			transition_timer = 0.0
			can_turn_blue_count -= 1
			print("Transisi: Coklat → Biru (Sisa: ", can_turn_blue_count, " kali)")
		
		elif current_state == ColorState.LOCKED_BROWN:
			# Sudah locked coklat, tidak bisa biru lagi
			print("Companion ikut, tapi tetap coklat (locked)")
		
		# Kalau sudah biru, tetap biru (tidak reset)
	
	else:
		# UNFOLLOW
		print("Companion: Aku berhenti...")
		
		# Cek apakah sedang biru atau dalam transisi ke biru
		if current_state == ColorState.BLUE or current_state == ColorState.TRANSITIONING_TO_BLUE:
			# Mulai transisi ke coklat
			current_state = ColorState.TRANSITIONING_TO_BROWN
			color_progress = 0.0
			transition_timer = 0.0
			print("Transisi: Biru → Coklat (cepat)")

func on_folder_opened():
	"""Bonus warna saat folder dibuka (hanya kalau sedang transisi ke biru)"""
	if current_state == ColorState.TRANSITIONING_TO_BLUE:
		color_progress += 0.15
		color_progress = clamp(color_progress, 0.0, 1.0)
		
		if color_progress >= 1.0:
			current_state = ColorState.BLUE
		
		update_visual_color()
		print("Companion: Bonus warna dari folder! Progress: ", color_progress * 100, "%")

func update_visual_color():
	var current_color: Color
	
	match current_state:
		ColorState.BLACK:
			# Hitam penuh
			current_color = color_black
		
		ColorState.TRANSITIONING_TO_BLUE:
			# Transisi hitam/coklat → biru
			var start_color = color_brown if can_turn_blue_count == 1 else color_black
			current_color = start_color.lerp(color_blue, color_progress)
		
		ColorState.BLUE:
			# Biru penuh
			current_color = color_blue
		
		ColorState.TRANSITIONING_TO_BROWN:
			# Transisi biru → coklat
			current_color = color_blue.lerp(color_brown, color_progress)
		
		ColorState.BROWN, ColorState.LOCKED_BROWN:
			# Coklat penuh (locked atau tidak)
			current_color = color_brown
	
	# Apply warna
	if body_node != null:
		body_node.color = current_color
	
	if head_node != null:
		head_node.modulate = current_color
