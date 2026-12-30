extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	for chapter in [1,2]:
		set_meta("district",chapter)
		var g=load("res://main.tscn").instantiate()
		root.add_child(g)
		g.test=true
		g.practice=true
		g.play()
		g.set_process(false)
		g.story.seen=true
		g.update_player(.016)
		for j in 2:
			var p=g.story.ROUTES[chapter][j]
			g.cam.fov=76
			g.cam.position=p+Vector3(4,2,13)
			g.cam.look_at(p+Vector3.UP*2 if j==0 else g.story.arena.roof(g.story,j,1,0)-Vector3.UP*1.7)
			g.hud.queue_redraw()
			for i in 6:await process_frame
			root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../vue%d%d.jpg"%[chapter,j]),.95)
		var origin=g.cam.position
		var ray=g.cam.project_ray_normal(Vector2(1210,284))
		for node in g.find_children("*","GeometryInstance3D",true,false):
			var bounds=node.global_transform*node.get_aabb()
			if bounds.size.y<20 or bounds.intersects_ray(origin,ray)==null:continue
			if node is MultiMeshInstance3D:
				var mm=node.multimesh
				for i in mm.instance_count:
					var box=node.global_transform*mm.get_instance_transform(i)*mm.mesh.get_aabb()
					if box.size.y>20 and box.intersects_ray(origin,ray)!=null:print("HIT ",mm.mesh.get_class(),box)
			else:print("HIT ",node.name,bounds)
		g.queue_free()
		await process_frame
	print("PASS")
	quit()