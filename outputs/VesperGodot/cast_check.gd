extends SceneTree
var game
func _initialize():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("run")

func capture(id):
	for j in 9:await process_frame
	root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../"+id+".jpg"),.95)

func run():
	game.test=true
	game.practice=true
	await capture("Company")
	game.test=false
	game.set_process(false)
	game.set_physics_process(false)
	for h in 11:
		game.mode="select"
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.position=game.cast_rect(h).get_center()
		click.pressed=true
		game._input(click)
		assert(game.hero==h and game.kit==game.HEROES[h])
		game.test=true
		game.play()
		for j in 6:await process_frame
		game.test=false
		game.cam.position=Vector3(0,1.55,3.)
		game.warp_camera()
		var foe=game.spawn(-1,0,0,-8)
		foe.hp=950.
		foe.max=950.
		game.cam.look_at(game.pos(foe))
		game.update_player(.02)
		game.canal.sync(true)
		game.hud.queue_redraw()
		await capture("Kit"+str(h))
		game.fire()
		game.arts.tick(.1)
		game.practice=false
		game.test=true
		game.power(1)
		if h==4:game.hp=45.
		game.power(2)
		if h==4:assert(game.hp>45.)
		if h==8:assert(game.boost>0)
		if h==7:assert(game.arts.intercept(Vector3.ZERO,game.motor.position+Vector3.UP-game.cam.basis.z*4.))
		game.charge=100.
		game.power(3)
		assert(game.charge<100.)
		for frame in 24:
			game.elapsed+=.04
			game.skill_tick(.04)
			game.brains(.04)
			game.advance_bolts(.04)
		if h in [5,6]:assert(game.arts.missiles.is_empty())
		if h==4:assert(game.arts.stopped(foe.node.position))
		if h==9:assert(game.units.filter(func(a):return a.side>0 and a.kind==0).size()>=5)
		game.hud.queue_redraw()
		await capture("Ultimate"+str(h))
		game.mode="market"
		game.hud.queue_redraw()
		await process_frame
		game.mode="play"
		for frame in 320:game.skill_tick(.05)
		assert(game.arts.zones.is_empty())
		game.practice=true
		print("CAST PASS ",h)
	quit()
