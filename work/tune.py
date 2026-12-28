from pathlib import Path
s=Path('draft').read_text(encoding='utf8')
for a,b in [
('90,280,800,1100','155,420,2100,2800'),
('[11,13,35,22]','[17,16,24,21]'),
('wave*13','wave*10'),
('a.wait-=dt','a.wait-=dt'),
('a.z-=a.team*dt*(a.type?3.5:2.55)','a.z-=a.team*dt*(a.type?3.5:3.1)'),
('a.type?13:9','a.type?13:11'),
('[10,17,18,14]','[12,17,15,14]'),
('a.back=time+9','a.back=time+7'),
('if(a==P){hurt','if(a.type>=2&&player&&!units.some(q=>q.team==1&&q.hp&&q.type==0&&dist(q,a)<19)){d*=.37;msg("BRING SENTINELS TO BREAK ARMOR")}\nif(a==P){hurt'),
('d*=1+level*.13','d*=1+level*.13'),
('a.hp=Math.max(0,a.hp-d)','if(!player&&a.type>=2)d*=1.8;a.hp=Math.max(0,a.hp-d)'),
('if(a==P){dead=4','if(a==P){dead=4'),
('if(!live||!playing)break','if(!live||!playing)break'),
('let walking=d>', 'let walking=d>'),
('if(!a.hp){if(a.back','if(!a.hp){if(a.back'),
('if(a.type==1)a.back','if(a.type==1)a.back'),
('a.type==0&&a.hp==a.max','a.type==0&&a.hp==a.max'),
('if(!a.hp){\nif(a==P)','if(!a.hp){\nif(a==P)'),
('P.hp=Math.min(P.max,P.hp+(P.z>25?24:hurt<-4?6:0)*dt)','P.hp=Math.min(P.max,P.hp+(P.z>25?24:hurt<-4?6:0)*dt)'),
('if(a.type==2)msg','if(a.type==2)msg'),
('if(a.team<0){score++','if(a.team<0){score++'),
('if(walking)a.z','if(walking&&Math.abs(a.z)<41)a.z'),
('if(a.type==3)end','if(a.type==3)end'),
('if(a.team>0&&!a.type)','if(a.team>0&&!a.type)'),
('if(a.hp<=0)return','if(a.hp<=0)return'),
('if(a.type==1)a.back','if(a.type==1)a.back'),
('if(a==P){hurt=.35;d*=shield?.21:1}', 'if(a==P){hurt=.35;d*=shield?.21:1}'),
('let x=w/2,y=h/2','let x=w/2,y=h/2'),
('if(a.type)txt','if(a.type)txt')
]:s=s.replace(a,b)
Path('game').write_text(s,encoding='utf8')
