from pathlib import Path
p=Path('../outputs/VesperGodot/main.gd')
s=p.read_text(encoding="utf-8-sig")
s=s.replace('func reset():','''func reset():
	if showcase:
		showcase.queue_free()
		showcase=null
	shown=-1''')
s=s.replace('if kind:node.scale=Vector3.ONE*1.35','''if kind:
			node.scale=Vector3.ONE*1.42
			regalia(node,3)
		elif mode=="play":node.rotation.y=PI if side>0 else 0.
		a.lane=x''')
s=s.replace('if a.kind:a.node.position.x','''if a.side>0:
				var avoid=1.-smoothstep(1.,5.,abs(cam.position.z-a.node.position.z))
				var lane=a.lane
				if abs(lane-cam.position.x)<2.65:
					lane=lerpf(lane,clamp(cam.position.x+sign(lane-cam.position.x)*2.65,-3.18,3.18),avoid)
				a.node.position.x=move_toward(a.node.position.x,lane,dt*4.25)
			if a.kind:a.node.position.x''')
s=s.replace('var fade=clamp((nearby-1.1)/1.9,0.,1.)','var fade=smoothstep(1.37,2.1,nearby)')
s=s.replace('a.node.visible=fade>.02','a.node.visible=fade>.26').replace('for part in a.node.get_children():\n\t\t\t\t\tif part is GeometryInstance3D:part.transparency=1.-fade','a.node.scale.y=lerpf(a.node.scale.y,fade,1-exp(-19*dt))')
s=s.replace('a.node.scale.y=lerpf(a.node.scale.y,fade,1-exp(-19*dt))','')
s=s.replace('hud.queue_redraw()', 'if mode=="select":preview()\n\thud.queue_redraw()')
s=s.replace('hud.draw_line(Vector2(640,360)+axis*6','hud.draw_line(Vector2(640,360)+axis*5,Vector2(640,360)+axis*16,INK,5,true)\n\t\thud.draw_line(Vector2(640,360)+axis*6')
s=s.replace('q.x+age*40','q.x+18+age*40')
s=s.replace('if kind>=2 and target','if kind>=2 and target').replace('a.y*2+.28','a.y*(2.88 if kind==1 else 2.)+.28')
s=s.replace('cam.position.z-=.143','cam.position.z-=.143')
s=s.replace('if ticks==121:get_tree().quit()', '''if ticks==121:
		mode="select"
		hero=1
		kit=HEROES[hero]
		reset()
	if ticks==125:
		hero=2
		kit=HEROES[hero]
	if ticks==130:get_tree().quit()''').replace('80,81,120','80,81,120,125,129')
s=s.replace('if ticks==5:play()', '''if ticks==5:
		play()
		for a in units:
			if not a.kind and a.side>0:a.node.rotation.y=PI''')
s=s.replace('cam.rotation=Vector3.ZERO\n\tmode','cam.rotation=Vector3.ZERO\n\t\tfor a in units:\n\t\t\tif not a.kind and a.side>0:a.node.rotation.y=PI\n\tmode')
p.write_text(s,encoding="utf8")
