extends SceneTree
func _initialize():
	set_meta("story",true)
	change_scene_to_file("res://main.tscn")
	call_deferred("run")
func run():
	await scene_changed
	var g=current_scene
	g.test=true
	g.practice=true
	g.play()
	g.money=980
	g.story.cleared=true
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_H
	g._input(key)
	await scene_changed
	g=current_scene
	g.test=true
	g.practice=true
	assert(g.village and g.units.is_empty() and g.money==980)
	for i in 12:await process_frame
	if DisplayServer.get_name()!="headless":
		var photo=root.get_texture().get_image()
		photo.resize(800,450)
		photo.save_jpg(ProjectSettings.globalize_path("res://../../refuge.jpg"),.96)
	var town=g.haven.town
	assert(not g.grove.relic.visible and not g.grove.sanctuary.visible)
	for room in town.rooms:
		var approach=room-Vector3.RIGHT*sign(room.x)*8.
		assert(g.clear_path(approach+Vector3.UP*1.5,room+Vector3.UP*1.5))
		g.motor.position=room+Vector3(sign(room.x)*3.35,.04,4.55)
		for frame in 480:
			g.motor.velocity=Vector3(0,-.8,-7.)
			g.motor.move_and_slide()
			if g.motor.position.z<room.z-4.:break
		print("STAIR ",g.motor.position-room)
		assert(g.motor.position.y>4.)
		town.tick(.01)
	assert(town.visited.size()==10)
	if DisplayServer.get_name()!="headless":
		g.set_process(false)
		g.hud.hide()
		for j in 8:
			var p=town.rooms[2]
			g.cam.position=[p+Vector3(4,1.62,2),Vector3(-.2,2.3,1.),Vector3(1,11.36,-11.2),Vector3(-3,1.7,-8),Vector3(-23,2.4,32),Vector3(-40,1.8,34),p+Vector3(-2,1.5,-4.),p+Vector3(-.2,1.6,.68)][j]
			g.cam.look_at([p+Vector3(-1,1.6,-4),Vector3(0,9,-15),Vector3(-4,4,19),Vector3(-11,3,-6),Vector3(-42,5,27),Vector3(-42,4,27),p+Vector3(.4,1.3,-5.45),p+Vector3(0,1.32,-1.47)][j])
			for frame in 6:await process_frame
			var shot=root.get_texture().get_image()
			shot.resize(720,405)
			shot.save_jpg(ProjectSettings.globalize_path("res://../../refuge-%d.jpg"%j),.96)
		g.set_process(true)
	g.progress.set_value("refuge","pages",[])
	key.keycode=KEY_F
	key.physical_keycode=KEY_F
	for page in town.keepsakes:
		page.show()
		g.cam.position=page.position+Vector3.BACK
		g._input(key)
		g._input(key)
		assert(not page.visible)
	assert(g.money==1730)
	assert(g.progress.get_value("refuge","pages",[]).size()==10)
	town.tide(0.,8.)
	assert(town.lake_level>.99)
	if DisplayServer.get_name()!="headless":
		g.set_process(false)
		g.cam.position=Vector3(-39,1.85,33)
		g.cam.look_at(town.lake_center+Vector3.UP*2.35)
		for frame in 6:await process_frame
		var lake=root.get_texture().get_image()
		lake.resize(800,450)
		lake.save_jpg(ProjectSettings.globalize_path("res://../../pavillon.jpg"),.97)
		g.set_process(true)
	print("PAGES PASS")
	g.motor.position=g.haven.folk[0].position+Vector3.BACK
	key.keycode=KEY_F
	key.physical_keycode=KEY_F
	g._input(key)
	assert(g.money==1300 and 7 in g.bag)
	var orders=g.haven.orders
	orders.active=-1
	orders.returning=false
	orders.done=[]
	var street=g.haven.town
	var walker=street.walkers[0][0]
	g.motor.position=walker.position+Vector3.RIGHT*.1
	street.tick(.016)
	orders.tick(.016)
	key.keycode=KEY_E
	key.physical_keycode=KEY_E
	g._input(key)
	assert(street.talking==0 and orders.suggested>=0)
	var stop=walker.position
	g.elapsed+=.25
	street.tick(.25)
	assert(stop.distance_to(walker.position)<.001)
	print("GUIDE PASS")
	for i in 10:
		var person=orders.people[i]
		g.cam.position=person.position+Vector3(0,1.55,1.9)
		g.motor.position=g.cam.position-Vector3.UP*1.55
		orders.tick(.016)
		assert(orders.interact(g.haven) and orders.active==i)
		g.motor.position=orders.site(i)
		g.cam.position=g.motor.position+Vector3.UP*1.55
		orders.tick(.016)
		assert(orders.interact(g.haven) and orders.returning)
		g.cam.position=person.position+Vector3(0,1.55,1.9)
		g.motor.position=g.cam.position-Vector3.UP*1.55
		orders.tick(.016)
		assert(orders.interact(g.haven) and orders.active==-1)
		orders.interact(g.haven)
	assert(g.money==2700 and orders.done.size()==10)
	print("ORDERS PASS")
	key.keycode=KEY_ENTER
	key.physical_keycode=KEY_ENTER
	g._input(key)
	await scene_changed
	g=current_scene
	assert(g.campaign and g.story.chapter==1 and g.money==2700 and 7 in g.bag)
	print("VILLAGE PASS")
	quit()