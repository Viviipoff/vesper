extends RefCounted

# Architectural silhouettes are built in arena-local coordinates.
var origin
const SPAN=5.0
var b
var game
var wheels=[]
var rotors=[]

func block(p,size,mat=1,yaw=0.,tilt=0.):
	b.box(origin+p*SPAN,size*SPAN,mat,yaw,tilt)

func support(p,h,w,mat):
	var mid=p+Vector3.UP*h*.5
	var size=Vector3(w,h,w)
	block(mid,size,mat)
	game.barrier(origin+mid*SPAN,size*SPAN)

func wheel(p,r,axis,color,speed):
	var node=game.hoop(origin+p*SPAN,color)
	node.rotation=axis
	node.scale=Vector3.ONE*r*SPAN
	wheels.append(node)
	rotors.append(speed)

func build(s,builder,n):
	game=s.g
	b=builder
	origin=s.ROUTES[s.chapter][n]
	var id=3*s.chapter+n
	var hue=Color(s.TINT[s.chapter])
	match id:
		0: # vaulted winter garden
			for z in range(-20,22,6):
				for k in 27:
					var a=(k+.5)*PI/27.
					var p=Vector3(cos(a)*23,7.+sin(a)*20,z)
					block(p,Vector3(.46,2.93,.48),2,0,a)
					if z<16:
						var tangent=Vector3(-sin(a),cos(a),0)
						for edge in [-1,1]:
							block(p+tangent*edge*1.41+Vector3.BACK*3.,Vector3(.086,.12,6.1),2,0,a)
						for q in 3:
							var pane=p+Vector3.BACK*(1.+q*2.)
							block(pane+Vector3.BACK*.96,Vector3(.09,2.84,.086),2,0,a)
							if (z+2*k+q)%5==0:
								block(pane,Vector3(.054,2.71,1.88),11,0,a)
							elif q==1 and k%3==0:
								strand(pane-tangent*1.37-Vector3.BACK,pane+tangent*1.37+Vector3.BACK,.064,2)
					if k%4==0:b.ivy(origin+p*SPAN,1.,b.rand(2,8))
				for side in [-1,1]:support(Vector3(side*23,0,z),8,1,1)
		1: # suspended silk factory
			for k in 11:
				var a=k*TAU/11
				var p=Vector3(28*cos(a),0,28*sin(a))
				support(p,24+k%3*4,1.3,6)
				for j in 4:
					var start=p+Vector3.UP*(13+j*3.)
					strand(start,Vector3(0,22+j,0),.09,2)
					strand(start,Vector3(28*cos(a+.572),14+j*3.,28*sin(a+.572)),.12,1)
				if k%2:
					strand(p*.55+Vector3.UP*18,p*.55+Vector3.UP*11,.12,2)
					for j in 9:block(p*.55+Vector3.UP*(11-j*.48),Vector3(1.+sin(j*.4),.56,1.+sin(j*.4)),1,j)
		2: # giant corolla
			for i in 22:
				var a=i*TAU/22
				var ray=Vector3.RIGHT.rotated(Vector3.UP,a)
				if abs(ray.x)<.22:continue
				support(ray*26,4,2,6)
				for j in 11:
					var p=ray*(26.+sin(j*.37)*5.)+Vector3.UP*(3.+j*1.78)
					block(p,Vector3(1.7,2.8,1.+7*sin(j*.31)),6,a,-.7*cos(j*.37))
					b.ivy(origin+p*SPAN,.9,2.2)
				wheel(ray*26+Vector3.UP*17,4.,Vector3(PI*.5,a,0),Color("ff698b"),.31)
		3: # lighthouse and harbour
			for j in 30:
				var w=12.-j*.21
				block(Vector3(-9,j*1.36,-24),Vector3(w,1.4,w),2 if j%8<3 else 1,j*.04)
			game.barrier(origin+Vector3(-9,20,-24)*SPAN,Vector3(8,40,8)*SPAN)
			game.detail(game,origin+Vector3(-9,41,-24)*SPAN,Vector3(7,4,7)*SPAN,Color("fff5c9")*3.,0,2,true)
			for j in 5:wheel(Vector3(-9,39+j,-24),6.,Vector3.ZERO,hue,.07)
			for j in 17:block(Vector3(0,.023,j*2.-7),Vector3(9,.04,1.88),6)
		4: # dry dock gantries
			for k in [-1,1]:
				for z in [-22,13]:
					var p=Vector3(25*k,0,z)
					support(p,25,2.5,2)
					for j in 11:
						block(p+Vector3(-k*j*2,24,0),Vector3(.5,4,1),2,0,.62*k)
					for y in [22,26]:block(p+Vector3(-10*k,y,0),Vector3(24,.5,1.4),2)
					block(p+Vector3(-15*k,18,0),Vector3(.13,8,.13),2)
					var load_center=p+Vector3(-15*k,13,0)
					block(load_center,Vector3(7,3,3),6)
					for face in [-1,1]:
						for rail in [-1,1]:
							block(load_center+Vector3(0,rail*1.38,face*1.51),Vector3(7.13,.22,.21),2)
							block(load_center+Vector3(rail*3.35,0,face*1.51),Vector3(.27,3,.21),2)
							block(load_center+Vector3(rail*1.72,0,face*1.58),Vector3(4.21,.17,.13),2,0,rail*.68)
							strand(load_center+Vector3(rail*3.,1.5,face*1.4),load_center+Vector3.UP*5.,.13,2)
						for bar in range(-3,4):
							block(load_center+Vector3(bar,0,face*1.51),Vector3(.095,2.7,.1),1)
		5: # rib cage of a beached ship
			for z in range(-27,28,4):
				var radius=27.-abs(z)*.26
				for k in [-1,1]:
					for j in 9:
						var a=j*.153
						block(Vector3(k*(radius-7+7*cos(a)),j*2,z),Vector3(1.35,2.8,1.3),6,0,k*a*.59)
			for i in 3:
				var p=Vector3(5+i*6,0,-24)
				support(p,32-i*4,1.,6)
				strand(p+Vector3.UP*(30-i*4),Vector3(-17,10,-22),.15,6)
		6: # foundry crucibles
			for j in 7:
				var x=(j-3)*9
				var h=15.+15.*abs(sin(j*2.7))
				support(Vector3(x,0,-25),h,5.,3)
				for y in range(3,int(h),3):block(Vector3(x,y,-25),Vector3(5.5,.4,5.5),2)
				for k in 3:wheel(Vector3(x,h+k,-25),3.4,Vector3.ZERO,Color(3.,.46,.04),.19)
			for x in [-8,8]:block(Vector3(x,.04,0),Vector3(.55,.08,44),2)
		7: # clock station
			for z in [-20,30]:
				var p=Vector3(0,14,z)
				for r in [9.,12.,13.]:wheel(p,r,Vector3(PI*.5,0,0),hue,.04)
				for k in 60:
					var a=k*TAU/60
					block(p+Vector3(cos(a),sin(a),0)*11,Vector3(3 if k%5==0 else .9,.42,1),2,0,a)
				for k in [-1,1]:support(Vector3(14*k,0,z),31,2,2)
				for k in 2:
					var pivot=Node3D.new()
					game.add_child(pivot)
					pivot.position=origin+p*SPAN
					pivot.scale=Vector3.ONE*SPAN
					game.detail(pivot,Vector3.UP*(4+k),Vector3(.54,8+k*2,.52),hue,0,0,true)
					wheels.append(pivot)
					rotors.append(-.1-k*.63)
		8: # antler forest
			for j in 20:
				var a=j*TAU/20.
				var p=Vector3(28*cos(a),0,28*sin(a))
				if abs(p.x)<6.:continue
				support(p,12.,1.4,6)
				for k in [-1,1]:
					var fork=p+Vector3.UP*11
					for i in 5:
						var tip=fork+Vector3(k*(3-i*.51),2.6,cos(j))
						strand(fork,tip,1.-i*.13,6)
						strand(fork,fork+Vector3(-k,4,0),.47,6)
						fork=tip
		9: # glacial ravine
			for side in [-1,1]:
				for j in 21:
					var p=Vector3(side*(26+4*sin(j)),0,j*3-30)
					var h=10.+24.*abs(cos(j*.35))
					support(p,h,3.8,1)
					block(p+Vector3.UP*h,Vector3(3.7,14,4),11,0,side*.44)
		10: # chapel
			for j in 14:
				var p=Vector3(0,0,j*4-26)
				for k in [-1,1]:
					support(p+Vector3(24*k,0,0),21,1.45,1)
					block(p+Vector3(12*k,29,0),Vector3(30,1.,3.9),1,0,-.61*k)
					if j%2:block(p+Vector3(24*k,13,0),Vector3(.25,14,3.8),11)
			for r in range(2,12,2):wheel(Vector3(0,20,-25),r,Vector3(PI*.5,0,0),Color("c993ff"),r*.015)
		11: # descending battlements
			for i in range(-4,5):
				var p=Vector3(i*7,0,-23-abs(i)*2)
				var h=46-abs(i)*8
				support(p,h,6.,1)
				for k in [-1,1]:block(p+Vector3(k*2,h+2,0),Vector3(2,5,6),2)
				for j in range(4,h,5):block(p+Vector3(0,j,3.1),Vector3(1.4,3,.2),11)
		12: # fossil tunnel
			for j in 10:
				var p=Vector3(0,0,j*6-26)
				for k in 20:
					var a=(k+.5)*PI/20
					var radius=25.+sin(j)*2.
					block(p+Vector3(cos(a),sin(a),0)*radius,Vector3(2.,4.6,1.6),3,0,a)
					if k%3==0:block(p+Vector3(cos(a),sin(a),0)*(radius-3.),Vector3(5,.56,.58),1,0,a)
		13: # submerged archives
			for j in 13:
				var a=j*TAU/13
				var p=Vector3.RIGHT.rotated(Vector3.UP,a)*28
				if abs(p.x)<7:continue
				support(p,25,1.8,6)
				for y in range(2,26,2):
					block(p+Vector3.UP*y,Vector3(2,.29,10),6,a)
					for k in 11:
						var q=p+Vector3.UP*(y+.91)+Vector3.BACK.rotated(Vector3.UP,a)*(k*.83-4)
						block(q,Vector3(1.45,b.rand(.7,1.6),.61),[1,2,3,6][(j+k+y)%4],a)
		14: # crown of roots
			for j in 14:
				var a=j*TAU/14
				var ray=Vector3.RIGHT.rotated(Vector3.UP,a)
				if abs(ray.x)<.2:continue
				var start=ray*29
				support(start,8,2,6)
				for k in 15:
					var end=ray*(29.-.12*k*k)+Vector3.UP*(k*2.8+3)
					strand(start,end,4.-k*.16,6)
					if k>5:b.ivy(origin+end*SPAN,2.,b.rand(3,10))
					start=end
			for j in 6:wheel(Vector3.UP*(29+j*2),20.-j*2.,Vector3(.18*j,0,0),Color("ff7e88"),.17)
	galleries(id,hue)
	b.flush()

func galleries(id,hue):
	var count=[8,11,9,6,8,7,10,12,8,7,9,8,10,6,12][id]
	for i in count:
		var a=TAU*(i+.5)/count
		var radius=50.+8.*sin(a*(2+id%3)+id)
		var center=Vector3(cos(a),0,sin(a))*radius
		if abs(center.x)<7:continue
		var h=8.+(1.+cos(a*3.+id))*5.+id%3*2.
		var top=center+Vector3.UP*h
		var mat=[6,6,2,1,3][int(id/3.)]
		b.box(origin+top,Vector3(12,.8,11),mat)
		game.barrier(origin+top,Vector3(12,.8,11))
		for x in [-1,1]:
			for z in [-1,1]:
				var foot=center+Vector3(x*4.7,0,z*4.)
				var mid=origin+foot+Vector3.UP*h*.5
				b.box(mid,Vector3(.88,h,.88),mat)
				game.barrier(mid,Vector3(.88,h,.88))
				for y in [.6,h-1.6,h-.62]:
					b.box(origin+foot+Vector3.UP*y,Vector3(1.43,.47,1.43),2)
				b.box(origin+foot+Vector3.UP*(h+1.),Vector3(.42,1.2,.42),2)
				game.detail(game,origin+foot+Vector3.UP*(h+1.69),Vector3(.52,.67,.52),hue*1.6,0,2,true)
				if id<3 or id>=12:b.ivy(origin+foot+Vector3.UP*h,1.7,h*.7)
				for k in 3:
					var v=Vector3(-x*1.3,-1.7+k*.36,0)
					b.box(origin+foot+Vector3.UP*h+v,Vector3(4.,.23,.38),mat,0,-x*.69)
		for j in 17:
			b.box(origin+top+Vector3(j*.68-5.44,.42,0),Vector3(.62,.06,10.8),mat)
		if i%2==0:
			wheel((top+Vector3.UP*3.1)/SPAN,1.04,Vector3(PI*.5,a,0),hue,.32)

func strand(start,end,width,mat):
	var p=end-start
	var yaw=atan2(-p.z,p.x)
	var tilt=atan2(p.y,Vector2(p.x,p.z).length())
	block((start+end)*.5,Vector3(p.length()+.1,width,width),mat,yaw,tilt)

var cycle=0
var remaining=7.
const CUES=["VERRIÈRE   /   Sors de l'axe","SOIE   /   Quitte le bord","PÉTALES   /   Rejoins le centre","PHARE   /   Coupe le faisceau","GRUE   /   Quitte le quai","HOULE   /   Saute","COULÉE   /   Évite les rails","CADRAN   /   Suis l'aiguille","TRAQUE   /   Change de sentier","AVALANCHE   /   Gagne le flanc","CLOCHE   /   Reste dans la nef","REMPART   /   Évite la salve","EFFONDREMENT   /   Avance","ARCHIVES   /   Change de côté","RACINES   /   Entre dans la clairière"]

func hazard(s,dt):
	if not s.seen or s.cleared or s.cinema>0 or game.dead>0 or s.boss.hp<=0:return
	var o=s.boss.home+Vector3.UP*.1
	if o.distance_to(game.cam.position)>68:return
	remaining-=dt
	if remaining>0:return
	cycle+=1
	remaining=10. if s.boss.awakened else 13.
	var id=s.chapter*3+s.index
	var side=1 if cycle%2 else -1
	var player=game.cam.position
	player.y=.1
	game.message(CUES[id])
	# Keep hazards relevant in the outer galleries.
	if player.distance_to(o)>24.:
		o+=((player-o).limit_length(52.))* .91
	match id:
		0:
			for k in range(-2,4):s.mark(o+Vector3(0,0,k*4.),1.4+.12*k)
		1:
			for k in 6:s.mark(o+Vector3(side*10,0,k*4.-9),1.25)
		2:
			for k in 12:s.mark(o+Vector3.RIGHT.rotated(Vector3.UP,k*PI/6)*11.,1.65)
		3:
			var lamp=s.boss.home+Vector3(-9,41,-24)*SPAN
			for k in 6:
				var p=player+Vector3((k-2)*3*side,0,0)
				game.beam(lamp,p,game.GOLD,.13)
				s.mark(p,1.+k*.28)
		4:
			for z in [-6,0,6]:s.mark(o+Vector3(10*side,0,z),1.55)
		5:
			for k in range(-7,8):
				var start=o+Vector3(k*1.6,.68,-16)
				game.launch_bolt(start,start+Vector3.BACK,18,false)
		6:
			for k in range(-3,4):s.mark(o+Vector3(side*8,0,k*4),1.24+.12*k)
		7:
			for k in 8:s.mark(o+Vector3.BACK.rotated(Vector3.UP,(cycle+k)*PI/4)*8.,1.+k*.34)
		8:
			for k in [-1,1]:
				for j in 4:s.mark(player+Vector3(k*(7.-j*1.8),0,j*3.-6),1.+j*.3)
		9:
			for j in 8:s.mark(o+Vector3(side*(14.-j*3.5),0,player.z-o.z),1.+j*.19)
		10:
			for k in [-1,1]:
				for j in 5:s.mark(o+Vector3(k*9,0,j*4-8),1.6)
		11:
			for j in range(-4,5):game.launch_bolt(o+Vector3(2*j,8,-17),player+Vector3(j*2,1,0),18,true)
		12:
			for j in range(-2,3):s.mark(player+Vector3(j*4,0,0),1.68)
		13:
			for k in 6:
				var start=o+Vector3(side*11,2,k*3-8)
				game.launch_bolt(start,start+Vector3(-side,-.07,0),17,false)
		14:
			for j in 14:s.mark(o+Vector3.RIGHT.rotated(Vector3.UP,j*TAU/14)*13.,1.+j*.13)

func tick(dt):
	for i in wheels.size():
		wheels[i].rotate_z(rotors[i]*dt)
