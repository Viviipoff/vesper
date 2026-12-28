extends SceneTree
var game
func _initialize():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("run")
func press(x,y,down):
	var ev=InputEventMouseButton.new()
	ev.button_index=1
	ev.pressed=down
	ev.position=Vector2(x,y)*Vector2(root.size)/Vector2(1280,720)
	Input.parse_input_event(ev)
func run():
	game.practice=false
	game.test=false
	await process_frame
	press(112,586,true)
	press(112,586,false)
	for i in 18:await process_frame
	press(640,360,true)
	press(640,360,false)
	for i in 15:await process_frame
	print("Tap fired ",game.fired," locked ",game.click_lock)
	press(640,360,true)
	for i in 32:await process_frame
	press(640,360,false)
	print("Held total ",game.fired, " ammo ",game.ammo," mode ",game.mode," capture ", Input.mouse_mode," hits ",game.connects);assert(game.fired>=5 and game.connects>0)
	quit()


