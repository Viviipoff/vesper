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
		for i in 3:
			var a=s.boss
			s.seen=true
			g.cam.position=a.home+Vector3(0,1.55,9)
			g.warp_camera()
			var gem=a.gem.global_position
			var contact=g.monster_hit(a,gem+Vector3.BACK*16.,gem)
			assert(contact!=null and a.gem_hit)
			g.cam.look_at(gem)
			assert(s.duel.grapple_target(s)!=Vector3.ZERO)
			g.motor.position=a.home+Vector3(0,6,2)
			s.duel.plunge(g)
			assert(s.duel.falling and g.vy<0)
			g.motor.position.y=0.
			s.duel.land(g)
			assert(a.hp<a.max and not s.duel.falling)
			g.warp_camera()
			var health=g.hp
			a.delay=0.
			a.cd=3.
			for frame in 180:
				g.elapsed+=1./60.
				if a.action in ["rush","dive"]:g.counter=.2
				s.think(a,1./60.)
				if s.duel.exposed>0:break
			assert(g.hp==health and s.duel.exposed>0)
			assert(is_equal_approx(s.duel.impact(s,a,100.,false),172.))
			s.duel.tick(s,3.)
			g.damage(a,50000,true)
			s.tick(.01)
			if i==2:break
			s.seen=false
			assert(s.duel.choose(g,KEY_1+i))
			assert(not s.duel.choose(g,KEY_1+i))
			var count=0
			for gate in s.atlas.gates:
				if gate[0]!=i+1:continue
				g.cam.position=gate[1].position
				s.atlas.travel(s,.01)
				count+=1
				assert(s.atlas.combo==count and gate[2])
			assert(count>0)
		print("DUEL PASS ",chapter," gates ",s.atlas.gates.size())
		g.queue_free()
		await process_frame
	quit()
