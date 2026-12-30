extends RefCounted

var site=-1
var next=0
var time=0.
var targets=[]
var paid=[]
var remaining=0.

func stop():
	for node in targets:node.queue_free()
	targets.clear()
	site=-1

func nearby(s):
	if s.seen or s.cleared or s.g.dead>0:return -1
	for i in s.atlas.found:
		if s.g.cam.position.distance_to(s.atlas.sites[i])<6.:return i
	return -1

func toggle(s):
	if site>=0:
		stop()
		return
	var i=nearby(s)
	if i<0:return
	var g=s.g
	site=i
	next=0
	time=0.
	remaining=21.
	var origin=s.atlas.sites[i]
	var yaw=g.cam.rotation.y
	for k in 6:
		var t=float(k)/5.
		var a=yaw+(i-1.5)*t*3.+s.chapter*.28*t+sin(k*1.67)*.82
		var goal=origin+Vector3.FORWARD.rotated(Vector3.UP,a)*[4.4,5.,4.,5.][i]+Vector3.UP*(4.+k*1.95)
		if i==3:goal=origin+Vector3(3.2*sin(k*1.4),4.+k*1.95,4.*cos(k*1.4))
		var ring=g.hoop(goal,g.GOLD if k==0 else Color("367479"))
		ring.scale=Vector3.ONE*2.35
		ring.mesh.inner_radius=.961
		targets.append(ring)
		# Crystal visible when the horizontal ring is viewed edge-on.
		g.detail(ring,Vector3.ZERO,Vector3(.17,.3,.17),g.GOLD,PI*.25,2,true)
	g.vy=11.
	g.jets=g.jet_max
	g.sfx(520,.18)

func tick(s,dt):
	if site<0:return
	var g=s.g
	if s.seen or g.dead>0 or s.cleared or g.cam.position.distance_to(s.atlas.sites[site])>30.:
		stop()
		return
	time+=dt
	remaining-=dt
	if remaining<=0:
		stop()
		g.message("Temps écoulé   /   Retour au relais")
		return
	var ring=targets[next]
	var delta=g.cam.position-ring.position
	if abs(delta.y)>1.24 or Vector2(delta.x,delta.z).length()>2.35:return
	g.pulse(ring.position,3.,g.BLUE)
	g.sfx(600+next*96,.13)
	ring.hide()
	next+=1
	g.jets=g.jet_max
	g.jumps=1
	s.sail.reserve=1.
	if next<targets.size():
		targets[next].material_override.albedo_color=g.GOLD
		g.vy=11.5
		return
	var key="relay_%d_%d"%[s.chapter,site]
	var best=g.progress.get_value("ascent",key,0.)
	if best==0. or time<best:
		g.progress.set_value("ascent",key,time)
		if not g.test and not g.practice:g.progress.save("user://records.cfg")
	var reward=site not in paid
	if reward:
		paid.append(site)
		g.money+=300
		g.charge=100.
	g.message("Ascension   /   %.2f s"%time+("   ·   +300 et ultime" if reward else ""))
	g.arts.burst(g.cam.position,g.GOLD,60,8.)
	stop()

func draw(s):
	var g=s.g
	if site<0:
		var i=nearby(s)
		if i<0:return
		var best=g.progress.get_value("ascent","relay_%d_%d"%[s.chapter,i],0.)
		g.plate(408,302,464,38,g.INK)
		g.label("T   /   Ascension   ·   "+("Record %.2f s"%best if best>0 else "6 anneaux en 21 s"),408,327,16,g.GOLD,464)
		return
	g.plate(416,84,448,65,g.INK)
	g.label("ASCENSION     %d / 6     ·     %.1f s"%[next,remaining],416,111,18,g.GOLD,448)
	g.label("Espace maintenu   Planer      MAJ   Propulsion      T   Quitter",416,136,13,g.CREAM,448)
	var point=targets[next].position
	var q=g.cam.to_local(point)
	var dir=Vector2(q.x,-q.y)
	if q.z>0:dir.y=absf(dir.y)+q.z
	var p=Vector2(640,360)+dir.normalized()*92.
	if q.z<-.1:
		var screen=g.cam.unproject_position(point)
		if screen.distance_to(Vector2(640,360))<100.:p=screen
	g.hud.draw_arc(p,12.,0,TAU,32,g.GOLD,2.,true)
	g.label("%.1f m"%q.length(),p.x-45,p.y+31,15,g.CREAM,90)
