extends SceneTree
func _initialize():
	call_deferred("run")

func run():
	for chapter in 5:
		set_meta("district",chapter)
		var g=load("res://main.tscn").instantiate()
		root.add_child(g)
		g.test=true
		g.practice=true
		g.play()
		g.set_process(false)
		var s=g.story
		for j in 3:
			var boss=s.boss
			var mob=g.units.back()
			var center=boss.home
			g.cam.position=center+Vector3(0,1.55,9)
			g.warp_camera()
			g.update_player(.016)
			g.cam.look_at(center+Vector3.UP*3)
			mob.delay=0.
			mob.cd=3.
			var states=[]
			for frame in 260:
				g.elapsed+=1./60.
				s.think(mob,1./60.)
				if not mob.action in states:states.append(mob.action)
				if mob.action=="roof":assert(mob.node.position.y>=s.arena.HEIGHT[chapter]-.01)
				if mob.action=="rest":break
			assert(states==["climb","roof","coil","dive","rest"])
			assert(mob.node.position.y<.01)
			boss.delay=0.
			boss.cd=3.
			var hp=g.hp
			for frame in 150:
				g.elapsed+=1./60.
				s.think(boss,1./60.)
				if boss.action=="coil":g.cam.position.x=center.x+8.
				if boss.action=="rest":break
			assert(boss.action=="rest" and g.hp==hp)
			assert(boss.node.position.distance_to(center)>5.)
			g.cam.position=center+Vector3(0,1.55,9)
			boss.node.position=center
			boss.action="hunt"
			boss.delay=0.
			boss.cd=3.
			for frame in 150:
				g.elapsed+=1./60.
				s.think(boss,1./60.)
				if boss.action=="rest":break
			assert(g.hp<hp)
			g.damage(boss,50000,true)
			s.tick(.01)
		print("MOTION PASS ",chapter)
		g.queue_free()
		await process_frame
	quit()
