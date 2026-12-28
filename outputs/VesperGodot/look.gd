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
func walk():
	game.practice=true
	game.test=true
	game.play()
	await tick(9)
	snap("center4")
	for i in 2:
		var k=game.signs[i]
		game.cam.position=Vector3(k*4.,1.55,24.)
		game.warp_camera()
		game.cam.rotation.y=-k*PI/2
		await tick(5)
		snap("gate"+str(i))
		game.cam.position=Vector3(k*27.,1.55,14.)
		game.warp_camera()
		game.cam.rotation.y=0.
		await tick(9)
		snap("avenue"+str(i))
		game.cam.position=Vector3(k*27.,1.55,-.65)
		game.warp_camera()
		await tick(3)
		game.cam.look_at(game.pos(game.guards[i]))
		await tick(2)
		snap("near"+str(i))
		await tick(1)
		snap("next"+str(i))
		game.damage(game.guards[i],1000,true)
		await tick(127)
		print("buff ",i," ",game.holds[i])
		assert(game.holds[i]>40.)
		game.cam.rotation=Vector3.ZERO
	game.cam.position=Vector3(22,1.55,-5.)
	game.warp_camera()
	await tick(42)
	print("Lift ",game.motor.position)
	quit()

