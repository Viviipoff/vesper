extends SceneTree
func _initialize():
	call_deferred("run")

func run():
	for chapter in 5:
		set_meta("district",chapter)
		var g=load("res://main.tscn").instantiate()
		root.add_child(g)
		g.test=true
		g.practice=false
		g.progress.clear()
		g.play()
		g.set_process(false)
		var s=g.story
		var t=g.trophies
		for j in 3:
			var id=chapter*3+j
			var a=s.boss
			assert(t.species==id)
			var spot
			var selected=-1
			var approach
			for i in a.regalia.pivots.size():
				var joint=a.regalia.pivots[i]
				for part in joint.find_children("*","MeshInstance3D",true,false):
					var aim=part.to_global(part.get_aabb().get_center())
					for side in [Vector3.BACK,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD]:
						spot=g.monster_hit(a,aim+side*25.,aim-side*2.)
						if spot!=null and a.plate_hit>=0:
							approach=side
							selected=a.plate_hit
							break
					if selected>=0:break
				if selected>=0:break
			assert(selected>=0,"unreachable %d"%id)
			if id==0:
				g.cam.position=spot+approach*1.5
				g.cam.look_at(spot)
				g.fire()
				assert(t.integrity[selected]<1.)
				var before=t.integrity[selected]
				g.motor.position.y=0.
				g.punch()
				assert(t.integrity[selected]<before)
				print("SHOT AND MELEE PASS")
			t.hit(g,a,a.max*.06,spot)
			if id!=0:assert(t.integrity[selected]>0 and t.integrity[selected]<1.)
			t.hit(g,a,a.max*.06,spot)
			assert(t.broken==1 and not a.regalia.pivots[selected].visible and s.duel.exposed>0.)
			assert(a.impaired and t.falling.size()==1)
			t.tick(1.7)
			assert(t.falling.is_empty())
			t.hit(g,a,a.max,spot)
			assert(t.broken==1)
			t.forge(g,id)
			assert(t.equipped(g)!=id)
			g.damage(a,50000,true)
			s.tick(.01)
			s.tick(.01)
			assert(t.stock(g,id)==2)
			t.forge(g,id)
			assert(t.stock(g,id)==0 and t.equipped(g)==id)
			t.forge(g,id)
			assert(t.equipped(g)==-1)
			t.forge(g,id)
			assert(t.equipped(g)==id)
			print("HARVEST PASS ",id)
		g.queue_free()
		await process_frame
	quit()
