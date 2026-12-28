extends SceneTree
var game
func _initialize():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("walk")
func tick(n):
	for i in n:await process_frame
func snap(name):
	root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../../work/"+name+".jpg"),.96)
func view(p,q,id):
	game.cam.position=p
	game.warp_camera()
	game.cam.look_at(q)
	await tick(4)
	snap(id)
func walk():
	game.practice=true
	game.test=true
	game.play()
	await tick(7)
	snap("spawn5")
	await view(Vector3(27,1.55,-25),Vector3(35,1.77,-24),"window5")
	await view(Vector3(-25,1.55,15),Vector3(-27,2,-5),"street5")
	for i in 2:
		var g=game.guards[i]
		var at=g.node.position
		await view(at+Vector3(.34,1.55,3.55),at+Vector3.UP*1.35,"ward"+str(i))
		await tick(1)
		snap("hold"+str(i))
		await view(g.node.position+Vector3(1.,1.55,2.24),g.node.position+Vector3.UP*1.91,"face"+str(i))
	var hex=game.units.filter(func(a):return a.kind==1)[0]
	await view(hex.node.position+Vector3(1,1.55,3.61),game.pos(hex),"hex5")
	var watch=game.units.filter(func(a):return a.kind==0 and a.side<0)[0]
	await view(watch.node.position+Vector3(.4,1.55,2.71),game.pos(watch),"watch5")
	quit()

