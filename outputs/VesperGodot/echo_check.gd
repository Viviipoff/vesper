extends SceneTree
var g
func _initialize():
	call_deferred("run")
func run():
	for i in 5:
		set_meta("district",i)
		g=load("res://main.tscn").instantiate()
		root.add_child(g)
		g.test=true
		g.practice=true
		g.hero=10
		g.kit=g.HEROES[10]
		g.play()
		for j in 3:
			var a=g.story.boss
			g.cam.position=a.home+Vector3(0,1.55,18)
			g.warp_camera()
			g.cam.look_at(g.pos(a))
			g.test=false
			g.story.seen=false
			g.story.reveal(.01)
			assert(g.story.cinema>0)
			g.test=true
			for k in 27:g.story.reveal(.1)
			g.hud.queue_redraw()
			for k in 4:await process_frame
			root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../Entry%d-%d.jpg"%[i,j]),.95)
			if j==0:
				var skip=InputEventKey.new()
				skip.pressed=true
				skip.keycode=KEY_SPACE
				g._input(skip)
			else:g.story.reveal(1.)
			assert(g.gun.visible)
			var hits=0
			for r in range(-4,5):
				var point=g.pos(a)+Vector3.UP*r
				if g.monster_hit(a,g.cam.position,g.cam.position.direction_to(point)*40.+g.cam.position)!=null:hits+=1
			assert(hits>0)
			assert(g.story.cinema==0 and a.node.position==a.home)
			for k in 1:
				a.cd=0
				g.story.think(a,.01)
			g.clean_view=j!=0
			for k in 7:await process_frame
			root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../Titan%d-%d.jpg"%[i,j]),.95)
			g.damage(a,50000,true)
			g.story.tick(.01)
			assert(g.story.index==j+1)
		assert(g.story.cleared)
		print("DISTRICT PASS ",i)
		g.queue_free()
		await process_frame
	quit()
