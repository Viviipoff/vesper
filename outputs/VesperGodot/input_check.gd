extends SceneTree

var game
func _initialize():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("walkthrough")
func key(k,pressed=true):
	var event=InputEventKey.new()
	event.keycode=k
	event.physical_keycode=k
	event.pressed=pressed
	Input.parse_input_event(event)
func tap(k):
	key(k)
	key(k,false)
func mouse(p,id=1,pressed=true):
	var e=InputEventMouseButton.new()
	e.position=p*Vector2(root.size)/Vector2(1280,720)
	e.global_position=e.position
	e.button_index=id
	e.pressed=pressed
	Input.parse_input_event(e)
func click(p):
	mouse(p)
	mouse(p,1,false)

func walkthrough():
	game.practice=true
	game.test=true
	await process_frame
	click(Vector2(1111,248))
	click(Vector2(110,585))
	await process_frame
	await process_frame
	print(game.mode,game.hero,root.size);assert(game.mode=="play" and game.hero==2)
	tap(KEY_B)
	await process_frame
	await process_frame
	assert(game.mode=="market")
	click(Vector2(169,225))
	await process_frame
	await process_frame
	print(game.money, game.mode, game.bag, root.size);assert(game.money==50)
	tap(KEY_B)
	await process_frame
	await process_frame
	assert(game.mode=="play" and game.ammo==8)
	key(KEY_S)
	for i in 33:await process_frame
	key(KEY_S,false)
	key(KEY_A)
	for i in 65:await process_frame
	key(KEY_A,false)
	key(KEY_W)
	for i in 155:await process_frame
	key(KEY_W,false)
	print("Bank pickup ",game.money," / ",game.cam.position)
	assert(game.flags[0]>0)
	mouse(Vector2(640,360),2)
	for i in 20:await process_frame
	print(game.zoom);assert(game.zoom>.95)
	mouse(Vector2(640,360),2,false)
	mouse(Vector2(640,360))
	for i in 13:await process_frame
	mouse(Vector2(640,360),1,false)
	assert(game.ammo==7)
	tap(KEY_ESCAPE)
	for i in 4:await process_frame
	assert(game.mode=="pause")
	tap(KEY_ESCAPE)
	for i in 4:await process_frame
	assert(game.mode=="play")
	game.detail_mode=true
	game.tune()
	for i in 12:await process_frame
	print('Controls passed, detail mode active ',game.cam.environment.ssao_enabled)
	quit()







