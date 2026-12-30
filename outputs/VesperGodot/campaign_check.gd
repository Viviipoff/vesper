extends SceneTree
func _initialize():
	change_scene_to_file("res://main.tscn")
	call_deferred("exercise")
func exercise():
	for cycle in 6:
		await scene_changed
		var game=current_scene
		game.practice=true
		game.test=true
		if cycle==5:
			assert(not game.campaign and game.wild and game.village)
			assert(game.units.is_empty() and game.objective_bodies.is_empty() and game.haven.folk.size()==3)
			assert(game.jet_max==3 and 2 in game.bag)
			print("END PASS")
			quit()
			return
		assert(game.campaign and game.story.chapter==cycle)
		if cycle==0:
			game.hero=10
			game.kit=game.HEROES[10]
		assert(game.hero==10)
		game.play()
		await process_frame
		if cycle==0:
			var click=InputEventMouseButton.new()
			click.button_index=MOUSE_BUTTON_LEFT
			click.pressed=true
			click.position=Vector2(1111,541)
			game.shop_input(click)
			game.bag.append(2)
		assert(game.jet_max==3 and 2 in game.bag and game.kills==cycle*3)
		for j in 3:
			var boss=game.story.boss
			var count=0
			for i in 12:
				var p=boss.home+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)*10+Vector3.UP*1.55
				if game.clear_path(p,game.pos(boss)):count+=1
			assert(count>3)
			game.damage(boss,100000,true)
			game.story.tick(.01)
			await process_frame
		var key=InputEventKey.new()
		key.pressed=true
		key.keycode=KEY_ENTER
		print("TRAVEL PASS ",cycle)
		game._input(key)
		if cycle==0:
			var checkpoint=[1,get_meta("pack"),10,game.level_setting]
			var cfg=ConfigFile.new()
			cfg.set_value("story","checkpoint",checkpoint)
			var copy=ConfigFile.new()
			assert(copy.parse(cfg.encode_to_text())==OK)
			assert(copy.get_value("story","checkpoint")==checkpoint)
			print("SAVE PASS")
