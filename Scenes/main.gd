#extends Node
#
#const DINO_START_POS := Vector2i(150, 485)
#const START_SPEED := 10
#
#var screen_size : Vector2i
#
#
#func _ready():
#
	#screen_size = get_viewport().get_visible_rect().size
	#new_game()
#
#
#func new_game():
#
	#$ryn.position = DINO_START_POS
	#$ground.position = Vector2i(0,0)
#
#
#func _process(delta):
#
	#var direction = 0
#
#
	#if Input.is_action_pressed("move_right"):
		#direction = 1
#
	#elif Input.is_action_pressed("move_left"):
		#direction = -1
#
#
	#if direction != 0:
#
		#$ryn.position.x += direction * START_SPEED
		
		
		
		
extends Node

const RYN_START_POS := Vector2(150, 485)
var screen_size : Vector2

# NEW: Reference the new WinScreen node
@onready var win_screen = $WinScreen 

func _ready():
	screen_size = get_viewport().get_visible_rect().size
	win_screen.hide() # NEW: Hide the screen when the game starts
	new_game()

func new_game():
	$ryn.position = RYN_START_POS
	$ground.position = Vector2(0, 0)

# NEW: Function to show the end screen, called by Dino
func show_win_screen():
	win_screen.show()

# This is the signal function connected to your Play Again button!
func _on_button_pressed():
	# Hides the win screen just in case before reloading
	win_screen.hide()
	# Reloads the current scene to play again
	get_tree().reload_current_scene()
