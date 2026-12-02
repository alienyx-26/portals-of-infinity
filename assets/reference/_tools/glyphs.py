from PIL import Image, ImageDraw, ImageFont, ImageFilter
exec(open('boards.py').read().split('# ---------- 00 paleta')[0])
L=[((0.5,0),(1.5,0))]  # lintel: traço de família
G=[
 ('PORTAL','vel-',  L+[((0,0.6),(0,3)),((2,0.6),(2,3)),((0,0.6),(0.6,1.2)),((2,0.6),(1.4,1.2))],[(1,2.2)]),
 ('OLHO','or-',     L+[((0,1.6),(1,0.8)),((1,0.8),(2,1.6)),((2,1.6),(1,2.4)),((1,2.4),(0,1.6))],[(1,1.6)]),
 ('COROA','khaz-',  L+[((0,3),(2,3)),((0.5,3),(1,1.6)),((1,1.6),(1.5,3))],[(1,1.0)]),
 ('FENDA','ir-',    L+[((0.7,0.6),(0.7,1.8)),((0.7,1.8),(1.3,2.3)),((1.3,2.3),(1.3,3.1))],[]),
 ('NÚCLEO','an-',   L+[((0.4,1.0),(1.6,1.0)),((1.6,1.0),(1.6,2.2)),((1.6,2.2),(0.4,2.2)),((0.4,2.2),(0.4,1.0)),((1,2.2),(1,3.1))],[(1,1.6)]),
 ('CENTELHA','tsi-',L+[((1,0.6),(1,1.3)),((1,2.5),(1,3.1)),((0.3,1.2),(0.65,1.55)),((1.7,1.2),(1.35,1.55))],[(1,1.9)]),
 ('FLUXO','mae-',   L+[((0,1.1),(0.7,1.1)),((0.7,1.1),(1.3,1.8)),((1.3,1.8),(2,1.8)),((0,2.2),(0.7,2.2)),((0.7,2.2),(1.3,2.9)),((1.3,2.9),(2,2.9))],[]),
 ('BÚSSOLA','dor-', L+[((1,0.8),(1,1.35)),((1,2.45),(1,3)),((0,1.9),(0.55,1.9)),((1.45,1.9),(2,1.9))],[(1,1.9)]),
 ('MÁSCARA','sul-', L+[((0,0.8),(2,0.8)),((2,0.8),(2,2)),((2,2),(1,3)),((1,3),(0,2)),((0,2),(0,0.8))],[(0.6,1.5),(1.4,1.5)]),
 ('LÂMINA','kesh-', L+[((1.6,0.7),(0.4,2.0)),((0.4,2.0),(0.4,3)),((0.4,2.0),(1.2,2.6))],[]),
 ('TRÍADE','tre-',  L+[((1,1.0),(1,1.5)),((0.3,2.5),(0.75,2.25)),((1.7,2.5),(1.25,2.25))],[(1,1.0),(0.3,2.5),(1.7,2.5)]),
 ('O SINAL','—',    L+[((0,0.8),(1,1.55)),((1,1.55),(2,0.8)),((0,3),(1,2.25)),((1,2.25),(2,3))],[(1,1.9)]),
]
def draw_glyph(d,ox,oy,s,segs,dots,col,wid):
    P=lambda p:(ox+p[0]*s,oy+p[1]*s)
    for a,b in segs: d.line([P(a),P(b)],fill=col,width=wid,joint='curve')
    for a,b in segs:
        for p in (a,b): x,y=P(p); d.ellipse((x-wid/2,y-wid/2,x+wid/2,y+wid/2),fill=col)
    for p in dots: x,y=P(p); r=wid*0.9; d.ellipse((x-r,y-r,x+r,y+r),fill=col)
im=Image.new('RGB',(W,H),OBS)
glow=Image.new('RGB',(W,H),OBS); gd=ImageDraw.Draw(glow)
cw=(W-160)//6; s=58
cells=[]
for i,(n,snd,segs,dots) in enumerate(G):
    cx=80+(i%6)*cw; cy=215+(i//6)*370
    cells.append((cx,cy,n,snd,segs,dots))
    draw_glyph(gd,cx+cw/2-s,cy+30,s,segs,dots,VIO,16)
glow=glow.filter(ImageFilter.GaussianBlur(14))
im=Image.blend(im,glow,1.0); d=ImageDraw.Draw(im)
header(d,'GLIFOS ANCESTRAIS — PROPOSTA v0.1','Escrita original dos construtores (Fio 01) · regras: traço reto 0°/45°/90°, lintel no topo, sem anéis completos')
for cx,cy,n,snd,segs,dots in cells:
    d.rounded_rectangle((cx+10,cy,cx+cw-10,cy+330),14,outline=COS,width=2)
    draw_glyph(d,cx+cw/2-s,cy+30,s,segs,dots,LIG if n!='O SINAL' else GOLD,7)
    tw=d.textlength(n,font=font(ORB,20,'Bold')); d.text((cx+cw/2-tw/2,cy+250),n,font=font(ORB,20,'Bold'),fill=GOLD if n=='O SINAL' else LIG)
    tw=d.textlength(snd,font=font(INT,18)); d.text((cx+cw/2-tw/2,cy+284),snd,font=font(INT,18),fill=(130,138,170))
footer(d,'Linhas finas = como aparecem gravados na pedra (Ancient Light); halo = quando despertam (Mystic Violet). "O SINAL" é a proposta do símbolo dos construtores.')
im.save('02-glifos.png')

# inscrição em pedra
im=Image.new('RGB',(W,520),(24,25,36)); d=ImageDraw.Draw(im)
import random; random.seed(7)
for _ in range(9000):
    x=random.randrange(W); y=random.randrange(520); v=random.randint(18,40); d.point((x,y),fill=(v,v+1,v+8))
seq=[0,3,11,1,6,4,8,2,11,9,5,7,10]
s=44; x=90
glow=Image.new('RGB',im.size,(0,0,0)); gd=ImageDraw.Draw(glow)
for k in seq:
    _,_,segs,dots=G[k]
    draw_glyph(gd,x,150,s,segs,dots,VIO,12); x+=s*2+40
glow=glow.filter(ImageFilter.GaussianBlur(10))
im=Image.composite(Image.new('RGB',im.size,VIO),im,glow.convert('L').point(lambda v:min(255,v*2))) 
d=ImageDraw.Draw(im); x=90
for k in seq:
    _,_,segs,dots=G[k]
    draw_glyph(d,x+2,152,s,segs,dots,(10,10,16),6)
    draw_glyph(d,x,150,s,segs,dots,LIG,5); x+=s*2+40
d.text((90,40),'INSCRIÇÃO DESPERTA — exemplo de uso em ruína',font=font(ORB,26,'Bold'),fill=LIG)
d.text((90,440),'Leitura sugerida (provisória): "O portal se abre ao olho que carrega o sinal…"',font=font(INT,22),fill=(150,160,190))
im.save('02b-inscricao.png')
