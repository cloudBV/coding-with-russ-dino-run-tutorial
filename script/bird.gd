extends Area2D
#node used attached to this script , why area body instead of charabody or rigit body?
#its cuz this is just a 'glorified obstacles' in which you stamp a sprite and collision
#and make it so if ur character body node hits it, 'something' happens 
#which in this case, end the game, you could also use this for bonus and stuff

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
#no im not gonna delete the built in function

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.x -= get_parent().speed / 2
	#to give the illusion of flying towards us
	#basically every frame change this bird horizontal aka x position to be the
	#the speed from the parent node divided by 2
	#the speed btw are from the main node so yes this is basically using the
	#get parent to look into the parent node (which idk why not use get tree instead especially since
	#since the bird isnt even a child of the main node)
	#and takes the variable named speed which btw the values are a float between 10 - 25 depending on score on dino
