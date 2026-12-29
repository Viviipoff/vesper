extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.test=true
	g.practice=true
	g.play()
	g.set_physics_process(false)
	g.solid(Vector3(2,5,16),Vector3(1,10,5))
	g.cam.position=Vector3(0,4.55,16)
	g.warp_camera()
	await physics_frame
	g.motor.velocity=Vector3(25,0,0)
	for i in 45:
		g.motor.move_and_slide()
		if g.motor.is_on_wall():break
	assert(g.motor.is_on_wall())
	g.jets=0
	g.jumps=0
	g.grace=0.
	g.jump_buffer=.1
	g._physics_process(.008)
	assert(g.jets==1 and g.jumps==1 and g.vy>10 and g.locomotion.x<0)
	print("WALL PASS")
	quit()
