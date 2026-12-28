extends SceneTree
var game
func _initialize():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("exercise")

func exercise():
	game.set_process(false)
	game.test=true
	seed(27)
	for hero in 4:
		game.mode="select"
		game.hero=hero%3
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
			if hero<3 and game.dead<=0:
				var chosen=null
				var distance=200
				for a in game.units:
					if a.side>0 or a.hp<=0:continue
					var d=game.cam.position.distance_to(game.pos(a))
					if d<distance:
						distance=d
						chosen=a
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


