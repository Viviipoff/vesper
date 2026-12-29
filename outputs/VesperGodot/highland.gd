extends RefCounted
var g
var site
var pads=[]
var loops=[]
var patrol=[]
var stage=0
var falls=0
var rotors=[]
var ships=[]
var checkpoint=0
var grace=0.
const ROUTE=[
 Vector3(0,22,82),Vector3(0,27,64),Vector3(-13,31,49),Vector3(-31,36,37),
 Vector3(-51,40,34),Vector3(-68,47,19),Vector3(-71,51,-3),Vector3(-57,57,-19),
 Vector3(-37,60,-26),Vector3(-16,63,-24),Vector3(3,66,-34),Vector3(19,68,-51),
 Vector3(40,71,-57),Vector3(60,77,-49),Vector3(76,82,-34),Vector3(76,87,-13),
 Vector3(62,92,3),Vector3(42,95,11),Vector3(22,99,3),Vector3(4,105,-9)]
const BASES=[0,3,7,11,15,19]

func build(game,biome):
	g=game
	site=biome
	for loc in [[-31,44,30,.49],[87,78,32,.68],[-82,97,-65,.86],[7,123,-54,.81]]:
		var ship=g.from_blender("Cloudliner",g)
		ship.position=Vector3(loc[0],loc[1],loc[2])
		ship.scale=Vector3.ONE*loc[3]
		ship.rotation.y=.27*ships.size()-.4
		ships.append([ship,ship.position])
	for i in ROUTE.size():
		var p=ROUTE[i]
		var major=i in BASES
		var r=7. if major else 4.25
		var dims=Vector3(2*r,.9,2*r)
		g.barrier(p-Vector3.UP*.45,dims)
		site.box(p-Vector3.UP*.45,dims,0)
		site.box(p-Vector3.UP*1.12,Vector3(r*1.87,.52,r*1.87),2)
		for s in [-1,1]:
			for t in [-1,1]:
				var foot=p+Vector3(s*(r-1),0,t*(r-1))
				var h=p.y+20
				site.box(foot-Vector3.UP*h*.5,Vector3(1.55,h,1.55),0)
				for k in range(3,int(h),6):
					site.box(foot-Vector3.UP*k,Vector3(2.1,.52,2.1),1)
				site.ivy(foot+Vector3(0,.01,t*1.38),1.,5.)
			for k in range(5,int(p.y+14),8):
				site.box(p+Vector3(s*(r-1),-k,0),Vector3(.96,.75,r*2.),1)
				site.box(p+Vector3(0,-k,s*(r-1)),Vector3(r*2.,.75,.96),1)
		for j in 94:
			var a=site.rand(0.,TAU)
			var pos=p+Vector3(cos(a),0,sin(a))*site.rand(.76*r,.98*r)
			site.box(pos+Vector3.UP*.22,Vector3(.97,.54,1),4,a)
			if j%4==0:site.box(pos+Vector3.UP*.45,Vector3(.18,.22,1),5,a)
		for t in [-1,1]:
			for j in 9:
				var pos=p+Vector3(site.rand(-r,r),.07,t*(r+.09))
				site.ivy(pos,.59,site.rand(1.,6.))
		if i%2==0:
			var tree=site.seedling.duplicate()
			g.add_child(tree)
			tree.position=p+Vector3(-r*.83,0,r*.78)
			tree.rotation.y=site.rand(0.,6.)
			tree.scale=Vector3.ONE*(.53 if major else .32)
		var ring=g.hoop(p+Vector3.UP*.08,g.GOLD)
		ring.scale=Vector3.ONE*2.9
		pads.append(ring)
		var gate=g.hoop(p+Vector3.UP*2.5,g.GOLD)
		gate.mesh.inner_radius=.957
		gate.scale=Vector3.ONE*2.48
		var approach=p-ROUTE[maxi(i-1,0)]
		gate.rotation=Vector3(PI/2,atan2(approach.x,approach.z),0)
		loops.append(gate)
		if major and i!=0:
			for side in [-1,1]:
				var path=ROUTE[mini(19,i+1)]-ROUTE[i-1]
				path.y=0.
				var pos=p+path.normalized().cross(Vector3.UP)*side*6.4
				var tower=g.from_blender("Meridian" if side<0 else "Crucible",g)
				tower.position=pos
				tower.scale=Vector3(.25,.55,.25)
				g.barrier(pos+Vector3.UP*2.8,Vector3(2.3,5.6,2.3))
		if i%4==1:
			var path=ROUTE[i+1]-ROUTE[i-1]
			path.y=0.
			var offset=path.normalized().cross(Vector3.UP)*7.
			var at=p+offset
			site.box(at,Vector3(1.,17.,4.) if abs(offset.x)>abs(offset.z) else Vector3(4.,17.,1.),1)
			g.barrier(at,Vector3(1.,17.,4.) if abs(offset.x)>abs(offset.z) else Vector3(4.,17.,1.))
			for j in 6:site.box(at+Vector3(0,j*1.38,0),Vector3(1.06,.14,4.1) if abs(offset.x)>abs(offset.z) else Vector3(4.1,.14,1.06),2)
	# Outlying windmills and abandoned towers establish scale.
	for i in 28:
		var a=i*TAU/28.
		var p=Vector3(cos(a),0,sin(a))*site.rand(110,155)
		var h=site.rand(28,85)
		site.box(p+Vector3.UP*(h*.5-10),Vector3(8,h+20,8),1)
		for j in range(0,int(h),5):
			site.box(p+Vector3.UP*j,Vector3(9,.41,9),0)
		if i%2:continue
		var root=Node3D.new()
		g.add_child(root)
		root.position=p+Vector3.UP*h-p.normalized()*5.
		root.rotation.y=atan2(-p.x,-p.z)
		var wheel=Node3D.new()
		root.add_child(wheel)
		rotors.append(wheel)
		g.detail(wheel,Vector3.ZERO,Vector3.ONE*2.7,Color("946238"),0,2)
		for j in 6:
			var blade=Node3D.new()
			wheel.add_child(blade)
			blade.rotation.z=j*TAU/6.
			g.detail(blade,Vector3.UP*8,Vector3(.28,16.,.32),Color("473b35"))
			g.detail(blade,Vector3(1.1,10,0),Vector3(2.2,11.,.12),Color("d9b685"),-.08)
			for k in 4:g.detail(blade,Vector3(1.1,6.+k*3.,.1),Vector3(2.4,.15,.13),Color("6d5442"))
	site.flush()

func reset():
	stage=1
	falls=0
	checkpoint=0
	grace=0.
	patrol.clear()
	for i in ROUTE.size():
		loops[i].visible=i!=0
		pads[i].material_override.albedo_color=g.BLUE if i==0 else g.GOLD
		if i not in BASES or i==0:continue
		for k in [-1,1]:
			var p=ROUTE[i]+Vector3(3.55*k,0,1.7)
			var a=g.spawn(-1,0,p.x,p.z)
			a.node.position=p
			a.home=p
			a.relay=i
			a.hp=140.+float(i)*7.
			a.max=a.hp
			patrol.append(a)
func respawn():
	g.cam.position=ROUTE[checkpoint]+Vector3.UP*1.57
	g.warp_camera()
	g.cam.look_at(ROUTE[mini(stage,19)]+Vector3.UP*1.8)
	g.vy=0.
	g.locomotion=Vector3.ZERO
	g.dash=0.
	g.shield=1.6
	grace=.4

func guard(a,dt):
	var delta=g.cam.position-g.pos(a)
	a.cd-=dt
	a.node.rotation.y=atan2(delta.x,delta.z)
	g.pose_guard(a,false,dt)
	if delta.length()<27 and g.dead<=0 and a.cd<=0 and g.clear_path(g.pos(a),g.cam.position):
		g.launch_bolt(g.pos(a),g.cam.position-Vector3.UP*.32,18,false)
		a.action=1.
		a.cd=1.2

func locked():
	for a in patrol:
		if a.relay==stage and a.hp>0:return true
	return false
func tick(dt):
	for pair in ships:
		pair[0].position=pair[1]+Vector3(6.*sin(g.elapsed*.061),.67*sin(g.elapsed*.42),0)
	for wheel in rotors:wheel.rotation.z+=dt*.21
	grace-=dt
	if g.dead>0 or stage>=ROUTE.size():return
	if g.cam.position.y<ROUTE[checkpoint].y-14 and grace<=0:
		falls+=1
		g.elapsed+=4.
		respawn()
		g.message("RECOVERY    /    +4 s")
		return
	var p=ROUTE[stage]
	loops[stage].material_override.albedo_color=(g.RED if locked() else g.BLUE)*(1.6+.5*sin(g.elapsed*4.))
	loops[stage].material_override.albedo_color.a=1.
	if (g.cam.position-p-Vector3.UP*2.).length()>3.55 or locked():return
	g.money+=320 if stage in BASES else 90
	g.jets=g.jet_max
	g.fuel_clock=0.
	g.hook_cd=0.
	g.jumps=1
	g.pulse(p+Vector3.UP*.2,6.,g.BLUE)
	g.sfx(824,.3)
	loops[stage].hide()
	pads[stage].material_override.albedo_color=g.BLUE
	checkpoint=stage
	stage+=1
	if stage==ROUTE.size():
		g.win_state=true
		g.old_best=g.progress.get_value(g.kit[0]+str(g.level_setting)+"_sky","best",0)
		g.archive(true)
		g.mode="over"
	elif checkpoint in BASES:
		g.message("RELAY SECURED   /   +320   /   B   SHOP")
		g.hp=g.maximum
		g.charge=100.
func ui():
	if stage>=ROUTE.size():return
	var p=ROUTE[stage]+Vector3.UP*2.
	var d=p.distance_to(g.cam.position)
	g.plate(26,86,216,103,g.INK)
	g.label("SKYLINE   /   %02d OF 19"%(stage-1),38,111,15,g.GOLD)
	g.label("Clear both sentries" if locked() else "Reach the cyan ring",38,136,15,g.CREAM)
	g.label("G  Grapple    SHIFT  Boost",38,161,13,g.BLUE)
	g.rect(38,174,191.*(stage-1)/19.,3,g.GOLD)
	var local=g.cam.to_local(p)
	var dir=Vector2(local.x,local.z).normalized()
	var at=Vector2(640,123)
	g.hud.draw_colored_polygon(PackedVector2Array([at+dir*11,at+dir.rotated(2.42)*9,at+dir.rotated(-2.42)*9]),g.GOLD)
	g.label("%d m"%ceili(d),596,156,14,g.CREAM,88)
	if not g.cam.is_position_behind(p):
		var screen=g.cam.unproject_position(p+Vector3.UP*3.4)
		if screen.y>80 and screen.y<570 and screen.x>180 and screen.x<1100:
			g.plate(screen.x-43,screen.y-21,86,24,g.INK)
			g.label("RELAY %02d"%stage,screen.x-43,screen.y-4,12,g.RED if locked() else g.BLUE,86)
	g.label("%d FALLS   /   +%d s"%[falls,falls*4],1050,50,15,g.GOLD,200)
