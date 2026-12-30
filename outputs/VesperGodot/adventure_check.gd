extends SceneTree
var sheet=Image.create(1200,1125,false,Image.FORMAT_RGB8)
func _initialize():
	call_deferred("run")

func run():
	for chapter in 5:
		set_meta("district",chapter)
		var g=load("res://main.tscn").instantiate()
		root.add_child(g)
		g.test=true
		g.practice=true
		g.play()
		g.set_process(false)
		var s=g.story
		assert(s.chapter==chapter)
		if DisplayServer.get_name()!="headless" and chapter==0:
			s.seen=false
			g.update_player(.016)
			var site=s.atlas.sites[0]
			g.cam.position=site+Vector3(0,6,26)
			g.cam.look_at(site+Vector3.UP*5)
			g.hud.queue_redraw()
			for k in 5:await process_frame
			root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../voyage.jpg"),.94)
			s.seen=true
		for p in s.atlas.sites:
			g.cam.position=p+Vector3.UP*1.55
			var money=g.money
			s.tick(.01)
			s.tick(.01)
			assert(g.money==money+180)
		assert(s.atlas.found.size()==4)
		for j in 3:
			var a=s.boss
			g.cam.position=a.home+Vector3(0,1.55,18)
			g.warp_camera()
			g.update_player(.016)
			g.cam.look_at(g.pos(a))
			s.intro=0.
			if DisplayServer.get_name()!="headless":
				g.clean_view=true
				g.gun.hide()
				g.cam.position=a.home+Vector3(0,7,23)
				g.cam.look_at(a.home+Vector3.UP*6)
				g.hud.queue_redraw()
				for frame in 4:await process_frame
				var img=root.get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				img.resize(400,225)
				sheet.blit_rect(img,Rect2i(0,0,400,225),Vector2i(j*400,chapter*225))
				g.clean_view=false
				g.gun.show()
				g.cam.position=a.home+Vector3(0,1.55,18)
				g.cam.look_at(g.pos(a))
			s.arena.theatre.remaining=0.
			s.arena.theatre.hazard(s,.1)
			assert(s.arena.theatre.cycle==1)
			a.hp=a.max*.4
			a.cd=0
			s.think(a,.01)
			assert(a.awakened)
			for volley in 2:
				a.cd=0
				var count=g.bolts.size()+s.warnings.size()
				s.think(a,.01)
				assert(g.bolts.size()+s.warnings.size()>count)
			a.regalia.animate(a,1.)
			if DisplayServer.get_name()!="headless" and chapter==0:
				g.hud.queue_redraw()
				for k in 5:await process_frame
				root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../refonte%d.jpg"%j),.94)
			g.damage(a,50000,true)
			s.tick(.01)
			assert(s.index==j+1)
			assert(not s.triumph.fragments.is_empty())
			s.triumph.tick(g,1.81)
			assert(s.triumph.fragments.is_empty())
		print("PHASE PASS ",chapter)
		g.queue_free()
		await process_frame
	if DisplayServer.get_name()!="headless":sheet.save_jpg(ProjectSettings.globalize_path("res://../../arenes.jpg"),.94)
	quit()
