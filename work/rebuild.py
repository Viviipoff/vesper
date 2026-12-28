from pathlib import Path
out=Path('../outputs/VesperGodot')
s=Path('oldgodot/main.gd').read_text(encoding="utf-8-sig")
def rep(a,b):
 global s
 assert a in s,a
 s=s.replace(a,b)
def cut(a,b,t):
 global s
 i=s.index(a);s=s[:i]+t+s[s.index(b,i):]
s=s[:s.index('var showcase')]
s+='\n'+Path('market.gd').read_text(encoding='utf-8-sig')+'\n'
rep('var art=', 'var tailor=preload("res://atelier.gd").new()\nvar art=')
rep('art.read_art()', '''roster=acquire("roster")
	icons=acquire("items")
	game_font.font_names=font.font_names
	art.read_art()''')
cut('	if showcase:', '	for a in units:a.node.queue_free()', '''	bag.clear()
	money=450
	skills=[false,false,false]
	flags=[0.,0.]
	tokens=0
	shots=0
	melee=0
	recent=""
	banked=0
	banner=0
	click_lock=false
''')
rep('gun=art.model("gun%d"%hero,cam)','gun=tailor.weapon(cam,hero)\n\tgun.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF')
rep('var node=art.model("unit%d_%d"%[side,kind],self)','var group=tailor.soldier(self,side,kind==1) if kind<2 else []\n\tvar node=art.model("unit%d_%d"%[side,kind],self) if kind>=2 else group[0]')
cut('	if kind<2:\n		for k in [-1,1]:','		a.lane=x','''	if kind<2:
		a.legs=group[2]
		a.body=group[1]
		if kind:node.scale=Vector3.ONE*1.35
		node.rotation.y=PI if side>0 else 0.
''')
rep('if mode=="select":preview()', 'if not Input.is_mouse_button_pressed(1):click_lock=false')
rep('func _input(e):','''func _input(e):
	if mode=="market":
		shop_input(e)
		return
	if mode=="play" and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_B:
		mode="market"
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		recent="Choose an item to buy it."
		return''')
rep('Rect2(68+137*i,311,128,45)','Rect2(519+246*i,64,233,557)')
rep('if Rect2(68,494,397,62).has_point(e.position):play()', '''if (Rect2(52,559,400,62) if mode=="select" else Rect2(68,494,397,62)).has_point(e.position):
			play()
			click_lock=true''')
rep('func draw_hud():','''func draw_hud():
	if mode=="select":
		roster_draw()
		return
	if mode=="market":
		shop_draw()
		return''')
cut('		if mode=="select":\n			label(result','			label("PAUSED', '		if mode=="pause":\n')
rep('label("Advance within 18 m of the objective.",70,403,17)','label("B    Buy relics and improve your abilities",70,373,16)\n\t\tlabel("Advance within 18 m of the objective.",70,403,17)')
rep('ammo<kit[3]', 'ammo<capacity()')
rep('ammo=kit[3]','ammo=capacity()')
rep('[ammo,kit[3]]','[ammo,capacity()]')
rep('d*=.32','d*=.16')
rep('d*=1+.13*(rank-1)','''d*=1+.085*(rank-1)
		if crit and 3 in bag:d*=2.45/1.65''')
rep('charge+d*.103','charge+d*(.098 if 11 in bag else .065)')
rep('if own:kills+=1','''if own:kills+=1
		banked=[86,280,560,780][a.kind] if own else [43,140,350,460][a.kind]
		money+=banked
		banner=1.35''')
rep('points>=5 and rank<6','points>=4 and rank<8')
rep('points-=5','points-=4\n\t\t\ttokens=min(3,tokens+1) if rank<=4 else tokens')
rep('RANK %d   /   +25 HEALTH   +13%% POWER','RANK %d   /   B   OPEN THE EXCHANGE')
rep('cooldown[2]=12.', 'cooldown[2]=9. if 9 in bag else 12.')
rep('shield=[5.,1.5,2.][hero]','shield=[7. if skills[1] else 5.,1.5,2.][hero]')
rep('var heal=[35,35,155][hero]', 'var heal=[35,35,245 if skills[1] else 155][hero]')
rep('a.hp+105','a.hp+(195 if skills[1] else 105)')
rep('damage(a,35,true)','damage(a,80 if skills[1] else 35,true)')
rep('heal+=28','heal+=73 if skills[1] else 28')
rep('boost=7','boost=11 if skills[2] else 7')
rep('else:cooldown[1]=7','else:cooldown[1]=5.25 if 9 in bag else 7')
rep('a.stun=1.65 if','a.stun=(2.65 if skills[0] else 1.65) if')
rep('damage(a,[290,0,320][hero] if index==3 else [115,90,82][hero],true)','''var force=([290,0,320][hero]+([150,0,175][hero] if skills[2] else 0)) if index==3 else ([115,90,82][hero]+([65,55,0][hero] if skills[0] else 0))
		damage(a,force*(1.4 if 8 in bag else 1.),true)''')
rep('cooldown[3]=kit[5]*','cooldown[3]=kit[5]/(1.28 if 1 in bag else 1.)*')
rep('if victim:damage(victim,kit[4]*(1.65 if critical else 1.)*(1.4 if boost>0 else 1.),true,critical)','''if victim:
		var old=victim.hp
		damage(victim,kit[4]*(1.23 if 0 in bag else 1.)*(1.65 if critical else 1.)*(1.4 if boost>0 else 1.),true,critical)
		if old>victim.hp:
			if 5 in bag:hp=min(maximum,hp+(old-victim.hp)*.11)
			shots+=1
			if 10 in bag and shots%5==0:
				for other in units:
					if other.side<0 and other!=victim and other.hp>0 and pos(other).distance_to(pos(victim))<11:
						beam(pos(victim),pos(other),COLORS[1],.11)
						damage(other,55,true)
						break''')
rep('cooldown[0]=2.8','cooldown[0]=1.74 if 6 in bag else 2.8')
rep('dir*dt*(8 if','dir*dt*(1.2 if 6 in bag else 1.)*(8 if')
rep('hp=min(maximum,hp+dt*','if 7 in bag:hp=min(maximum,hp+dt*7)\n\thp=min(maximum,hp+dt*')
rep('if Input.is_mouse_button_pressed(1) and reload','if not click_lock and Input.is_mouse_button_pressed(1) and reload')
rep('var life=[145,445,2300,2850]', 'var life=[175,590,4550,6100]')
rep('if wave>=6:', 'if wave>=9:')
rep('if elapsed>=wave*10:', 'money+=int(elapsed*3)-int((elapsed-dt)*3)\n\t\tbanner-=dt\n\t\tif elapsed>=wave*10:')
rep('if a.kind:a.node.position.x','a.body.position.y=.044*abs(sin(a.phase)) if moving else .009*sin(elapsed*3+a.phase)\n\t\t\tif a.kind:a.node.position.x')
rep('for j in 2:\n				a.legs', 'for j in 2:\n				a.legs')
rep('beam(pos(a),end,BLUE','beam(a.node.to_global(Vector3(0,1.235,.89)) if a.kind<2 else pos(a),end,BLUE')
rep('rect(34,610,262,80,INK)','''rect(28,608,337,82,INK)
	portrait(hero,Rect2(34,614,68,68),true)
	rect(29,20,196,54,INK)
	label("◆  %d"%money,42,54,20,GOLD)
	label("B   SHOP",147,53,15,BLUE)
	if tokens>0:label("%d SKILL POINTS"%tokens,31,96,14,GOLD)
	if banner>0:label("+%d CROWNS"%banked,30,123,15,GOLD)
	for i in bag.size():icon(bag[i],30+43*i,562,38)''')
rep('str(rank),49,646','str(rank),115,646')
rep('ceili(hp),197','ceili(hp),266')
rep('rect(49,663','rect(115,663')
rep('hud.queue_redraw()', 'hud.queue_redraw()')
rep('if ticks==121:', '''if ticks==100:
		mode="market"
		money=1530
		tokens=1
	if ticks==108:close_market()
	if ticks==121:''')
rep('80,81,120','80,81,104,120')
def save(): (out/'main.gd').write_text(s,encoding="utf8")
save()
rep('\n\t\tlabel("Advance', '\n\t\t\tlabel("Advance')
save()
s+='\n'+Path('combat.gd').read_text(encoding="utf-8-sig")
rep('art.model("street",self)','art.model("street",self)\n\tsetup_lane()\n\tprogress.load("user://records.cfg")')
rep('bag.clear()','''variant=[false,false,false]
	for w in warnings:
		w[0].queue_free()
		w[1].queue_free()
	warnings.clear()
	blast_timer=4.
	melee=0
	bag.clear()''')
rep('if cam.position.y<=1.56:vy=7','if cam.position.y<=surface(cam.position)+1.56:vy=7.6\n\t\t\tKEY_V:punch()')
rep('if abs(p.x)>10.3','if surface(p)>p.y-1.55+.45:return false\n\tif abs(p.x)>10.3')
rep('cam.position.y=max(1.55,cam.position.y+vy*dt)\n\tif cam.position.y<=1.55:vy=0','var ground=1.55+surface(cam.position)\n\tcam.position.y=max(ground,cam.position.y+vy*dt)\n\tif cam.position.y<=ground:vy=0')
rep('update_player(dt)','update_player(dt)')
rep('		update_player(dt)','		update_player(dt)\n\t\tlane_tick(dt)')
rep('if hurt>0 or shield>0:', 'lane_ui()\n\tif hurt>0 or shield>0:')
rep('if a.kind==3:\n		result=', 'if a.kind==3:\n\t\tarchive(a.side<0)\n\t\tresult=')
rep('if test:return\n	if not sounds','if test or practice:return\n\tif not sounds')
rep('if start.distance_to(finish)<.01:return','if practice or start.distance_to(finish)<.01:return')
rep('a.node.position.z=max(-40,a.node.position.z-2.2)','surge(a)')
rep('if cam.position.distance_to(pos(a))>(24 if index==3 else [13,17,21][hero])', '''if a.kind>=2 and (target(-1)!=a or cam.position.distance_to(pos(a))>18):continue
		if cam.position.distance_to(pos(a))>(24 if index==3 else [13,17,21][hero]+(6 if variant[0] else 0))''')
rep('if index==3:charge=0\n	if not reached:message("NO ENEMIES IN RANGE")','''if index==3:charge=100 if not reached else (32 if variant[2] else 0)
	if not reached:
		message("NO ENEMIES IN RANGE")
		if index==1:cooldown[1]=0.
	elif hero==0:
		for i in 3:pulse(cam.position-Vector3.UP*(1.4-i*.19),24. if index==3 else 13.,GOLD if i==1 else COLORS[0],.37+i*.07)''')
rep('beam(origin,pos(a),GOLD if hero!=1 else BLUE,.115)','''if hero==1:shock(origin,pos(a),COLORS[1])
		elif hero==2:
			beam(origin,pos(a),GOLD,.136)
			pulse(a.node.position+Vector3.UP*.1,1.93,GOLD)
		else:beam(origin,pos(a),GOLD,.055)''')
rep('if hero==1:origin=pos(a)','if hero==1:origin=pos(a)')
rep('var heal=[35','if variant[1]:cooldown[0]=0.\n\t\tvar heal=[35')
rep('boost=11 if skills[2] else 7','boost=11 if skills[2] else 7\n\t\t\tif variant[2]:charge=32')
rep('if not skills[i] and tokens>0:\n					skills[i]=true','''if not skills[i] and not variant[i] and tokens>0:
					if e.position.x>=850:variant[i]=true
					else:skills[i]=true''')
rep('elif not skills[i]:recent','elif not skills[i] and not variant[i]:recent')
rep('label(TALENTS[hero][i],694,559+45*i,14,BLUE)\n		label("ACTIVE" if skills[i] else "+ 1 PT",931,559+45*i,14,GOLD if skills[i] or tokens else Color("797687"))','''for branch in 2:
			var x=656+branch*194
			var chosen=variant[i] if branch else skills[i]
			var locked=skills[i] or variant[i]
			var col=BLUE if chosen else Color("746e77") if locked else GOLD
			if not locked and Rect2(x,533+45*i,178,41).has_point(mouse):rect(x,533+45*i,164,41,Color("483a42"))
			label(("✓ " if chosen else "")+([["+6 m range","Reset dash","Keep 32% charge"][i],TALENTS[hero][i]][1-branch]),x,559+45*i,14,col)''')
rep('if Rect2(496,533+45*i,517,41)','if Rect2(656,533+45*i,357,41)')
rep('ABILITY MASTERY    /    1 POINT EACH','MASTERY    /    CHOOSE ONE PER ROW FOR 1 POINT')
rep('    •     %d SKILL POINTS','    •     %d SKILL PTS')
rep('%d SKILL POINTS','%d SKILL PTS')
rep('Rect2((i%4)*362,floor(i/4.)*362,362,362)','Rect2((i%4)*362,[0,351,696][int(i/4)],362,[350,343,374][int(i/4)])')
rep('if mode=="select":\n			for i in 3:', '''if mode=="select":
			for j in 3:
				if Rect2(52+136*j,523,126,29).has_point(e.position):level_setting=j
			for i in 3:''')
rep('rect(52,559,400,62,accent', '''for j in 3:
		rect(52+j*136,523,126,29,Color("38414a") if j==level_setting else INK)
		label(["STORY","STANDARD","NIGHTMARE"][j],52+j*136,543,13,accent if j==level_setting else Color("a6a1a1"),126)
	var key=kit[0]+str(level_setting)
	label("PERSONAL BEST    /    "+(str(progress.get_value(key,"best",0))+" s" if progress.has_section(key) else "—")+"      •      %d WINS"%progress.get_value(key,"wins",0),52,692,12,GOLD)
	rect(52,559,400,62,accent''')
rep('d*(.19 if shield','d*[.66,1.,1.38][level_setting]*(.19 if shield')
rep('var life=[175,590,4550,6100][kind]','var life=[175,590,4550,6100][kind]\n\tif side<0:life=roundi(life*[.76,1.,1.18][level_setting])')
rep('a.lane=x','''a.lane=x
		a.role=(wave%4) if not kind and side<0 and (x==-1.2 or wave%4==3) else 0
		if a.role==1:
			a.hp*=1.75
			a.max=a.hp
			detail(node,Vector3(-.25,1.05,.48),Vector3(.51,1.06,.104),Color("352548"),-.15)
			detail(node,Vector3(-.25,1.05,.55),Vector3(.31,.31,.06),GOLD,PI/4,0,true)
		if a.role==2:
			detail(node,Vector3(0,1.64,0),Vector3(.69,.06,.65),Color("341734"),0,1)
			detail(node,Vector3(0,1.228,.81),Vector3(.074,.077,.69),GOLD)
		if a.role==3:
			for k in [-1,1]:detail(node,Vector3(.29*k,1.4,0),Vector3(.052,.51,.054),RED,-k*.68,1,true)''')
rep('var moving=nearest>(13 if a.kind else 10)','var moving=nearest>(13 if a.kind else [10,7,17,4][a.role])')
rep('a.side*dt*(3.45 if a.kind else 3.1)','a.side*dt*(3.45 if a.kind else [3.1,2.95,3.2,5.6][a.role])')
rep('if victim and nearest<[12,17,15,14][a.kind]','if victim and nearest<([12,10,19,6][a.role] if not a.kind else [12,17,15,14][a.kind])')
rep('damage(victim,[17,16,24,21][a.kind])','damage(victim,[17,16,24,21][a.kind] if a.kind else [17,20,23,26][a.role])')
rep('if wave>=9:', 'if wave>=[12,9,6][level_setting]:')
rep('if a.kind==1:spawn(-1,1,1,-32)','if a.kind==1:spawn(-1,1,1,-32)')
rep('a.body.position.y=.044','a.body.position.y=.028')
rep('if a.kind:a.node.position.x=1.04+sin(elapsed*1.37)*1.78','''if a.kind:
				var lane_x=sin(elapsed*1.37)*2.77 if elapsed>a.stun else a.node.position.x
				a.node.position.x=move_toward(a.node.position.x,lane_x,dt*3.5)''')
rep('var status="ARMORED"','var status="ARMORED"')
rep('if not a.kind and a.side>0:a.node.rotation.y=PI','if not a.kind and a.side>0:a.node.rotation.y=PI')
save()

src=Path('oldgodot/main.gd').read_text(encoding="utf-8-sig")
s+='\n'+src[src.index('func detail'):src.index('func regalia')]
save()
rep('if ticks==130:get_tree().quit()', '''if ticks==130:
		play()
		cam.position=Vector3(0,1.55,-4)
		for a in units:
			if a.kind==1:
				a.node.position=Vector3(0,0,-10)
				a.stun=1.
			elif a.kind==0:a.node.position.z+=a.side*4
	if ticks==142:
		cam.position=Vector3(8.9,4.04,7.)
		cam.rotation=Vector3(-.25,.67,0)
	if ticks==149:
		mode="select"
		hero=1
		kit=HEROES[hero]
		play()
		cam.position=Vector3(0,1.55,-5.7)
		blast_timer=.1
		for a in units:
			if a.side<0 and a.kind==0:a.node.position.z=-10
	if ticks==168:power(1)
	if ticks==180:get_tree().quit()''')
rep('104,120,125,129','104,120,125,129,140,147,166,169,170')
rep('muzzle.light_energy=.58','muzzle.light_energy=.24')
rep('muzzle.light_energy=.45','muzzle.light_energy=.23')
rep('if hero==2:\n			origin=', 'if hero==2:\n			origin=')
rep('node.mesh.inner_radius=.965','node.mesh.inner_radius=.988')
rep('if own:message("CLOSE TO 18 M','if own:message("CLOSE TO 18 M') if 'if own:message("CLOSE TO 18 M' in s else None
rep('message("CLOSE TO 18 M  /  "+("SPIRE" if a.kind==2 else "HEART"))','message("PUSH WITH YOUR SENTINELS")')
rep('var tilt=sin(reload_time','var tilt=sin(reload_time')
rep('if test:run_test()', 'if test and not practice:run_test()')
save()
rep('var node=art.model("unit%d_%d"%[side,kind],self) if kind>=2 else group[0]', 'var node=tailor.heart(self,side) if kind==3 else (art.model("unit%d_%d"%[side,kind],self) if kind==2 else group[0])')
rep('a.node.position.y=','a.node.position.y=') if 'a.node.position.y=' in s else None
rep('var origin=cam.position-Vector3.UP*.35','var origin=gun.to_global(Vector3(0,0,-.7))-cam.basis.z*.85')
rep('for i in 8:\n		var next=a.lerp(b,(i+1)/8.)','for i in 8:\n\t\tvar next=a.lerp(b,(i+1)/8.)')
rep('beam(previous,next,c,.044)','beam(previous,next,c,.017)')
rep('if elapsed<6 and notice<=0:label("B    SHOP      /      V    MELEE      /      SIDE RAMPS    PICKUPS",295,151,15,CREAM,690)','''if elapsed<4 and notice<=0:
		rect(417,530,446,29,INK)
		label("B   SHOP     /     V   MELEE     /     SIDE RAMPS   PICKUPS",417,550,14,CREAM,446)''')
rep('if notice>0:label(tip,340,131,17,GOLD,600)','''if notice>0:
		var wide=font.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+32
		rect(640-wide/2,104,wide,29,INK)
		label(tip,340,125,16,GOLD,600)''')
rep('label("DASH OUT"','label("DASH OUT"') if 'label("DASH OUT"' in s else None
rep('if p.y<90:p.y=90','if p.y<168:p.y=168')
cut('			if kind>=2:\n				p.y-=36','			if taken.any','''			if kind>=2 and taken.any(func(r):return area.intersects(r)):
				p.y+=36
				area.position.y+=36
''')
rep('if kind:label("HEX"','if kind:label("HEX"')
rep('c=RED if hurt','c=RED if hurt')
rep('var pickups=[]','''var bell_time=3.
var ring_node=null
var bell_radius=0.
var ring_hit=false
var pickups=[]''')
rep('warnings.clear()','''warnings.clear()
	bell_time=3.
	if ring_node:
		ring_node.queue_free()
		ring_node=null''')
rep('func lane_tick(dt):','''func bell_tick(dt):
	var core=target(-1)
	if not core or core.kind!=3:return
	var center=core.node.position
	var d=Vector2(cam.position.x,cam.position.z-center.z).length()
	if ring_node:
		bell_radius+=dt*10.4
		ring_node.scale=Vector3.ONE*bell_radius
		if not ring_hit and d<=bell_radius+.26:
			ring_hit=true
			if cam.position.y<2.22:damage(player,92)
			elif dead<=0:
				charge=min(100,charge+12)
				message("DODGED    /    +12% CHARGE")
		if bell_radius>22:
			ring_node.queue_free()
			ring_node=null
	elif d<21 and dead<=0:
		bell_time-=dt
		if bell_time<0:
			ring_hit=false
			bell_radius=1.5
			ring_node=hoop(center+Vector3.UP*.29,RED)
			ring_node.scale=Vector3.ONE*1.5
			bell_time=5.5
			sfx(112,.95)

func lane_tick(dt):
	bell_tick(dt)''')
rep('if not warnings.is_empty():','''if ring_node and not ring_hit:
		var d=Vector2(cam.position.x,cam.position.z+38).length()
		var t=maxf(0,(d-bell_radius)/10.4)
		rect(506,385,268,35,INK)
		label("JUMP    /    BELL PULSE    %.1f s"%t,506,408,16,GOLD if t>.5 else RED,268)
	if not warnings.is_empty():''')
rep('cam.fov=lerpf(cam.fov,70.-22*zoom','gun.visible=not (hero==2 and zoom>.8)\n\tcam.fov=lerpf(cam.fov,70.-(40. if hero==2 else 22.)*zoom')
rep('	lane_ui()','''	if hero==2 and zoom>.8:
		var sight=Vector2(640,360)
		hud.draw_arc(sight,564,0,TAU,164,Color("080914eb"),520,true)
		hud.draw_arc(sight,305,0,TAU,128,GOLD,2,true)
		for j in 4:
			var dir=Vector2.RIGHT.rotated(j*PI/2)
			hud.draw_line(sight+dir*27,sight+dir*305,INK,2)
			for k in range(1,10):
				var center=sight+dir*30*k
				hud.draw_line(center-dir.orthogonal()*6,center+dir.orthogonal()*6,INK,2)
	lane_ui()''')
rep('if ticks==180:get_tree().quit()', '''if ticks==173:
		for a in units:
			if a.kind==2 and a.side<0:
				a.hp=0
				a.node.hide()
		cam.position=Vector3(1.,1.55,-27)
		cam.rotation=Vector3(.1,0.,0.)
		bell_time=.01
	if ticks==211:get_tree().quit()''')
rep('166,169,170','166,169,170,208')
rep('if a.kind==2:message("RED HEART EXPOSED"','if a.kind==2:message("HEART EXPOSED    /    JUMP THE BELL PULSE"')
rep('if a.kind==1:spawn(-1,1,1,-32)','if a.kind==1:spawn(-1,1,1,-32)')
rep('if game' , 'if game') if 'if game' in s else None
save()
rep('var bell_time=3.', '''var fired=0
var connects=0
var total_damage=0
var deaths=0
var old_best=0
var win_state=false
var bell_time=3.''')
rep('money=450\n	skills=', '''fired=0
	connects=0
	total_damage=0
	deaths=0
	money=450
	skills=''')
rep('dead=4.','dead=4.\n\t\t\tdeaths+=1')
rep('if not player','if not player') if 'if not player' in s else None
rep('a.hp=max(0,a.hp-d)','if own:total_damage+=roundi(min(a.hp,d))\n\ta.hp=max(0,a.hp-d)')
rep('func fire():','func fire():\n\tfired+=1')
rep('if old>victim.hp:', 'if old>victim.hp:\n\t\t\tconnects+=1')
rep('archive(a.side<0)','win_state=a.side<0\n\t\told_best=progress.get_value(kit[0]+str(level_setting),"best",0)\n\t\tarchive(win_state)')
rep('mode="select"\n		reset()\n	hud.queue_redraw()', 'mode="summary"\n\thud.queue_redraw()') if 'mode="select"\n		reset()\n	hud.queue_redraw()' in s else None
cut('	if mode=="over":','	hud.queue_redraw()', '''	if mode=="over":
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		mode="summary"
''')
rep('func _input(e):','''func _input(e):
	if mode=="summary":
		var click=e is InputEventMouseButton and e.pressed and e.button_index==1
		var key=e is InputEventKey and e.pressed and not e.echo
		if (click and Rect2(574,561,282,61).has_point(e.position)) or (key and e.keycode==KEY_ENTER):
			mode="select"
			result=""
			play()
			click_lock=true
		elif (click and Rect2(867,561,266,61).has_point(e.position)) or (key and e.keycode==KEY_ESCAPE):
			mode="select"
			reset()
		return''')
rep('func draw_hud():','''func draw_hud():
	if mode=="summary":
		summary_draw()
		return''')
rep('if ticks==211:get_tree().quit()', '''if ticks==209:
		win_state=true
		mode="summary"
	if ticks==215:get_tree().quit()''')
rep('169,170,208','169,170,208,213')
rep('if test and not practice:run_test()', 'if test and not practice:run_test()')
rep('if e.physical_keycode==KEY_B or','if e.physical_keycode==KEY_B or')
rep('if a.kind==3:', 'if a.kind==3:')
rep('var tilt=sin(reload_time/1.28*PI)','var tilt=sin(reload_time/1.28*PI)\n\tvar strike=sin(clamp((1.1-melee)*4.,0.,1.)*PI)')
rep('-.49+.049*recoil','-.49+.049*recoil-.173*strike')
rep('.62*tilt-.04*dir.x','.62*tilt-.04*dir.x+.27*strike')
rep('if a.kind==1:spawn(-1,1,1,-32)','if a.kind==1:spawn(-1,1,1,-32)')
rep('if e.keycode==KEY_ENTER:play()', 'if e.keycode==KEY_ENTER:play()')
rep('if a.kind==1 and elapsed','if a.kind==1 and elapsed')
rep('if a.side>0 or a.hp<=0:continue\n			if hero','if a.side>0 or a.hp<=0:continue\n			if hero') if False else None
s+="""
func summary_draw():
	rect(0,0,1280,720,Color("080b14f9"))
	portrait(hero,Rect2(125,52,309,616))
	outline(Rect2(125,52,309,616),COLORS[hero])
	var accent=BLUE if win_state else RED
	label("L A N T E R N   R O W     /     "+["STORY","STANDARD","NIGHTMARE"][level_setting],571,105,14,GOLD)
	label("Victory" if win_state else "Defeat",566,198,85,accent,0,true)
	label(kit[0]+"     /     RANK %d     /     %d:%02d"%[rank,int(elapsed/60),int(elapsed)%60],574,246,18,CREAM)
	if win_state and (not old_best or old_best>elapsed):label("PERSONAL BEST",975,246,15,GOLD)
	var stat_names=["ELIMINATIONS","DEATHS","DAMAGE","ACCURACY"]
	var values=[kills,deaths,total_damage,"%d%%"%roundi(100.*connects/max(1,fired))]
	for i in 4:
		var x=574+(i%2)*285
		var y=285+floor(i/2.)*73
		rect(x,y,274,64,Color("1e2030"))
		label(stat_names[i],x+13,y+40,13,GOLD)
		label(values[i],x+155,y+42,24,CREAM,110)
	for i in 6:
		outline(Rect2(574+i*69,453,61,61),Color("474350"))
		if i<bag.size():icon(bag[i],576+i*69,455,57)
	rect(574,561,282,61,accent)
	label("ENTER   /   REMATCH",574,599,17,INK,282)
	outline(Rect2(867,561,266,61),CREAM)
	label("ESC   /   CHANGE HERO",867,599,16,CREAM,266)
"""
save()
