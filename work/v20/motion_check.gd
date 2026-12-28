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
func walk():
	game.practice=true
	game.test=true
	game.play()
	for i in 12:await process_frame
	key(KEY_SPACE)
	var peak=0.
	var start=Time.get_ticks_msec()
	for i in 60:
		await process_frame
		peak=max(peak,game.motor.position.y)
	key(KEY_SPACE,false)
	print("Jump ",peak," landing ",game.motor.position.y," fps ",60000./(Time.get_ticks_msec()-start)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	key(KEY_D)
	key(KEY_SHIFT)
	for i in 28:await process_frame
	key(KEY_SHIFT,false)
	print("dash into crate ",game.motor.position)
	key(KEY_W)
	for i in 43:await process_frame
	print("slide ",game.motor.position)
	key(KEY_W,false)
	key(KEY_D,false)
	game.cam.position=Vector3(0,1.55,3)
	game.warp_camera()
	var victim=game.units.filter(func(a):return a.side<0 and a.kind==1)[0]
	game.cam.look_at(game.pos(victim))
	key(KEY_CTRL)
	for i in 12:await process_frame
	key(KEY_CTRL,false)
	print("Target hits ",game.connects," shots ",game.fired," remaining ",game.ammo)
	quit()

