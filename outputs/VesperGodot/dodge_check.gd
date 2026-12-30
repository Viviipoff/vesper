extends SceneTree
func _initialize():
	change_scene_to_file("res://main.tscn")
	call_deferred("run")

func run():
	await scene_changed
	var g=current_scene
	g.test=true
	g.practice=true
	g.play()
	var s=g.story
	g.charge=0.
	var start=g.cam.position
	for overlap in [false,true]:
		g.elapsed+=2.
		g.cam.position=start
		s.mark(start,.2)
		if overlap:s.mark(start+Vector3.RIGHT*4,.2)
		s.tick(.01)
		g.cam.position.x+=4
		var hp=g.hp
		g.elapsed+=.21
		s.tick(.01)
		assert(s.warnings.is_empty())
		assert((g.hp<hp)==overlap)
		assert(g.charge==8.)
	print("DODGE PASS")
	quit()
