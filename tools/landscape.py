"""Build the original pixel landscapes for Jejak Tanpa Nama with Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw
from math import sin,cos,pi,hypot
import random,json
random.seed(92311)
rand=random.randint
pick=random.choice
out=Path(__file__).resolve().parents[1]/'game'/'atlas'
out.mkdir(exist_ok=True)
def rgb(c):return tuple(bytes.fromhex(c)) if isinstance(c,str) else c
def blend(a,b,w):return tuple(round(x+(y-x)*w) for x,y in zip(rgb(a),rgb(b)))
def box(x,y,w,h,c):d.rectangle((x,y,x+w-1,y+h-1),rgb(c))
def dot(x,y,a,b,c):d.ellipse((x-a,y-b,x+a,y+b),fill=rgb(c))
def ln(points,c,w=1):d.line(points,rgb(c),w)
def poly(points,c):d.polygon(points,rgb(c))
def spr(n,w,h):
 global im,d
 im=Image.new("RGBA",(w,h))
 d=ImageDraw.Draw(im)
def save(n):im.save(out/(n+".png"))
ink='201c35'
for k in [0,1]:
 spr('peti',34,27)
 box(1,9,32,17,ink);box(3,10,28,13,'a74735')
 box(3,12,28,2,'df7536');box(3,21,28,2,'723334')
 box(2,2,30,10,ink);box(4,0,26,13,ink);box(4,4,26,6,'e58134')
 box(5,3,24,2,'ffcc5e');box(3,11,28,2,'ffd96b')
 for x in [5,26]:box(x,3,3,20,'fbb537');box(x,6,2,3,'fff6a3')
 if k:box(3,7,28,8,ink);box(4,8,26,4,'412239')
 box(13,11,8,8,ink);box(14,12,6,5,'ffc451');box(16,14,2,4,ink)
 save('peti'+str(k))
spr('',38,39)
box(15,10,6,29,ink);box(16,13,3,23,'925039')
poly([(1,5),(28,5),(37,14),(28,22),(1,22)],ink)
poly([(3,7),(28,7),(34,14),(28,20),(3,20)],'c77c43')
box(4,7,22,2,'ffc367');ln([(10,13),(23,13)],'ffe498',3);ln([(19,9),(24,13),(19,17)],'ffe498',2)
save('arah')
for k,col in enumerate(['5ee9ff','f68b42','c092fa']):
 spr('',49,72)
 dot(24,65,23,6,'304559')
 for x,y,a in [(9,36,8),(36,29,10),(23,0,12)]:
  poly([(x-a,62),(x-a,y+17),(x+2,y),(x+a,y+19),(x+a-3,62)],ink)
  poly([(x-a+2,59),(x-a+2,y+18),(x+2,y+5),(x+a-2,y+19),(x+a-5,60)],col)
  poly([(x+2,y+7),(x+a-2,y+19),(x+a-5,60),(x,49)],blend(col,ink,.4))
  ln([(x-a+4,y+18),(x+1,y+8)],'fffacd',2)
 save('crystal'+str(k))
spr('',116,146)
for x in [16,87]:
 box(x,15,13,128,ink);box(x+3,20,7,120,'b53836');box(x+4,20,2,114,'ed6b39')
 for y in [33,48,115,136]:box(x-3,y,19,6,ink);box(x-2,y,17,2,'ffb749')
box(7,30,102,10,ink);box(9,32,98,4,'b3393b')
for col,w in [(ink,15),('a9433e',9),('ffcc65',3)]:ln([(4,8),(22,17),(94,17),(111,8)],col,w)
box(45,16,26,42,ink);box(48,19,20,36,'893646')
poly([(57,24),(65,36),(57,46),(51,36)],'ffd05a')
for x in [10,105]:
 box(x-1,39,3,24,ink);dot(x,65,7,11,ink);dot(x,65,5,9,'ee5830');box(x-2,60,4,8,'ffe683')
save('gerbang')
spr('',104,90)
for x in [14,78]:box(x,23,10,64,ink);box(x+2,24,5,60,'975136')
box(12,57,78,30,ink);box(15,59,72,21,'c6773a');box(16,60,71,4,'ffbe5c')
for x in range(20,86,11):dot(x,57,6,6,pick(['ffc536','ff6652','73df70']))
for x in range(5,97,12):
 c='ef6040' if x%24==5 else 'ffdb89'
 poly([(x,30),(x+6,6),(x+17,6),(x+12,30)],c);dot(x+6,30,6,6,blend(c,ink,.23))
ln([(3,23),(11,4),(96,4),(101,23)],ink,3)
save('warung')
spr('',100,100)
for a in range(0,360,45):
 x=round(50+43*cos(a*pi/180));y=round(50+43*sin(a*pi/180))
 ln([(50,50),(x,y)],'ffd291',5)
for i,c in enumerate([ink,'f9b34e','a43b37',ink]):
 d.ellipse((6+i*3,6+i*3,94-i*3,94-i*3),outline=rgb(c),width=3)
dot(50,50,13,13,ink);dot(50,50,10,10,'ffae57')
save('roda')
W,H=1200,800
order=[0,1,2,7,8,3,6,5,4]
hues=[('83b759','dcb36c','315e49','e9f580'),('4ca691','d3c588','215566','acfff1'),('b19a54','efc784','76565e','ffb4bf'),('824754','be7250','462843','ff984b'),('52758b','74a4a3','2b395a','b0ddff'),('93566e','c58773','593047','ffbc65'),('779a9e','c8d8c3','454773','c2f5ff'),('614778','a56b77','302549','ffb6cd'),('3a6972','719e8c','253752','71f2da')]
atlas=Image.new('RGB',(720,480))
data=[]
for tile,idx in enumerate(order):
 random.seed(91222+idx)
 base,road,deep,highlight=hues[idx]
 im=Image.new('RGB',(W,H),rgb(base));d=ImageDraw.Draw(im)
 props=[];obstacles=[]
 shrine=(573,386)
 markers=[(150,223),(427,580),(650,135),(920,486),(1033,178)]
 if idx==0:markers=[(421,304),(180,196),(830,547),(1010,205),(627,636)]
 elif idx!=8:
  markers=[(w if idx%2 else 1200-w,h if idx%3 else 800-h)for w,h in markers]
  markers=markers[idx%5:]+markers[:idx%5]
 loot=[(rand(105,250),rand(546,691)),(rand(934,1070),rand(350,426))]
 herb=[(rand(110,237),rand(300,474)),(rand(657,772),rand(186,263)),(rand(769,901),rand(570,685))]
 mob=[(235,463),(461,657),(900,182),(779,408),(1048,588),(645,109)]
 if idx==0:mob=[(176,526),(399,661),(936,210),(834,400),(1066,595),(668,111)]
 if idx==8:mob=[(356,246),(774,500),(908,254),(363,542),(603,123),(545,655)]
 elite=(939,655) if idx!=8 else (585,368)
 if idx==8:shrine=(179,387)
 important=[shrine,*markers,*loot,*herb,*mob,elite]
 if idx==0:important += [(164,275),(731,263),(145,327),(482,324),(289,261),(716,295),(515,261),(357,187),(360,222),(491,226),(308,265)]
 def prop(n,x,y,a=0,b=0):
  props.append([n,x,y])
  if a:obstacles.append([x-a,y-b,a*2,b])
 # Meadow textures and flowering ground cover.
 for j in range(1900):
  x=rand(0,W);y=rand(0,H)
  dot(x,y,rand(5,44),rand(4,22),blend(base,pick([deep,highlight]),rand(3,12)/100))
 palette=[blend(base,c,w) for c in [deep,highlight] for w in [.10,.16,.25]]
 for j in range(44800):
  x=rand(0,W);y=rand(0,H);c=pick(palette)
  box(x,y,rand(1,6),rand(1,2),c)
  if j%4==0:ln([(x-2,y-3),(x,y),(x+2,y-4)],c)
 for j in range(540):
  x=rand(0,W);y=rand(0,H)
  for i in range(5):
   u=x+rand(-13,13);v=y+rand(-8,8)
   box(u,v,2,4,deep);box(u-1,v-1,4,2,pick([highlight,'ffebad',highlight]));box(u,v-2,1,1,'fff7d5')
 # Roads and branches. All crossings line up at the edge of the region.
 routes=[[(0,240),(244,240),(422,284),(578,391),(770,294),(900,240),(1200,240)],[(0,560),(300,560),(470,524),(580,392),(760,504),(925,560),(1200,560)],[(300,0),(300,125),(260,243),(310,390),(300,560),(300,800)],[(900,0),(900,245),(865,410),(900,560),(900,800)]]
 if idx==0:routes+=[[(178,185),(184,248)],[(495,187),(488,322)],[(360,160),(360,262)]]
 for x,y in markers+[shrine]:
  pt=min([p for rt in routes[:4] for p in rt],key=lambda q:hypot(x-q[0],y-q[1]))
  routes+=[[pt,(x,y)]]
 for j,rt in enumerate(routes):
  r=23 if j<4 else 15
  for p,q in zip(rt,rt[1:]):
   length=int(hypot(p[0]-q[0],p[1]-q[1]))
   for k in range(length):
    u=p[0]+(q[0]-p[0])*k/length;v=p[1]+(q[1]-p[1])*k/length
    a=r+sin(k*.13)*2+rand(-2,2)
    dot(int(u),int(v),int(a),int(a*.88),blend(road,base,.34))
   ln([p,q],road,r*2-9)
   for i in range(length*2):
    t=random.random();u=round(p[0]+t*(q[0]-p[0]))+rand(-r,r);v=round(p[1]+t*(q[1]-p[1]))+rand(-r,r)
    box(u,v,rand(1,6),rand(1,2),blend(road,pick([deep,highlight]),.2))
 # Central plaza and rune circles.
 for x,y in [shrine,elite]:
  for rad,c in [(82,deep),(79,road),(74,deep),(71,blend(road,deep,.36)),(49,road),(46,deep),(43,blend(road,deep,.46))]:
   dot(x,y,rad,int(rad*.65),c)
  for j in range(16):
   u=x+round(61*cos(j*pi/8));v=y+round(39*sin(j*pi/8))
   poly([(u,v-4),(u+3,v),(u,v+4),(u-3,v)],highlight)
 # Bridges over rivers separating biomes.
 for side in range(4):
  vertical=side<2
  lim=H if vertical else W
  def coord(x,y):return [(x,y),(W-1-x,y),(y,x),(y,H-1-x)][side]
  def slab(x,y,w,h,c):
   u,v=coord(x,y);a,b=coord(x+w-1,y+h-1)
   box(min(u,a),min(v,b),abs(u-a)+1,abs(v-b)+1,c)
  for y in range(lim):
   u=round(4*sin(y/17)+3*cos(y/11))
   for x,c in [(46,deep),(42,'cf9e5d'),(39,'6a5a4f'),(36,'eddd98'),(35,'62cabe'),(30,'369eae'),(22,'257d99'),(11,'226b87')]:
    slab(0,y,x+u,1,c)
   slab(rand(1,22),y,rand(1,9),1,pick(['5abcc4','429cb3','318e9d']))
  cross=[240,560] if vertical else [300,900]
  last=0
  for y in cross+[lim+32]:
   a,b=coord(0,last);u,v=coord(40,y-32)
   obstacles.append([min(a,u),min(b,v),abs(u-a)+1,abs(v-b)+1])
   last=y+32
  outer=[tile%3==0,tile%3==2,tile<3,tile>5][side]
  for y in cross:
   if outer:
    a,b=coord(0,y-34);u,v=coord(42,y+34)
    obstacles.append([min(a,u),min(b,v),abs(u-a)+1,abs(v-b)+1])
    continue
   slab(0,y-36,60,73,ink)
   for x in range(0,60,10):
    slab(x,y-32,9,65,'bf6532');slab(x+1,y-29,7,58,'de9045');slab(x+2,y-28,1,53,'ffb963')
    for m in range(5):slab(x+rand(3,7),y+rand(-28,16),1,rand(2,10),'ae5d32')
   for b in [-37,31]:
    slab(0,y+b,60,6,'563643');slab(0,y+b,57,3,'ffcb72')
    for x in (9,36,57):
     slab(x-4,y+b-3,9,11,ink);slab(x-3,y+b-2,7,7,'ab6441');slab(x-3,y+b-2,6,3,'fcd581')
 if idx==0:
  for x,y,t in [(168,184,0),(495,184,1),(737,628,0)]:prop('rumah'+str(t),x,y,49,51)
  for x,y in [(223,189),(327,198),(406,200),(530,213),(406,366),(308,363)]:prop('lampu',x,y,4,8)
  for x in [202,238,274,423,459,495]:prop('pagar',x,375,16,10)
  prop('warung',175,425,37,24)
  for x in range(363,516,16):
   for y in range(404,453,14):
    dot(x,y,8,6,'9e683f');dot(x,y-3,5,4,'488844');dot(x,y-5,3,3,'b2d752')
 elif idx!=8:
  for x,y,name in [(463,344,'warung'),(697,375,'rumah'+str(idx%2)),(597,291,'gerbang')]:
   if min(hypot(x-a,y-b) for a,b in important)>64:prop(name,x,y,37 if name!='gerbang' else 0,29)
 else:
  prop('gerbang',585,278)
 for x,y in [(835,208),(349,530),(659,344),(97,203),(938,113)]:prop('arah',x,y)
 for x,y in [shrine]: prop('altar',x,y)
 # Respect paths and leave approaches to every interaction clear.
 for j in range(75):
  x=rand(75,1125);y=rand(89,745)
  for m in range(rand(3,7)):
   u,v=x+rand(-45,45),y+rand(-35,35)
   if not(66<u<1135 and 81<v<745):continue
   if min(hypot(u-a,v-b) for a,b in important)<65:continue
   if min([hypot(u-a,v-b) for _,a,b in props]+[999])<30:continue
   if idx==0 and 97<u<551 and 104<v<460:continue
   if sum(abs(i-j) for i,j in zip(im.getpixel((u,v)),rgb(base)))>33:continue
   n=pick(['tree','tree','batu','semak','tree','semak'])
   if n=='tree':
    n='tree'+str(pick([[0,1,4],[1,2],[4,4,1],[4,5],[3,5],[4,5],[5,2],[3,5],[2,3]][idx]))
    if idx in (3,4,7,8) and rand(0,1):n='crystal'+str({3:1,4:0,7:2,8:0}[idx])
   prop(n,u,v,0 if n=='semak' else 10,13)
 for n,x,y in props:
  w=51 if n.startswith('rumah') or n=='warung' else (29 if n.startswith('tree') else 13)
  dot(x+6,y-3,w,max(5,w//3),blend(base,deep,.56))
 save('tanah'+str(idx))
 mini=im.resize((240,160),Image.Resampling.BILINEAR)
 md=ImageDraw.Draw(mini)
 for n,x,y in props:
  if n.startswith('tree'):md.ellipse((x//5-4,y//5-6,x//5+4,y//5+2),fill=rgb(deep))
  elif n.startswith('rumah'):md.rectangle((x//5-7,y//5-7,x//5+6,y//5),fill=rgb('ffc076'))
 atlas.paste(mini,((tile%3)*240,(tile//3)*160))
 data.append(dict(id=idx,props=props,blocks=obstacles,hearth=shrine,markers=markers,chests=loot,flowers=herb,mobs=mob,elite=elite))
atlas.save(out/'peta.png')
(out/'bumi.json').write_text(json.dumps(data,separators=(',',':')))
print('Generated',sum(len(t['props']) for t in data),'props,',sum(len(t['blocks'])for t in data),'blocks')
