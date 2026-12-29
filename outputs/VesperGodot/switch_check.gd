extends SceneTree
func _initialize():
	change_scene_to_file("res://main.tscn")
	call_deferred("exercise")

func exercise():
	for cycle in 3:
		await scene_changed
		var game=current_scene
		game.practice=true
		game.test=true
		assert(game.wild==(cycle==1))
		if cycle>0:assert(game.hero==cycle-1)
		game.hero=cycle
		game.kit=game.HEROES[cycle]
		game.play()
		await process_frame
		game.ammo-=1
		game.time_reload()
		game.reload_time=.49
		game.time_reload()
		assert(game.primed==[3,6,2][cycle])
		game.fire()
		game.pause()
		game.mode="select"
		print("SWITCH ",cycle," PASS")
		if cycle<2:game.change_map()
	quit()
