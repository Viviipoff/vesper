extends RefCounted

var strain=0.
var exposed=0.
var grace=0.
var pending=0
var relics=[0,0,0]
const TITLES=["BRAISE","SÈVE","ORAGE"]
const NOTES=["+12 % dégâts critiques","Soin sur élimination","Esquive accélérée"]

var falling=false
var altitude=0.

func grapple_target(s):
	if not s.seen or s.cleared:return Vector3.ZERO
	var g=s.g
	var p=s.boss.gem.global_position
	var ray=p-g.cam.position
	if ray.length()>g.HOOK_RANGE or ray.length()<4.:return Vector3.ZERO
	if ray.normalized().dot(-g.cam.global_basis.z)<.981:return Vector3.ZERO
	if not g.clear_path(g.cam.position,p):return Vector3.ZERO
	return g.cam.position+(ray+Vector3.UP*2.7).limit_length(g.HOOK_RANGE)

func plunge(g):
	altitude=g.motor.position.y
	falling=true
	g.tether=0.
	g.dash=0.
	g.vy=-32.
	g.sfx(155,.2)

func land(g):
	falling=false
	var p=g.motor.position+Vector3.UP*.15
	var power=clampf(altitude-p.y,2.,12.)
	var radius=4.8+power*.27
	g.pulse(p,radius,g.BLUE,.38)
	g.pulse(p,radius*.72,g.GOLD,.23)
	g.sfx(68,.27)
	for k in 18:
		var ray=Vector3.RIGHT.rotated(Vector3.UP,k*TAU/18)
		g.beam(p+ray*.7,p+ray*radius+Vector3.UP*.25,g.GOLD,.044)
	for a in g.units:
		if not a.has("beast") or a.hp<=0:continue
		if a.node.position.distance_to(p)>radius or not g.clear_path(p+Vector3.UP,g.pos(a)):continue
		g.damage(a,70.+power*11.,true)
		if not a.kind:a.stun=maxf(a.stun,1.3)

func threats(g):
	var sectors={}
	for b in g.bolts:
		var delta=g.cam.position-b[0].position
		var eta=delta.dot(b[1])/b[1].length_squared()
		if eta<=0 or eta>.75 or (delta-b[1]*eta).length()>2.2:continue
		var relative=g.cam.to_local(b[0].position)
		if relative.z<0 and abs(relative.x)<-relative.z*.75:continue
		var angle=Vector2(relative.x,relative.z).angle()
		var key=roundi(angle*4./PI)
		if sectors.has(key):continue
		sectors[key]=true
		g.hud.draw_arc(Vector2(640,360),94.,angle-.19,angle+.19,18,g.RED if eta<.38 else g.GOLD,4.,true)

var result=""
var result_time=-10.
var result_color=Color.WHITE
func verdict(g,text,color):
	result=text
	result_color=color
	result_time=g.elapsed

func encounter():
	result_time=-10.
	falling=false
	strain=0.
	exposed=0.
	grace=0.

func choose(g,key):
	if pending<=0 or key not in [KEY_1,KEY_2,KEY_3]:return false
	var i=key-KEY_1
	relics[i]+=1
	pending-=1
	g.sfx(920+i*110,.16)
	g.message(TITLES[i]+"   /   "+NOTES[i])
	return true

func tick(s,dt):
	exposed=maxf(0.,exposed-dt)
	grace=maxf(0.,grace-dt)
	if grace<=0:strain=maxf(0.,strain-dt*.063)
	var a=s.boss
	if a.hp>0:
		if a.node.position.y>0. and exposed>0:a.node.position.y=move_toward(a.node.position.y,0.,dt*24.)
		a.regalia.mat.set_shader_parameter("fracture",minf(1.,exposed*3.))
		for layer in a.regalia.coatings:layer.set_shader_parameter("fracture",minf(1.,exposed*3.))
		if exposed>0:
			a.body.rotation.x=lerpf(a.body.rotation.x,.62,1.-exp(-dt*12.))
			a.body.position.y=lerpf(a.body.position.y,.58,1.-exp(-dt*12.))

func fracture(s):
	var a=s.boss
	strain=0.
	exposed=2.65
	a.stun=exposed
	a.node.position.y=maxf(0.,a.node.position.y)
	a.action="hunt"
	a.delay=2.
	a.cd=1.18
	var g=s.g
	g.pulse(g.pos(a),a.y*2.,g.BLUE)
	g.sfx(122,.32)
	g.primed=maxi(g.primed,2)
	g.counter_cd=0.

func impact(s,a,amount,crit):
	if crit:amount*=1.+.12*relics[0]
	if not a.kind:return amount
	if exposed>0:return amount*1.72
	grace=2.4
	strain+=amount/float(a.max)*(2.85 if crit else 1.94)
	if strain>=1. and amount<a.hp:fracture(s)
	return amount

func intercept(s,a,damage):
	var g=s.g
	if g.counter<=0:
		var hp_before=g.hp
		if a.kind and a.impaired and a.regalia.id in [4,8,11]:damage*=.65
		g.damage(g.player,damage)
		if a.kind:
			var loss=ceili(hp_before-g.hp)
			verdict(g,"−%d PV"%loss if loss>0 else "BLOQUÉ",g.RED if loss>0 else g.BLUE)
		return false
	g.counter=0.
	g.counter_cd=.6
	g.charge=minf(100.,g.charge+15.)
	g.shock(g.cam.position-Vector3.UP*.3,g.pos(a),g.BLUE)
	if a.kind:
		verdict(g,"PARADE",g.GOLD)
		fracture(s)
	else:
		a.stun=1.4
		a.action="rest"
		a.duration=.5
		a.clock=0.
		g.damage(a,75,true,true)
	g.message("RIPOSTE   /   +15 % ULTIME")
	return true

func ui(s):
	var g=s.g
	var age=g.elapsed-result_time
	if age>=0. and age<.64:
		var fade=1.-smoothstep(.26,.64,age)
		var ink=Color(result_color,fade)
		g.label(result,515,450-age*38,18,ink,250,true)
		for j in 8:
			var axis=Vector2.RIGHT.rotated(j*PI*.25+PI*.125)
			var r=32.+84.*sqrt(age)
			g.hud.draw_line(Vector2(640,360)+axis*r,Vector2(640,360)+axis*(r+15.*fade),ink,2.4,true)
	if pending>0 and not s.seen and s.intro<=0:
		g.plate(308,483,664,89,g.INK)
		g.label("CHOISIS UNE RELIQUE",308,505,13,g.GOLD,664)
		for i in 3:
			var x=311+i*220
			g.label("%d   %s"%[i+1,TITLES[i]],x,531,16,g.CREAM,220,true)
			g.label(NOTES[i],x,555,14,g.BLUE,220)
	if not s.seen or g.dead>0:return
	threats(g)
	if g.motor.position.y>2. and g.melee<=0 and not falling:
		g.label("V   /   FRAPPE PLONGEANTE",500,507,14,g.GOLD,280)
	elif g.hook_cd<=0 and grapple_target(s)!=Vector3.ZERO:
		g.label("G   /   GRAPPIN",530,505,14,g.BLUE,220)
	var a=s.boss
	var value=exposed/2.65 if exposed>0 else strain
	if value>.001 and s.seen and g.pos(a).distance_to(g.cam.position)<140.:
		g.rect(361,126,558,3,g.INK)
		g.rect(361,126,558*clampf(value,0.,1.),3,g.BLUE)
	if exposed>0:
		g.plate(477,142,326,36,g.INK)
		g.label("BRÈCHE   /   +72 %%   ·   %.1f s"%exposed,477,166,16,g.BLUE,326)
	elif a.action in ["rush","dive","coil"]:
		var left=maxf(0.,a.duration-a.clock)
		var ready=g.counter_cd<=0
		var text="X   RIPOSTE" if ready else "MAJ   ESQUIVE"
		if a.action=="coil":
			var fraction=clampf(a.clock/a.duration,0.,1.)
			var col=g.RED if fraction>.72 else g.GOLD
			g.hud.draw_arc(Vector2(640,360),42.,-PI*.5,TAU*fraction-PI*.5,48,col,3.,true)
			text=s.arena.MOVES[a.regalia.id]
		g.plate(479,142,322,36,g.INK)
		g.label(text+"    /    "+("DÉCALE-TOI" if a.action=="coil" else "MAINTENANT"),479,166,15,g.GOLD if ready else g.RED,322)
		g.rect(487,175,306*left/a.duration,3,g.RED)
