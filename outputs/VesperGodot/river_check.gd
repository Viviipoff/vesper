extends SceneTree
var g
func _initialize():
	set_meta("village",true)
	set_meta("grove",true)
	change_scene_to_file("res://main.tscn")
	call_deferred("run")
func shot(title):
	for j in 6:await process_frame
	if DisplayServer.get_name()!="headless":
		var photo=root.get_texture().get_image()
		photo.save_jpg(ProjectSettings.globalize_path("res://../../refuge-"+title+".jpg"),.96)
func run():
	await scene_changed
	g=current_scene
	g.test=true
	g.practice=true
	var h=g.haven
	await physics_frame
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_M
	g._input(key)
	assert(g.mode=="village_map")
	await shot("plan")
	var click=InputEventMouseButton.new()
	click.button_index=1
	click.pressed=true
	click.position=h.plan.row(14).get_center()
	g._input(click)
	assert(g.mode=="play" and h.plan.target==14)
	print("MAP PASS")
	g.set_process(false)
	g.hud.hide()
	g.gun.hide()
	for v in [["quais",Vector3(-3.1,2.4,11.8),Vector3(.4,2.,-3)],["moulin",Vector3(-2,1.35,-.67),Vector3(1,.73,-5)],["orangerie",Vector3(.15,1.81,-49.76),Vector3(1.,3.,-54.)],["salon",Vector3(-1.,1.62,39.),Vector3(4.,1.3,43.)],["toits",Vector3(-8.,17.,28.),Vector3(1.,1.5,-8.)]]:
		g.cam.position=v[1]
		g.cam.look_at(v[2])
		g.canal.sync(true)
		await shot(v[0])
	var m=g.motor
	for i in 10:
		for side in [-1,1]:
			var p=h.town.rooms[i]+Vector3(0,20.,side*3.)
			m.position=p
			for frame in 340:
				m.velocity=Vector3.DOWN*18.
				m.move_and_slide()
				if m.is_on_floor():break
			assert(m.is_on_floor() and abs(m.position.y-(8.6+float((i*7)%4)*.69+2.06))<.4,"roof %d %s"%[i,m.position])
	for z in [-54.,42.]:
		for side in [-1,1]:
			m.position=Vector3(side*3.65,14.,z)
			for frame in 200:
				m.velocity=Vector3.DOWN*18.
				m.move_and_slide()
				if m.is_on_floor():break
			assert(m.is_on_floor() and abs(m.position.y-6.78)<.3)
	print("ROOFS PASS")
	for z in h.town.river.BRIDGES:
		for s in [-1,1]:
			m.position=Vector3(-s*3.97,.06,z)
			for j in 340:
				m.velocity=Vector3(s*5.,-1.,0.)
				m.move_and_slide()
				if m.position.x*s>3.78:break
			assert(m.position.x*s>3.78 and m.position.y>-.1,"bridge %s"%m.position)
	print("BRIDGES PASS")
	m.position=Vector3(0,1.3,7.)
	g.vy=-3.
	for j in 210:
		g.vy-=24./120.
		m.velocity=h.town.river.swim(Vector3.ZERO,1./120.,false)+Vector3.UP*g.vy
		m.move_and_slide()
	assert(m.position.y< -1. and m.position.y> -2.1,"depth %s"%m.position)
	print("WATER PASS ",m.position)
	for side in [-1,1]:
		m.position=Vector3(side*2.,-1.6,7.)
		for frame in 130:
			g.vy-=32./120.
			m.velocity=h.town.river.swim(Vector3.RIGHT*side*6.,1./120.,true)+Vector3.UP*g.vy
			m.move_and_slide()
			if m.position.x*side>3.1:break
		assert(m.position.x*side>3.1 and m.position.y>=0.)
	print("EXIT PASS")
	g.progress.set_value("refuge","citrus",0)
	var cash=g.money
	key.keycode=KEY_F
	key.physical_keycode=KEY_F
	for i in [0,1,1]:
		m.position=h.hosts[i].position+Vector3.BACK*(2. if i==0 else -2.)
		g._input(key)
	assert(g.money==cash+90 and g.progress.get_value("refuge","citrus")==2)
	print("DELIVERY PASS")
	quit()
