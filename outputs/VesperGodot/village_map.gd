extends RefCounted
var places=[]
var titles=[]
var target=-1
var prev_mouse
var focus=-1
const SCALE=5.1
const GOLD=Color("f1c587")
const INK=Color("101c25")
const SEA=Color("56d4c2")
func setup(h):
	places=h.town.rooms.duplicate()
	titles=h.town.NAMES.duplicate()
	for i in 3:
		places.append(h.folk[i].position)
		titles.append(h.PEOPLE[i])
	places.append(h.town.lake_center)
	places.append(Vector3(0,0,-54))
	places.append(Vector3(0,0,42))
	titles.append_array(["Pavillon du lac","Orangerie des sources","Maison du thé"])

func project(p):
	return Vector2(498,389)+Vector2(p.x,p.z)*SCALE

func row(i):
	return Rect2(838,98+34*i,383,32)

func pick(p):
	for i in places.size():
		if row(i).has_point(p) or project(places[i]).distance_to(p)<(9. if i in [10,11,12] else 22.):return i
	return -1

func handle(g,e):
	var key=e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
	if g.mode=="play" and key==KEY_M:
		g.stop_shooting()
		prev_mouse=Input.mouse_mode
		g.mode="village_map"
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		g.hud.queue_redraw()
		return true
	if g.mode!="village_map":return false
	var click=e is InputEventMouseButton and e.pressed and e.button_index==1
	if e is InputEventMouseMotion:
		focus=pick(e.position)
		g.hud.queue_redraw()
	if click:
		var id=pick(e.position)
		if id>=0:
			target=id if target!=id else -1
			key=KEY_ESCAPE
		elif Rect2(1100,24,142,52).has_point(e.position):key=KEY_ESCAPE
	if key in [KEY_ESCAPE,KEY_M]:
		g.mode="play"
		Input.mouse_mode=prev_mouse
		g.click_lock=click
		g.hud.queue_redraw()
	return true

func pin(h,p,c):
	h.draw_circle(p,9,INK)
	h.draw_circle(p,6,c)

func draw(g):
	var h=g.hud
	var v=g.haven
	g.rect(0,0,1280,720,INK)
	g.label("Le Refuge",44,62,34,g.CREAM,0,true)
	g.label("PLAN DES QUAIS",262,58,15,GOLD)
	g.label("M   /   Fermer",1100,56,16,g.CREAM,142)
	g.rect(38,88,756,571,Color("1a3337"))
	for i in 19:g.rect(54+i*40,88,1,571,Color("bdd9b710"))
	for i in 14:g.rect(38,111+i*40,756,1,Color("bdd9b710"))
	for i in 75:
		var a=i*2.4
		var point=Vector2(411+341*cos(a),357+245*sin(a))
		h.draw_circle(point,10+6*cos(i),Color("2d5146"))
	var lake=project(places[13])
	for i in 4:h.draw_circle(lake,102-i*6,Color("2a746e").darkened(i*.095))
	g.label("Lac des souvenirs",lake.x-102,lake.y+47,14,g.CREAM,204)
	h.draw_line(lake,project(places[0]),Color("b89b6e"),6.)
	g.rect(432,150,132,410,Color("65584b"))
	g.rect(483,144,30,430,Color("247b81"))
	for z in v.town.river.BRIDGES:
		var p=project(Vector3(0,0,z))
		g.rect(p.x-23,p.y-6,46,12,GOLD)
	g.label("N",725,135,17,GOLD,40)
	h.draw_colored_polygon(PackedVector2Array([Vector2(745,142),Vector2(736,174),Vector2(745,166),Vector2(754,174)]),GOLD)
	g.label("Marché",633,400,15,GOLD)
	h.draw_line(Vector2(607,396),Vector2(627,396),GOLD,1.5)
	g.label("Beffroi",300,318,15,GOLD)
	h.draw_line(Vector2(365,313),Vector2(405,313),GOLD,1.5)
	g.rect(463,308,70,9,Color("d7ac6e"))
	for i in places.size():
		var p=project(places[i])
		var pos=row(i).position
		var selected=i==focus or i==target
		var hue=SEA if selected else GOLD if i>=10 else g.CREAM
		if selected:g.rect(pos.x,pos.y,383,32,Color("28514c"))
		g.label("%02d"%(i+1),pos.x+10,pos.y+22,14,GOLD)
		g.label(titles[i],pos.x+53,pos.y+22,16,hue)
		if i<10 and i in v.town.visited:g.label("✓",pos.x+354,pos.y+22,16,SEA)
		if i in [10,11,12]:pin(h,p,hue)
		else:
			var size=Vector2(55,61) if i<10 else Vector2(72,40)
			h.draw_rect(Rect2(p-size*.5,size),Color(v.town.HUES[i]) if i<10 else Color("495568"))
			h.draw_rect(Rect2(p-size*.5,size),hue,false,1.8)
			g.label("%02d"%(i+1),p.x-22,p.y+6,16,g.CREAM,44)
	var here=project(g.motor.position).clamp(Vector2(53,102),Vector2(779,645))
	if v.orders.active>=0:
		var goal=project(v.orders.goal)
		h.draw_arc(goal,16,0,TAU,32,GOLD,3.)
		pin(h,goal,GOLD)
	var f=Vector2.UP.rotated(-g.cam.rotation.y)
	h.draw_circle(here,13,INK)
	h.draw_colored_polygon(PackedVector2Array([here+f*12,here+f.rotated(2.48)*11,here-f*4,here+f.rotated(-2.48)*11]),SEA)
	g.label("Clique sur une adresse pour la suivre ou retirer le repère.",42,695,16,g.CREAM)
	g.label("Maisons visitées    %d / 10"%v.town.visited.size(),849,695,15,GOLD)

func guide(g):
	if target<0:return
	var p=places[target]+Vector3.UP*1.6
	var dist=g.cam.position.distance_to(p)
	if dist<3.:
		target=-1
		return
	var local=g.cam.to_local(p)
	var dir=Vector2(local.x,local.z).normalized()
	var at=Vector2(640,360)+dir*125.
	g.hud.draw_colored_polygon(PackedVector2Array([at+dir*11,at+dir.rotated(2.44)*9,at+dir.rotated(-2.44)*9]),SEA)
	g.plate(824,80,432,41,INK)
	g.label(titles[target]+"    ·    %d m"%roundi(dist),824,107,16,SEA,432)
