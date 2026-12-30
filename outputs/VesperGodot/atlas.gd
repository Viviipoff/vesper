extends RefCounted

const NAMES=[
	["Orangerie","Arbre solaire","Rosace","Jardin suspendu"],
	["Vigie","Docks","Astrolabe","Portique des brumes"],
	["Creuset","Forge royale","Turbine","Aqueduc"],
	["Observatoire","Aiguille","Cadran polaire","Cloître"],
	["Tombeau","Saule des âmes","Éclipse","Voûte des songes"]]
var sites=[]
var found=[]
var lights=[]

func build(s,b):
	var route=s.ROUTES[s.chapter]
	var color=Color(s.TINT[s.chapter])
	for i in 2:
		var start=route[i]
		var finish=route[i+1]
		var side=start.direction_to(finish).cross(Vector3.UP)
		for fraction in [.46,.73]:
			var p=start.lerp(finish,fraction)+side*(19. if fraction<.5 else -34.)
			sites.append(p)
		for j in range(1,int(start.distance_to(finish)/12.)):
			var p=start+start.direction_to(finish)*j*12.+side*4.
			if not s.open(p,3):continue
			b.box(p+Vector3.UP*.65,Vector3(.32,1.3,.32),2)
			b.box(p+Vector3.UP*1.35,Vector3(.46,.22,.46),11)
	for i in sites.size():
		var p=sites[i]
		var ring=s.g.hoop(p+Vector3.UP*3,color*1.7)
		ring.rotation.x=PI*.5
		ring.scale=Vector3.ONE*2.7
		lights.append(ring)
		for k in 16:
			var a=k*TAU/16
			var axis=Vector3.RIGHT.rotated(Vector3.UP,a)
			var foot=p+axis*9
			b.box(foot+Vector3.UP*.09,Vector3(1,.18,3.55),1,a)
			if k%4==0:continue
			var h=9.+s.chapter*1.6+2.*cos(a*(i+1))
			match i:
				0:
					b.box(foot+Vector3.UP*h*.5,Vector3(.8,h,.8),1,a)
					s.g.barrier(foot+Vector3.UP*h*.5,Vector3(.8,h,.8))
					b.ivy(foot+Vector3.UP*h,1.3,h*.75)
					for j in 9:
						var t=j*PI/18.
						b.box(p+axis*9*cos(t)+Vector3.UP*(h+9*sin(t)),Vector3(.4,1.85,.5),2,a,t)
						b.box(p+axis*9.24*cos(t)+Vector3.UP*(h+9.24*sin(t)),Vector3(.13,1.83,3.55*cos(t)),11,a,t)
				1:
					if k%4==2:b.tree(foot,1.6+s.chapter*.21)
					for j in 5:b.ivy(foot+Vector3.UP*(8+j),1.,6.)
				2:
					for j in 3:
						var t=a+j*.17
						b.box(p+Vector3(0,14,0)+Vector3(cos(t),sin(t),0)*(7+j),Vector3(.8,3.4,.8),2,0,t)
				3:
					for side_sign in [-1,1]:
						var pier=p+Vector3(side_sign*7,0,k*3-22)
						b.box(pier+Vector3.UP*6,Vector3(1,12,1),1)
						s.g.barrier(pier+Vector3.UP*6,Vector3(1,12,1))
						b.box(pier+Vector3(-side_sign*3.5,14,0),Vector3(8,.6,2.8),11,0,-side_sign*.48)
		for j in 3:
			var halo=s.g.hoop(p+Vector3.UP*(21+j*1.6),color)
			halo.scale=Vector3.ONE*(6-j*1.6)
	b.flush()
	var rocks=preload("res://outcrops.gd").new()
	rocks.setup(817+s.chapter)
	# Stream ground cover in independent cells using the existing MultiMesh batches.
	for x in range(-8,8):
		for z in range(-8,8):
			var center=Vector3(x*40+20,0,z*40+20)
			if abs(center.x)<81 and abs(center.z)<81:continue
			var density=sin(x*.87+s.chapter)+cos(z*1.31)
			for j in 3:
				var p=center+Vector3(b.rand(-16,16),0,b.rand(-16,16))
				if not s.open(p,26) or near_site(p):continue
				if s.chapter in [1,2,3] and j!=0:continue
				if s.chapter in [0,4] and (density>.45 or b.rand(0.,1.)<.31) and j==0:
					b.tree(p,b.rand(.7,1.9))
				else:
					var height=b.rand(1.2,5.)*(2.4 if s.chapter==3 else 1.)
					var size=Vector3(3,height,3)
					rocks.place(p+Vector3.UP*height*.43,size,b.rand(-.3,.3),b.rand(-.32,.32))
					s.g.barrier(p+Vector3.UP*height*.5,size)
					for k in 5:
						rocks.place(p+Vector3(b.rand(-1.6,1.6),height*.26,b.rand(-1.6,1.6)),size*.71,k,.23)
					b.ivy(p+Vector3(0,height,1.55),1.6,height*.8)
			for k in [110,0,0,0,71][s.chapter]:
				var patch=center+Vector3(b.rand(-20,20),0,b.rand(-20,20))
				var lush=.5+.25*sin(patch.x*.16+sin(patch.z*.21))+.25*cos(patch.z*.31)
				var h=b.rand(.32,1.14)*(.65+.85*lush)
				for j in 6:
					var p=patch+Vector3(b.rand(-2,2),h*.5,b.rand(-2,2))
					b.box(p,Vector3(h*2,h,1),4,b.rand(0,TAU))
					if lush>.56:
						var sprout=p+Vector3(.76*cos(k+j),-h*.17,.76*sin(k+j))
						b.box(sprout,Vector3(h,.66*h,1),4,k*.31+j)
					if j==0:b.box(p+Vector3.UP*h*.55,Vector3(.42,.42,1),5,k)
			b.flush()
	rocks.flush(s,b)
	var peaks=preload("res://outcrops.gd").new()
	peaks.setup(463+s.chapter,true)
	for k in 120:
		var a=k*TAU/120
		var ray=Vector3.RIGHT.rotated(Vector3.UP,a)
		var distance_to_edge=320./maxf(abs(ray.x),abs(ray.z))
		var margin=b.rand(165,290)
		var height=b.rand(55,175)
		var ridge=.5+.5*sin(a*7.+s.chapter+cos(a*3.))
		if s.chapter==1 and ridge<.58:continue
		var h=height*(.26+ridge*.8)*[.88,.59,.78,1.28,.97][s.chapter]
		var foot=ray*(distance_to_edge+margin)
		peaks.place(foot,Vector3(136,h,154),a,.06)
		if ridge>.54:
			peaks.place(foot-ray*60.,Vector3(94,h*.51,126),a+.34,-.08)
	peaks.flush(s,b)
	b.flush()

var gates=[]
var boost=0.
var combo=0
var active=-1

func make_gates(s):
	var g=s.g
	for leg in 2:
		var start=s.ROUTES[s.chapter][leg]
		var finish=s.ROUTES[s.chapter][leg+1]
		var dir=start.direction_to(finish)
		var right=dir.cross(Vector3.UP)
		for j in range(64,int(start.distance_to(finish))-38,41):
			var p=start+dir*j+Vector3.UP*2.65
			for offset in [0.,6.,-6.,12.,-12.,18.,-18.]:
				var q=p+right*offset
				var valid=true
				for wall in g.blocks:
					if wall.grow(2.6).intersects_segment(q-dir*18.,q+dir*11.)!=null:
						valid=false
						break
				if not valid:continue
				var holder=Node3D.new()
				g.add_child(holder)
				holder.position=q
				holder.look_at(q+dir)
				for k in 2:
					var rim=g.hoop(Vector3.ZERO,g.BLUE if k==0 else g.GOLD)
					rim.reparent(holder,false)
					rim.position=Vector3.BACK*k*.3
					rim.rotation.x=PI*.5
					rim.scale=Vector3.ONE*(2.72+k*.23)
				for i in 12:
					var a=i*TAU/12
					g.detail(holder,Vector3(cos(a),sin(a),0)*2.87,Vector3(.32,.11,.44),g.GOLD,a,0,true)
				holder.hide()
				gates.append([leg+1,holder,false])
				break

func travel(s,dt):
	var g=s.g
	var leg=-1 if s.seen or s.cleared else s.index
	if active!=leg:
		active=leg
		combo=0
		boost=0.
		for gate in gates:gate[1].visible=gate[0]==leg and not gate[2]
	boost=maxf(0.,boost-dt)
	if boost<=0:combo=0
	if leg<1 or g.dead>0:return
	for gate in gates:
		var ring=gate[1]
		if not ring.visible:continue
		ring.rotate_object_local(Vector3.BACK,dt*.47)
		var local=ring.to_local(g.cam.position)
		if abs(local.z)>1.45 or Vector2(local.x,local.y).length()>2.72:continue
		gate[2]=true
		ring.hide()
		combo+=1
		boost=4.2
		g.money+=10*mini(combo,5)
		if s.sail.opened:g.vy=6.
		g.jets=g.jet_max
		s.sail.reserve=1.
		g.cooldown[0]=0.
		g.pulse(ring.position,4.,g.BLUE)
		g.sfx(520.+80.*mini(combo,6),.16)
		break

func reset():
	active=-1
	boost=0.
	combo=0
	for gate in gates:
		gate[2]=false
		gate[1].hide()

func near_site(p):
	for site in sites:
		if p.distance_to(site)<27:return true
	return false

func tick(s,dt):
	travel(s,dt)
	var g=s.g
	for i in sites.size():
		if i in found:continue
		lights[i].rotation.y+=dt*.8
		lights[i].position.y=3.+sin(g.elapsed*2.)*.4
		if g.dead>0 or g.cam.position.distance_to(sites[i])>6.:continue
		found.append(i)
		lights[i].hide()
		g.money+=180
		g.hp=g.maximum
		g.player.hp=g.hp
		g.pulse(sites[i],10,g.GOLD)
		g.sfx(710,.3)
		g.message(NAMES[s.chapter][i]+"   /   +180   •   SOIN   •   VITESSE +")

func ui(s):
	if s.seen:return
	var g=s.g
	if boost>0:
		g.label("COURANT   ×%d    /    +%d"%[combo,10*mini(combo,5)],490,251,16,g.BLUE,300)
		g.rect(553,262,174*boost/4.2,2,g.BLUE)
	var center=Vector2(1170,162)
	g.hud.draw_circle(center,76,g.INK)
	var last=center
	for gate in gates:
		if not gate[1].visible:continue
		var offset=gate[1].position-g.cam.position
		var point=center+Vector2(offset.x,offset.z).rotated(g.cam.rotation.y).limit_length(350.)*.19
		g.hud.draw_line(last,point,Color(.25,.91,.85,.45),1.4,true)
		g.hud.draw_circle(point,2.,g.BLUE)
		last=point
	g.hud.draw_arc(center,74,0,TAU,64,g.GOLD,1.,true)
	for i in range(-1,sites.size()):
		var p=s.boss.home if i<0 else sites[i]
		var delta=p-g.cam.position
		var dir=Vector2(delta.x,delta.z).rotated(g.cam.rotation.y)
		var at=center+dir.limit_length(350.)*.19
		g.hud.draw_circle(at,5 if i<0 else 3.5,g.RED if i<0 else g.BLUE if i in found else g.GOLD)
	g.hud.draw_colored_polygon(PackedVector2Array([center+Vector2(0,-7),center+Vector2(-5,5),center+Vector2(5,5)]),g.CREAM)
	g.label("M   /   CARTE",1080,281,13,g.CREAM,180)
	g.label("RELAIS   %d / 4"%found.size(),1080,257,14,g.GOLD,180)
