extends SceneTree
var g
func _initialize():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	call_deferred("run")
func shot(id):
	g.hud.queue_redraw()
	for i in 12:await process_frame
	root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../"+id+".jpg"),.96)
func run():
	g.test=true
	g.practice=true
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=KEY_K
	g._input(e)
	assert(g.hero==10)
	await shot("Scout")
	g.play()
	g.set_process(false)
	g.set_physics_process(false)
	g.cam.position=Vector3(0,1.55,7)
	g.warp_camera()
	g.update_player(.02)
	g.canal.sync(true)
	await shot("Merlin")
	g.zoom=1.
	g.update_player(0.)
	g.cam.fov=52.
	g.canal.sync(true)
	await shot("Sight")
	g.power(1)
	g.jets=0
	g.power(2)
	assert(g.jets==2)
	g.charge=100.
	g.power(3)
	g.fire()
	assert(g.arts.ultimate>0)
	print("FLIGHT PASS")
	quit()