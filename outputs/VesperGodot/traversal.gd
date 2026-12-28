extends SceneTree
var game
func _initialize():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("walk")
func key(k,d=true):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.keycode=k
	e.pressed=d
	Input.parse_input_event(e)
func tick(n):
	for i in n:await process_frame
func tap(k):
	key(k)
	key(k,false)
func walk():
	game.practice=true
	game.test=true
	game.play()
	game.cam.position=Vector3(5,1.55,16.3)
	game.warp_camera()
	await tick(5)
	key(KEY_W)
	await tick(6)
	key(KEY_SPACE)
	await tick(30)
	print("VAULT ",game.motor.position)
	key(KEY_SPACE,false)
	await tick(32)
	key(KEY_W,false)
	await tick(36)
	print("Landing ",game.motor.position)
	game.cam.position=Vector3(5.85,1.55,5.)
	game.warp_camera()
	await tick(5)
	key(KEY_D)
	await tick(4)
	key(KEY_SPACE)
	await tick(31)
	print("BALCONY ",game.motor.position)
	key(KEY_D,false)
	key(KEY_SPACE,false)
	await tick(17)
	game.cam.position=Vector3(0,1.55,16)
	game.warp_camera()
	await tick(6)
	tap(KEY_SPACE)
	await tick(22)
	tap(KEY_SPACE)
	await tick(23)
	print("DOUBLE JUMP ",game.motor.position)
	await tick(52)
	key(KEY_W)
	await tick(20)
	tap(KEY_C)
	await tick(13)
	print("SLIDE ",game.running_speed," camera ",game.cam.position)
	key(KEY_W,false)
	await tick(30)
	for hero in 3:
		game.mode="select"
		game.hero=hero
		game.kit=game.HEROES[hero]
		game.play()
		game.cam.position=Vector3(0,1.55,-4)
		game.warp_camera()
		await tick(2)
		game.charge=100.
		tap(KEY_Q)
		await tick(3)
		tap(KEY_E)
		await tick(2)
		tap(KEY_F)
		await tick(10)
		print(hero," ",game.spell_mode," marks ",game.numbers.size())
		for n in 3:
			tap(KEY_F)
			await tick(42)
		print("DAMAGE ",game.total_damage," remaining ",game.echoes)
	for heat in [0.,390.]:
		game.mode="select"
		game.hero=0
		game.kit=game.HEROES[0]
		game.play()
		var dummy=game.units.filter(func(a):return a.kind==1)[0]
		dummy.hp=1000.
		dummy.max=1000.
		game.charge=100.
		game.power(3)
		game.spell_spot=dummy.node.position
		game.stored=heat
		game.power(3)
		print("heat ",heat," damage ",1000-dummy.hp)
	quit()



