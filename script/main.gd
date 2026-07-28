extends Node
#the node this script attaches to, yes its called a node cuz its just a basic node
#this is the main scene anyway, its just here to sticht up every other scene

var stump_scene = preload("res://scene/stump.tscn")
#like this stump scene variabel that im pretty sure can be called stump but sure
#anyway this variable value is the preload of the stump scene we made on the other scene
var rock_scene = preload("res://scene/rock.tscn")
#same but rock
var barrel_scene = preload("res://scene/barrel.tscn")
var bird_scene = preload("res://scene/bird.tscn")
#same but barrel and bird
var obstacle_types := [stump_scene,rock_scene,barrel_scene]
#and after putting each scene inside a variable, then we put each variable into an array and
#and give the array to be the value of a variable, why you may ask??
#this way when dropping them to the game, instead of instancing them every time we could just pick them up
#from this array , not to mention this makes randomness easy since data within array can be picked randomly easily
var obstacles : Array
#and for this obstacles variable IS the variable being put on the game window
#so the obstacles type array will be randomized and then the result will be picked and
#and put into this obstacles array, which goes as far as the player gameplay is
var bird_heights := [200,390]
#and this is the variable using px position of x and y (granted only the y part are important here,
#since the bird only spawn after certain distanc)

const DINO_START_POS := Vector2i(150,485)
#the dino start position on pixel x y
const CAM_START_POS := Vector2i(576,324)
#the camera start position, this you might need to change and redo to get them started properly
const SPEED_MODIFIER : int = 5000
#the speed modifier which will be used to change the speed based on score

var difficulty
#var difficulty which will be raised and decreased to adjust obstacles spawn amount
#idk why not put the : int here
const MAX_DIFFICLTY : int = 2
#max diff so the difficulty doesnt scale infinitely
var score : int
#var score, see why this one has : int while the diff isnt
const SCORE_MODIFIER : int = 10
#score modifier which actually used to divide instead of multiply since the score are pixel travel based
var high_score : int
#having high score as variable so we can use it to update the highscore on the hud
var speed : float
#speed as variable float since its everchanging
const START_SPEED : float = 10.0
#the start speed so you actually start moving when the game begins
const MAX_SPEED : int = 25
#max speed so you dont get too fast even if the speed is everchanging
#but why is this int if the other speed is float you ask?? since its a nice number,
#and also increasing speed using integer will make the game feel shit ngl
var screen_size : Vector2i
#screen size as vector2i since this is in 2d pixel and using integer vector2 to keep it simple
var ground_height : int
#ground height as int so its nice and steady instead of using float
var game_running : bool
#game runing as boolean true or false to set the game pause and endgame screen etc
var last_obs
#last obs being used so the obstacle , being only 4 choices , doesnt get repetitive

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	$GameOver.get_node("Button").pressed.connect(new_game)
	new_game()
#basically putting the window size into the screen size variable
#then set the ground height o be the height texture of the sprite2d on the ground node
#then if its from gameover, get the button node and connect the signal from pressed to a new game function
#but why not just use the normal _on_btton_pressed signal connect?? cuz its different scene, i think....

func new_game():
	score = 0
	show_score()
	difficulty = 0  
	game_running = false
	get_tree().paused = false
	#this is the actual new game function since _ready is only called once per game opened
	#this will also be called on restart anyway for whta this func does
	#set the score to 0, then activate show score func
	#set difficulty to 0 , set game running variable to false
	#and lastly get the scene tree, get the paused state, and set it to false, thus making it usable
	
	#delete all obstacles
	for obs in obstacles:
		obs.queue_free()
		#first we queue free the obs which is a built in method to delete nodes and its children within the game
	obstacles.clear()
	#but why clear after queue free?? its cuz the obstacles are array type of variable and if
	#if we dont clear then the array might pick up an empty array thats already cleared by queue free
	#atleast thats what i think it does, i deleted this line and the game ran normally
	
	$Dino.position = DINO_START_POS
	$Dino.velocity = Vector2i(0,0)
	$Camera2D.position = CAM_START_POS
	$Ground.position = Vector2i(0,0)
	#then since this is still the new game function, we have to set up the dino, camera, and the ground
	#the position are from dino start pos var
	#the velocity are using vector2i starting with 0 0 and incase ur asking why not jsut use start speed
	#that will be on the process since it needds to be called every frame
	#same as the ground positoin being vector2i starting with 0 0/
	#both of these just means those will use the vector2i type starting from 0 0
	#in case ur wondering, changing the numbers beside 0 0 does matter since it will shift
	#the ground position or make the dino moves before the game start which shouldve need to press ui enter
	
	#reset hud and game over screen
	$HUD.get_node("StartLabel").show()
	#then we first get into the hud node and THEN get into its children called startlabel and show that one
	$GameOver.hide()
	#and hide the gameover node
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if game_running:
		#i guess you could also call this if game_running == true or is true idk the differ
		#speed up and adjust difficulties
		speed = START_SPEED + score / SPEED_MODIFIER 
		#soo here it is, why the speed ever increasing, its pixel based so u gotta divide it properly
		if speed > MAX_SPEED:
			speed = MAX_SPEED
			#i know i said ever increase but the max speed are used for limiting it
		adjust_difficulty()
		#and this is just a helper function explained down below
		
		#generate obstacles
		generate_obs()
		#this is a proper function tho, you cant really put this here since its gonna be really messy
		
		#move dino and camera x position based on speed variable
		$Dino.position.x += speed
		$Camera2D.position.x += speed
		
		#remove obstacles that went offscreen
		for obs in obstacles:
			if obs.position.x < ($Camera2D.position.x - screen_size.x):
				remove_obs(obs)
				#of screen as it the camera2d x position - screen size x
				#the remove obs isnt built in btw, its down below
		
		#update score based on speed 
		score += speed
		show_score()
		#then activate the show score function
		
		#update ground position
		if $Camera2D.position.x - $Ground.position.x > screen_size.x * 1.5:
			$Ground.position.x += screen_size.x
	else:
		if Input.is_action_just_pressed("ui_accept"):
			game_running = true
			$HUD.get_node("StartLabel").hide()
		#so basically the ground isnt actually infinte but just twice as long as the project window
		#but after the position are like screen size x times 1.5 aka around 75% of its position
		#then we move the ground x pos by the screen size x, this way it will move like infinite ground
	#this else are for the if game is NOT running, which then we will
	#check if input is ui accept aka space or enter, then we set game running to true and hide the hud startlabel

func generate_obs():
	#generate ground obstacles
	if obstacles.is_empty() or last_obs.position.x < score + randi_range(300,500):
		#so if the obstacles array is empty (aka the start of the game)
		#or if the last obs x position are less than scor + random integer in 300-500 (cuz travel are score based)
		var obs_type = obstacle_types[randi()%obstacle_types.size()]
		#then we make inside variable called obs type which the values are
		#from the obstacle types with the random size which will be used to spawn multiple obs for difficulty
		var obs
		#and a local obs variable 
		var max_obs = difficulty + 1
		#with the local variable of max obs so it doesnt go too far beyond difficulty
		for i in range(randi()% max_obs +1):
			#so this is the for loop for obstacle amount generation
			obs = obs_type.instantiate()
			#which we will instantiate each obs , but
			var obs_height = obs.get_node('Sprite2D').texture.get_height()
			#the height will be from the sprite2d node ) incase ur wondering why not just use $Sprite2D,
			#i think its cuz u want to apply texture and get height?? idk ngl
			var obs_scale = obs.get_node('Sprite2D').scale
			#same but scale
			var obs_x : int = screen_size.x + score + 100 + (i * 100)
			var obs_y : int = screen_size.y - ground_height -(obs_height * obs_scale.y / 2) + 5
			#these obs x and y are here so that multiple obs spawn doesnt just stack on top each other
			last_obs = obs
			#and by putting obs value as the last obs variable, it can be used again 
			add_obs(obs,obs_x,obs_y)
			#then we add the obs according to its obs obsx and obsy
		#additional random change to spawn bird
		if difficulty == MAX_DIFFICLTY:
			if (randi()%2) == 0:
				obs = bird_scene.instantiate()
				var obs_x : int = screen_size.x + score + 100
				var obs_y : int = bird_heights[randi()%bird_heights.size()]
				add_obs(obs, obs_x, obs_y)
				#this is basically the bird spawner that only spawn on max difficulty
				#same x as the pervious obs, but
				#the y needs to be randomized within the bird heigh variable so its not always the same sky

func add_obs(obs, x, y):
	#the function to add obstacle using the obs as the obstacle array to take out the obs from 
	#and the x y parameter to set their position
	obs.position = Vector2i(x,y)
	#so first we set their position to the vector2i of x and y
	obs.body_entered.connect(hit_obs)
	#then when a body (which is charbody in this case) enter which is actually a signal name
	#hence the connect method activating the hit obs function we built
	add_child(obs)
	#then add the obs as the child of this node so it can be used
	obstacles.append(obs)
	#and then append the obs to the obstacles variably which is an array


func remove_obs(obs):
	obs.queue_free()
	obstacles.erase(obs)
	#soo yeah this is the remove obs that both queue free and erase, which combined with the
	#the clear from above, actually cleans up the memory so its not taking more space the more game runs

func hit_obs(body):
	if body.name == 'Dino':
		game_over()
	#and a helper function to check if the charbody node called dino is the one hitting the other colls
	#this way if we were to add another char body , it wont call the game over even if it hits other colls

func show_score():
	$HUD.get_node("ScoreLabel").text = 'SCORE:' + str(score / SCORE_MODIFIER)
	#and hits is just a function that get into hud node, get its scorelabel child, and change its text

func check_high_score():
	if score > high_score:
		high_score = score
		$HUD.get_node("HighScoreLabel").text = 'HIGH SCORE : ' + str (high_score / SCORE_MODIFIER)
	#this one checks wheter scor variable is higher than hig score var, and if it is then
	#get into hud node, get its child node called high score label, set the text to be
	#the string of high score plus set to string highscore divided by score modifier

func adjust_difficulty():
	difficulty = score / SPEED_MODIFIER
	if difficulty > MAX_DIFFICLTY:
		difficulty = MAX_DIFFICLTY
	#this is basically a 'helper function' which is used so the process func isnt bloated
	#this basically set the dif to be score divided by speed modifier and
	#set the max scal for the diff using max diff var

func game_over():
	check_high_score()
	get_tree().paused = true
	game_running = false
	$GameOver.show()
	#so first activate the check hs function
	#the set the tree paused to true
	#then set the game running variable to false
	#and show the game over node
