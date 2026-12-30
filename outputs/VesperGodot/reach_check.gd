extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	set_meta("district",0)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.test=true
	g.practice=true
	g.play()
	var s=g.story
	s.seen=true
	g.cam.position=s.boss.home+Vector3(0,1.55,3.)
	g.warp_camera()
	g.cam.look_at(s.boss.home+Vector3.UP*1.55)
	var hp=s.boss.hp
	g.punch()
	print("MELEE ",hp-s.boss.hp)
	assert(s.boss.hp<hp)
	var start=Vector3(0,160,100)
	g.cam.position=start
	g.warp_camera()
	g.cam.look_at(start+Vector3.FORWARD)
	g.solid(start+Vector3.FORWARD*200.,Vector3(8,12,1))
	await physics_frame
	await physics_frame
	g.test=false
	g.practice=false
	g.grapple()
	print("TRAVEL ",g.hook_goal,g.cam.position,g.tether,g.mode,g.is_processing(),g.dash)
	assert(g.tether>0.)
	for frame in 600:
		await physics_frame
		if frame%150==0:print("TRAVEL ",g.motor.position,g.tether,g.mode,g.dead,g.is_processing())
		if g.tether<=0.:break
	print("TRAVEL ",start.distance_to(g.motor.position))
	assert(start.distance_to(g.motor.position)>196.)
	print("REACH PASS")
	quit()