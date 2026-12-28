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
func tick(n):
	for i in n:await process_frame
func start(p,angle):
	game.cam.position=p
	game.cam.rotation.y=angle
	game.warp_camera()
	await tick(4)
func walk():
	game.practice=true
	game.test=true
	game.play()
	for k in [-1,1]:
		await start(Vector3(k*3.,1.55,25.9),-k*PI*.461)
		key(KEY_W)
		await tick(16)
		key(KEY_C)
		await tick(6)
		key(KEY_C,false)
		await tick(106)
		key(KEY_W,false)
		print("gate ",game.motor.position)
		assert(abs(game.motor.position.x)>20.)
	await start(Vector3(33.91,1.55,4.),0)
	key(KEY_W)
	key(KEY_D)
	await tick(12)
	key(KEY_SPACE)
	await tick(37)
	print("Wall ride ",game.motor.position," clock ",game.glide," lean ",game.glide_side)
	key(KEY_SPACE,false)
	await tick(1)
	key(KEY_SPACE)
	await tick(6)
	print("Rebound ",game.motor.position," vertical ",game.vy)
	quit()
