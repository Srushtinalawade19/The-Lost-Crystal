extends CharacterBody2D
class_name Dino

var gravity = 980.0
var hits = 0

var is_dead = false
var is_attacking = false
var can_attack = true

const ATTACK_RANGE = 300.0
const ATTACK_COOLDOWN = 1.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar = $HealthBar # NEW: Grab the health bar node
var player: Node2D = null

func _ready():
	anim.play("idle")
	anim.animation_finished.connect(_on_animation_finished)
	player = get_parent().find_child("ryn")
	
	# Add this test!
	if player == null:
		print("ERROR: Dino cannot find ryn!")
	else:
		print("SUCCESS: Dino found ryn!")
	# NEW: Set up Dino's health bar
	if health_bar != null:
		health_bar.max_value = 3 # Dino's max hits
		health_bar.value = 3
		health_bar.show_percentage = false

func _physics_process(delta):
	if is_dead:
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	move_and_slide()

	if player == null:
		return

	# Flip toward player
	anim.flip_h = player.global_position.x < global_position.x

	if is_attacking or not can_attack:
		return

	var distance = global_position.distance_to(player.global_position)

	if distance <= ATTACK_RANGE:
		attack()

func attack():
	if is_dead:
		return

	is_attacking = true
	can_attack = false
	anim.play("attacking")

	# Damage player ONCE
	if player != null:
		player.take_damage()

	# Start cooldown timer
	await get_tree().create_timer(ATTACK_COOLDOWN).timeout
	can_attack = true

func take_damage():
	if is_dead:
		return

	hits += 1
	print("Dino hits:", hits)
	# NEW: Make the health bar go down!
	if health_bar != null:
		health_bar.value = 3 - hits
		
	is_attacking = false

	if hits >= 3:
		die()
	else:
		anim.play("hurt")

func die():
	is_dead = true
	anim.play("dying")

func _on_animation_finished():
	if anim.animation == "attacking":
		is_attacking = false
		if not is_dead:
			anim.play("idle")

	elif anim.animation == "hurt":
		if not is_dead:
			anim.play("idle")

	elif anim.animation == "dying":
		# CHANGED: Instead of just deleting the node, we tell Main to show the screen, then delete the node
		get_parent().show_win_screen()
		queue_free() # Removes Dino after showing the screen
