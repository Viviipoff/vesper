extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	set_meta("district",0)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.test=true
	g.practice=true
	g.play()
	g.set_process(false)
	g.gun.hide()
	g.clean_view=true
	var p=g.story.ROUTES[0][1]
	g.cam.position=p+Vector3(4,1.3,13)
	g.cam.look_at(p+Vector3(6,0,6))
	g.hud.queue_redraw()
	for i in 45:await process_frame
	for enabled in [true,false,true]:
		for child in g.get_children():
			if child is MultiMeshInstance3D and child.material_override==g.grove.surfaces[4]:child.visible=enabled
		for i in 14:await process_frame
		var samples=[]
		for i in 100:
			var start=Time.get_ticks_usec()
			await process_frame
			samples.append((Time.get_ticks_usec()-start)*.001)
		samples.sort()
		print("MEASURE grass=",enabled," median_ms=",samples[50]," p95=",samples[94]," primitives=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	var photo=root.get_texture().get_image()
	photo.save_jpg(ProjectSettings.globalize_path("res://../../prairie.jpg"),.96)
	photo.resize(720,405,Image.INTERPOLATE_LANCZOS)
	photo.save_jpg(ProjectSettings.globalize_path("res://../../prairie-preview.jpg"),.94)
	quit()