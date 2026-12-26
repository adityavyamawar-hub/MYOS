#!/usr/bin/env python3
"""Render the shapes for Drift's North Point wallpaper. No runtime process."""
import sys
from pathlib import Path
from random import Random
from math import cos, sin
r=Random(249)
u=r.uniform
print('''<svg xmlns="http://www.w3.org/2000/svg" width="2560" height="1440" viewBox="0 0 1600 900">
<defs>
<linearGradient id="air" x2="0" y2="1">
<stop stop-color="#81a9b4"/><stop offset=".55" stop-color="#e9dabe"/><stop offset="1" stop-color="#ffdeae"/></linearGradient>
<linearGradient id="water" x2=".1" y2="1">
<stop stop-color="#80b6b4"/><stop offset=".34" stop-color="#428a98"/><stop offset="1" stop-color="#143748"/></linearGradient>
<linearGradient id="stone" x2=".1" y2="1">
<stop stop-color="#37565b"/><stop offset="1" stop-color="#132f40"/></linearGradient>
<linearGradient id="sail"><stop stop-color="#fff0ca"/><stop offset=".55" stop-color="#ffefd4"/><stop offset=".56" stop-color="#c4bba6"/><stop offset="1" stop-color="#8d9a96"/></linearGradient>
<pattern id="grain" width="157" height="137" patternUnits="userSpaceOnUse">''')
def path(d,c,a=1):
    print(f'<path fill="{c}" opacity="{a:.2f}" d="{d}"/>')
def poly(p,c,a=1):
    path('M'+' '.join(f'{x:.1f},{y:.1f}' for x,y in p)+'Z',c,a)
def rock(a,b,n=4,k=.1):
    if not n:return [a]
    x,y=a
    dx,dy=b[0]-x,b[1]-y
    t=u(.37,.63)
    m=(x+t*dx+dy*u(-k,k),y+t*dy+dx*u(-k,k))
    return rock(a,m,n-1,k)+rock(m,b,n-1,k)
def edge(points,n=4,k=.1):
    return sum((rock(a,b,n,k) for a,b in zip(points,points[1:])),[])+points[-1:]
for c in ['#112635','#fff9db']:
    path(''.join(f'M{u(0,157):.1f} {u(0,137):.1f}h{u(.3,1.6):.1f}v.8h-1Z' for _ in range(2300)),c,.22)
print('''</pattern></defs>
<path fill="url(#air)" d="M0 0H1600V505H0Z"/>
<circle cx="559" cy="338" r="87" fill="#fc7954"/>
''')
for x,y,w,h in [(34,223,414,10),(140,181,385,8),(513,366,170,3),(643,312,185,5),(1043,167,357,7),(1428,235,394,20),(777,114,265,4)]:
    for i in range(19):
        a=x+u(-w*.4,w*.4)
        b=y+u(-h,h)
        poly([(a-w*.4,b),(a,b-u(.3,h*.6)),(a+w*u(.3,.87),b),(a,b+.7)],'#fff2da',u(.04,.19))
for pts,c in [
    ([(0,289),(130,239),(262,329),(339,314),(447,389),(561,404),(642,430),(794,448),(868,502),(0,506)],'#9baea4'),
    ([(0,298),(136,326),(205,357),(254,350),(389,418),(533,444),(621,467),(705,495),(0,502)],'#6d9192'),
    ([(1600,212),(1468,290),(1395,282),(1213,362),(995,406),(839,473),(767,501),(1600,506)],'#92a9a1'),
    ([(1600,307),(1448,312),(1320,394),(1127,425),(1070,450),(963,461),(856,500),(1600,504)],'#557c83')]:
    poly(edge(pts[:-1],5,.055)+[pts[-1]],c)
path('M0 496H1600V900H0Z','url(#water)')
for i in range(1850):
    t=r.random()**1.7
    x,y=u(0,1600),496+t*404
    w=u(4,46)*(t+.34)
    poly([(x-w,y),(x,y-u(.2,2.1)*(t+.35)),(x+w,y),(x-2,y+.6)],r.choice(['#ffedcc','#d3eee1','#103d51']),u(.05,.34))
for i in range(360):
    t=r.random()**2
    x,y=r.gauss(551-58*t,30+60*t),497+t*310
    w=u(2,28)
    poly([(x-w,y),(x,y-u(.5,1.7)),(x+w,y)],'#ffdfab',u(.12,.85)*(1-.7*t))
def pine(x,y,h,c):
    points=[(x,y-h)]
    for i in range(1,17):
        j=i/17
        points.extend([(x-h*j*u(.09,.19),y-h*(1-j)),(x-h*j*.055,y-h*(1-j)+1)])
    poly(points+[(2*x-a,b) for a,b in reversed(points)],c)
    poly([(x-1,y+3),(x,y-h),(x+1,y+3)],c)
for pts,c,n in [
    ([(-10,343),(124,409),(233,420),(347,477),(409,492),(431,520),(-10,535)],'#3a6873',280),
    ([(-10,405),(76,432),(165,470),(218,513),(296,548),(-10,575)],'#234957',170),
    ([(1610,260),(1515,322),(1414,350),(1313,407),(1264,472),(1610,531)],'#2d565b',250)]:
    p=edge(pts[:-1],5,.085)
    for i in range(n):
        x,y=r.choice(p)
        pine(x,y+5,u(8,45)*(1.3-abs(x-pts[0][0])/410),c)
    poly(p+[pts[-1]],c)
for i in range(80):
    x,y=u(330,866),u(537,745)
    w=u(1,12)
    poly([(x-2*w,y),(x,y-w*.4),(x+w,y)],'#254956',.7)
def cliffs(pts,c,light):
    p=edge(pts,4,.115)
    poly(p+[ (pts[-1][0],946),(pts[0][0],946)],c)
    for a,b in zip(pts,pts[1:]):
        x,y=a
        dx,dy=b[0]-x,b[1]-y
        for _ in range(15):
            t=r.random()
            q=x+t*dx
            z=y+t*dy
            w=u(5,35)
            h=u(15,115)
            poly(edge([(q,z),(q+w,z+u(-4,10)),(q+w-h*.31,z+h*.6),(q-h*.42,z+h)],2),r.choice(light),u(.2,.65))
# Ribbon of surf at the foot of the point.
p=[(1610,471),(1248,543),(1012,584),(899,601),(842,626),(791,638),(954,646),(1028,665),(1205,703),(1610,723)]
poly(edge(p,5,.11),'#e7e5c9')
for i in range(210):
    x,y=r.choice(edge(p[1:-1],2))
    x+=u(-69,44);y+=u(-7,13)
    poly([(x-25,y),(x,y-2),(x+u(8,69),y)],'#e5e9d4',u(.27,.82))
# Western face, with grass and exposed ochre rock.
ridge=[(795,631),(874,588),(911,537),(953,528),(980,474),(1045,448),(1140,429),(1216,442),(1316,395),(1420,409),(1610,315)]
poly(edge(ridge)+edge([(1610,700),(1306,692),(1097,660),(946,618),(897,628),(795,636)]),'url(#stone)')
for x,y,w,h in [(950,524,44,74),(1011,473,66,136),(1090,458,91,143),(1194,475,90,163),(883,584,47,35)]:
    for i in range(22):
        a=x+u(-w*.3,w);b=y+u(0,15);t=u(10,h)
        poly(edge([(a,b),(a+u(8,36),b-8),(a+.08*t,b+t*.4),(a-.38*t,b+t)],2),r.choice(['#c58257','#c19972','#183746','#213d47','#527474']),u(.15,.76))
poly(edge(ridge[4:])+edge([(1610,428),(1271,481),(1110,451),(980,490)]),'#9d965d')
poly(edge([(982,478),(1052,445),(1147,427),(1246,443),(1312,394),(1448,407),(1610,315)])+[(1610,372),(1217,452),(1151,439),(1032,463)],'#ddac61')
# Keeper's cottage and lantern gallery.
path('M1148 435V401H1212V440Z','#ffedcc')
path('M1196 437V400L1205 384L1222 402V438Z','#ae9780')
path('M1142 402L1158 383H1207L1195 402Z M1172 390V374H1179V391Z','#bd462a')
path('M1156 411h6v10h-6zM1171 411h6v10h-6zM1186 412h6v21h-6zM1206 410h6v9h-6z','#263e47')
path('M1087 443L1102 302H1126L1142 439Z','url(#sail)')
path('M1096 356L1132 355L1136 389H1093ZM1099 326L1102 302H1126L1129 326Z','#cd4c31')
path('M1110 441V421Q1114 414 1118 421V440ZM1109 338h4v9h-4zM1107 372h4v10h-4zM1104 399h5v9h-5zM1093 299H1135L1125 308H1102ZM1101 273H1127V298H1101Z','#203741')
path('M1104 276h8v16h-8zM1115 276h8v16h-8z','#ffd681')
path('M1095 273L1114 259L1133 273Z','#a63929')
print('<path d="M1114 262V245M1093 301V290H1135V301M1098 290V299M1130 290V299" fill="none" stroke="#243746" stroke-width="1.8"/>')
for x,y,w in [(751,237,22),(814,207,15),(835,258,10),(694,213,9),(742,281,9)]:
    path(f'M{x-w} {y}q{w*.65} -6 {w} 1q{w*.4} -9 {w} -8q{-w*.7} 3 {-w} 12Z','#243e47')
for x,y,w in [(633,634,22),(748,649,39),(909,692,63),(273,665,37),(1018,683,54)]:
    poly(edge([(x-w,y),(x-w*.46,y-w*.28),(x,y-w*.24),(x+w,y)]),'#1b3944')
cliffs([(875,919),(1021,780),(1166,714),(1276,589),(1433,565),(1611,430)],'#193b43',['#122f38','#3f6057','#254b50'])
cliffs([(-10,688),(95,696),(154,751),(266,792),(319,861),(478,915)],'#13313f',['#34616a','#142936'])
for x,y,h in [(1336,621,137),(1408,582,278),(1510,580,329),(1582,538,366),(104,764,274),(211,806,201),(21,743,352),(315,876,136)]:
    pine(x,y,h,'#102f36')
for i in range(230):
    x=u(1060,1600)
    pine(x,868-(x-1060)*.46,u(58,223),'#102f36')
poly(edge([(1012,918),(1137,798),(1262,742),(1429,649),(1610,605)],5,.075)+[(1610,920)],'#102f36')
for i in range(110):
    x=u(1150,1600)
    pine(x,960-(x-1150)*.47,u(20,115),'#102a31')
path('M0 0H1600V900H0Z','url(#grain)',.57)
if sys.argv[1:] in (["locked.svg"], ["locked-day.svg"]):
    print(Path(__file__).with_name(sys.argv[1]).read_text())
print('</svg>')
