from pathlib import Path
p=Path('../outputs/VesperGodot/atelier.gd')
s=p.read_text(encoding="utf-8-sig")
i=s.index('	for i in 12:\n		var t=.37')
s=s[:i]+'''	var along=(wrist-elbow).normalized()
	var lat=Vector3(-along.y,along.x,0).normalized()
	var face=along.cross(lat).normalized()
	var cuff=func(t,offset,depth):return elbow.lerp(wrist,t)+lat*offset+face*depth
	for t in [.36,.42,.8,.844,.96]:
		line(cuff.call(t,0,0),cuff.call(t+.028,0,0),.166,BRASS if t!=.42 else BLACK)
	match hero:
		0:
			for j in 5:
				var t=.48+j*.065
				line(cuff.call(t,0,0),cuff.call(t+.054,0,0),.168,STEEL)
				line(cuff.call(t+.02,.076,.035),cuff.call(t+.02,.018,.083),.014,light,1)
			for k in [-1,1]:
				line(cuff.call(.435,.073,.03*k),cuff.call(.836,.073,.03*k),.029,BRASS)
				for t in [.46,.73,.81]:
					var a=cuff.call(t,.083,.032*k)
					put("orb",a,Vector3.ONE*.018,LIGHT)
			for k in [-1,1]:
				for j in 6:
					var z=-.185+.027*j
					tube.call(.066*k,.044,z,z+.012,.006,light,1)
		1:
			for k in [0,2,4]:
				for j in 29:
					var t=j*.36+k
					var a=cuff.call(.16+j*.027,.098*cos(t),.098*sin(t))
					var b=cuff.call(.16+(j+1)*.027,.098*cos(t+.36),.098*sin(t+.36))
					line(a,b,.006,light,1)
			for j in 6:
				plate(-.07,-.04,-.33+j*.017,.014,.014,.013,LIGHT,PI/4)
		2:
			for j in 6:
				var t=.42+j*.061
				var a=cuff.call(t,.036,.078)
				var b=cuff.call(t+.056,.077,.037)
				line(a,b,.006,LIGHT)
				line(cuff.call(t,.077,.037),cuff.call(t+.056,.036,.078),.006,LIGHT)
			for i in 24:
				var t=TAU*i/24
				tube.call(.047*cos(t),.117+.047*sin(t),-.013,.012,.003,BRASS)
				tube.call(.037*cos(t),.117+.037*sin(t),.041,.044,.002,BLACK)
			for k in [-1,1]:
				for j in 10:
					var z=-.257+j*.019
					line(Vector3(.041*k,.125,z),Vector3(.044*k,.108,z+.013),.0025,LIGHT)
''' + s[s.index('	sphere(-.057,-.064',i):]
s=s.replace('sphere(-.07,-.025,z,.065,.09,.037','sphere(-.082,-.022,z,.068,.107,.037').replace('sphere(-.083,-.006,z,.047,.044,.032','sphere(-.099,.003,z,.049,.051,.035').replace('sphere(-.088,.002,z,.017,.025,.02','sphere(-.109,.014,z,.019,.027,.02')
s=s.replace('var h=22+6*sin(14*i)+7*cos(i)','var h=16+5*sin(14*i)+4*cos(i)')
s=s.replace('plate(0,7.4,z,15.2','''for index in 19:
					var loc=-6.75+index*.75
					for front in [-1,1]:
						plate(loc,7.39,z+.278*front,.67,.324,.044,frame)
						sphere(loc-.27,7.4,z+.314*front,.059,.059,.036,LIGHT)
						sphere(loc+.27,7.4,z+.314*front,.059,.059,.036,LIGHT)
					if index%3==0:
						line(Vector3(loc,7.14,z),Vector3(loc,6.81,z),.044,BLACK)
						sphere(loc,6.78,z,.177,.23,.177,Color("ffcc88"),1)
				plate(0,7.4,z,15.2''')
s=s.replace('		for j in [-1,1]:\n			for i in 3:\n				plate(x,2.49+.2*i,j*(13.4+i*.49),.43,.04,.092,Color("60cbb7"),0,1)','		for j in [-1,1]:')
s=s.replace('plate(x+1.4*k,.98,z,.052,.57,.57,LIGHT,PI/4)','put("box",Vector3(x+1.4*k,.98,z),Vector3(.052,.57,.57),LIGHT,Vector3(PI/4,0,0))').replace('plate(x+1.44*k,.98,z,.06,.465,.465,BLACK,PI/4)','put("box",Vector3(x+1.44*k,.98,z),Vector3(.06,.465,.465),BLACK,Vector3(PI/4,0,0))').replace('plate(x+1.47*k,.98,z,.06,.25,.25,Color("ffb866"),PI/4,1)','put("box",Vector3(x+1.47*k,.98,z),Vector3(.06,.25,.25),Color("ffb866"),Vector3(PI/4,0,0),1)')
p.write_text(s,encoding="utf8")
