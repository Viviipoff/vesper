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
	g.damage(s.boss,50000,true)
	s.tick(.01)
	s.seen=false
	s.intro=0.
	s.duel.choose(g,KEY_1)
	g.test=false
	g.practice=false
	g.notice=0.
	g.banner=0.
	var gate=s.atlas.gates[0][1]
	var forward=-gate.global_basis.z
	g.cam.position=gate.position-forward*17.+Vector3.UP*2.
	g.warp_camera()
	g.cam.look_at(gate.position+forward*20.)
	g.vy=-1.
	var key=InputEventKey.new()
	key.physical_keycode=KEY_SPACE
	key.pressed=true
	Input.parse_input_event(key)
	await process_frame
	g.jump_buffer=0.
	g.want_vault=0.
	var distance=g.motor.position
	var flying=false
	for i in 260:
		await physics_frame
		if s.atlas.combo>0:break
		if s.sail.opened:flying=true
		if i==135 and DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../planeur.jpg"),.96)
	key.pressed=false
	Input.parse_input_event(key)
	await physics_frame
	await physics_frame
	print("SAIL ",flying," distance ",g.motor.position.distance_to(distance)," combo ",s.atlas.combo," reserve ",s.sail.reserve)
	assert(flying and not s.sail.opened and s.atlas.combo>=1)
	print("FLIGHT PASS")
	quit()
