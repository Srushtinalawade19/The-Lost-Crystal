extends CharacterBody2D
class_name Ryn

var speed = 200
var jump_force = -400
var gravity = 980.0

var hits = 0
var is_dead = false
var is_attacking = false
var is_hurt = false
var is_invincible = false # NEW: Added to prevent taking 5 hits instantly

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar = $HealthBar # NEW: Grab the health bar node

func _ready():
	anim.play("idle")
	anim.animation_finished.connect(_on_animation_finished)
	# NEW: Set up the health bar when the game starts
	if health_bar != null:
		health_bar.max_value = 5 # Ryn's max hits
		health_bar.value = 5
		health_bar.show_percentage = false # Hides the "100%" text

func _physics_process(delta):
	if is_dead:
		return

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# CHANGED: Ryn now listens to the new "move_left" and "move_right" actions!
	var direction = Input.get_axis("move_left", "move_right")

	if not is_attacking:
		if direction != 0:
			velocity.x = direction * speed
			anim.flip_h = direction < 0
			if not is_hurt:
				anim.play("run")
		else:
			velocity.x = 0
			if is_on_floor() and not is_hurt:
				anim.play("idle")

		# CHANGED: Listens to the "jump" action
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = jump_force
			if not is_hurt:
				anim.play("jump")

		# CHANGED: Listens to the "attack" action
		if Input.is_action_just_pressed("attacking") and is_on_floor():
			is_attacking = true
			is_hurt = false
			anim.play("attack")
			check_attack_hit()
	else:
		velocity.x = 0

	move_and_slide()

# Inside your check_attack_hit() function
func check_attack_hit():
	var dino = get_parent().find_child("dino")
	
	if dino == null:
		print("ERROR: Ryn could not find Dino in the scene!")
		return

	var distance = global_position.distance_to(dino.global_position)
	print("Ryn swung! Distance to Dino is: ", distance)

	# Increased from 120 to 300
	if distance <= 300:
		dino.take_damage()

func take_damage():
	# CHANGED: Ignore hits if Ryn is already dead or has invincibility active
	if is_dead or is_invincible:
		return

	hits += 1
	print("Ryn hits:", hits)
	
	# NEW: Make the health bar go down!
	if health_bar != null:
		health_bar.value = 5 - hits
	
	is_attacking = false
	if hits >= 5:
		die()
	else:
		is_hurt = true
		anim.play("hurt")
		
		is_invincible = true
		await get_tree().create_timer(1.0).timeout
		is_invincible = false
		
		# NEW: Give Ryn 1 full second of invincibility so he can escape
		is_invincible = true
		await get_tree().create_timer(1.0).timeout
		is_invincible = false

func die():
	is_dead = true
	anim.play("dying")

func _on_animation_finished():
	if anim.animation == "attack":
		is_attacking = false
		if not is_hurt: # CHANGED: Don't go to idle if we got hit mid-attack
			anim.play("idle")

	elif anim.animation == "hurt":
		is_hurt = false
		if not is_attacking:
			anim.play("idle")

	elif anim.animation == "dying":
		get_tree().reload_current_scene()
