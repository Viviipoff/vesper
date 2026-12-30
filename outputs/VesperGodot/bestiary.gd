extends RefCounted

const KINDS=["Mante ambrée","Araignée tisserande","Orchidée carnivore","Méduse des brumes","Crabe cuirassé","Léviathan de récif","Colosse volcanique","Automate orbital","Cervidé de forge","Raie boréale","Spectre polaire","Titan glaciaire","Ver des dunes","Hydre des archives","Arbre ancestral"]
const NOTES=[
["Ses cinq traits couvrent un large éventail.","Décale-toi avant que les lames se croisent."],
["Sa toile éclate du centre vers les bords.","Traverse la ligne au lieu de la longer."],
["Huit épines convergent sur ta position.","Sors du cercle avant la germination."],
["Les remous avancent en ligne droite.","Esquive sur le côté dès le premier anneau."],
["Les deux pinces tirent en tenaille.","Change de profondeur entre les salves."],
["Un seul passage reste dans la vague.","Repère la brèche entre les projectiles."],
["Les braises tombent en rang serré.","Avance ou recule pour quitter la ligne."],
["Deux rafales arrivent par les flancs.","Passe entre deux rangées de tirs."],
["Les impacts se resserrent en V.","Recule avant que les deux pointes se ferment."],
["Six éventails tournent à chaque salve.","Reste à distance pour élargir les intervalles."],
["Cinq sceaux entourent un tir direct.","Évite le trait puis sors entre deux sceaux."],
["La faille alterne entre deux axes.","Coupe en diagonale après le premier choc."],
["Les crocs et les pièges changent de côté.","Franchis la ligne des cercles en biais."],
["Sept échos tirent vers le centre.","Quitte leur point de mire dès leur apparition."],
["Les racines poussent en spirale.","Saute la vague basse puis quitte la spirale."]]
const BUTTON=Rect2(1011,652,232,42)
var back=""
var mouse
var index=0
var view
var pivot
var model
var actor
var angle=.32
var time=0.
var drag=false
var spin=true
var inspect=false
const INSPECT=Rect2(338,79,550,42)
var zoom=1.
var camera
var distance_base
var accent

func handle(g,e):
	var key=e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
	var click=e is InputEventMouseButton and e.button_index==1 and e.pressed
	if g.mode!="journal":
		if not (key==KEY_N or (click and g.mode=="select" and BUTTON.has_point(e.position))):return false
		if not g.mode in ["select","play","pause"] or g.story.cinema>0:return false
		back=g.mode
		mouse=Input.mouse_mode
		g.stop_shooting()
		g.mode="journal"
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		view=SubViewport.new()
		view.size=Vector2i(1050,900)
		view.own_world_3d=true
		view.transparent_bg=true
		view.msaa_3d=Viewport.MSAA_4X
		g.add_child(view)
		camera=Camera3D.new()
		view.add_child(camera)
		camera.fov=29.
		camera.environment=Environment.new()
		camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		camera.environment.ambient_light_color=Color("cadbff")
		camera.environment.ambient_light_energy=.5
		camera.environment.tonemap_exposure=.78
		camera.environment.tonemap_mode=Environment.TONE_MAPPER_ACES
		for setting in [[-37,35,"ffe2b4",2.3],[-15,-128,"80deff",3.9],[28,-35,"a384ee",.7]]:
			var light=DirectionalLight3D.new()
			view.add_child(light)
			light.rotation_degrees=Vector3(setting[0],setting[1],0)
			light.light_color=Color(setting[2])
			light.light_energy=setting[3]
		if g.campaign:index=g.story.chapter*3+mini(g.story.index,2)
		show_entry(g,index)
		return true
	if key in [KEY_N,KEY_ESCAPE] or (click and Rect2(1090,14,164,58).has_point(e.position)):
		view.queue_free()
		view=null
		model=null
		actor=null
		g.mode=back
		Input.mouse_mode=mouse
		g.click_lock=click
		g.hud.queue_redraw()
		return true
	if key==KEY_F or (click and g.trophies.FORGE.has_point(e.position)):
		g.trophies.forge(g,index)
		return true
	if key in [KEY_LEFT,KEY_UP]:show_entry(g,index-1)
	if key in [KEY_RIGHT,KEY_DOWN]:show_entry(g,index+1)
	if key==KEY_SPACE:spin=not spin
	if key==KEY_I or (click and INSPECT.has_point(e.position)):
		inspect=not inspect
		highlight()
		return true
	if e is InputEventMouseButton:
		if e.button_index==1:drag=e.pressed and e.position.x>291 and e.position.x<947
		if click and Rect2(24,92,257,555).has_point(e.position):show_entry(g,int((e.position.y-92)/37))
		if e.pressed and e.button_index in [4,5]:zoom=clampf(zoom*(.89 if e.button_index==4 else 1.12),.52,1.52)
	if drag and e is InputEventMouseMotion:
		angle+=e.relative.x*.012
		spin=false
	return true

func show_entry(g,n):
	index=posmod(n,15)
	if is_instance_valid(pivot):pivot.queue_free()
	pivot=Node3D.new()
	view.add_child(pivot)
	actor={ "kind":1,"body":Node3D.new(),"hp":100,"max":100,"cd":2.,"last_cast":-10.,"volley":0 }
	g.story.arena.init(actor,1)
	pivot.add_child(actor.body)
	model=preload("res://regalia.gd").new()
	model.build(g,actor,index)
	highlight()
	accent=model.fire.lightened(.23)
	var bounds=AABB()
	for part in pivot.find_children("*","MeshInstance3D",true,false):
		if part.mesh:
			var box=part.global_transform*part.get_aabb()
			bounds=box if not bounds.has_volume() else bounds.merge(box)
	actor.body.position-=bounds.get_center()
	distance_base=maxf(2.6,maxf(bounds.size.y,maxf(bounds.size.x,bounds.size.z)*.9)*2.53)
	angle=.28
	time=0.
	zoom=1.
	spin=true
	drag=false
	tick(g,0.)

func highlight():
	for coating in model.coatings:coating.set_shader_parameter("inspect",inspect)
	for piece in pivot.find_children("*","MeshInstance3D",true,false):
		if piece.has_meta("breakable") and piece.material_override is ShaderMaterial and piece.material_override.shader==preload("res://membrane.gdshader"):
			piece.material_override.set_shader_parameter("inspect",inspect)

func tick(g,dt):
	time+=dt
	if spin and not drag:angle+=dt*.24
	pivot.rotation.y=angle
	actor.gait=time*3.
	actor.cd=3.6-fmod(time,3.6)
	model.animate(actor,time)
	camera.position=Vector3(0,.1,1)*distance_base*zoom
	camera.look_at(Vector3.ZERO)
	g.hud.queue_redraw()

func draw(g):
	var h=g.hud
	var mute=Color("9faebd")
	var total=0
	for i in 15:
		if g.progress.get_value("hunts",str(i),0)>0:total+=1
	g.rect(0,0,1280,720,Color("0c121c"))
	g.label("Carnet de chasse",32,54,32,g.CREAM,0,true)
	g.label("%02d / 15   ESPÈCES VAINCUES"%total,343,50,15,g.GOLD)
	g.label("ÉCHAP    Fermer",1090,49,16,g.CREAM,160)
	g.rect(32,75,1216,1,Color("394454"))
	for i in 15:
		var y=92+i*37
		var active=i==index
		if active or Rect2(24,y,257,37).has_point(g.hud.get_local_mouse_position()):
			g.rect(24,y,257,36,Color("243342"))
			g.rect(24,y,3,36,accent)
		g.label("%02d"%(i+1),36,y+24,13,accent if active else mute)
		g.label(g.story.NAMES[i],70,y+24,16,g.CREAM if active else mute)
		if g.trophies.equipped(g)==i:g.label("◆",251,y+24,15,g.GOLD)
		elif g.progress.get_value("hunts",str(i),0)>0:h.draw_circle(Vector2(265,y+18),4,g.GOLD)
	var center=Vector2(615,365)
	for j in range(24,0,-1):h.draw_circle(center,j*12,Color(accent,.009))
	for r in [218,268]:h.draw_arc(center,r,0,TAU,152,Color(accent,.21),1.,true)
	for i in 72:
		var ray=Vector2.RIGHT.rotated(i*TAU/72)
		h.draw_line(center+ray*268,center+ray*(278 if i%6==0 else 272),Color(accent,.42),1.,true)
	h.draw_texture_rect(view.get_texture(),Rect2(293,89,644,552),false)
	g.label(g.story.PLACES[int(index/3.)],941,142,17,accent)
	g.label(g.story.NAMES[index],941,198,29,g.CREAM,0,true)
	g.label(KINDS[index],941,231,18,mute)
	g.rect(941,263,286,1,Color("394454"))
	g.label("ATTAQUE SIGNATURE",941,310,13,g.GOLD)
	g.label(g.story.SPECIAL[index],941,347,22,g.CREAM,0,true)
	for j in 2:
		h.draw_multiline_string(g.font,Vector2(941,378+j*56),NOTES[index][j],HORIZONTAL_ALIGNMENT_LEFT,288,15,-1,mute if j==0 else g.CREAM)
	g.label("Victoires   %02d"%g.progress.get_value("hunts",str(index),0),941,106,14,mute)
	g.trophies.panel(g,index)
	g.label("I   /   "+("Masquer les parties fragiles" if inspect else "Voir les parties fragiles"),338,106,15,Color("79f6cf") if inspect else mute,550)
	g.label(g.trophies.PART[index]+"    ·    "+g.trophies.CONSEQUENCE[index]+"    ·    +1 composant",292,649,15,accent,643)
	g.rect(32,662,1216,1,Color("394454"))
	g.label("←  →    Espèce          Glisser    Pivoter          Molette    Zoom          Espace    Rotation",0,697,16,mute,1280)
