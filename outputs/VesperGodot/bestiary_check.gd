extends SceneTree
func _initialize():
	change_scene_to_file("res://main.tscn")
	call_deferred("run")
func run():
	await scene_changed
	var g=current_scene
	g.test=true
	g.practice=true
	var k=InputEventKey.new()
	k.keycode=KEY_N
	k.pressed=true
	g._input(k)
	assert(g.mode=="journal")
	for i in 15:
		assert(g.journal.index==i)
		for j in 6:await process_frame
		if DisplayServer.get_name()!="headless":
			var shot=root.get_texture().get_image()
			shot.resize(800,450)
			shot.save_jpg(OS.get_environment("TEMP")+"/hunt%d.jpg"%i,.96)
		if i==5:
			k.keycode=KEY_I
			g._input(k)
			assert(g.journal.inspect)
			for j in 5:await process_frame
			if DisplayServer.get_name()!="headless":
				root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../chasse-inspection.jpg"),.96)
			g._input(k)
		k.keycode=KEY_RIGHT
		g._input(k)
	k.keycode=KEY_ESCAPE
	g._input(k)
	assert(g.mode=="select")
	g.play()
	k.keycode=KEY_N
	g._input(k)
	var freeze=g.elapsed
	await process_frame
	assert(g.mode=="journal" and g.elapsed==freeze)
	g._input(k)
	assert(g.mode=="play")
	var s=g.story
	var key=str(s.chapter*3+s.index)
	var prior=g.progress.get_value("hunts",key,0)
	for part in s.boss.parts:assert(not part.has_meta("decoration"))
	var stock=g.trophies.stock(g,s.chapter*3+s.index)
	g.damage(s.boss,100000,true)
	s.tick(.01)
	s.tick(.01)
	assert(g.progress.get_value("hunts",key,0)==prior+1)
	assert(g.trophies.stock(g,0)==stock+1)
	k.keycode=KEY_N
	g._input(k)
	assert(g.journal.index==1)
	g._input(k)
	assert(g.mode=="play")
	print("BESTIARY PASS")
	quit()
