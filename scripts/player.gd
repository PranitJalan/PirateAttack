extends CharacterBody2D
@onready var _1: TextureProgressBar = $"CanvasLayer/1"

@export var friction := 200
@export var acceleration := 100
@export var gravity := 300
@export var jump_strength := 200
@export var max_speed := 600
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
var health := 100
var direction := 1
var jump := false
var dead = false
var hurt = false
var is_busy = false

func _ready() -> void:
	_1.max_value = health

func _physics_process(delta: float) -> void:
	if not dead:
		get_input()
		set_movement(delta)
		move_and_slide()
		_1.value = health
		if health < 1:
			dead = true
		animate()


func animate():
	if not is_busy:
		if direction:
			animated_sprite_2d.play("walk")
		else:
			animated_sprite_2d.play("default")
		if hurt:
			animated_sprite_2d.play("hit")
			hurt = false
			is_busy = true
			await animated_sprite_2d.animation_finished
			is_busy = false
			return
	if dead:
		animated_sprite_2d.play("die")


func die():
	animated_sprite_2d.play("die")
	await animated_sprite_2d.animation_finished
	get_tree().reload_current_scene()


func get_input():
	direction = Input.get_axis("left", "right")
	if Input.is_action_just_pressed("jump"):
		jump = true

func set_movement(delta):
	if direction:
		velocity.x = move_toward(velocity.x, max_speed*direction, acceleration*delta)
	else:
		velocity.x = move_toward(velocity.x, 0, friction*delta)
	if not is_on_floor():
		velocity.y += gravity*delta
	elif jump:
		velocity.y -= jump_strength
	jump = false
