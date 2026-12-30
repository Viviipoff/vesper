extends RefCounted

var lift=0.
var reserve=1.
var wings=[]
var opened=false
var air_time=0.

func setup(g):
	for side in [-1,1]:
		var arm=Node3D.new()
		g.cam.add_child(arm)
		wings.append(arm)
		arm.hide()
		for j in 8:
			var start=Vector3(side*.003*j,-.005*j,.001*j)
			var tip=Vector3(side*(.18+.012*j),.19-.018*j,-.065-.002*j)
			var edge=g.detail(arm,start+tip*.5,Vector3(.024,.012,tip.length()),Color("13343f").lerp(Color("3cc7b1"),j*.09),0,2)
			edge.look_at_from_position(edge.global_position,arm.to_global(start+tip))
			edge.material_override.metallic=.61
			edge.material_override.roughness=.28
			var nib=g.detail(arm,start+tip*.93,Vector3(.016,.012,.024),g.GOLD,0,2,true)
			nib.basis=edge.basis.scaled_local(Vector3(.75,1.,.18))
			g.detail(arm,start+tip*.67,Vector3.ONE*.009,g.BLUE,0,2,true)
			for part in [edge,nib]:part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func reset():
	reserve=1.
	air_time=0.
	lift=0.
	opened=false
	for arm in wings:arm.hide()

func fly(g,dt,wish,held,grounded,blocked):
	if grounded:
		reserve=minf(1.,reserve+dt*1.6)
		air_time=0.
	else:air_time+=dt
	var allowed=held and not blocked and not grounded and air_time>.13 and g.vy<0. and reserve>0.
	if allowed and not opened:g.sfx(410,.21)
	opened=allowed
	if not opened:return
	reserve=maxf(0.,reserve-dt*(.33 if g.story.seen else .16))
	var forward=Vector3.FORWARD.rotated(Vector3.UP,g.cam.rotation.y)
	var dive=clampf(-g.cam.rotation.x,0.,1.)
	var course=(forward+wish*.8).normalized()
	var speed=(18. if g.story.seen else 27.)+dive*12.+(6. if g.story.atlas.boost>0 else 0.)
	if wish.dot(forward)<-.7:speed*=.32
	g.locomotion=g.locomotion.move_toward(course*speed,dt*46.)
	g.vy=move_toward(g.vy,-1.7-dive*8.,dt*68.)

func animate(g,dt):
	lift=move_toward(lift,1. if opened and g.dead<=0 and g.story.cinema<=0 else 0.,dt*5.)
	for i in wings.size():
		var side=i*2-1
		var arm=wings[i]
		arm.visible=lift>.01
		arm.position=Vector3(side*(.47-.19*lift),-.245+.062*lift,-.31)
		arm.rotation.z=side*(.14*sin(g.elapsed*3.)-.67*(1.-lift))

func draw(g):
	if lift<.05:return
	var center=Vector2(640,360)
	g.hud.draw_arc(center,58.,PI*.23,PI*.77,32,g.INK,6.,true)
	g.hud.draw_arc(center,58.,PI*.23,PI*(.23+.54*reserve),32,g.BLUE,2.5,true)
	if not g.camera_roll:return
	for i in 18:
		var t=fmod(g.elapsed*1.6+i*.618,1.)
		var dir=Vector2.RIGHT.rotated(i*2.4)
		dir.x*=1.77
		var start=center+dir*(240.+t*135.)
		g.hud.draw_line(start,start+dir*36.,Color(.72,.96,1.,.24*lift*sin(t*PI)),1.4,true)
