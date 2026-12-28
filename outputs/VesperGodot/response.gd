extends SceneTree
var game
func _initialize():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("walk")
func key(k,d=true):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.keycode=k
	e.pressed=d
	Input.parse_input_event(e)
func run(k):
	var time=0.
	for i in 60:
		await physics_frame
		time+=1./120
		if (k==1 and game.locomotion.z< -7.25) or (k==2 and game.locomotion.z>7.25) or (k==3 and game.locomotion.length()<.05):
			print(k,"  ms to target ",roundi(time*1000)," position ",game.motor.position)
			return
func walk():
	game.practice=true
	game.test=true
	game.play()
	for i in 10:await physics_frame
	key(KEY_W)
	await run(1)
	key(KEY_W,false)
	key(KEY_S)
	await run(2)
	key(KEY_S,false)
	await run(3)
	quit()
