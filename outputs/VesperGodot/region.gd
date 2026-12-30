extends RefCounted

func skyline(b,realm):
	for side in [-1,1]:
		for i in range(-10,11):
			var base=Vector3(side*334.,0,i*31.)
			var h=24.+12.*sin(i*1.72)+7.*cos(i*.9)
			if realm==1:
				if i%3==0:continue
				for z in [-1,1]:
					b.box(base+Vector3(0,h*.5,z*5),Vector3(2,h,2),6)
					b.box(base+Vector3(-side*6,h-5,z*5),Vector3(16,.8,.8),2,0,side*.63)
				b.box(base+Vector3(-side*5,h,0),Vector3(17,1.3,13),6)
				b.box(base+Vector3(-side*12,h*.68,0),Vector3(.14,h*.64,.14),2)
				b.box(base+Vector3(-side*12,h*.36,0),Vector3(3,3,4),3)
			else:
				for k in 4:
					var height=h+9*k
					var p=base+Vector3(side*k*6,0,k*3)
					b.box(p+Vector3.UP*height*.5,Vector3(7,height,12),3)
					for y in range(3,int(height),6):
						b.box(p+Vector3.UP*y,Vector3(8,.63,13),2)
						b.box(p+Vector3.UP*(y+1),Vector3(7.1,1.,12.2),11)
		b.flush()

func build(s,b):
	var g=s.g
	if s.chapter in [1,2]:skyline(b,s.chapter)
	if s.chapter==1:preload("res://gulls.gd").new().build(s)
	var detail=preload("res://district_detail.gd").new()
	var ice=preload("res://outcrops.gd").new()
	if s.chapter==3:ice.setup(742)
	for i in range(-5,6):
		for j in range(-5,6):
			var p=Vector3(i*56.,0,j*56.)
			if p.length()<72 or not s.open(p,28) or s.atlas.near_site(p):continue
			var tower_height=0.
			match s.chapter:
				0: # island groves separated by winding meadows
					if sin(i*.9+j*.63)<-.25:continue
					for k in 4:
						var tree=p+Vector3(cos(k*1.57),0,sin(k*1.57))*12.
						b.tree(tree,b.rand(.94,2.1))
					for k in 12:
						var arch=p+Vector3(14*cos(k*PI/11),14*sin(k*PI/11)+5,0)
						b.box(arch,Vector3(.88,4.2,1.3),6,0,k*PI/11)
						b.ivy(arch,1.,b.rand(2.,6.))
				1: # north-south piers and mooring masts
					if i%2:continue
					for k in 27:b.box(p+Vector3(0,.04,k*2-26),Vector3(10,.08,1.94),6)
					for side in [-1,1]:
						var mast=p+Vector3(6*side,7,0)
						b.box(mast,Vector3(.8,14,.8),6)
						g.barrier(mast,Vector3(.8,14,.8))
						b.box(mast+Vector3(0,4,0),Vector3(.6,.52,16),6)
						for k in 7:b.box(mast+Vector3(1.7*sin(k*.48),k-3,0),Vector3(.26,1.2,13-k*.94),1)
				2: # furnace blocks beside elevated rail lines
					var h=b.rand(12,48)
					tower_height=h
					var tower=p+Vector3.UP*h*.5
					b.box(tower,Vector3(15,h,15),3)
					g.barrier(tower,Vector3(15,h,15))
					for y in range(3,int(h),4):
						b.box(p+Vector3.UP*y,Vector3(16,.7,16),2)
						b.box(p+Vector3.UP*(y+1),Vector3(15.1,1.2,15.1),11)
					for k in [-1,1]:b.box(p+Vector3(0,10,k*3),Vector3(56,.8,.8),2)
				3: # broken bands of ice
					if (i+j*2)%4==0:continue
					for k in 6:
						var h=b.rand(8.,37.)
						var peak=p+Vector3(k*5.-13.,h*.5,k*2.)
						ice.place(peak,Vector3(6.7,h*1.48,9.),k,.09*sin(i+j))
						g.barrier(peak,Vector3(4.6,h,7))
						ice.place(peak+Vector3(1.,h*.21,2.),Vector3(3.2,h*1.32,4.),k*.81,.27)
				4: # levitating sanctuaries and inverted forests
					var h=24.+sin(p.length()*.04)*9.
					for k in 7:
						b.box(p+Vector3.UP*(h-k*1.6),Vector3(18-k*2.,1.78,18-k*2.),6,k*.32)
					for k in 9:
						var root=p+Vector3(8*cos(k),h,8*sin(k))
						b.ivy(root,1.4,b.rand(5,15))
					var ring=g.hoop(p+Vector3.UP*(h+3),Color("f289b9"))
					ring.scale=Vector3.ONE*11
					ring.rotation.x=.22*i
			detail.finish(b,p,s.chapter,i,j,tower_height)
		b.flush()
	if s.chapter==3:ice.flush(s,b)
