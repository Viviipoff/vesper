import sys
from pathlib import Path
exec((Path(__file__).parent/'Workshop.py').read_text('utf8'))
# Dimensions in metres, looking down -Z in Godot.
slate=mat("Parkerized","31373a",.64,.42)
steel=mat("Satin","727578",.77,.36)
nickel=mat("Polished edges","b2afa1",.75,.28)
ebony=mat("Oxide","121b20",.35,.43)
wood=mat("Walnut","744531",.09,.61)
linen=mat("Canvas","a9a58b",.04,.7)
ochre=mat("Firing pin","b88343",.62,.35)
palm=mat("Black calfskin","2e2a29",.02,.62)
def barrel(x,y,a,b,r,m,n=24):band((x,y,a),(x,y,b),r,m,n)
def screw(x,y,z,r=.005):
    barrel(x,y,z,z+.003,r,steel,10)
    block((x,y,z+.003),(r*1.35,r*.26,.002),ebony,.00035,.71)
def arm(h):
    coat=mat('Twill'+str(h),['284246','5d3d50','484033','925537','384454','496344','b78036','47616d','77583c','702c34','46523e'][h])
    accent=mat('Enamel'+str(h),['37666a','85445a','806145','c4632e','4d6477','61764c','c59434','b3c5c6','b5884c','8d3641','827459'][h],.19,.47)
    dot=mat('Tritium'+str(h),['8ad3bb','dda4cd','ffd38c','ff9755','8ebedf','b9d985','ffc263','a5eef0','ffe798','ff8370','ff3529'][h],.1,.3,.43)
    long=h in [2,5,7,9]
    heavy=h in [0,3,6]
    w=.061 if heavy else (.043 if long else .038)
    z=[-.69,-.54,-.94,-.66,-.5,-.76,-.77,-.88,-.59,-.84,-.79][h]
    start("Frame")
    block((0,-.013,-.106),(w*2,.115,.41),slate,.015)
    block((0,.01,-.148),(w*2.08,.087,.286),accent if h in [0,1,3,7] else steel,.012)
    block((0,-.045,.076),(w*1.76,.106,.157),wood if long else ebony,.017)
    block((0,.018,.087),(w*1.86,.064,.071),slate,.012)
    block((0,.019,.123),(w*1.43,.046,.006),ebony,.004)
    for k in [-1,1]:
        screw(k*w*.49,.02,.127)
        block((k*w,.013,-.115),(.009,.051,.23),slate if heavy else accent,.006)
        for j in range(6):
            block((k*(w+.005),.015,-.165+j*.022),(.006,.026,.008),ebony,.002)
        for j in range(4):
            oval((k*(w+.004),-.029,-.24+j*.092),(.004,.006,.006),nickel,10)
    barrel(0,0,z,-.247,.027 if long else .033,slate)
    for a in [z,z+.024,z+.083,-.394,-.31]:barrel(0,0,a,a+.012,.035 if long else .042,steel)
    for j in range(13):
        block((0,.058,-.26+.021*j),(.054,.009,.012),slate,.002)
    block((0,.052,-.155),(.045,.012,.34),ebony)
    block((0,-.029,-.375),(.107,.094,.17),wood if long or h==0 else coat,.021)
    for i in range(7):
        block((0,-.033,-.435+i*.019),(.111,.096,.008),ebony if not long else wood,.003)
    # Rear profile is deliberately different on each model, visible even at hip fire.
    if h==0:
        block((0,.027,.063),(.142,.088,.153),slate,.019)
        for k in [-1,1]:
            barrel(.036*k,.032,.123,.149,.032,steel)
            barrel(.036*k,.032,.149,.153,.023,ebony)
            barrel(.036*k,.032,.154,.156,.009,ochre)
            block((k*.07,.016,.042),(.016,.09,.18),wood,.008)
        block((0,.074,.067),(.017,.016,.12),steel)
    if h in [1,4]:
        block((0,.046,.048),(.088,.077,.19),accent if h==1 else ebony,.015)
        for j in range(7):
            block((0,.052,.022+.014*j),(.091,.059,.006),slate,.002)
        block((0,.084,.085),(.061,.012,.013),ebony)
        for k in [-1,1]:barrel(.021*k,.093,.083,.095,.0035,dot)
        if h==4:
            for k in [-1,1]:
                block((k*.039,.013,.081),(.017,.086,.128),wood,.008)
    if h==3:
        for k in [-1,1]:
            barrel(k*.063,.005,.006,.132,.025,ebony)
            barrel(k*.063,.005,.12,.137,.022,ochre,8)
            curve([(k*.063,.005,.132),(k*.076,.002,.163),(k*.096,-.054,.151),(k*.068,-.12,.06)],.008,palm)
        block((0,.022,.107),(.111,.083,.066),accent,.009)
        for i in range(-2,3):block((i*.017,.023,.14),(.008,.045,.004),ebony,.002)
    if h==5:
        for k in [-1,1]:
            curve([(k*.031,.026,.153),(k*.055,.034,.033),(k*.059,.042,-.13),(k*.065,.04,-.31)],.022,wood)
            for i in range(5):band((k*.055,.035,-.028*i),(k*.055,.035,-.028*i-.009),.023,linen,12)
        block((0,.073,.064),(.021,.036,.083),steel,.008)
    if h==6:
        barrel(0,.026,-.074,.146,.086,accent,12)
        barrel(0,.026,.134,.15,.081,slate,12)
        barrel(0,.026,.148,.154,.063,ebony,12)
        barrel(0,.026,.155,.159,.048,steel,12)
        for i in range(8):
            a=tau*i/8
            screw(.071*cos(a),.026+.071*sin(a),.152,.004)
        for x in [-.025,-.0125,0,.0125,.025]:
            block((x,.026,.16),(.007,.062,.006),ebony)
    if h==8:
        barrel(0,.014,.028,.137,.074,slate,12)
        for i in range(6):
            a=tau*i/6
            barrel(.048*cos(a),.014+.048*sin(a),.137,.142,.019,ochre)
            barrel(.048*cos(a),.014+.048*sin(a),.142,.143,.009,nickel)
        block((0,.089,.111),(.019,.044,.058),steel,.007)
    if h==9:
        block((0,-.013,.11),(.112,.131,.17),wood,.023)
        block((0,.046,.034),(.088,.064,.17),slate,.011)
        for j in range(6):block((0,.06,.073+j*.01),(.091,.036,.004),steel,.002)
        for k in [-1,1]:
            block((k*.041,.091,.044),(.014,.064,.048),ebony)
            barrel(k*.041,.11,.068,.071,.004,dot)
    # Bespoke upper actions, stocks and optics.
    if h==0:
        for k in (-1,1):
            barrel(k*.039,0,z+.003,-.242,.036,steel)
            barrel(k*.039,0,z+.045,z+.14,.038,slate)
            block((k*.052,.033,-.33),(.031,.031,.286),wood,.008)
        block((0,.027,-.545),(.026,.034,.24),ebony)
    if h==1:
        for k in (-1,1):
            curve([(k*.044,.032,-.023),(k*.067,.043,-.092),(k*.07,.04,-.35),(k*.038,.016,-.45)],.007,accent)
            band((k*.062,.008,-.15),(k*.062,.008,-.21),.019,ebony)
        barrel(0,0,z-.045,z+.111,.047,slate,8)
    if h in [2,7]:
        y=.116 if h==2 else .104
        for a in [-.29,-.082]:block((0,.078,a),(.057,.062,.025),ebony)
        barrel(0,y,-.436,.07,.037,slate)
        for a,b,r in [(-.45,-.32,.059),(-.035,.089,.047),(-.24,-.184,.042)]:
            barrel(0,y,a,b,r,ebony if h==2 else accent)
            for i in range(3):barrel(0,y,b-i*.008,b-i*.008+.003,r+.002,steel)
        barrel(0,y,.09,.094,.041,slate)
        barrel(0,y,.094,.095,.035,mat('Coated glass'+str(h),'172d3a',.66,.08))
        oval((-.011,y+.013,.096),(.012,.003,.001),steel,12,.54)
        band((0,y+.032,-.207),(0,y+.066,-.207),.028,ebony)
        for j in range(18):
            a=tau*j/18
            rod((.028*cos(a),y+.039,-.207+.028*sin(a)),(.028*cos(a),y+.063,-.207+.028*sin(a)),.0015,steel,5)
        if h==7:
            for k in [-1,1]:block((.038*k,.034,-.516),(.024,.068,.391),accent,.009)
        else:
            rod((-.032,.019,.007),(-.108,-.009,.048),.011,nickel)
            oval((-.108,-.009,.048),(.022,.021,.024),wood)
    if h==3:
        for k in (-1,1):
            block((k*.058,.023,-.328),(.047,.072,.46),accent,.012)
            for j in range(10):block((k*.083,.024,-.489+.029*j),(.008,.045,.009),slate)
        barrel(0,.026,-.695,-.522,.061,steel,8)
        block((0,.047,-.034),(.092,.077,.089),slate,.013)
        barrel(0,.063,.01,.016,.03,linen)
        block((0,.064,.02),(.003,.04,.003),ebony,.001,-.8)
    if h==4:
        barrel(0,0,-.73,-.407,.045,ebony)
        for i in range(13):barrel(0,0,-.72+i*.013,-.714+i*.013,.046,slate)
        for k in [-1,1]:block((k*.042,0,.003),(.008,.075,.16),accent)
    if h==5:
        for k in [-1,1]:
            bow=[(k*x,.016,z+d) for x,d in [(0,.14),(.115,.062),(.213,.02),(.281,.034),(.338,.091)]]
            curve(bow,.018,wood)
            curve([(x,y+.01,t) for x,y,t in bow],.006,linen)
            rod(bow[-1],(0,.073,-.16),.0025,ebony)
            barrel(.017*k,.029,z,-.24,.009,nickel)
        rod((0,.07,-.15),(0,.07,z-.08),.006,wood)
        rod((0,.07,z-.07),(0,.07,z-.14),.016,steel,6,.001)
    if h==6:
        barrel(0,.008,z,-.335,.072,slate,12)
        for i in range(9):barrel(0,.008,z+.029*i,z+.029*i+.009,.077,steel,12)
        for k in [-1,1]:
            barrel(.071*k,0,-.462,.019,.031,accent)
            barrel(.071*k,0,.018,.027,.028,ebony)
            curve([(.074*k,0,.02),(.089*k,-.004,.054),(.088*k,-.061,.079),(.06*k,-.12,.025)],.01,ebony)
    if h==8:
        barrel(0,.014,-.31,.04,.076,slate,16)
        for i in range(6):
            a=tau*i/6
            barrel(.053*cos(a),.014+.053*sin(a),-.28,.047,.021,wood)
            barrel(.053*cos(a),.014+.053*sin(a),.047,.051,.013,ochre)
        block((0,.084,-.174),(.047,.029,.33),steel)
    if h==9:
        block((0,.018,-.473),(.089,.087,.464),wood,.016)
        for j in range(4):block((0,.022,-.63+j*.093),(.095,.092,.012),slate)
        curve([(-.049,-.015,-.681),(-.089,-.16,-.51),(-.072,-.186,-.246),(-.036,-.1,.02)],.01,hide)
    if h==10:
        block((0,.067,-.104),(.152,.028,.185),slate,.007)
        for k in [-1,1]:
            block((k*.069,.137,-.098),(.013,.126,.092),ebony,.005)
            block((k*.064,.137,-.051),(.009,.109,.007),steel,.003)
            block((k*.064,.19,-.098),(.014,.032,.093),ebony,.004,k*.59)
            block((k*.074,.076,-.101),(.032,.039,.096),accent,.005)
            screw(.073*k,.076,-.051,.009)
            for i in range(9):block((k*.049,.013,-.509+i*.024),(.014,.047,.015),slate)
        block((0,.201,-.098),(.121,.014,.093),ebony,.005)
        block((0,.082,-.046),(.134,.022,.021),ebony)
        for j in range(3):
            block(((j-1)*.027,.081,-.033),(.019,.013,.005),steel,.002)
        barrel(0,0,-.8,-.56,.046,ebony)
        for i in range(9):barrel(0,0,-.77+i*.022,-.765+i*.022,.048,steel)
    if h not in [1,2,4,7,9,10]:
        base=.104 if h in [3,6,8] else .067
        for k in [-1,1]:
            block((k*.022,base+.009,-.018),(.015,.031,.038),ebony,.003)
            barrel(k*.021,base+.015,.001,.004,.0038,dot)
        block((0,.057,z+.069),(.011,.068,.024),slate,.003)
        barrel(0,.084,z+.08,z+.084,.0038,dot)
    # Machined locking plate, safety detent and individual sight graduations.
    x=-w-.009
    block((x,.009,-.097),(.011,.058,.164),ebony,.005)
    block((x-.006,.009,-.097),(.005,.047,.155),steel,.002)
    block((x-.009,.009,-.097),(.003,.038,.142),slate,.001)
    for j in range(9):
        t=-.15+.011*j
        block((x-.011,.016,t),(.002,.012 if j%4==0 else .006,.002),linen,.0004)
    for t in [-.159,-.038]:
        rod((x-.009,.004,t),(x-.014,.004,t),.008,nickel,12)
        block((x-.014,.004,t),(.002,.011,.002),ebony,.0004)
    for k in [-1,1]:
        for j in range(7):
            block((k*.023,.064,-.238+j*.025),(.006,.003,.012),steel,.001)
    if h==0:
        for k in [-1,1]:
            for j in range(24):
                ang=tau*j/24
                block((k*.036+.027*cos(ang),.032+.027*sin(ang),.15),(.002,.005,.002),nickel,.0004,ang)
            barrel(k*.036,.032,.156,.158,.005,steel)
            for j in range(9):
                block((k*.079,.023,.005+j*.012),(.003,.047,.003),hide,.001)
    if h in [2,7]:
        for j in range(36):
            ang=tau*j/36
            block((.045*cos(ang),y+.045*sin(ang),.091),(.003,.004,.006),steel,.001,ang)
        for k in [-1,1]:
            block((k*.021,y,.096),(.024,.001,.001),nickel,.0002)
    finish()
    start('Cycler')
    block((0,.049,-.081),(.046,.025,.1),steel)
    block((-.064,.031,-.04),(.082,.017,.024),ebony)
    block((-.096,.036,-.04),(.022,.023,.049),steel)
    finish((0,.048,-.066))
    start('Cartridge')
    block((0,-.144,-.166),(.071,.192,.094),slate,.01)
    for i in range(3):block((0,-.152,-.196+i*.03),(.074,.141,.009),ebony)
    block((0,-.237,-.166),(.078,.021,.097),accent)
    finish((0,-.152,-.152))
    start('Bracer')
    a=V((-.347,-.32,-.206));b=V((-.088,-.079,-.34))
    sweep(a,b,[(0,.102),(.18,.099),(.27,.105),(.34,.094),(.44,.102),(.5,.086),(.61,.091),(.75,.073),(.89,.076),(1,.054)],coat,28)
    for t in [.37,.44,.77,.81,.87]:
        band(a.lerp(b,t),a.lerp(b,t+.035),.097 if t<.5 else .078,palm if t>.5 else coat,26)
    block((-.172,-.095,-.303),(.072,.037,.086),palm,.009,.57)
    for j in range(4):block((-.183+j*.009,-.08+j*.006,-.301),(.004,.007,.048),linen,.001,.56)
    oval((-.054,-.067,-.358),(.077,.058,.078),palm)
    for i in range(4):
        t=-.406+i*.034
        y=(-.01,.003,.005,-.002)[i]
        curve([(-.053,-.067,t),(-.088,-.049,t),(-.091,y,t),(-.075,y+.023,t),(-.053,y+.025,t)],.017,palm,10)
        oval((-.097,y,t),(.017,.018,.016),hide,12)
    curve([(-.051,-.076,-.286),(.028,-.057,-.302),(.056,-.011,-.329)],.022,palm,12)
    # Double stitched cuff, keeper and brushed buckle.
    u=(b-a).normalized();v=u.cross(V((0,0,1))).normalized();q=u.cross(v)
    def cuff(t,ang,r):return a.lerp(b,t)+(v*cos(ang)+q*sin(ang))*r
    sweep(a,b,[(.52,.092),(.535,.096),(.618,.095),(.64,.089)],hide,40)
    for t in [.543,.608]:
        for j in range(52):
            ang=j*tau/52
            rod(cuff(t,ang,.096),cuff(t,ang+.074,.096),.0014,linen,5)
    for j in range(4):
        t=-.406+j*.034
        oval((-.106,.003,t),(.012,.017,.013),palm,12)
        curve([(-.107,-.038,t),(-.113,-.019,t),(-.115,-.008,t)],.0016,linen,5)
    finish((-.057,-.065,-.35))
    start('Grip')
    rod((0,-.07,0),(.143,-.283,.242),.06,coat,24,.096)
    oval((0,-.084,.038),(.062,.098,.078),palm)
    for i in range(4):oval((-.042,-.067-i*.028,.026),(.034,.017,.047),hide,12)
    finish()
    export('Field'+str(h))
for h in ([10] if '--kestrel' in sys.argv else range(11)):arm(h)
