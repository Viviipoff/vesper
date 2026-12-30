extends SceneTree

func _initialize():
	change_scene_to_file("res://main.tscn")
	call_deferred("run")

func run():
	await scene_changed
	var g=current_scene
	g.test=true
	g.practice=true
	g.play()
	g.test=false
	g.practice=false
	var boss=g.story.boss
	boss.stun=5.
	g.cam.position=boss.home+Vector3(0,1.55,14)
	g.warp_camera()
	await physics_frame
	g.cam.look_at(boss.gem.global_position)
	g.grapple()
	assert(g.tether>0.)
	var peak=0.
	var launched=false
	for i in 160:
		await physics_frame
		peak=maxf(peak,g.motor.position.y)
		if not launched and g.motor.position.y>3. and (g.motor.position-boss.home).slide(Vector3.UP).length()<4.:
			g.punch()
			launched=g.story.duel.falling
		if launched and g.motor.is_on_floor():break
	print("LIVE peak ",g.motor.position," ",launched," ",g.story.duel.falling," ",peak," damage ",boss.max-boss.hp)
	assert(launched and not g.story.duel.falling and boss.hp<boss.max)
	print("FLIGHT PASS")
	quit()
