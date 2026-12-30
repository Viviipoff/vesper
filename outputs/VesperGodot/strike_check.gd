extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var sheet=Image.create(1080,1015,false,Image.FORMAT_RGB8)
	for chapter in 5:
		set_meta("district",chapter)
		var g=load("res://main.tscn").instantiate()
		root.add_child(g)
		g.test=true
		g.practice=true
		g.play()
		g.set_process(false)
		var s=g.story
		for j in 3:
			s.triumph.reset()
			g.gun.show()
			var boss=s.boss
			g.cam.position=boss.home+Vector3(2,1.55,17)
			g.warp_camera()
			g.update_player(.016)
			g.cam.look_at(boss.home+Vector3.UP*3.4)
			boss.delay=0.
			boss.cd=3.
			for frame in 75:
				g.elapsed+=1./60.
				s.think(boss,1./60.)
				if boss.action=="coil" and boss.clock>.78*boss.duration:break
			assert(boss.action=="coil" and is_instance_valid(boss.zone))
			g.hud.queue_redraw()
			for i in 6:await process_frame
			var img=root.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			if chapter==3 and j==2:img.save_jpg(ProjectSettings.globalize_path("res://../../poing.jpg"),.96)
			img.resize(360,203,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(img,Rect2i(0,0,360,203),Vector2i(j*360,chapter*203))
			if j==0:
				g.clean_view=true
				g.gun.hide()
				g.cam.position=boss.home+Vector3(17,45,91)
				g.cam.look_at(boss.home+Vector3.UP*9.)
				g.hud.queue_redraw()
				for i in 5:await process_frame
				var vista=root.get_texture().get_image()
				vista.save_jpg(ProjectSettings.globalize_path("res://../../arene-%d.jpg"%chapter),.95)
				g.clean_view=false
			g.damage(boss,50000,true)
			s.tick(.01)
		g.queue_free()
		await process_frame
	sheet.save_jpg(ProjectSettings.globalize_path("res://../../attaques.jpg"),.96)
	print("STRIKE PASS")
	quit()