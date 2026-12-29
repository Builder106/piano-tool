"""Lesson drawings in ink line, each with one accent in blue pencil.

Writes one SVG per lesson into the folder given:

    python3 design/lessons/draw.py design/lessons

The app uses PNGs made from them, 1120 pixels wide, in assets/lessons.
"""
import math, random, sys
INK='#111327'; BLUE='#1F4FE0'; W,H=640,440
class D:
    def __init__(s,name,seed): s.n=name; s.r=random.Random(seed); s.o=[]
    def _wob(s,p,a):
        return [(x+s.r.uniform(-a,a),y+s.r.uniform(-a,a)) for x,y in p]
    def _path(s,p,closed):
        n=len(p); g=(lambda i:p[i%n]) if closed else (lambda i:p[max(0,min(n-1,i))])
        d='M%.1f %.1f'%p[0]
        for i in range(n if closed else n-1):
            a,b,c,e=g(i-1),g(i),g(i+1),g(i+2)
            d+=' C%.1f %.1f %.1f %.1f %.1f %.1f'%(b[0]+(c[0]-a[0])/6,b[1]+(c[1]-a[1])/6,c[0]-(e[0]-b[0])/6,c[1]-(e[1]-b[1])/6,*c)
        return d+('Z' if closed else '')
    def curve(s,p,c=INK,w=5,closed=False,fill='none',a=.7):
        s.o.append(f'<path d="{s._path(s._wob(p,a),closed)}" fill="{fill}" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>')
    def poly(s,p,c=INK,w=5,closed=True,fill='#FFFFFF',over=0):
        """Straight-edged shape whose sides bow very slightly, as by hand."""
        q=s._wob(p,.8); d='M%.1f %.1f'%q[0]; m=len(q)
        for i in range(1,m+(1 if closed else 0)):
            (x0,y0),(x1,y1)=q[i-1],q[i%m]; L=math.hypot(x1-x0,y1-y0) or 1; b=s.r.uniform(-1,1)*min(2.4,L*.012)
            d+=' Q%.1f %.1f %.1f %.1f'%((x0+x1)/2-(y1-y0)/L*b*2,(y0+y1)/2+(x1-x0)/L*b*2,x1,y1)
        s.o.append(f'<path d="{d}{"Z" if closed else ""}" fill="{fill if closed else "none"}" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>')
    def line(s,*p,c=INK,w=5): s.poly(list(p),c,w,False)
    def ell(s,x,y,rx,ry,c=INK,w=5,fill='#FFFFFF',rot=0,n=14):
        t=math.radians(rot); pts=[]
        for i in range(n):
            a=2*math.pi*i/n; u,v=rx*math.cos(a),ry*math.sin(a)
            pts.append((x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)))
        s.curve(pts,c,w,True,fill,min(rx,ry)*.02)
    def loop(s,x,y,rx,ry,w=7):
        p=[]
        for i in range(41):
            a=-math.pi*.62+2*math.pi*1.12*i/40; k=1+.035*math.sin(3*a)-.05*i/40
            p.append((x+rx*k*math.cos(a),y+ry*k*math.sin(a)))
        s.curve(p,BLUE,w,a=0)
    def hatch(s,x0,y0,x1,y1,n,dx=14,w=3):
        for i in range(n):
            t=i/(n-1); s.line((x0+(x1-x0)*t,y0+(y1-y0)*t),(x0+(x1-x0)*t-dx,y0+(y1-y0)*t+dx),w=w)
    def note(s,x,y,k=1,c=INK,up=True):
        s.ell(x,y,13*k,9.5*k,c,3,c,-20)
        sx=x+(12*k if up else -12*k); s.line((sx,y-(3 if up else -3)),(sx,y-(58*k if up else -58*k)),c=c,w=4.5)
    def ground(s,x0,x1,y=392): s.curve([(x0,y),((x0+x1)/2,y+2),(x1,y-1)],w=5)
    def svg(s): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">'+'\n'.join(s.o)+'</svg>'

def middle_c():
    d=D('middle_c',3); d.ground(60,585)
    # upright piano, seen square on
    d.poly([(130,96),(500,96),(500,392),(130,392)]); d.poly([(116,78),(514,78),(514,98),(116,98)])
    d.poly([(156,122),(474,122),(474,206),(156,206)],w=4)
    d.poly([(262,132),(312,126),(312,196),(262,200)],w=4); d.poly([(312,126),(364,132),(364,200),(312,196)],w=4)
    for i in range(4): d.line((272,146+i*13),(303,143+i*13),w=2.5); d.line((322,143+i*13),(354,146+i*13),w=2.5)
    d.poly([(104,262),(526,262),(530,284),(100,284)])
    d.poly([(116,226),(514,226),(522,262),(108,262)])
    n=14
    for i in range(1,n): d.line((116+398*i/n,227),(108+414*i/n,261),w=3)
    for i in range(n-1):
        if i%7 in(2,6): continue
        x=116+398*(i+1)/n; d.poly([(x-8,226),(x+8,226),(x+8,246),(x-8,246)],w=2,fill=INK)
    for x in(122,486): d.poly([(x,284),(x+22,284),(x+18,392),(x+4,392)])
    d.poly([(166,304),(464,304),(464,366),(166,366)],w=4)
    for x in(296,316,336): d.curve([(x,372),(x,384),(x+4,388)],w=5)
    x=108+414*7.5/14; d.loop(x,248,30,34); return d
def steps():
    d=D('steps',5); d.ground(50,600)
    xs=[96,226,356]; top=[318,246,174]
    d.poly([(96,392),(96,318),(226,318),(226,246),(356,246),(356,174),(500,174),(500,392)])
    d.poly([(500,174),(540,150),(540,368),(500,392)]); d.poly([(356,174),(396,150),(540,150),(500,174)])
    d.poly([(226,246),(266,222),(356,222),(356,246)],w=4); d.poly([(96,318),(136,294),(226,294),(226,318)],w=4)
    d.hatch(530,200,530,330,7,18,2.5)
    for (x,y),ch in zip([(166,300),(296,228),(446,156)],'CDE'): d.ell(x,y-26,25,25)
    for i,(x,y) in enumerate([(166,300),(296,228),(446,156)]): d.curve([(x-14,y-32),(x-8,y-41),(x+3,y-44)],w=3)
    for a,b in(((180,246),(284,176)),((310,174),(432,104))):
        m=((a[0]+b[0])/2-8,min(a[1],b[1])-34); d.curve([a,(a[0]+(m[0]-a[0])*.5,(a[1]+m[1])/2-14),m,(b[0]-(b[0]-m[0])*.35,(b[1]+m[1])/2-10),b],BLUE,6)
        d.line((b[0]-18,b[1]-10),b,(b[0]+3,b[1]-21),c=BLUE,w=6)
    return d
def rest():
    d=D('rest',8); d.ground(60,590)
    # an armchair with a cat asleep in it
    d.curve([(196,250),(190,150),(214,92),(320,76),(428,92),(450,150),(444,250)],closed=False,fill='#FFFFFF')
    d.curve([(232,240),(228,160),(246,120),(320,108),(396,120),(412,160),(408,240)],w=3.5)
    d.curve([(150,366),(138,300),(140,244),(168,222),(206,232),(218,270),(218,366)],closed=False,fill='#FFFFFF')
    d.curve([(422,366),(422,270),(434,232),(472,222),(500,244),(502,300),(490,366)],closed=False,fill='#FFFFFF')
    d.poly([(218,300),(422,300),(422,366),(218,366)]); d.line((150,366),(490,366)); d.line((224,334),(416,334),w=3)
    for x in(170,462): d.poly([(x-10,367),(x+10,367),(x+6,391),(x-6,391)],fill=INK,w=3)
    d.curve([(246,300),(238,262),(268,226),(326,216),(380,232),(402,268),(398,300)],closed=True,fill='#FFFFFF')
    d.curve([(250,300),(238,272),(250,250),(256,232),(270,246),(288,246),(302,232),(306,254),(312,276),(300,298),(276,304)],closed=True,fill='#FFFFFF')
    d.curve([(262,272),(268,277),(275,272)],w=3.5); d.curve([(286,272),(292,277),(299,272)],w=3.5); d.line((278,284),(284,284),w=4)
    d.curve([(398,292),(376,306),(330,306),(306,296)],w=5)
    for i in range(3): d.curve([(340+i*17,226+i*5),(344+i*17,240+i*5),(341+i*17,250+i*5)],w=3)
    for x,y,k in((330,182,.8),(362,140,1.1),(404,82,1.5)):
        d.line((x-13*k,y-13*k),(x+13*k,y-13*k),(x-13*k,y+13*k),(x+13*k,y+13*k),c=BLUE,w=6)
    return d
def hold():
    d=D('hold',11); d.ground(70,580)
    d.poly([(206,366),(434,366),(434,390),(206,390)]); d.poly([(206,58),(434,58),(434,82),(206,82)])
    for x in(222,418): d.poly([(x-7,82),(x+7,82),(x+7,366),(x-7,366)],w=4)
    d.curve([(254,84),(252,140),(276,184),(312,216),(312,232),(276,264),(252,308),(254,364)],w=5); d.curve([(386,84),(388,140),(364,184),(328,216),(328,232),(364,264),(388,308),(386,364)],w=5)
    d.curve([(268,150),(320,158),(372,150),(350,184),(320,208),(290,184)],BLUE,5,True,BLUE)
    d.line((320,208),(320,330),c=BLUE,w=5)
    d.curve([(264,362),(286,340),(320,322),(354,340),(376,362)],BLUE,5,True,BLUE)
    d.curve([(272,104),(270,128)],w=3); d.curve([(270,300),(268,324)],w=3)
    return d
def phrase():
    d=D('phrase',4)
    # two poles, five wires: a staff with birds on it for notes
    for x,h in((84,60),(556,60)):
        d.poly([(x-9,h),(x+9,h),(x+11,410),(x-11,410)]); 
    d.ground(30,610,410)
    ys=[112+i*42 for i in range(5)]
    def wy(i,x): t=(x-84)/472; return ys[i]+26*4*t*(1-t)*.5
    for i in range(5): d.curve([(84+472*t/6,wy(i,84+472*t/6)) for t in range(7)],w=3.5,a=.4)
    for x in(84,556):
        for y in ys: d.poly([(x-20,y-5),(x+20,y-5),(x+20,y+3),(x-20,y+3)],w=3,fill=INK)
    def bird(x,y,c=INK,f=1):
        g=lambda a:[(x+f*u,y+v) for u,v in a]; fill=BLUE if c==BLUE else '#FFFFFF'
        d.curve(g([(-46,-6),(-26,-16),(-12,-30),(4,-44),(20,-44),(28,-32),(24,-16),(8,-5),(-12,-3)]),c,4.5,True,fill)
        d.poly(g([(27,-37),(40,-31),(27,-27)]),c,3.5,True,c); e=g([(17,-34)])[0]; d.ell(*e,2.2,2.2,'#FFFFFF' if c==BLUE else INK,2,'#FFFFFF' if c==BLUE else INK)
        d.curve(g([(-18,-14),(-4,-12),(8,-22)]),'#FFFFFF' if c==BLUE else c,3); d.line(*g([(-2,-3),(-2,5)]),c=c,w=3.5); d.line(*g([(7,-4),(7,5)]),c=c,w=3.5)
    for x,i,c in((160,4,INK),(238,3,INK),(316,2,INK),(464,4,BLUE)): bird(x,wy(i,x)-3,c,1)
    return d
def scale():
    d=D('scale',9); d.ground(70,610)
    # a ladder of eight rungs against a wall of books
    a,b=(210,392),(352,44); off=96
    d.poly([(388,392),(388,70),(572,70),(572,392)]); d.poly([(388,70),(416,48),(600,48),(572,70)],w=4); d.poly([(572,70),(600,48),(600,372),(572,392)],w=4)
    for y in(150,230,310): d.line((388,y),(572,y),w=4)
    rr=random.Random(2)
    for y in(150,230,310,390):
        x=396
        while x<556:
            w=rr.choice([12,15,19]); h=rr.choice([50,58,64]); 
            if x+w>566: break
            d.poly([(x,y-h),(x+w,y-h),(x+w,y-2),(x,y-2)],w=3); 
            if w>14: d.line((x+4,y-h+12),(x+w-4,y-h+12),w=2.5)
            x+=w+1
    def P(t,s): return (a[0]+(b[0]-a[0])*t-off/2*(1-s)+off/2*s-10+ (0),a[1]+(b[1]-a[1])*t)
    for s in(0,1): d.line(P(0,s),P(1,s),w=13); 
    for i in range(8):
        t=.07+i*.121; top=i==7; d.line(P(t,0),P(t,1),c=BLUE if top else INK,w=9)
    return d
def joy():
    d=D('joy',12)
    cx,cy=320,292
    pts=[(cx+104*math.cos(math.radians(a)),cy-104*math.sin(math.radians(a))) for a in range(-8,186,14)]
    d.o.insert(0,''); d.curve(pts,BLUE,7)
    for i,a in enumerate(range(20,166,12)):
        r0,r1=130,(196 if i%2 else 172); t=math.radians(a); d.line((cx+r0*math.cos(t),cy-r0*math.sin(t)),(cx+r1*math.cos(t),cy-r1*math.sin(t)),c=BLUE,w=6)
    d.curve([(30,366),(130,318),(240,330),(330,372),(330,430),(30,430)],'none',0,True,'#FFFFFF'); d.curve([(284,340),(370,298),(490,304),(610,360),(610,430),(284,430)],'none',0,True,'#FFFFFF')
    d.curve([(284,340),(370,298),(490,304),(610,360)],w=5); d.curve([(30,366),(130,318),(240,330),(316,362)],w=5)
    d.ground(30,610,408)
    for x,y,k in((112,322,1),(150,317,.8),(500,304,1),(536,316,.8)):
        d.line((x,y),(x,y+4-30*k),w=4); d.curve([(x,y-74*k),(x+20*k,y-48*k),(x+15*k,y-24*k),(x,y-18*k),(x-15*k,y-24*k),(x-20*k,y-48*k)],w=4,closed=True,fill='#FFFFFF')
    for x,y in((150,120),(196,86),(474,104)): d.curve([(x-22,y-8),(x-10,y-15),(x,y),(x+10,y-15),(x+22,y-8)],w=4.5)
    return d
def mixed():
    d=D('mixed',6)
    # one long stride to every two quick steps of the dog alongside
    def track(t,off):
        x=66+508*t; y=250-46*math.sin(math.pi*(t*1.1-.05)); dy=-46*math.pi*1.1*math.cos(math.pi*(t*1.1-.05))/508
        k=math.hypot(1,dy); return x-off*dy/k*-1,y+off/k,math.degrees(math.atan(dy))
    def place(x,y,r,pts):
        c,q=math.cos(math.radians(r)),math.sin(math.radians(r)); return [(x+u*c-v*q,y+u*q+v*c) for u,v in pts]
    for i in range(4):
        side=-1 if i%2==0 else 1; x,y,r=track(.05+i*.29,-78+side*27)
        d.curve(place(x,y,r,[(-8,-14),(18,-20),(46,-14),(54,2),(42,15),(16,14),(-8,11)]),INK,5,True,'#FFFFFF')
        d.curve(place(x,y,r,[(-20,-12),(-20,11),(-36,13),(-46,0),(-36,-13)]),INK,5,True,'#FFFFFF')
        for u in(4,18,32): d.line(*place(x,y,r,[(u,-11+abs(18-u)*.1),(u+2,8)]),w=3)
    for i in range(8):
        side=-1 if i%2==0 else 1; x,y,r=track(.015+i*.139,74+side*15)
        d.curve(place(x,y,r,[(-14,0),(-8,-13),(4,-10),(8,0),(4,10),(-8,13)]),BLUE,3,True,BLUE)
        for u,v in((10,-16),(20,-6),(20,6),(10,16)): d.ell(*place(x,y,r,[(u,v)])[0],5.5,4,BLUE,2,BLUE,r)
    return d
if __name__=='__main__':
    for f in(middle_c,steps,rest,hold,phrase,scale,joy,mixed):
        d=f(); open(f'{sys.argv[1]}/{d.n}.svg','w').write(d.svg())
