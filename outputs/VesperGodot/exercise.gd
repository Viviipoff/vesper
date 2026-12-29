extends SceneTree
var game
func _initialize():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("exercise")

func exercise():
	game.set_process(false)
	game.practice=true
	game.test=true
	seed(27)
	game.play()
	key(KEY_B)
	assert(game.mode=="market")
	buy(0)
	assert(game.money==50 and game.bag.size()==1)
	buy(0)
	buy(11)
	assert(game.money==50 and game.bag.size()==1)
	click(game.slot(0).get_center())
	assert(game.money==350 and not game.bag)
	game.money=19000
	for id in 12:
		buy(id)
		assert(id in game.bag)
		click(game.slot(0).get_center())
	game.tokens=3
	click(Vector2(727,551))
	click(Vector2(887,551))
	click(Vector2(887,593))
	assert(game.skills[0] and not game.variant[0] and game.variant[1] and game.tokens==1)
	key(KEY_B)
	assert(game.mode=="play")
	game.cam.position=Vector3(-8.95,1.55 if game.wild else 4.04,0)
	var total=game.money
	game.lane_tick(.1)
	assert(game.money==total+285)
	print("Shop and pickup checks passed")
	for hero in 14:
		game.mode="select"
		game.result=""
		game.hero=hero%3 if hero<7 else hero-4
		game.kit=game.HEROES[game.hero]
		game.play()
		game.pause()
		game.play()
		for j in 6900:
			if game.mode!="play":break
			game.test=false
			game._process(1./30.)
			game.test=true
			if game.mode!="play":break
			if hero!=3 and game.dead<=0:
				var chosen=null
				var distance=200
				for a in game.units:
					if a.side>0 or a.hp<=0:continue
					var d=game.cam.position.distance_to(game.pos(a))
					if d<distance:
						distance=d
						chosen=a
				if hero>3:
					for item in [0,4,5,1,7,10]:
						if item not in game.bag and game.money>=game.ITEMS[item][1]:
							game.mode="market"
							buy(item)
							game.mode="play"
					if game.tokens>0:
						game.mode="market"
						for row in 3:click(Vector2(739,550+45*row))
						game.mode="play"
				if chosen:
					game.cam.look_at(game.pos(chosen))
					if distance>12:game.cam.position.z-=.18
					if game.cooldown[3]<=0 and game.reload_time<=0:game.fire()
					if distance<13 and game.cooldown[1]<=0:game.power(1)
					if game.hp<game.maximum*.7 and game.cooldown[2]<=0:game.power(2)
					if game.charge>=100:game.power(3)
			if j%180==0:await process_frame
		print(hero," ",game.result," ",game.mode," ",game.elapsed)
	await create_timer(1.0).timeout
	quit()



func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=true
	game._input(e)
func click(p):
	var e=InputEventMouseButton.new()
	e.position=p
	e.pressed=true
	e.button_index=1
	game._input(e)
func buy(i):click(game.cell(i).get_center())
