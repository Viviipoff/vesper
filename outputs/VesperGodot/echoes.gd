extends RefCounted
const PLACES=["LES SERRES","PORT AZUR","LES HALLES","LE BEFFROI","LE BERCEAU"]
const LORE=[
"À la crue, ma sœur a confié sa voix aux arbres. Ce matin, elle a appelé.",
"Le port s’est tu. Sous les quais, les racines répètent les noms des disparus.",
"Les marchands vendaient des souvenirs. La forêt les a tous rachetés.",
"Au premier gel, les cloches ont sonné sous la neige. Quinze voix. Un seul cœur.",
"Ma sœur n’est plus prisonnière. Elle tient la porte. Brise le cœur pour la libérer."]
const NAMES=["Ambre","Le Vannier","Dame Ortie","Écume","Le Naufrageur","Mère des marées","Scorie","Le Brocanteur","Cerf de cuivre","Givre","La Veilleuse","Roi sans voix","Vigile","L’Archiviste","La Racine-Mère"]
const ROUTES=[
[Vector3(0,0,-12),Vector3(-61,0,20),Vector3(52,0,-54)],
[Vector3(-12,0,-7),Vector3(63,0,43),Vector3(-62,0,-56)],
[Vector3(13,0,-14),Vector3(63,0,-56),Vector3(-56,0,48)],
[Vector3(0,0,-19),Vector3(-64,0,-49),Vector3(59,0,50)],
[Vector3(-15,0,-9),Vector3(61,0,12),Vector3(0,0,-62)]]
const TINT=["ffbc72","4de5ff","ff7138","9ffffa","ff477a"]
var chapter=0
var index=0
var g
var boss
var cleared=false
var warnings=[]
var checkpoint=Vector3.ZERO
var intro=0.
func travel(game,n):
	var tree=game.get_tree()
	tree.set_meta("story",n<5)
	tree.set_meta("district",n%5)
	tree.set_meta("grove",true)
	tree.set_meta("expedition",false)
	tree.set_meta("choice",[game.hero,game.level_setting])
	if n>0 and n<5:tree.set_meta("pack",[game.bag.duplicate(),game.money,game.rank,game.points,game.maximum-game.kit[2],game.jet_max,game.kills,game.skills.duplicate(),game.variant.duplicate(),game.tokens])
	else:tree.remove_meta("pack")
	if n>0 and n<5 and not game.test:
		game.progress.set_value("story","checkpoint",[n,tree.get_meta("pack"),game.hero,game.level_setting])
		game.progress.save("user://records.cfg")
	tree.reload_current_scene()
func resume(game):
	var data=game.progress.get_value("story","checkpoint",[])
	if data.is_empty():return
	var tree=game.get_tree()
	tree.set_meta("story",true)
	tree.set_meta("expedition",false)
	tree.set_meta("district",data[0])
	tree.set_meta("pack",data[1])
	tree.set_meta("choice",[data[2],data[3]])
	tree.reload_current_scene()
func open(p,r):
	if p.distance_to(Vector3(0,0,16))<r+6:return false
	for a in ROUTES[chapter]:
		if a.distance_to(p)<r+14 or (abs(a.x-p.x)<r+4 and p.z>a.z and p.z<a.z+21+r):return false
	return true

func build(game,b):
	g=game
	var glass=StandardMaterial3D.new()
	glass.albedo_color=Color("426473")
	glass.metallic=.83
	glass.roughness=.095
	glass.clearcoat_enabled=true
	glass.clearcoat=.91
	b.surfaces[11]=glass
	for i in 11:b.surfaces[i].set_shader_parameter("season",chapter+1)
	b.ground.material_override.set_shader_parameter("season",chapter+1)
	for side in [-1,1]:
		for j in 15:
			b.ruin(Vector3(b.rand(-150,150),0,side*b.rand(104,158)),b.rng.randi_range(7,21),b.rand(5,10))
		for j in 10:
			b.tree(Vector3(side*b.rand(102,142),0,b.rand(-110,110)),b.rand(1.2,2.4))
	for x in range(-3,4):
		for z in range(-3,4):
			var p=Vector3(26*x+b.rand(-5,5),0,23*z+b.rand(-4,4))
			if abs(p.x)<10 or not open(p,10):continue
			if chapter==1 and p.x<0 and p.z>0:continue
			if chapter==4 and p.length()<55:continue
			if b.rand(0,1)<.64:b.ruin(p,b.rng.randi_range(3,10),b.rand(4,8))
			else:b.tree(p,b.rand(1.3,2.8))
	for k in 85:
		var p=Vector3(b.rand(-89,89),0,b.rand(-84,84))
		if open(p,11) and abs(p.x)>8 and p.distance_to(b.SPRING)>20:b.tree(p,b.rand(.45,1.26))
	for side in [-1,1]:
		for i in 9:
			var p=Vector3(side*(9+chapter),0,14-i*9)
			if not open(p,1):continue
			var h=[9.,6.,5.,12.,16.][chapter]
			b.box(p+Vector3.UP*h*.5,Vector3(.88,h,.88),1)
			g.barrier(p+Vector3.UP*h*.5,Vector3(.88,h,.88))
			var span=Vector3(11,.5,4) if chapter!=2 else Vector3(10,.5,9)
			var top=p+Vector3(side*3,h,0)
			b.box(top,span,0)
			g.barrier(top,span)
			for j in 6:b.ivy(top+Vector3(b.rand(-5,5),0,span.z*.51),.6,b.rand(1,6))
			if chapter==0 or chapter==2:
				for j in 5:b.box(top+Vector3(j*2.-4,1.4,0),Vector3(1.95,.11,span.z),11,0,side*.26)
			if chapter==1:
				b.box(top+Vector3(-side*6,2,0),Vector3(16,.49,.5),2,0,side*.27)
				b.box(top+Vector3(-side*13,-1,0),Vector3(.08,3,.08),2)
			if chapter==3 and open(p+Vector3(side*9,0,0),6):b.ruin(p+Vector3(side*9,0,0),12,3)
	if chapter==4:
		b.tree(Vector3(0,0,-127),3.7)
		for j in 14:
			var ring=g.hoop(Vector3(0,13,-77-j*.55),Color(TINT[4])*1.5)
			ring.rotation.x=PI*.5
			ring.scale=Vector3.ONE*(12.+j*.8)
	for n in 3:landmark(b,ROUTES[chapter][n],n)
	for r in ROUTES[chapter]:
		for i in 12:
			var p=r+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)*9.
			b.box(p+Vector3.UP*.1,Vector3(.65,.2,3.8),1,i*TAU/12)
			for j in 8:b.box(p+Vector3(b.rand(-.8,.8),.49,b.rand(-2,2)),Vector3(.65,.86,1),4,j)
	b.flush()
	for x in range(-5,5):
		for z in range(-5,5):
			for i in 345:
				var p=Vector3(x*20+b.rand(0,20),0,z*20+b.rand(0,20))
				if abs(p.x)<3 or p.distance_to(b.SPRING)<20 or (chapter==1 and p.x<0 and p.z>0):continue
				var h=b.rand(.18,1.)*(.71+.33*sin(p.z*.49+p.x*.2))
				for k in 2:b.box(p+Vector3.UP*h*.5,Vector3(h*1.6,h,1),4,k*1.57+i)
				if i%6==0:b.box(p+Vector3.UP*h,Vector3(.29,.27,1),5,i)
			b.flush()
var weather
func lighting(env):
	weather=GPUParticles3D.new()
	var pm=ParticleProcessMaterial.new()
	pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents=Vector3(26,6,26)
	pm.gravity=Vector3(.32,-.27,.1)
	pm.direction=Vector3(.37,-1.,.04)
	pm.initial_velocity_min=1.
	pm.initial_velocity_max=2.7
	pm.spread=24.
	pm.scale_min=.48
	pm.scale_max=1.48
	var leaf=QuadMesh.new()
	leaf.size=Vector2(.046,.046) if chapter==3 else Vector2(.036,.073)
	var m=StandardMaterial3D.new()
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color(["ffd2dd","a0dbfa","ffc361","ffffff","ff98af"][chapter])
	leaf.material=m
	weather.process_material=pm
	weather.draw_pass_1=leaf
	weather.amount=2700 if chapter==3 else 670
	weather.lifetime=8.
	weather.preprocess=5.
	weather.visibility_aabb=AABB(Vector3(-35,-40,-35),Vector3(70,55,70))
	weather.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(weather)
	weather.position=Vector3(0,10,16)
	var tint=Color(["e8ffed","9edcef","ffc090","c2dbff","db88ba"][chapter])
	env.sky.sky_material.set_shader_parameter("tint",tint)
	env.fog_light_color=tint
	env.fog_density=[.004,.005,.006,.008,.006][chapter]
	env.volumetric_fog_albedo=tint
	env.ambient_light_color=tint
	for l in g.get_children():
		if l is DirectionalLight3D and l.shadow_enabled:
			l.light_color=Color(["ffe5bb","ffe3bf","ffad60","d4ecff","ffa5aa"][chapter])
			l.rotation_degrees=Vector3([-36,-48,-19,-25,-14][chapter],-146+chapter*32,0)

func reset():
	for w in warnings:w[0].queue_free()
	warnings.clear()
	var tree=g.get_tree()
	if tree.has_meta("pack"):
		var pack=tree.get_meta("pack")
		g.bag=pack[0].duplicate()
		g.money=pack[1]
		g.rank=pack[2]
		g.points=pack[3]
		g.maximum+=pack[4]
		g.jet_max=pack[5]
		g.kills=pack[6]
		g.skills=pack[7].duplicate()
		g.variant=pack[8].duplicate()
		g.tokens=pack[9]
		g.hp=g.maximum
		g.ammo=g.capacity()
	index=0
	cleared=false
	intro=7.
	checkpoint=Vector3(0,1.55,16)
	encounter()
func respawn():
	g.cam.position=checkpoint
	g.warp_camera()
	if not cleared:g.cam.look_at(boss.node.position+Vector3.UP*1.6)
func encounter():
	var p=ROUTES[chapter][index]
	seen=g.test
	cinema=0.
	boss=creature(p,true)
	boss.node.visible=seen
	for j in 3:
		var minion=creature(p+Vector3.RIGHT.rotated(Vector3.UP,TAU*j/3)*6.,false)
		minion.node.visible=seen
func creature(p,large):
	var a=g.spawn(-1,1 if large else 0,p.x,p.z)
	a.beast=true
	a.home=p
	a.cd=1.5+randf()
	a.volley=0
	a.hp=roundi((1050+chapter*450+index*300 if large else 110+chapter*24)*[.68,1.,1.4][g.level_setting])
	if large and chapter==4 and index==2:a.hp*=2
	a.max=a.hp
	for piece in a.node.find_children("*","MeshInstance3D",true,false):piece.hide()
	var s=(3.35+.44*index+.18*chapter) if large else .71
	a.y=s
	a.node.scale=Vector3.ONE*s
	var shell=Color(["344336","124458","61251c","526783","351637"][chapter])
	var rim=Color(["b49859","76baac","e59f57","d7e8f4","d99078"][chapter])
	var glow=Color(TINT[chapter])*2.4
	glow.a=1.
	a.body=Node3D.new()
	a.node.add_child(a.body)
	var root=a.body
	if large:
		a.regalia=preload("res://regalia.gd").new()
		a.regalia.build(g,a,chapter*3+index)
		a.parts=root.find_children("*","MeshInstance3D",true,false)
		return a
	g.detail(root,Vector3.ZERO,Vector3(1.27,1.24,1.29),shell,0,2)
	for side in [-1,1]:
		for i in 4:
			var part=g.detail(root,Vector3(side*(.4+i*.076),.36-i*.17,.07),Vector3(.44,.55,.96-i*.084),rim if i==0 else shell.lightened(.06*i),side*.37,2)
			part.material_override.metallic=.63
			part.material_override.roughness=.29
		for i in (3+chapter if large else 2):
			var t=float(i)/(chapter+3)
			var extent=.76+sin(t*PI)*.69
			var fin=g.detail(root,Vector3(side*(.64+t*.7),.38-t*.67,-.38),Vector3(.19,extent,.19),rim if i%2==0 else shell,-side*(.4+t+index*.47),1)
			fin.rotation.x=-.57
			fin.mesh.top_radius=.015
		for j in 3:
			var limb=g.detail(root,Vector3(side*.82,-.22,j*.42-.51),Vector3(.16,.88,.17),rim,side*1.03,1)
			limb.rotation.x=(j-1)*.52
			g.detail(root,Vector3(side*1.23,-.58,j*.59-.65),Vector3(.145,.83,.15),shell,side*.13,1)
		for j in 3:g.detail(root,Vector3(side*(.2+.102*j),.18-.11*j,.59),Vector3(.095,.096,.095),glow,0,2,true)
	g.detail(root,Vector3(0,0,.62),Vector3(.34,.48,.2),rim,0,2)
	g.detail(root,Vector3(0,0,.72),Vector3(.18,.32,.11),glow,0,2,true)
	return a
func think(a,dt):
	if not seen:return
	var p=a.node.position
	var delta=g.cam.position-p
	delta.y=0
	var d=delta.length()
	a.body.position.y=1.03+(.08 if not a.kind or a.regalia.id in [3,7,9,10] else .015)*sin(g.elapsed*2+a.phase)
	a.body.rotation.z=.028*sin(g.elapsed*2+a.phase)
	if a.kind:a.regalia.animate(a,g.elapsed)
	a.node.rotation.y=atan2(delta.x,delta.z)
	if d>37 or g.dead>0:return
	var dir=delta.normalized()
	var goal=p+dir*dt*(3.4 if a.kind else 5.)
	if a.kind:
		var stride=[2.6,4.,0.,1.4,3.8,1.8,0.,2.,3.,5.,2.8,1.,0.,1.8,0.][a.regalia.id]
		var drift=sin(g.elapsed*1.42)*float(a.regalia.id in [1,3,4,7,9,10])
		goal=p+(dir*clampf((d-13.)*.4,0.,1.)+dir.cross(Vector3.UP)*drift)*dt*stride
	if (a.kind or d>2) and goal.distance_to(a.home)<12 and g.clear_path(g.pos(a),goal+Vector3.UP*a.y):a.node.position=goal
	a.cd-=dt
	if a.cd>0 or not g.clear_path(g.pos(a),g.cam.position):return
	var enraged=a.hp<a.max*.5
	a.volley+=1
	a.cd=(1.36 if enraged else 2.15) if a.kind else 3.
	var target=g.cam.position-Vector3.UP*.43
	if not a.kind:
		g.launch_bolt(g.pos(a),target,12,false)
		return
	var id=chapter*3+index
	var right=dir.cross(Vector3.UP)
	var origin=g.pos(a)
	var floor_target=Vector3(target.x,.09,target.z)
	var seq=a.volley
	var side=1 if seq%2 else -1
	var tint=Color(a.regalia.PALETTE[id])
	g.pulse(origin,2.1,tint,.36)
	match id:
		0:
			for j in range(-2,3):g.launch_bolt(origin+right*j*.68,target+right*j*1.9,19,false)
		1:
			for j in range(-2,3):mark(floor_target+right*j*3.5,1.1+abs(j)*.19)
		2:
			for j in 8:
				var offset=dir.rotated(Vector3.UP,j*PI*.25+seq)*7.
				g.launch_bolt(target+offset,target,13,false)
			mark(floor_target,1.55)
		3:
			for j in 5:mark(floor_target+dir*(j-2)*3.,.84+j*.23)
		4:
			for k in [-1,1]:
				for j in 4:g.launch_bolt(origin+right*k*4.,target+dir*(j-1)*3.,17,true)
		5:
			for j in range(-4,5):
				if j==side:continue
				var offset=right*j*2.
				g.launch_bolt(p+Vector3.UP*.8+offset,target+offset,26,false)
		6:
			for j in 6:
				var top=target+Vector3.UP*9.+right*(j-3)*2.
				g.launch_bolt(top,target+right*(j-3)*1.6,19,false)
			mark(floor_target,1.3)
		7:
			for j in range(-2,3):
				for k in [-1,1]:g.launch_bolt(target+right*9*k+dir*j*2.,target+dir*j*2.,17,false)
		8:
			for k in [-1,1]:
				for j in 3:mark(floor_target+right*k*(7.-j*3.)+dir*(j-2)*2.,.95+j*.36)
		9:
			for j in 6:
				var ray=dir.rotated(Vector3.UP,j*PI/3.+seq*.47)
				for k in range(-1,2):g.launch_bolt(origin,origin+ray.rotated(Vector3.UP,k*.12),17,true)
		10:
			for j in 5:
				var point=floor_target+dir.rotated(Vector3.UP,j*TAU/5+seq)*4.8
				mark(point,.97)
			g.launch_bolt(origin,target,39,true)
		11:
			for j in 4:
				for k in [-1,1]:mark(floor_target+(right if seq%2 else dir)*k*j*3.9,1.+j*.18) if j or k==1 else null
			g.launch_bolt(origin,target,24,false)
		12:
			for j in 3:
				var start=origin+right*side*(j+1)*1.6
				g.launch_bolt(start,target,23,true)
				mark(floor_target-right*side*j*3.3,1.1+j*.2)
		13:
			for j in 7:
				var ghost=target+dir.rotated(Vector3.UP,j*TAU/7+seq)*10.+Vector3.UP*(j%3)
				g.launch_bolt(ghost,target+right*sin(j*2.),21,true)
			if seq%3==0:creature(p+right*4.,false)
		14:
			for j in 24:
				var ray=dir.rotated(Vector3.UP,j*TAU/24+seq*.34)
				g.launch_bolt(p+Vector3.UP*.89,p+Vector3.UP*.89+ray,25,false)
			for j in 7:mark(floor_target+dir.rotated(Vector3.UP,j*1.14+seq)*j*1.31,.92+j*.18)
			if seq%4==0:creature(p+right*4.,false)
	if enraged:g.launch_bolt(origin,target,21,true)
func mark(center,delay):
	var ring=g.hoop(center,g.RED)
	ring.scale=Vector3.ONE*3.4
	warnings.append([ring,g.elapsed+delay])

func tick(dt):
	weather.position=g.cam.position+Vector3.UP*7.
	intro-=dt
	for w in warnings.duplicate():
		if g.elapsed<w[1]:
			w[0].material_override.albedo_color=g.RED.lerp(g.GOLD,.5+.5*cos((w[1]-g.elapsed)*12.))
			continue
		var p=w[0].position
		g.pulse(p,3.4,g.RED)
		if not g.practice:
			for j in 9:
				var edge=p+Vector3.RIGHT.rotated(Vector3.UP,j*TAU/9)*3.1
				g.beam(edge,edge+Vector3.UP*(2.+sin(j)),g.GOLD,.046)
		if Vector2(p.x-g.cam.position.x,p.z-g.cam.position.z).length()<3.4 and g.cam.position.y<3:g.damage(g.player,46)
		w[0].queue_free()
		warnings.erase(w)
	if cleared or boss.hp>0:return
	g.pulse(boss.node.position,9,g.GOLD)
	for enemy in g.units:
		if enemy.has('beast') and enemy.hp>0:
			enemy.hp=0
			enemy.node.hide()
	for w in warnings:w[0].queue_free()
	warnings.clear()
	for bolt in g.bolts:bolt[0].queue_free()
	g.bolts.clear()
	g.money+=450
	g.hp=g.maximum
	g.player.hp=g.hp
	checkpoint=ROUTES[chapter][index]+Vector3.UP*1.55
	index+=1
	if index==3:
		cleared=true
		g.win_state=chapter==4
		g.sfx(1090,.6)
	else:
		g.message("Mémoire retrouvée   /   +450   •   B   Boutique")
		encounter()
func ui():
	if cleared:
		g.plate(266,135,748,103,g.INK)
		g.label("La ville respire. Dans le silence, j’entends enfin son rire." if chapter==4 else "Mémoire restaurée   /   "+PLACES[chapter],266,177,22,g.GOLD,748,true)
		g.label("ENTRÉE    /    Épilogue terminé   •   Retour au mode libre" if chapter==4 else "ENTRÉE    /    Vers "+PLACES[chapter+1],266,212,16,g.CREAM,748)
		return
	var p=g.pos(boss)
	var d=p.distance_to(g.cam.position)
	if seen and d<39:
		var hue=Color(TINT[chapter])
		g.plate(347,76,586,53,g.INK)
		g.label(NAMES[chapter*3+index],357,103,21,g.CREAM,566,true)
		g.rect(361,113,558,6,Color("433644"))
		g.rect(361,113,558*boss.hp/boss.max,6,hue)
		for k in range(1,5):g.rect(361+111.6*k,113,2,6,g.INK)
	g.plate(24,78,243,104,g.INK)
	g.label(SITES[chapter*3+index],38,110,17,g.GOLD,0,true)
	g.rect(38,123,214,5,Color("483a42"))
	g.rect(38,123,214.*(index+1)/3.,5,g.GOLD)
	g.label("%d m     /     B   Boutique"%roundi(d),40,159,15,g.CREAM)
	g.plate(1021,18,235,48,g.INK)
	g.label("%d élim.    /    +%d %% dégâts"%[g.kills,g.hunt_bonus()],1021,48,15,g.GOLD,235)
	if boss.cd<.92 and boss.cd>0 and d<37 and g.clear_path(p,g.cam.position):
		var cue=["ÉVENTAIL   /   Décale-toi","TRESSAGE   /   Avance","ÉPINES   /   Saute","RESSAC   /   Pas de côté","ÉTAU   /   Saute","MARÉE   /   Passe la vague","PLUIE DE FEU   /   Décale-toi","CISAILLE   /   Saute","RAMURE   /   Recule","FLOCON   /   Décale-toi","PRISON   /   Reste au centre","GLAS   /   Saute","GRIFFE   /   Recule","MIROIRS   /   Saute","ÉCLIPSE   /   Saute puis accélère"]
		g.plate(461,146,358,37,g.INK)
		g.label(cue[chapter*3+index],461,170,15,g.GOLD,358)
		g.rect(466,180,348*(1.-boss.cd/.92),3,g.RED)
	var loc=g.cam.to_local(p)
	var dir=Vector2(loc.x,loc.z).normalized()
	var at=Vector2(289,125)
	g.hud.draw_colored_polygon(PackedVector2Array([at+dir*10,at+dir.rotated(2.42)*9,at+dir.rotated(-2.42)*9]),g.GOLD)
	if d>30 and not g.cam.is_position_behind(p):
		var screen=g.cam.unproject_position(p+Vector3.UP*5)
		g.label("◆   %d m"%roundi(d),screen.x-49,screen.y,16,g.GOLD,98)
	if intro>0:
		g.plate(191,528,898,47,g.INK)
		g.label(LORE[chapter],191,558,18,g.CREAM,898,true)

const SITES=["La nef de verre","La filature","Le jardin des dents","Le phare englouti","Les chantiers navals","Le brise-lames","Les hauts fourneaux","La gare des heures","Le pavillon de chasse","Le gouffre blanc","La chapelle muette","La citadelle","Les catacombes","La bibliothèque noyée","Le dernier verger"]
var seen=false
var cinema=0.
var saved_view
var saved_fov
var landed=false
func landmark(b,p,n):
	var id=chapter*3+n
	var base=p+Vector3(0,0,-13)
	for side in [-1,1]:
		var foot=base+Vector3(side*(10+n*2),0,0)
		var height=[13,18,8,23,12,10,19,15,9,13,16,24,7,18,14][id]
		var width=2. if chapter==0 else 3.8
		if chapter==1 and n==0 and side==1:continue
		b.box(foot+Vector3.UP*height*.5,Vector3(width,height,4),1)
		g.barrier(foot+Vector3.UP*height*.5,Vector3(width,height,4))
		for y in range(1,height,3):
			b.box(foot+Vector3.UP*y,Vector3(width+.79,.31,4.7),2)
			for j in [-1,1]:
				b.box(foot+Vector3(j*width*.24,y+1.39,2.09),Vector3(width*.37,2.37,.13),11)
		for j in 6:b.ivy(foot+Vector3(b.rand(-1,1),height,2.31),.42,b.rand(2,9))
		match chapter:
			0:
				for j in 7:
					var t=j*PI/14.
					var arch=base+Vector3(side*(10+n*2)*cos(t),height+7*sin(t),0)
					b.box(arch,Vector3(.32,3.8,5.),2,0,side*t)
					b.box(arch+Vector3(0,0,3.7),Vector3(.14,3.6,2.3),11,0,side*t)
			1:
				if n==0:
					for k in 5:b.box(foot+Vector3(0,height+k*.8,0),Vector3(6 if k in [0,4] else 4,.82,6),2 if k in [0,4] else 11)
					g.detail(g,foot+Vector3.UP*(height+2),Vector3(4.4,1.52,6.2),Color(1.7,1.1,.42),0,2,true)
				else:
					for j in 2:b.box(foot+Vector3(-side*5,height+j,0),Vector3(18,.32,.5),2,0,-side*.26)
					b.box(foot+Vector3(-side*9,height-2,0),Vector3(.09,8,.09),2)
			2:
				for j in 5:
					var slope=Vector3(-side*(j*2.35),height+j*.86,0)
					b.box(foot+slope,Vector3(2.7,.45,6.),2,0,-side*.36)
					b.box(foot+slope+Vector3.DOWN*1.1,Vector3(.19,2.4,.19),2)
				if n==1:
					var clock=g.hoop(foot+Vector3(0,height-3,2.6),g.GOLD)
					clock.rotation.x=PI*.5
					clock.scale=Vector3.ONE*2.5
					b.box(clock.position+Vector3(0,.71,0),Vector3(.15,1.5,.18),2)
					b.box(clock.position+Vector3(.62,0,0),Vector3(1.3,.15,.18),2)
			3:
				for j in 11:b.box(foot+Vector3.UP*(height+j*.66),Vector3(5.-j*.43,.71,5.-j*.43),1)
				for k in 4:
					var pier=foot+Vector3(0,0,k*5.)
					b.box(pier+Vector3.UP*4,Vector3(1.2,8,1.2),0)
					g.barrier(pier+Vector3.UP*4,Vector3(1.2,8,1.2))
					b.box(pier+Vector3(-side*2,9,0),Vector3(6,.69,1.4),1,0,-side*.64)
			4:
				for k in 6:
					var rib=foot+Vector3(0,0,k*3.)
					b.box(rib+Vector3(-side*2,height*.42,0),Vector3(.68,height,.81),6,0,side*.37)
					b.ivy(rib+Vector3(-side*4,height*.86,0),1.,7.)
func reveal(dt):
	if cleared or g.dead>0:return false
	if not seen:
		if g.test or g.cam.position.distance_to(boss.home)>24 or not g.clear_path(g.cam.position,g.pos(boss)):return false
		begin_scene()
	if cinema<=0:return false
	var id=chapter*3+index
	cinema=maxf(0.,cinema-dt)
	var t=1.-cinema/3.6
	var rise=smoothstep(.03,.63,t)
	var home=boss.home
	var offset=Vector3.UP*(-boss.y*3.)
	match id:
		0,3,9,10:offset=Vector3(0,20,0)
		1,4,8:offset=Vector3(-13,0,0)
		5,13:offset=Vector3(0,-6,-9)
		7:offset=Vector3.ZERO
	boss.node.position=home+offset*(1.-rise)
	boss.node.rotation.y=(1.-rise)*(TAU if id==7 else .81)
	boss.body.scale=Vector3.ONE*(.06+.94*rise) if id in [2,7,14] else Vector3.ONE
	boss.regalia.animate(boss,t*3.6)
	var lens=home+Vector3(lerpf(-6.,4.,t)*(1 if id%2 else -1),1.2+t*2.7,16.+3.*sin(t*PI))
	if id in [1,4,9,12]:lens.y+=5.*(1.-rise)
	if id in [3,5,10,14]:lens.x+=3.*sin(t*PI)
	var focus=home+Vector3.UP*boss.y*(.52+rise*(1.24 if id in [5,8,13,14] else .83))
	g.cam.position=lens
	g.cam.look_at(focus)
	var angle=[61.,66.,72.,59.,69.,72.,63.,69.,79.,65.,67.,72.,61.,76.,88.][id]
	g.cam.fov=lerpf(angle+8.,angle,rise)
	if t>.57 and not landed:
		landed=true
		g.sfx(54+id,.87)
		for k in 3:g.pulse(home+Vector3.UP*(.16+k*.18),7.+k*3.,Color(TINT[chapter]),.74+k*.12)
	var back=smoothstep(.78,1.,t)
	g.cam.transform=g.cam.transform.interpolate_with(saved_view,back)
	g.cam.fov=lerpf(g.cam.fov,saved_fov,back)
	if cinema<=0:end_scene()
	return true
func begin_scene():
	seen=true
	landed=false
	saved_view=g.cam.transform
	saved_fov=g.cam.fov
	g.stop_shooting()
	g.gun.hide()
	boss.node.show()
	cinema=3.6
func end_scene():
	cinema=0.
	g.cam.transform=saved_view
	g.cam.fov=saved_fov
	boss.node.position=boss.home
	boss.node.rotation.y=atan2(g.cam.position.x-boss.home.x,g.cam.position.z-boss.home.z)
	boss.body.scale=Vector3.ONE
	g.gun.show()
	for a in g.units:
		if a.has("beast") and a.hp>0:a.node.show()
func title_card():
	var col=Color(TINT[chapter])
	g.rect(0,0,1280,56,g.INK)
	g.rect(0,602,1280,118,g.INK)
	g.label("V E S P E R     /     "+PLACES[chapter].to_upper(),42,35,15,col)
	g.label("ESPACE    /    PASSER",1024,35,14,g.CREAM,214)
	g.label(SITES[chapter*3+index].to_upper(),42,636,15,col)
	g.label(NAMES[chapter*3+index],40,690,46,g.CREAM,0,true)
	g.label("%02d   /   15"%(chapter*3+index+1),1034,674,23,col,205)
	g.rect(0,600,1280*(1.-cinema/3.6),2,col)