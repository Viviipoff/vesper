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
	g.practice=false
	g.test=false
	var a=s.boss
	g.cam.position=a.home+Vector3(0,1.55,20)
	g.warp_camera()
	var start=a.node.position
	var travel=0.
	var lunges=0
	var key=InputEventKey.new()
	key.physical_keycode=KEY_D
	key.pressed=true
	Input.parse_input_event(key)
	# Allow a final reload at lower render rates, with the same victory criteria.
	for i in 20*Engine.physics_ticks_per_second:
		await physics_frame
		if i==54:
			key.pressed=false
			Input.parse_input_event(key)
		if a.hp<=0:break
		g.cam.look_at(a.gem.global_position)
		g.trigger=true
		travel+=start.distance_to(a.node.position)
		start=a.node.position
		if a.action=="rush" or a.action=="dive":lunges+=1
		if a.action=="rush" and a.node.position.distance_to(g.cam.position)<6.:g.parry()
	g.stop_shooting()
	print("COMBAT time ",g.elapsed," hits ",g.connects," shots ",g.fired," boss hp ",a.hp," distance ",travel," phase ",a.awakened," rush frames ",lunges," player hp ",g.hp)
	assert(a.hp<=0 and g.fired>0 and travel>1. and a.awakened and lunges>0)
	for i in 250:
		await physics_frame
		if i==73 and DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../victoire.jpg"),.96)
	assert(s.index==1 and s.triumph.fragments.is_empty())
	print("COMBAT PASS")
	quit()
