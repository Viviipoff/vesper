extends SceneTree
var game
func _initialize():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("check")

func shot(id):
	for i in 12:await process_frame
	root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../"+("Grove-" if game.wild else "")+id+".jpg"),.96)

func check():
	game.test=true
	game.practice=true
	game.play()
	await shot("After-Rain")
	game.cam.position=Vector3(0,1.55,9)
	game.warp_camera()
	game.cam.look_at(Vector3(0,2.,-12))
	await shot("Broadway")
	if not game.wild:
		game.clean_view=true
		await shot("Midnight")
		game.clean_view=false
	if game.wild:
		game.cam.position=Vector3(-34,1.75,43)
		game.warp_camera()
		game.cam.look_at(Vector3(-57,6,0))
		await shot("Lake")
		game.clean_view=true
		await shot("Vista")
		game.clean_view=false
	game.set_process(false)
	game.ammo-=1
	game.time_reload()
	game.reload_time=.52
	game.time_reload()
	assert(game.ammo==game.capacity() and game.primed==3)
	game.primed=0
	var life=game.hp
	game.parry()
	game.launch_bolt(game.cam.position-Vector3.UP*.1,game.cam.position,20,false)
	game.advance_bolts(.005)
	assert(game.hp==life and game.primed==2)
	if game.wild:
		game.cam.position=game.grove.gates[0]
		game.grove.travel(.04)
		assert(game.cam.position.x< -50)
		game.cam.position=game.grove.SPRING+Vector3.UP*1.55
		var limit=game.maximum
		for i in 145:game.grove.lake_trial(.05)
		assert(game.maximum==limit+85 and game.charge==100.)
		game.cam.position=Vector3(0,1.55,9)
		game.warp_camera()
		game.cam.look_at(Vector3(0,9.8,-6))
		await physics_frame
		game.grapple()
		assert(game.tether>0.)
	print("COMBAT PASS")
	game.reset()
	game.play()
	for i in 16:
		var mob=game.spawn(-1,0,2,-3)
		var before=mob.hp
		var cash_before=game.money
		game.damage(mob,10,true)
		assert(is_equal_approx(before-mob.hp,10.*(1.+.085*(game.rank-1))*(1.+.02*mini(i,15))))
		game.damage(mob,9999,true)
		assert(game.money-cash_before==(336 if i==4 else 86))
		game.damage(mob,9999,true)
		assert(game.kills==i+1)
		assert(game.hunt_bonus()==mini(30,(i+1)*2))
	for i in [1,0]:
		game.guards[i].hp=0
		game.cam.position=game.rings[i].position
		var cash=game.money
		game.ward_tick(2.1)
		assert(game.claimed[i] and game.money-cash==(390 if i else 890))
	game.holds[1]=0.
	game.cam.position=game.rings[1].position
	var balance=game.money
	game.ward_tick(2.1)
	assert(game.money-balance==390)
	game.reset()
	assert(game.hunt_bonus()==0 and not game.claimed.has(true))
	print("HUNT PASS")
	quit()
