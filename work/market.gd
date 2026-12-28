const ITEMS=[
	["Hellfire",400,"+23% bullet damage"],
	["Escapement",520,"+28% fire rate"],
	["Sixth chamber",330,"+50% magazine size"],
	["Hawkeye",650,"Headshots deal 2.45×"],
	["Iron mantle",480,"+110 maximum health"],
	["Blood jade",760,"Heal 11% of gun damage"],
	["Fleetfoot",350,"+20% speed, faster dash"],
	["Green tonic",430,"Regenerate 7 HP / sec"],
	["Grimoire",580,"+40% ability damage"],
	["Borrowed time",620,"−25% Q and E cooldown"],
	["Storm coil",870,"Every 5th hit arcs for 55"],
	["Eclipse",550,"+50% ultimate charge"]]
const ROLES=["VANGUARD","DUELIST","MARKSMAN"]
const COLORS=[Color("69e5d6"),Color("c49aff"),Color("ffbf70")]
const LORE=["Former prizefighter. Now the last warden of the furnace.","A courier who learned to outrun her own ghost.","A disgraced bell keeper hunting the voice beneath the city."]
const MOVES=[
	["Blast enemies back within 13 m.","Gain 81% damage reduction for 5 s.","Detonate a 24 m ring of fire."],
	["Chain lightning through enemies in 17 m.","Drain nearby enemies and gain a ward.","7 s of rapid fire with infinite ammo."],
	["Stun foes in 21 m for 1.65 s.","Heal yourself and nearby sentinels.","Rain solar fire in a 24 m radius."]]
const TALENTS=[["+65 damage","+2 s ward","+150 damage"],["+55 damage","+45 drain","+4 s duration"],["+1 s stun","+90 healing","+175 damage"]]
var money=450
var bag=[]
var skills=[false,false,false]
var tokens=0
var shots=0
var melee=0.
var flags=[0.,0.]
var roster
var icons
var flares=[]
var sound_wait=0.
var banner=0.
var banked=0
var recent=""
var sprint=0.
var mode_before="play"
var game_font=SystemFont.new()
var click_lock=false

func acquire(path):
	var im=Image.load_from_file("res://"+path+".png")
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

func cell(i):
	return Rect2(68+287*(i%4),156+110*floor(i/4.),274,98)

func slot(i):return Rect2(69+i*65,565,56,56)

func close_market():
	mode="play"
	click_lock=Input.is_mouse_button_pressed(1)
	if not test:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func shop_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode==KEY_B or e.keycode==KEY_ESCAPE:close_market()
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		if Rect2(1045,592,154,56).has_point(e.position):close_market()
		for i in 12:
			if not cell(i).has_point(e.position):continue
			if i in bag:recent="Already equipped"
			elif bag.size()>=6:recent="All slots full. Sell an equipped item first."
			elif money<ITEMS[i][1]:recent="Need %d more crowns"%(ITEMS[i][1]-money)
			else:
				money-=ITEMS[i][1]
				bag.append(i)
				if i==4:
					maximum+=110
					if dead<=0:hp+=110
				if i==2:ammo+=int(kit[3]/2)
				recent=ITEMS[i][0]+" equipped"
				sfx(745,.25)
			return
		for i in bag.size():
			if slot(i).has_point(e.position):
				var id=bag[i]
				money+=int(ITEMS[id][1]*.75)
				if id==4:
					maximum-=110
					hp=min(hp,maximum)
				if id==2:ammo=min(ammo,kit[3])
				recent=ITEMS[id][0]+" sold for %d"%int(ITEMS[id][1]*.75)
				bag.remove_at(i)
				sfx(513,.19)
				return
		for i in 3:
			if Rect2(496,533+45*i,517,41).has_point(e.position):
				if not skills[i] and tokens>0:
					skills[i]=true
					tokens-=1
					sfx(881,.4)
					recent=kit[6+i]+" upgraded"
				elif not skills[i]:recent="Gain a rank to earn a skill point"

func capacity():return int(kit[3]*1.5) if 2 in bag else kit[3]

func icon(i,x,y,n):
	hud.draw_texture_rect_region(icons,Rect2(x,y,n,n),Rect2((i%4)*362,floor(i/4.)*362,362,362))

func portrait(i,dest,face=false):
	var src=Rect2(i*512+48,50,415,415) if face else Rect2(i*512+1,0,510,1024)
	hud.draw_texture_rect_region(roster,dest,src)

func outline(r,c,b=1.):hud.draw_rect(r,c,false,b)

func shop_draw():
	var mouse=hud.get_local_mouse_position()
	rect(0,0,1280,720,Color("070b15f7"))
	label("The Night Exchange",66,80,48,CREAM,0,true)
	label("EQUIP UP TO SIX RELICS     /     MATCH PAUSED",71,112,14,GOLD)
	label("%d   CROWNS"%money,958,74,25,GOLD,240)
	label("RANK %d     •     %d SKILL POINTS"%[rank,tokens],955,107,14,BLUE,244)
	for i in 12:
		var r=cell(i)
		var c=[GOLD,BLUE,COLORS[1]][int(i/4)]
		var x=r.position.x
		var y=r.position.y
		var over=r.has_point(mouse)
		hud.draw_rect(r,Color("282534") if over else Color("101422"))
		outline(r,c if over or i in bag else Color("353142"),2 if over else 1)
		icon(i,x+9,y+15,66)
		label(ITEMS[i][0],x+84,y+30,17,c)
		label(ITEMS[i][2],x+84,y+54,13,CREAM)
		label("EQUIPPED" if i in bag else "◆  %d"%ITEMS[i][1],x+84,y+80,14,BLUE if i in bag else GOLD if money>=ITEMS[i][1] else Color("ca8793"))
	label("LOADOUT    /    CLICK TO SELL AT 75%",69,540,14,GOLD)
	for i in 6:
		var r=slot(i)
		outline(r,RED if r.has_point(mouse) else Color("585467"))
		if i<bag.size():icon(bag[i],r.position.x+2,r.position.y+2,52)
	label(recent,69,658,16,BLUE)
	label("ABILITY MASTERY    /    1 POINT EACH",497,516,14,GOLD)
	for i in 3:
		var r=Rect2(496,533+45*i,517,41)
		hud.draw_rect(r,Color("3b3045") if r.has_point(mouse) else Color("181929"))
		label(["Q","E","F"][i]+"   "+kit[6+i],510,559+45*i,15,CREAM)
		label(TALENTS[hero][i],694,559+45*i,14,BLUE)
		label("ACTIVE" if skills[i] else "+ 1 PT",931,559+45*i,14,GOLD if skills[i] or tokens else Color("797687"))
	rect(1045,592,154,56,BLUE)
	label("B   /   BACK",1045,627,16,INK,154)

func roster_draw():
	rect(0,0,1280,720,Color("0c0f19"))
	var mouse=hud.get_local_mouse_position()
	var accent=COLORS[hero]
	for i in 3:
		var r=Rect2(519+246*i,64,233,557)
		var selected=hero==i
		var over=r.has_point(mouse)
		portrait(i,Rect2(r.position.x,64,233,467))
		for j in 80:rect(r.position.x,374+2*j,233,2,Color(.047,.059,.098,j/79.))
		if not selected: hud.draw_rect(r,Color(0,0,0,.1 if over else .38))
		outline(r,COLORS[i] if selected or over else Color("393746"),2 if selected else 1)
		if selected:rect(r.position.x,64,233,5,accent)
		label(HEROES[i][0],r.position.x,537,30,CREAM,233,true)
		label(ROLES[i],r.position.x,572,14,COLORS[i],233)
		label("0%d"%(i+1),r.position.x,601,12,CREAM,233)
	label("V E S P E R    /    T H E   B E L L   W A R",51,77,14,GOLD)
	label(kit[0].capitalize(),45,169,85,CREAM,0,true)
	label(ROLES[hero]+"    /    "+str(kit[2])+" HP    /    "+kit[1].to_upper(),52,209,15,accent)
	hud.draw_multiline_string(game_font,Vector2(52,246),LORE[hero],HORIZONTAL_ALIGNMENT_LEFT,412,18,-1,CREAM)
	for i in 3:
		var y=319+72*i
		outline(Rect2(54,y,42,42),accent)
		label(["Q","E","F"][i],54,y+28,19,accent,42)
		label(kit[6+i],113,y+14,17,CREAM)
		label(MOVES[hero][i],113,y+38,15,Color("c1c3d0"))
	rect(52,559,400,62,accent.lightened(.16) if Rect2(52,559,400,62).has_point(mouse) else accent)
	label("ENTER LANTERN ROW",73,598,18,INK)
	label("→",395,598,26,INK)
	label(result if result else "Escort the wave. Break the spire. Destroy the heart.",51,658,15,CREAM)
	label("1 – 3    Select     /     Enter    Deploy     /     B    Shop     /     Esc    Controls",519,658,15,Color("b1adbc"))

