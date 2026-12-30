extends RefCounted

const PEOPLE=["Mira • Herboriste","Basile • Armurier","Sol • Messagère"]
const GOODS=[7,0,6]
const GIFTS=["Régénération • 7 PV/s","Dégâts des tirs • +23 %","Vitesse • +20 %"]
var hosts=[]
var plan=preload("res://village_map.gd").new()
var town=preload("res://refuge.gd").new()
var orders=preload("res://orders.gd").new()
var folk=[]
var builders=[]
var next=0
var starting=false
var note=""
var until=0.

func build(g):
	next=g.get_tree().get_meta("district",0)
	starting=g.get_tree().get_meta("starting_refuge",false)
	g.get_window().title="Vesper | Le Refuge"
	g.grove.relic.hide()
	g.grove.sanctuary.hide()
	var b=g.grove
	town.build(g)
	orders.setup(g,town)
	for i in 3:
		var side=-1 if i!=1 else 1
		var p=Vector3(side*3.6,0,7-i*4.)
		var npc=preload("res://citizen.gd").new()
		g.add_child(npc)
		npc.position=p
		folk.append(npc)
		var base=p+Vector3.RIGHT*side*1.72
		var dye=Color(["257664","af4e32","4266a1"][i])
		for z in [-1,1]:
			for x in [-1,1]:
				b.box(base+Vector3(x*1.48,1.58,z*1.66),Vector3(.13,3.16,.13),6)
			var lamp=base+Vector3(-side*1.47,2.52,z*1.66)
			g.detail(g,lamp,Vector3(.21,.41,.21),Color("ffcc72")*2.,0,2,true)
		var awning=g.solid(base+Vector3.UP*3.05,Vector3(3.75,.11,3.72))
		awning.rotation.z=side*.15
		for j in 12:
			var color=dye if j%2==0 else Color("f5e1b4")
			var canvas=town.craft(4,color)
			var roof=g.detail(g,base+Vector3(0,3.05,j*.31-1.71),Vector3(3.75,.11,.31),color,side*.15)
			roof.material_override=canvas
			var hem=base+Vector3(-side*1.83,2.69,j*.31-1.71)
			var scallop=g.detail(g,hem,Vector3(.069,.32,.322),color,0,2)
			scallop.material_override.normal_enabled=true
			scallop.material_override.normal_texture=g.art.maps("fabric_pattern_07")[1]
			g.detail(g,hem-Vector3.UP*.17,Vector3(.052,.085,.052),town.brass,0,2)
		b.box(base+Vector3.UP*.46,Vector3(1.48,.92,3.1),6)
		g.barrier(base+Vector3.UP*.46,Vector3(1.48,.92,3.1))
		for j in 12:
			var spot=base+Vector3(.21*cos(j),.92,j*.236-1.3)
			var h=.19+.09*(1.+sin(j*3.7))
			if i==0:
				var tint=Color(["27a986","de6a37","6f81d4"][j%3])
				g.detail(g,spot+Vector3.UP*h*.48,Vector3(.22,h,.22),tint,0,2)
				g.detail(g,spot+Vector3.UP*h,Vector3(.103,.14,.103),tint,0,1)
				g.detail(g,spot+Vector3.UP*(h+.08),Vector3(.117,.067,.117),town.brass,0,1)
				g.detail(g,spot+Vector3.UP*h*.48,Vector3(.226,.075,.226),Color("ebd2a3"),0,1)
			elif i==1:
				g.detail(g,spot+Vector3.UP*.078,Vector3(.68,.056,.055),town.oak)
				g.detail(g,spot+Vector3(side*.26,.108,0),Vector3(.156,.198,.145),Color("667488"))
				g.detail(g,spot+Vector3(side*.14,.08,0),Vector3(.04,.087,.089),town.brass)
			else:
				g.detail(g,spot+Vector3.UP*.105,Vector3(.183,.61,.183),Color("f6dcab"),PI*.5,1)
				g.detail(g,spot+Vector3.UP*.105,Vector3(.207,.069,.207),dye,PI*.5,1)
				g.detail(g,spot+Vector3.UP*.196,Vector3(.098,.044,.098),Color("bc3524"),0,2)
	for side in [-1,1]:
		for i in 5:
			var p=Vector3(side*25,0,-12-i*5)
			b.box(p+Vector3.UP*6,Vector3(.21,12,.21),6)
			for j in 4:
				b.box(p+Vector3(0,2+j*3,-2.5),Vector3(2,.15,5),6)
				b.box(p+Vector3(0,3.4+j*3,-2.5),Vector3(5.8,.11,.11),2,PI*.5,.53*side)
		for z in [10.,-9.,-21.]:
			var foundation=Vector3(side*23.7,0,z)
			for j in 3:
				var level=foundation+Vector3.UP*(.16+2.7*j)
				b.box(level,Vector3(3.1,.22,4.6),6)
				g.barrier(level,Vector3(3.1,.22,4.6))
				for k in [-1,1]:
					b.box(level+Vector3(-side*1.41,1.35,k*2.15),Vector3(.14,2.7,.14),6)
					b.box(level+Vector3(0,1.22,k*2.15),Vector3(3.9,.13,.11),2,0,k*.69)
				if j==1:
					var worker=preload("res://citizen.gd").new()
					g.add_child(worker)
					worker.position=level+Vector3.UP*.13
					builders.append([worker,worker.position,side])
			for j in 6:
				b.box(foundation+Vector3(.48*j-1.2,.25+j*.09,2.7),Vector3(.38,.33,.41),6)
	for i in 3:
		for j in 21:
			var p=Vector3(j*.65-6.5,5.6-.99*sin(PI*j/20.),8.-i*6.)
			if j<20:b.box(p+Vector3.RIGHT*.32,Vector3(.68,.036,.036),2,0,-.23*cos(PI*j/20.))
			if j%2==0:g.detail(g,p-Vector3.UP*.19,Vector3(.23,.39,.23),Color("ffbc67")*1.8,0,2,true)
	for i in 2:
		var host=preload("res://citizen.gd").new()
		g.add_child(host)
		host.position=Vector3(0,.06,-57.64 if i==0 else 45.64)
		host.rotation.y=PI*i
		orders.dress(g,host,1 if i==0 else 8)
		hosts.append(host)
	plan.setup(self)
	for i in folk.size():orders.dress(g,folk[i],i+10)
	for i in builders.size():orders.dress(g,builders[i][0],i+15)
	for i in town.walkers.size():orders.dress(g,town.walkers[i][0],i+22)
	b.flush()

func host_near(g):
	for i in hosts.size():
		if hosts[i].position.distance_to(g.motor.position)<4.2:return i
	return -1

func delivery(g,host):
	var step=g.progress.get_value("refuge","citrus",0)
	if step==2:
		note="La première infusion du Refuge a le parfum des fleurs de l’orangerie."
	elif host==step:
		g.progress.set_value("refuge","citrus",step+1)
		if step==0:
			note="Soline   « Porte ces oranges à Nilo, de l’autre côté du canal. »"
			plan.target=15
		else:
			note="Nilo   « Juste à temps pour le thé ! »    +90 couronnes"
			g.money+=90
			plan.target=-1
		save(g)
		g.sfx(740,.19)
	else:
		plan.target=14 if step==0 else 15
		note="Nilo   « Soline récolte les oranges sous la verrière au nord. »" if step==0 else "Soline   « Nilo t’attend à la maison du thé. »"
	until=g.elapsed+4.

func closest(g):
	for i in folk.size():
		if folk[i].position.distance_to(g.motor.position)<3.35:return i
	return -1

func save(g):
	var pack=g.story.pack_for(g)
	g.get_tree().set_meta("pack",pack)
	if g.test or g.practice:return
	g.progress.set_value("story","checkpoint",[next if next or starting else 5,pack,g.hero,g.level_setting,true])
	g.progress.save("user://records.cfg")

func buy(g,i):
	var item=GOODS[i]
	var price=g.ITEMS[item][1]
	until=g.elapsed+2.
	if item in g.bag:note="Déjà équipé"
	elif g.bag.size()>=6:note="Sac plein • B pour revendre"
	elif g.money<price:note="Il manque %d couronnes"%(price-g.money)
	else:
		g.money-=price
		g.bag.append(item)
		note=GIFTS[i]+" • équipé"
		g.sfx(760,.19)
		save(g)

func handle(g,e):
	if plan.handle(g,e):return true
	if g.mode=="market":return false
	if g.mode=="pause" and e is InputEventKey and e.pressed and e.keycode==KEY_M:
		save(g)
		g.story.travel(g,0)
		return true
	if g.mode!="play":return false
	if e is InputEventMouseButton:return true
	if not e is InputEventKey:return false
	if e.physical_keycode==KEY_E and e.pressed and not e.echo and orders.nearest>=0:
		var resident=orders.nearest
		note=orders.NAMES[resident]+"   « "+orders.JOBS[resident][4 if resident in orders.done else 0]+" »"
		until=g.elapsed+4.
		return true
	if e.physical_keycode==KEY_E and e.pressed and not e.echo and town.nearby>=0:
		town.talking=town.nearby
		town.resume_at=g.elapsed+5.
		note=town.GUIDES[town.nearby]+"   ·   "+orders.directions(town)
		until=g.elapsed+4.
		return true
	if e.physical_keycode in [KEY_CTRL,KEY_V,KEY_Q,KEY_E,KEY_X,KEY_R]:return true
	if not e.pressed or e.echo:return false
	if e.keycode==KEY_ENTER:
		save(g)
		g.story.travel(g,next)
		return true
	if e.physical_keycode==KEY_F:
		var host=host_near(g)
		if host>=0:
			delivery(g,host)
			return true
		var page=town.find_page()
		if page>=0:
			town.keepsakes[page].hide()
			note=town.RELICS[page]+"   •   +75"
			until=g.elapsed+5.
			g.money+=75
			var pages=g.progress.get_value("refuge","pages",[])
			pages.append(page)
			g.progress.set_value("refuge","pages",pages)
			save(g)
			g.sfx(925,.22)
			return true
		if orders.interact(self):return true
		var i=closest(g)
		if i>=0:buy(g,i)
		return true
	return false

func tick(g,dt):
	g.gun.hide()
	if g.mode=="play":
		g.elapsed+=dt
		town.tick(dt)
		orders.tick(dt)
		g.track_camera(dt)
		for actor in builders:
			var phase=g.elapsed*1.2+actor[1].z
			actor[0].stride=phase*5.
			actor[0].gait=absf(cos(phase))
			actor[0].position=actor[1]+Vector3(0,.026*abs(sin(phase*5.)),1.44*sin(phase))
			actor[0].rotation.y=atan2(.32*actor[2],cos(phase))
		for npc in folk:
			var v=g.cam.position-npc.position
			npc.rotation.y=lerp_angle(npc.rotation.y,atan2(v.x,v.z),1.-exp(-dt*5.))
			npc.scale.y=1.+.008*sin(g.elapsed*2.+npc.position.z)
	g.canal.sync(g.detail_mode)
	g.hud.queue_redraw()

func draw(g):
	plan.guide(g)
	g.plate(24,22,295,75,g.INK)
	g.label("LE REFUGE",42,54,23,g.GOLD,0,true)
	g.label("M   Carte",226,53,15,g.CREAM)
	g.label("%d couronnes    •    B   Marché"%g.money,42,81,15,g.CREAM)
	g.label("Maisons visitées    %d / 10"%town.visited.size(),42,119,15,g.CREAM)
	g.plate(814,22,442,46,g.INK)
	g.label("ENTRÉE    /    "+(g.story.PLACES[next] if next or starting else "Nouvelle campagne"),814,51,16,g.GOLD,442)
	for i in folk.size():
		var p=folk[i].position+Vector3.UP*2.35
		if g.cam.is_position_behind(p) or g.cam.position.distance_to(p)>22:continue
		var q=g.cam.unproject_position(p)
		if g.cam.position.distance_to(p)>11.:
			g.hud.draw_circle(q,5,g.GOLD)
		else:
			g.plate(q.x-91,q.y-21,182,30,g.INK)
			g.label(PEOPLE[i],q.x-91,q.y,15,g.CREAM,182,true)
	var who=closest(g)
	var line="Explore les étages   •   Souvenirs %d / 10"%g.progress.get_value("refuge","pages",[]).size()
	if g.motor.position.distance_to(town.lake_center)<10.:
		line="Le pavillon des souvenirs    •    %d pétales éveillés sur 10"%g.progress.get_value("refuge","pages",[]).size()
	if town.find_page()>=0:line="F   /   Recueillir le souvenir   •   +75 couronnes"
	if who>=0:line="F   /   "+GIFTS[who]+"    •    %d couronnes"%g.ITEMS[GOODS[who]][1]
	if town.nearby>=0 and who<0 and town.find_page()<0:
		line="E   /   Demander son chemin à "+town.GUIDES[town.nearby]
	line=orders.prompt(line)
	var host=host_near(g)
	if host>=0:line="F   /   Parler à "+("Soline, l’agrumicultrice" if host==0 else "Nilo, le maître de thé")
	if g.motor.position.y<-.42:line="ESPACE   /   Remonter sur la berge"
	if g.elapsed<until:line=note
	g.plate(175,625,930,52,g.INK)
	g.label(line,175,658,16,g.CREAM,930)
