extends SceneTree
func _initialize():
	call_deferred("run")

func press(g,key):
	var e=InputEventKey.new()
	e.keycode=key
	e.pressed=true
	g._input(e)

func run():
	for chapter in 5:
		set_meta("district",chapter)
		var g=load("res://main.tscn").instantiate()
		root.add_child(g)
		g.test=true
		g.practice=true
		g.play()
		var s=g.story
		press(g,KEY_M)
		var t=g.elapsed
		for i in 3:await process_frame
		assert(g.mode=="chart" and g.elapsed==t)
		press(g,KEY_DOWN)
		assert(s.chart.selected==0)
		press(g,KEY_ENTER)
		assert(g.mode=="chart")
		s.atlas.found.append(0)
		press(g,KEY_ENTER)
		assert(g.mode=="chart")
		s.seen=false
		if chapter==0 and DisplayServer.get_name()!="headless":
			g.hud.queue_redraw()
			for k in 4:await process_frame
			root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../carte.jpg"),.96)
		for j in 4:
			if j>0:
				press(g,KEY_M)
				s.atlas.found.append(j)
				for k in j+1:press(g,KEY_DOWN)
			press(g,KEY_ENTER)
			assert(g.mode=="play" and g.cam.position.distance_to(s.atlas.sites[j])<2.)
			for wall in g.blocks:
				assert(not wall.grow(.4).has_point(g.cam.position))
		print("CHART PASS ",chapter)
		g.queue_free()
		await process_frame
	quit()
