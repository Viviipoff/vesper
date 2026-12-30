extends RefCounted

const NAMES=["Éloi","Iris","Nour","Alma","Marin","Lise","Oren","June","Sacha","Naël"]
const JOBS=[
	["Les visiteurs se perdent en venant du lac.","Pose ma carte à l’entrée du ponton.",-26,34,"Ils pourront enfin trouver le marché sans mouiller leurs bottes."],
	["La place manque de fleurs depuis la crue.","Plante mes boutures sur le quai.",3,14,"Ces fleurs résistent même aux pluies de Port Azur."],
	["Les ouvriers me rapportent des livres sauvés des eaux.","Installe la boîte à livres près du pont.",-4,17,"Je garderai une étagère pour les histoires du Refuge."],
	["À la relève, on mange encore debout.","Monte le banc au pied de la tour.",-4,-10,"Ce soir, on partagera le pain au bord du canal."],
	["La brume a emporté notre feu de rive.","Rallume la lanterne du pavillon.",-35,27,"Les barques verront la rive depuis les roseaux."],
	["J’ai cousu le premier fanion de notre guilde.","Hisse-le à la sortie du marché.",4,22,"Tu vois ce bleu ? C’est la couleur de mon ancien toit."],
	["La cloche du chantier a perdu son support.","Fixe la cloche près des échafaudages.",22,-4,"Un coup pour la relève, deux pour le repas."],
	["Les lettres s’entassent sur mon établi.","Pose la boîte aux lettres sur le quai.",4,-16,"Le courrier repart demain à l’aube."],
	["Il manque une voix au vent du lac.","Suspends mon carillon près des nénuphars.",-42,34,"Même d’ici, j’imagine la mélodie."],
	["J’ai calculé la position du nord cette nuit.","Assemble le cadran au bout de la rue.",0,-35,"Les apprentis pourront lire le ciel en plein jour."]]
var people=[]
var done=[]
var active=-1
var returning=false
var nearest=-1
var marker
var goal=Vector3.ZERO
var scene
var citizens=[]
func dress(g,npc,i):
	npc.tailor(i,Color(g.haven.town.HUES[i%10]))
	citizens.append(npc)

func site(i):
	return Vector3(JOBS[i][2],.1,JOBS[i][3])

func setup(g,town):
	scene=g
	done=g.progress.get_value("refuge","orders",[]).duplicate()
	active=g.progress.get_value("refuge","active",-1)
	returning=g.progress.get_value("refuge","returning",false)
	for i in 10:
		var npc=preload("res://citizen.gd").new()
		g.add_child(npc)
		npc.position=town.rooms[i]+Vector3(0,.06,-1.47)
		npc.scale=Vector3.ONE*(.93+.055*(i%4))
		people.append(npc)
		dress(g,npc,i)
		if i in done or (active==i and returning):install(i)
	marker=g.hoop(Vector3.ZERO,g.GOLD)
	marker.scale=Vector3.ONE*1.04
	marker.hide()

func install(i):
	var p=site(i)
	var g=scene
	var wood=Color("63391c")
	var gold=Color("d79241")
	var hue=Color(g.haven.town.HUES[i])
	match i:
		1:
			g.detail(g,p+Vector3.UP*.28,Vector3(.73,.55,2.),wood)
			for k in 21:
				g.detail(g,p+Vector3(.21*sin(k),.73+.1*cos(k),k*.089-.9),Vector3(.21,.32,.19),Color("ff8179") if k%2 else g.GOLD,0,2)
		3:
			for z in [-1,1]:g.detail(g,p+Vector3(0,.22,z),Vector3(.63,.48,.16),wood)
			for k in 4:g.detail(g,p+Vector3(k*.2-.3,.5,0),Vector3(.18,.1,2.7),gold)
			g.detail(g,p+Vector3(-.32,.81,0),Vector3(.11,.48,2.7),wood)
		9:
			for k in 5:
				var ring=g.hoop(p+Vector3.UP*1.63,g.GOLD)
				ring.rotation=Vector3(.38*k,.71*k,.13)
				ring.scale=Vector3.ONE*(1.3-.14*k)
			g.detail(g,p+Vector3.UP*1.62,Vector3.ONE*.65,g.GOLD,0,2,true)
		_:
			g.detail(g,p+Vector3.UP*1.17,Vector3(.16,2.4,.16),wood)
			g.detail(g,p+Vector3(.29,2.31,0),Vector3(1.,.11,.16),gold)
			if i in [4,6,8]:
				for j in (5 if i==8 else 1):
					g.detail(g,p+Vector3(.39+j*.1,1.95-j*.06,0),Vector3(.06 if i==8 else .45,.66,.33),g.GOLD,0,1,i==4)
			else:
				g.detail(g,p+Vector3(.31,1.72,0),Vector3(.92,1.,.13 if i in [0,5] else .49),hue)
				for k in 4:g.detail(g,p+Vector3(.31,1.43+.17*k,.27),Vector3(.7,.058,.035),gold)

func tick(dt):
	var g=scene
	nearest=-1
	if active>=0 or suggested in done:suggested=-1
	for i in people.size():
		var npc=people[i]
		var delta=g.cam.position-npc.position
		var close=delta.length()<3.68 and abs(delta.y)<2.6
		if close:nearest=i
		if close and suggested==i:suggested=-1
		var aim=atan2(delta.x,delta.z) if close else .32*sin(g.elapsed*.85+i)
		npc.rotation.y=lerp_angle(npc.rotation.y,aim,1.-exp(-dt*5.))
		npc.rotation.x=.047*sin(g.elapsed*(1.8+i*.06)+i)
	for citizen in citizens:citizen.animate(g.elapsed,dt,g.cam.position)
	marker.visible=active>=0
	if active>=0:
		goal=people[active].position if returning else site(active)
		marker.position=goal+Vector3.UP*.12
		marker.scale=Vector3.ONE*(1.+.11*sin(g.elapsed*3.))

func near_site():
	return active>=0 and not returning and scene.motor.position.distance_to(site(active))<2.6

func interact(h):
	var g=scene
	if near_site():
		install(active)
		returning=true
		h.note="Travail terminé • Retrouve "+NAMES[active]
	elif nearest<0:return false
	elif nearest in done:
		h.note=NAMES[nearest]+"   « "+JOBS[nearest][4]+" »"
	elif active<0:
		active=nearest
		h.note=NAMES[active]+"   « "+JOBS[active][0]+" »"
	elif nearest==active and returning:
		done.append(active)
		g.money+=140
		h.note=JOBS[active][4]+"  +140 couronnes"
		returning=false
		active=-1
	else:h.note="Termine d’abord la commande de "+NAMES[active]+"."
	h.until=g.elapsed+4.
	g.progress.set_value("refuge","orders",done.duplicate())
	g.progress.set_value("refuge","active",active)
	g.progress.set_value("refuge","returning",returning)
	h.save(g)
	g.sfx(688,.15)
	return true

var suggested=-1
func directions(town):
	if active>=0:return "Retourne voir "+NAMES[active] if returning else JOBS[active][1]
	var best=INF
	for i in people.size():
		if i in done:continue
		var distance=scene.motor.position.distance_squared_to(people[i].position)
		if distance<best:
			best=distance
			suggested=i
	if suggested<0:return "Tout est prêt ! Va voir les fleurs du pavillon au bord du lac."
	return NAMES[suggested]+" cherche de l’aide. Suis la flèche vers "+town.NAMES[suggested]+"."

func prompt(line):
	var g=scene
	if suggested>=0 and active<0:
		goal=people[suggested].position
		g.plate(24,142,411,66,g.INK)
		g.label(NAMES[suggested]+"   ·   %d m"%roundi(g.motor.position.distance_to(goal)),39,168,15,g.GOLD)
		g.label(g.haven.town.NAMES[suggested],39,192,15,g.CREAM)
	if active>=0:
		var target="Retourne voir "+NAMES[active] if returning else JOBS[active][1]
		g.plate(24,142,411,66,g.INK)
		g.label(NAMES[active]+"   •   %d m"%roundi(g.motor.position.distance_to(goal)),39,168,15,g.GOLD)
		g.label(target,39,192,15,g.CREAM)
	if active>=0 or suggested>=0:
		var local=g.cam.to_local(goal)
		var arrow=Vector2(local.x,local.z).normalized()
		var pos=Vector2(640,360)+arrow*89.
		g.hud.draw_colored_polygon(PackedVector2Array([pos+arrow*10,pos+arrow.rotated(2.4)*9,pos+arrow.rotated(-2.4)*9]),g.GOLD)
	if near_site():return "F   /   "+JOBS[active][1]
	if nearest>=0:
		var action="Parler"
		if active<0 and not nearest in done:action="Accepter   •   140 couronnes     E   /   Écouter"
		if nearest==active and returning:action="Recevoir 140 couronnes"
		return "F   /   "+NAMES[nearest]+"   •   "+action
	return line
