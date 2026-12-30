extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	for c in 5:
		set_meta("district",c)
		var g=load("res://main.tscn").instantiate()
		root.add_child(g)
		g.test=true
		g.practice=true
		g.play()
		g.set_process(false)
		var s=g.story
		s.seen=false
		var race=s.ascent
		for i in 4:
			s.atlas.found.append(i)
			var money=g.money
			for turn in 2:
				g.cam.position=s.atlas.sites[i]+Vector3.UP*1.55
				race.toggle(s)
				assert(race.site==i)
				for k in 6:
					g.cam.position=race.targets[k].position
					race.tick(s,.5)
				assert(race.site==-1 and g.money==money+300)
			race.toggle(s)
		g.cam.position=s.atlas.sites[0]+Vector3.UP
		race.toggle(s)
		race.tick(s,22.)
		assert(race.site==-1)
		print("ASCENT PASS ",c)
		g.queue_free()
		await process_frame
	quit()
