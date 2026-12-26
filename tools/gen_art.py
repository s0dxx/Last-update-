from PIL import Image, ImageDraw
import math, random
random.seed(7)
K=(12,10,18,255); SKIN=(222,164,122,255); HAIR=(28,24,34,255); JK=(122,32,44,255); JK2=(84,22,36,255)
SC=(178,44,48,255); PANT=(44,48,66,255); PANT2=(30,33,48,255); BOOT=(78,52,40,255); PACK=(70,82,62,255)

def pt(o,a,l): return (o[0]+math.sin(a)*l, o[1]+math.cos(a)*l)
def limb(d,a,b,c,col,w,end):
    d.line([a,b,c],fill=col,width=w,joint="curve")
    d.rectangle([c[0]-2,c[1]-1,c[0]+end,c[1]+2],fill=BOOT if end>1 else SKIN)

def hero(legs,arms,bob=0,low=0,lean=0,sway=0,radio=False):
    im=Image.new("RGBA",(32,48)); d=ImageDraw.Draw(im)
    hip=(15,31+bob+low); sh=(15+lean,20+bob+low*1.5)
    def leg(i,col):
        a,b=legs[i]; l=9 if not low else 7
        if low: knee=(hip[0]+7-i*3,hip[1]+3); foot=(hip[0]+1-i*6,45)
        else: knee=pt(hip,a,l); foot=pt(knee,a-b,l-1)
        limb(d,hip,knee,foot,col,4,3)
    def arm(i,col):
        a,b=arms[i]; el=pt((sh[0],sh[1]+1),a,6); limb(d,(sh[0],sh[1]+1),el,pt(el,a+b,6),col,3,1)
    arm(1,JK2); leg(1,PANT2)
    d.rounded_rectangle([sh[0]-10,sh[1],sh[0]-3,sh[1]+10],2,fill=PACK)
    d.line([sh[0]-9,sh[1],sh[0]-11,sh[1]-7],fill=(150,160,170,255))
    leg(0,PANT)
    d.polygon([(sh[0]-4,sh[1]),(sh[0]+4,sh[1]),(hip[0]+4,hip[1]+1),(hip[0]-4,hip[1]+1)],fill=JK)
    hx,hy=sh[0]+1,sh[1]-7
    d.ellipse([hx-4,hy-4,hx+4,hy+5],fill=SKIN)
    d.chord([hx-6,hy-7,hx+5,hy+4],150,340,fill=HAIR)
    d.polygon([(hx-4,hy-4),(hx-7-sway,hy+2),(hx-3,hy+1)],fill=HAIR)
    for x in (-2,2): d.point((hx+x,hy-7),fill=HAIR)
    d.point((hx+2,hy),fill=K)
    d.rectangle([sh[0]-3,sh[1]-2,sh[0]+4,sh[1]+1],fill=SC)
    d.line([sh[0]-3,sh[1],sh[0]-7-sway,sh[1]+4],fill=SC,width=2)
    arm(0,JK)
    if radio: d.rectangle([sh[0]+7,sh[1]+1,sh[0]+10,sh[1]+7],fill=(57,255,136,255))
    out=Image.new("RGBA",im.size)
    a=im.split()[3]
    for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
        out.paste(K,(dx,dy),a)
    out.alpha_composite(im); return out

def cyc(n,amp,knee,arm,elbow,lean):
    r=[]
    for i in range(n):
        p=i/n*math.tau
        legs=[(math.sin(p+k)*amp, max(0,math.cos(p+k))*knee) for k in (0,math.pi)]
        arms=[(math.sin(p+k)*arm, elbow) for k in (math.pi,0)]
        r.append(hero(legs,arms,bob=round(abs(math.sin(p))),lean=lean,sway=round(math.sin(p))+1))
    return r
S=[(.12,0),(-.12,0)]; A=[(.1,.2),(-.1,.2)]
anims={
 "idle":[hero(S,A,bob=int(i in(2,3,4)),sway=int(i>2)) for i in range(6)],
 "walk":cyc(8,.55,.8,.5,.4,0), "run":cyc(8,.95,1.5,1.0,1.4,3),
 "jump":[hero([(.7,1.3),(-.2,.9)],[(1.0+i*.3,.8),(-.8,.5)],sway=i%2) for i in range(4)],
 "fall":[hero([(.3,.4),(-.3,.3)],[(2.2,.3),(-1.8,.3)],sway=2+i) for i in range(2)],
 "land":[hero(S,A,low=l,lean=1) for l in (6,4,2)],
 "crouch":[hero(S,A,low=l,lean=2) for l in (7,8,8)],
 "interact":[hero(S,[(.6+i*.25,.6),(-.1,.2)],lean=1) for i in range(4)],
 "climb":[hero([(.3+.5*math.sin(i/6*math.tau),1),(.3-.5*math.sin(i/6*math.tau),1)],[(2.6+.4*math.sin(i/6*math.tau),.2),(2.6-.4*math.sin(i/6*math.tau),.2)]) for i in range(6)],
 "radio":[hero(S,[(1.0,1.6),(-.1,.2)],sway=i%2,radio=i%3!=0) for i in range(6)]}
sheet=Image.new("RGBA",(256,48*len(anims)))
for r,fr in enumerate(anims.values()):
    for i,f in enumerate(fr): sheet.paste(f,(i*32,r*48))
sheet.save("assets/hero.png")

def new(w,h): im=Image.new("RGBA",(w,h)); return im,ImageDraw.Draw(im)
im,d=new(640,360)
for y in range(360):
    t=y/360; d.line([0,y,640,y],fill=(int(10+22*t),int(14+38*t),int(30+38*t),255))
c,cd=new(640,360)
for _ in range(90):
    x,y=random.randint(0,640),random.randint(0,150)
    for o in (-640,0,640): cd.ellipse([x+o,y,x+o+random.randint(60,150),y+random.randint(8,22)],fill=(46,58,82,35))
im.alpha_composite(c); im.save("assets/sky.png")

def building(d,x,w,top,base,wall,lit,detail):
    d.rectangle([x,top,x+w,300],fill=wall)
    for i in range(0,w,9): d.rectangle([x+i,top-random.randint(0,7),x+i+6,top],fill=wall)
    for wy in range(top+9,base,19):
        for wx in range(x+7,x+w-10,15):
            on=random.random()<lit
            d.rectangle([wx,wy,wx+7,wy+10],fill=(224,146,70,255) if on else (12,16,28,255))
            if detail:
                d.line([wx+3,wy,wx+3,wy+10],fill=wall); d.line([wx-1,wy+11,wx+8,wy+11],fill=(80,86,100,255))
                if random.random()<.15: d.line([wx,wy,wx+7,wy+9],fill=(110,130,150,255))
    if detail:
        for _ in range(w):
            vx=x+random.randint(0,w); d.line([vx,top,vx,top+random.randint(1,30)],fill=(34,70,52,255))
for name,wall,lit,lo,hi,det in (("far",(26,36,58,255),.05,120,220,False),("mid",(34,37,52,255),.08,90,200,True)):
    im,d=new(640,360); x=0
    while x<600:
        w=random.randint(50,95); w=min(w,630-x); top=300-random.randint(lo,hi)
        building(d,x,w,top,250 if det else 290,wall,lit,det)
        if det:
            d.rectangle([x+6,264,x+w-6,300],fill=(16,18,28,255))
            d.polygon([(x+2,256),(x+w-2,256),(x+w-8,268),(x+8,268)],fill=(96,38,46,255))
        x+=w+random.randint(3,18)
    im.save(f"assets/{name}.png")
im,d=new(80,240); m=(70,96,110,255)
d.line([20,240,40,20,60,240],fill=m,width=2)
for y in range(40,240,20):
    s=18*(y-20)/220+3; d.line([40-s,y,40+s,y+20],fill=m); d.line([40+s,y,40-s,y+20],fill=m)
d.ellipse([37,14,43,20],fill=(57,255,136,255)); im.save("assets/tower.png")
im,d=new(64,64); d.rectangle([0,0,63,63],fill=(34,36,44,255))
for _ in range(160):
    x,y=random.randint(0,63),random.randint(6,63); d.rectangle([x,y,x+2,y+1],fill=random.choice([(48,50,60,255),(24,26,34,255)]))
d.rectangle([0,0,63,4],fill=(66,74,82,255))
for x in range(0,64,3): d.line([x,0,x,random.randint(-1,3)],fill=(62,112,72,255))
im.save("assets/ground.png")
im,d=new(96,44)
d.polygon([(4,32),(6,20),(24,18),(34,6),(64,6),(76,19),(92,23),(92,34),(4,34)],fill=(60,78,84,255),outline=K)
d.polygon([(36,9),(48,9),(48,18),(28,18)],fill=(14,20,32,255)); d.polygon([(52,9),(62,9),(71,18),(52,18)],fill=(14,20,32,255))
for x in (22,74): d.ellipse([x-9,26,x+9,43],fill=K); d.ellipse([x-3,32,x+3,38],fill=(90,90,100,255))
for _ in range(60): d.point((random.randint(8,90),random.randint(20,30)),fill=(130,70,45,255))
im.save("assets/car.png")
im,d=new(40,110); d.line([8,110,8,6,28,6],fill=(70,76,90,255),width=3); d.rectangle([24,6,34,11],fill=(255,200,120,255))
d.polygon([(25,12),(33,12),(40,108),(16,108)],fill=(255,170,90,28)); im.save("assets/lamp.png")
pv=Image.open("assets/sky.png").copy()
for n in ("far","mid"): pv.alpha_composite(Image.open(f"assets/{n}.png"))
pv.alpha_composite(sheet.resize((512,960),0).crop((0,0,512,300)),(60,0)); pv.save("/home/claude/preview.png")
