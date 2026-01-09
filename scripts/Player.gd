extends CharacterBody2D

# Kecepatan gerak
var speed = 200.0

# Reference ke companion
var companion = null

# Range untuk memanggil companion
var call_range = 200.0

func _ready():
	# Tambahkan player ke group "player"
	add_to_group("player")
	
	# Cari companion di scene (tunggu sebentar karena mungkin belum ready)
	await get_tree().process_frame
	companion = get_tree().get_first_node_in_group("companion")

func _physics_process(delta):
	# Ambil input movement
	var input_x = Input.get_axis("move_left", "move_right")
	var input_y = Input.get_axis("move_up", "move_down")
	
	# Buat vector direction
	var direction = Vector2(input_x, input_y)
	
	# Normalize agar speed diagonal tidak lebih cepat
	if direction.length() > 0:
		direction = direction.normalized()
	
	# Set velocity
	velocity = direction * speed
	
	# Gerakkan player
	move_and_slide()

func _input(event):
	# Deteksi input call_companion
	if event.is_action_pressed("call_companion"):
		call_companion()

func call_companion():
	# Pastikan companion ada
	if companion == null:
		companion = get_tree().get_first_node_in_group("companion")
		if companion == null:
			print("Companion tidak ditemukan!")
			return
	
	# Cek jarak ke companion
	var distance = global_position.distance_to(companion.global_position)
	
	# Kalau dalam range, toggle follow
	if distance <= call_range:
		companion.toggle_follow()
		print("Companion dipanggil!")
	else:
		print("Companion terlalu jauh! (Jarak: ", int(distance), ")")
