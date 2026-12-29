extends SceneTree
var g
func _initialize():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	call_deferred("run")
func shot(id):
	for j in 10:await process_frame
	root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../"+id+".jpg"),.96)
func run():
	g.test=true
	g.practice=true
	g.hero=10
	g.kit=g.HEROES[10]
	g.play()
	await shot("Departure")
	g.clean_view=true
	await shot("Skyline")
	for i in range(1,20):
		g.cam.position=g.ridge.ROUTE[i]+Vector3.UP*1.55
		g.warp_camera()
		if g.ridge.locked():
			g.ridge.tick(.01)
			assert(g.ridge.stage==i)
			for a in g.ridge.patrol:
				if a.relay==i:g.damage(a,3000,true)
		g.ridge.tick(.01)
		assert(g.ridge.stage==i+1)
		if i==7:
			g.ridge.respawn()
			await shot("Summit")
	assert(g.win_state)
	print("SKY PASS")
	quit()