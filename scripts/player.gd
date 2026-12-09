extends CharacterBody2D
@onready var _1: TextureProgressBar = $"CanvasLayer/1"
@onready var animated_sprite_2d_2: AnimatedSprite2D = $AnimatedSprite2D2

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
var jumped = false
var is_jumping = false
func _ready() -> void:
	_1.max_value = health
	animated_sprite_2d_2.visible = false
func _physics_process(delta: float) -> void:
	if not dead:
		get_input()
		set_movement(delta)
		move_and_slide()
		_1.value = health
		if health < 1:
			die()
		else:
			animate()


func animate():
	if direction > 0:
		animated_sprite_2d.flip_h = false
	elif direction < 0:
		animated_sprite_2d.flip_h = true
	if not is_busy and not is_jumping:
		if direction:
			animated_sprite_2d.play("walk")
		else:
			animated_sprite_2d.play("default")
		if velocity.y > 0:
			animated_sprite_2d.play("fall")
		elif velocity.y < 0:
			animated_sprite_2d.play("air")
		if jumped:
			animated_sprite_2d.play("jump")
			jumped = false
			is_jumping = true
			await animated_sprite_2d.animation_finished
			is_jumping = false
	if hurt:
		animated_sprite_2d.play("hit")
		is_busy = true
		hurt = false
		await animated_sprite_2d.animation_finished
		is_busy = false



func die():
	dead = true
	velocity = Vector2.ZERO
	animated_sprite_2d.play("die")
	animated_sprite_2d_2.visible= true
	animated_sprite_2d_2.play("default")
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
		jumped = true
	jump = false
