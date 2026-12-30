extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var sheet=Image.create(960,1350,false,Image.FORMAT_RGB8)
	for chapter in 5:
		set_meta("district",chapter)
		var g=load("res://main.tscn").instantiate()
		root.add_child(g)
		g.test=true
		g.practice=true
		g.play()
		g.set_process(false)
		g.clean_view=true
		g.gun.hide()
		for j in 2:
			var p=g.story.ROUTES[chapter][j]
			g.cam.fov=65 if j==0 else 76
			g.cam.position=p+Vector3(-5,1.55,17) if j==0 else p+Vector3(4,2,13)
			g.cam.look_at(p+Vector3(4,5,0) if j==0 else g.story.arena.roof(g.story,j,1,0)-Vector3.UP*1.7)
			g.hud.queue_redraw()
			for i in 6:await process_frame
			var img=root.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			var folder=ProjectSettings.globalize_path("res://../../Vesper-Portfolio/")
			DirAccess.make_dir_recursive_absolute(folder)
			var label=["Serres","Port-Azur","Halles","Beffroi","Berceau"][chapter]
			var result=img.save_png(folder+label+str(j+1)+".png")
			assert(result==OK)
			img.resize(480,270,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(img,Rect2i(0,0,480,270),Vector2i(j*480,chapter*270))
		g.queue_free()
		await process_frame
	sheet.save_jpg(ProjectSettings.globalize_path("res://../../architecture.jpg"),.96)
	print("ART PASS")
	quit()
