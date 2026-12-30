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
	var s=g.story
	s.seen=false
	s.intro=0.
	g.cam.position=s.atlas.sites[0]+Vector3.UP*1.55
	g.warp_camera()
	for i in 4:await process_frame
	g.practice=DisplayServer.get_name()=="headless"
	g.test=true
	var key=InputEventKey.new()
	key.keycode=KEY_T
	key.physical_keycode=KEY_T
	key.pressed=true
	g._input(key)
	var race=s.ascent
	assert(race.site==0)
	var walk=InputEventKey.new()
	walk.physical_keycode=KEY_W
	walk.pressed=true
	Input.parse_input_event(walk)
	var peak=0.
	for frame in 800:
		await physics_frame
		if race.site<0:break
		var goal=race.targets[race.next].position
		var dir=goal-g.motor.position
		dir.y=0.
		peak=maxf(peak,g.motor.position.y)
		g.cam.look_at(goal)
		if dir.length()<.1:g.cam.rotation.y=0.
		if frame==75 and DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../ascension.jpg"),.96)
	walk.pressed=false
	Input.parse_input_event(walk)
	print("RUN ",race.next," peak ",peak," time ",race.time)
	assert(race.next==6)
	for i in 100:await process_frame
	print("ASCENT LIVE PASS")
	quit()
