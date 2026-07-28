extends CharacterBody2D
#the node type this script attaches to

const GRAVITY : int = 4200
#variable used for gravity of the dino
const JUMP_SPEED : int = -1800
#variable used for the jump speed , negative cuz its going up

func _physics_process(delta: float) -> void:
	#built in function in godot , like process it runs every frame
	velocity.y += GRAVITY * delta
	#first we set up the velocity for vertical movement aka falling to be gravity times delta
	#so basically delta is used here so either in 60 , 120 or 240 fps it will ran the same
	#and this means every delta, you will be pulled down by 4200 (gravity value) pixel
	if is_on_floor():
		#is on floor is a built in godot function that are self explanatory
		if not get_parent().game_running:
			$AnimatedSprite2D.play("idle")
			#this is running while game isnt running
			#aka if get_parent().game_running == false
			#'but if its the same then why not just use the == false??' i genuinly also dont know why
		else:
			#else aka when the game is running then ran EVERYTHING WITHIN THIS INDENTED CODE
			$RunCol.disabled = false
			#so first you turn on the collsion for running 
			if Input.is_action_pressed("ui_accept"):
				velocity.y += JUMP_SPEED
				$JumpSound.play()
				#then if you press ui accept which is the built in godot for space or enter
				#it will increase ur velocity y by jump speed which throws u upwards
				#and play the jumpsound from audiostreamplayer node in ine scene
			elif Input.is_action_pressed("ui_down"):
				$AnimatedSprite2D.play("duck")
				$RunCol.disabled = true
				#elif aka else if since this is like the second option, if you press ui down
				#it will set the animated sprite to play the animation called duck
				#and turn of the running collision
				#and before you ask 'but this doesnt enable the duck collision'
				#yes its because the duck colls is always on and never turned off
				#its basically running colls but shorter so it doesnt need to be turned off
			else:
				$AnimatedSprite2D.play("run")
				#else aka if ui accept and ui down isnt pressed, you play the animation called run
			#this is the end of the else for the if not get parent game running
	else:
	#and this is the else for if chara is NOT on floor aka where to put the jump animation
		$AnimatedSprite2D.play('jump')
	move_and_slide()
	#this move and slide is also a built in godot function to be put preferably at the end of physic process func
	#if u delete this, the game runs normally but the chara basically unafected by gravity and physic basically
