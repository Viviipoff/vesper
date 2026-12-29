extends SceneTree
var g
func _initialize():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	call_deferred("run")
func press(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=true
	g._input(e)
func run():
	g.test=true
	g.practice=true
	g.play()
	g.set_physics_process(false)
	await physics_frame
	var passed=0
	for i in range(1,20):
		g.ridge.stage=i
		g.ridge.checkpoint=i-1
		g.ridge.respawn()
		var p=g.ridge.ROUTE[i]
		var best=100.
		for frame in 345:
			var dir=p-g.motor.position
			dir.y=0.
			if dir.length()>.1:
				g.cam.rotation.y=atan2(-dir.x,-dir.z)
			if frame==4:press(KEY_SPACE)
			if frame==39 or frame==98:press(KEY_SHIFT)
			if frame==151 and p.y>g.motor.position.y:press(KEY_SPACE)
			g._physics_process(1./120.)
			g.cam.position=g.motor.position+Vector3.UP*1.55
			best=minf(best,g.motor.position.distance_to(p+Vector3.UP*.45))
			if best<3.55:break
		if best<3.55:passed+=1
		else:print("MISS ",i," delta ",g.motor.position-p," best ",best)
	print("PASS ",passed," of 19")
	quit()
