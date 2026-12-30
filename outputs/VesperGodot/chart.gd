extends RefCounted

const ORIGIN=Vector2(385,360)
const SCALE=.94
var selected=-1
var pin=null
var footprints=[]

func project(p):
	return ORIGIN+Vector2(p.x,p.z)*SCALE

func row(i):
	return Rect2(752,227+i*64,444,55)

func available(s):
	return selected in s.atlas.found and not s.seen and not s.cleared and s.g.dead<=0

func handle(s,e):
	var g=s.g
	var key=e.keycode if e is InputEventKey and e.pressed and not e.echo else KEY_NONE
	if g.mode!="chart":
		if g.mode!="play" or key!=KEY_M or g.dead>0:return false
		g.stop_shooting()
		g.mode="chart"
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		footprints.clear()
		for wall in g.blocks:
			var size=Vector2(wall.size.x,wall.size.z)*SCALE
			var p=project(wall.position)
			if Rect2(84,59,602,602).has_point(p):footprints.append(Rect2(p,size.max(Vector2.ONE)))
		return true
	if key in [KEY_ESCAPE,KEY_M]:
		g.play()
		return true
	if key in [KEY_UP,KEY_DOWN]:
		selected=posmod(selected+(1 if key==KEY_DOWN else -1),4)
		pin=s.atlas.sites[selected]
	var jump=key==KEY_ENTER
	if e is InputEventMouseButton and e.pressed:
		var mouse=g.hud.get_local_mouse_position()
		if e.button_index==MOUSE_BUTTON_RIGHT:
			selected=-1
			pin=null
		elif e.button_index==MOUSE_BUTTON_LEFT:
			if Rect2(84,59,602,602).has_point(mouse):
				selected=-1
				var dest=(mouse-ORIGIN)/SCALE
				pin=Vector3(clampf(dest.x,-316,316),0,clampf(dest.y,-316,316))
			for i in 4:
				if row(i).has_point(mouse) or project(s.atlas.sites[i]).distance_to(mouse)<16:
					selected=i
					pin=s.atlas.sites[i]
					break
			jump=Rect2(752,512,444,54).has_point(mouse)
	if jump and available(s):
		s.ascent.stop()
		g.cam.position=s.atlas.sites[selected]+Vector3.UP*1.55
		g.warp_camera()
		g.vy=0.
		g.cam.look_at(s.boss.home+Vector3.UP*2.)
		g.sfx(803,.28)
		pin=null
		selected=-1
		g.play()
		g.click_lock=true
	return true

func marker(g,p,c,r):
	g.hud.draw_circle(p,r+2,g.INK)
	g.hud.draw_circle(p,r,c)

func draw(s):
	var g=s.g
	var ink=Color("09151e")
	var tint=Color(s.TINT[s.chapter])
	g.rect(0,0,1280,720,Color("071019f5"))
	g.rect(84,59,602,602,ink.lerp(tint,.06))
	for k in 11:
		g.rect(84+k*60,59,1,602,Color("cedcef17"))
		g.rect(84,59+k*60,602,1,Color("cedcef17"))
	for r in footprints:g.hud.draw_rect(r,Color("a1ced53b"))
	var route=s.ROUTES[s.chapter]
	for j in 2:
		var start=project(route[j])
		for gate in s.atlas.gates:
			if gate[0]!=j+1:continue
			var end=project(gate[1].position)
			g.hud.draw_line(start,end,Color(g.BLUE,.47),1.6,true)
			marker(g,end,g.BLUE if gate[2] else g.CREAM,2.)
			start=end
		g.hud.draw_line(start,project(route[j+1]),Color(g.BLUE,.47),1.6,true)
	for j in 3:
		var p=project(route[j])
		var col=g.BLUE if j<s.index else g.RED if j==s.index else Color("8ba3af")
		g.hud.draw_arc(p,24,0,TAU,48,col,1.3,true)
		g.hud.draw_circle(p,14,ink)
		g.label(["I","II","III"][j],p.x-18,p.y+5,15,col,36,true)
	g.label("N",360,48,14,g.GOLD,50)
	g.label("V E S P E R    /    ATLAS   %02d"%[s.chapter+1],752,83,15,tint)
	g.label(s.PLACES[s.chapter],749,139,39,g.CREAM,0,true)
	g.label(s.SITES[s.chapter*3+s.index] if not s.cleared else "Chapitre terminé",753,177,20,g.CREAM)
	g.label("RELAIS DÉCOUVERTS     %d / 4"%s.atlas.found.size(),752,211,13,tint)
	for i in 4:
		var p=project(s.atlas.sites[i])
		var col=g.BLUE if i in s.atlas.found else g.GOLD
		var r=row(i)
		var hover=r.has_point(g.hud.get_local_mouse_position())
		g.hud.draw_rect(r,Color(col,.19 if i==selected or hover else .055))
		g.rect(r.position.x,r.position.y,3,55,col)
		g.label("%02d"%(i+1),770,r.position.y+34,15,col)
		g.label(s.atlas.NAMES[s.chapter][i],813,r.position.y+34,17,g.CREAM)
		g.label("%d m"%roundi(g.cam.position.distance_to(s.atlas.sites[i])),1090,r.position.y+34,15,col,90)
		marker(g,p,col,10)
		g.label(str(i+1),p.x-11,p.y+5,13,ink,22)
	if pin!=null:g.hud.draw_arc(project(pin),16,0,TAU,36,g.GOLD,2.,true)
	var player=project(g.cam.position)
	var dir=Vector2.UP.rotated(-g.cam.rotation.y)
	g.hud.draw_colored_polygon(PackedVector2Array([player+dir*11,player+dir.rotated(2.42)*9,player+dir.rotated(-2.42)*9]),Color.WHITE)
	g.rect(752,512,444,54,g.GOLD if available(s) else Color("22313c"))
	var action="ENTRÉE   /   Voyager" if available(s) else "Voyage indisponible en combat" if s.seen and not s.cleared else "Sélectionne un relais découvert"
	g.label(action,752,545,16,ink if available(s) else g.CREAM,444)
	g.label("Clic   Poser un repère      Clic droit   Effacer",752,609,15,g.CREAM)
	g.label("M  /  ÉCHAP     Reprendre",752,651,15,tint)

func guide(s):
	var g=s.g
	if pin==null:return
	var delta=pin-g.cam.position
	if delta.length()<6.:
		pin=null
		selected=-1
		return
	var dir=Vector2(delta.x,delta.z).rotated(g.cam.rotation.y).normalized()
	var p=Vector2(640,360)+dir*Vector2(445,174)
	g.hud.draw_arc(p,8,0,TAU,24,g.GOLD,3.,true)
	g.label("%d m"%roundi(delta.length()),p.x-45,p.y+29,15,g.GOLD,90)
