extends SceneTree
var game
func _initialize():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("check")
func check():
	game.test=true
	game.practice=true
	game.play()
	for i in 4:await process_frame
	var goal=game.cam.position-Vector3.UP*.31
	var origin=goal+Vector3.FORWARD*9.
	var health=game.hp
	game.launch_bolt(origin,goal,30,false)
	for i in 35:await process_frame
	print("Stationary damage ",health-game.hp)
	assert(health>game.hp)
	health=game.hp
	game.launch_bolt(origin,goal,30,false)
	for k in [KEY_A,KEY_SHIFT]:
		var e=InputEventKey.new()
		e.pressed=true
		e.keycode=k
		e.physical_keycode=k
		Input.parse_input_event(e)
	for i in 35:await process_frame
	print("Dash position ",game.motor.position," damage ",health-game.hp)
	assert(game.hp>=health)
	quit()
