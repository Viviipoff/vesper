extends RefCounted

func finish(b,p,realm,i,j,height_hint):
	var phase=i*3.4+j*5.7
	match realm:
		0:
			# Rose trellis, with shorter outer petals.
			var heart=p+Vector3.UP*14.1
			b.box(heart+Vector3.UP*2.52,Vector3(.32,5.1,.38),2)
			for k in 12:
				var a=k*PI/6
				var d=Vector3(cos(a),sin(a),0)
				var length=3.8 if k%2 else 5.2
				for sign_x in [-1,1]:
					b.box(heart+d*length*.48+Vector3.BACK*.14,Vector3(length,.16,.28),2,0,a+sign_x*.16)
				b.box(heart+d*length,Vector3(.66,.66,.42),11,0,a+PI*.25)
			b.box(heart,Vector3(1.7,1.7,.83),2,0,PI*.25)
		1:
			for side in [-1,1]:
				var foot=p+Vector3.RIGHT*side*6
				for y in [1.,2.,9.,11.,13.]:
					b.box(foot+Vector3.UP*y,Vector3(1.03,.22,1.03),2)
				for z in [-1,1]:
					b.box(foot+Vector3(0,8.5,4*z),Vector3(9.44,.14,.14),2,PI*.5,-z*.559)
					for k in 3:
						b.box(foot+Vector3(0,10.5-k*.73,z*7.7),Vector3(.41+k*.22,.68,.44),6 if k!=1 else 2)
				b.box(foot+Vector3.UP*14.6,Vector3(1,1,1),11,0,.785)
		2:
			var h=height_hint
			for k in [-1,1]:
				var chimney=p+Vector3(k*4,h,-2)
				var height=10.+6.*sin(phase+k)
				b.box(chimney+Vector3.UP*height*.5,Vector3(2.4,height,2.4),3)
				for y in [.2,.7,.91,1.]:
					b.box(chimney+Vector3.UP*height*y,Vector3(2.95,.49,2.95),2)
				for z in [-1,1]:
					b.box(p+Vector3(k*7.4,h*.5,z*7.4),Vector3(1.1,h+1.,1.1),2)
		4:
			for k in 4:
				var angle=k*PI*.5
				var edge=p+Vector3.UP*(24.+sin(p.length()*.04)*9.)+Vector3.RIGHT.rotated(Vector3.UP,angle)*7.
				for side in [-1,1]:
					var col=edge+Vector3.BACK.rotated(Vector3.UP,angle)*side*5.
					b.box(col+Vector3.UP*3.6,Vector3(.57,7.2,.57),6)
					b.box(col+Vector3.UP*6.4,Vector3(.88,.55,.88),2)
				for tier in 3:
					b.box(edge+Vector3.UP*(7.+tier*.48),Vector3(3.2-tier*.6,.5,17.-tier*2.),6 if tier!=1 else 2,angle)
				for end in [-1,1]:
					b.box(edge+Vector3.UP*7.74+Vector3.BACK.rotated(Vector3.UP,angle)*end*8.,Vector3(3.3,.46,2.),2,angle+PI*.5,-end*.58)
