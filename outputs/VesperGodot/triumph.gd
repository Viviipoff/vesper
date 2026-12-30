extends RefCounted

var impact=preload("res://impacts.gd").new()
var age=0.
var style=0
var fragments=[]
var shell
var separation=Vector3.ZERO
var origin
var color
var title
var spoils
var strike=0.
var last_crit=false
var timer=0.
var chain=0

func reset():
	if impact.clips.is_empty():impact.setup()
	if is_instance_valid(shell):shell.queue_free()
	fragments.clear()
	strike=0.
	chain=0
	timer=0.

func hit(g,critical):
	last_crit=critical
	strike=.16
	if critical:
		chain+=1
		timer=1.6
		if chain%5==0:g.primed=maxi(g.primed,1)
		if chain%3==0:
			g.charge=minf(100.,g.charge+5.)
			g.hook_cd=maxf(0.,g.hook_cd-1.25)
			g.sfx(1470,.12)

func collapse(s,a):
	var g=s.g
	if is_instance_valid(shell):shell.queue_free()
	fragments.clear()
	age=0.
	origin=g.pos(a)
	var away=g.cam.position.direction_to(origin)
	separation=away*maxf(0.,a.y*3.6-g.cam.position.distance_to(origin))
	color=Color(a.regalia.PALETTE[a.regalia.id])
	title=s.NAMES[a.regalia.id]
	spoils=g.trophies.LOOT[a.regalia.id]
	style=[0,0,1,1,0,2,2,3,0,1,1,0,2,3,1][a.regalia.id]
	shell=Node3D.new()
	g.add_child(shell)
	var rng=RandomNumberGenerator.new()
	rng.seed=213+a.regalia.id
	for part in a.parts:
		if not part.is_visible_in_tree():continue
		var piece=MeshInstance3D.new()
		piece.mesh=part.mesh
		piece.material_override=part.material_override
		piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shell.add_child(piece)
		piece.global_transform=part.global_transform
		var delta=piece.position-origin
		var velocity=delta.normalized()*rng.randf_range(1.7,5.5)+Vector3.UP*rng.randf_range(2.,6.)
		var axis=Vector3(rng.randf_range(-1.,1.),rng.randf_range(-1.,1.),.3).normalized()
		fragments.append([piece,piece.transform,velocity,axis,rng.randf_range(.04,.31)])
	g.arts.burst(origin,color,125,13.,.58)
	g.pulse(origin,a.y*1.6,color,.6)
	impact.play(g,3,.94+style*.05)

func tick(g,dt):
	strike=maxf(0.,strike-dt)
	timer=maxf(0.,timer-dt)
	if timer<=0:chain=0
	if fragments.is_empty():return
	age+=dt
	if age>=1.8:
		shell.queue_free()
		fragments.clear()
		return
	if age>=.46 and age-dt<.46:
		g.arts.burst(origin+separation,g.GOLD,95,9.,.5)
		g.pulse(Vector3(origin.x,.2,origin.z),14.,color,.74)
		g.sfx(97,.51)
	for piece in fragments:
		var t=maxf(0.,age-piece[4])
		var offset=piece[1].origin-origin
		var v=piece[2]
		var point=piece[1].origin+v*t
		match style:
			0:point.y=maxf(.12,point.y-12.*t*t)
			1:point=origin+offset.rotated(Vector3.UP,t*1.9)+v*t*.65+Vector3.UP*5.*t*t
			2:point=origin+offset*(1.+t*.4)+Vector3.DOWN*10.*t*t
			3:point=origin+offset.rotated(Vector3.UP,t*t*4.)*(1.-smoothstep(.0,1.35,t))+Vector3.UP*t*3.
		point+=separation*smoothstep(0.,.39,age)
		var shrink=1.-.999*smoothstep(.19,1.29,t)
		piece[0].transform=Transform3D(piece[1].basis.rotated(piece[3],t*2.7).scaled(Vector3.ONE*shrink),point)

func ui(g):
	if strike>0. and fragments.is_empty():
		var shade=g.BLUE if last_crit else g.CREAM
		shade.a=strike/.16
		for i in 4:
			var dir=Vector2.RIGHT.rotated(PI*.25+i*PI*.5)
			var pos=Vector2(640,360)+dir*(14.+strike*56.)
			g.hud.draw_line(pos,pos+dir*(10. if last_crit else 5.),shade,2.,true)
	if chain>=2 and timer>0. and fragments.is_empty():
		g.label("PRÉCISION  ×%d"%chain,540,294,14,g.BLUE,200)
		g.rect(587,301,106*timer/1.6,2,g.BLUE)
	if fragments.is_empty():return
	var alpha=smoothstep(.0,.22,age)*(1.-smoothstep(1.37,1.8,age))
	var ink=Color(.035,.045,.07,.86*alpha)
	g.rect(0,0,1280,34*alpha,ink)
	g.rect(0,720-34*alpha,1280,34*alpha,ink)
	for i in 48:
		g.rect(0,480+i*5,1280,5,Color(.018,.021,.037,alpha*smoothstep(0.,44.,i)*.91))
	g.label("C O L O S S E    V A I N C U",320,552,15,Color(g.GOLD,alpha),640)
	g.label(title,320,607,48,Color(g.CREAM,alpha),640,true)
	for side in [-1,1]:
		g.rect(640+side*182-64*alpha,580,128*alpha,1,Color(color,alpha))
	g.label("%s   × %d     ·     +450 couronnes"%[spoils,g.trophies.loot_count],320,646,16,Color(g.GOLD,alpha),640)
