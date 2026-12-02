from PIL import Image, ImageDraw, ImageFont, ImageFilter
W,H=1920,1080
OBS=(0x11,0x13,0x1D); COS=(0x28,0x2B,0x50); VIO=(0x78,0x63,0xC8); LIG=(0xA7,0xC9,0xE8); GOLD=(0xB8,0x9B,0x63)
def font(path,size,var=None):
    f=ImageFont.truetype(path,size)
    if var:
        try: f.set_variation_by_name(var)
        except Exception: pass
    return f
ORB='/tmp/fonts/Orbitron.ttf'; INT='/tmp/fonts/Inter.ttf'
def header(d,title,sub):
    d.text((80,60),title,font=font(ORB,44,'Bold'),fill=LIG)
    d.text((80,120),sub,font=font(INT,22,'Regular'),fill=(150,160,190))
    d.line((80,165,W-80,165),fill=COS,width=2)
def footer(d,txt):
    d.text((80,H-50),txt,font=font(INT,18,'Regular'),fill=(110,115,150))

# ---------- 00 paleta
im=Image.new('RGB',(W,H),OBS); d=ImageDraw.Draw(im)
header(d,'PALETA OFICIAL','ALIENYX: Beyond the Gate · Guia de Identidade Visual v1.0 · referência interna')
cols=[('OBSIDIAN','#11131D',OBS,'Fundo principal, sombras, vazio do cosmos'),
      ('DEEP COSMOS','#282B50',COS,'Painéis, céu noturno, profundidade'),
      ('MYSTIC VIOLET','#7863C8',VIO,'Energia dos portais, títulos grandes, brilho'),
      ('ANCIENT LIGHT','#A7C9E8',LIG,'Texto principal, glifos ativos, cristais'),
      ('OLD GOLD','#B89B63',GOLD,'Relíquias, destaques, raridade, metal antigo')]
x0=80; w=(W-160-4*30)//5
for i,(n,hx,c,role) in enumerate(cols):
    x=x0+i*(w+30)
    d.rounded_rectangle((x,200,x+w,620),18,fill=c,outline=(60,64,100) if c==OBS else None,width=2)
    d.text((x,645),n,font=font(ORB,26,'Bold'),fill=LIG)
    d.text((x,685),hx,font=font(INT,24,'Medium'),fill=GOLD)
    # wrap role
    words=role.split(); line=''; y=725
    for wd in words:
        t=(line+' '+wd).strip()
        if d.textlength(t,font=font(INT,20))>w: d.text((x,y),line,font=font(INT,20),fill=(170,178,205)); y+=28; line=wd
        else: line=t
    d.text((x,y),line,font=font(INT,20),fill=(170,178,205))
d.text((80,860),'Contraste para texto (mínimo 4,5:1 em texto pequeno)',font=font(INT,24,'SemiBold'),fill=LIG)
rows=[('Ancient Light',LIG,'10,7:1','7,8:1'),('Old Gold',GOLD,'7,0:1','5,1:1'),('Mystic Violet',VIO,'3,9:1  só título','2,9:1  não usar')]
for j,(n,c,a,b) in enumerate(rows):
    y=905+j*40
    d.text((80,y),n,font=font(INT,22,'Medium'),fill=c)
    d.text((380,y),'sobre Obsidian: '+a,font=font(INT,22),fill=(170,178,205))
    d.text((820,y),'sobre Deep Cosmos: '+b,font=font(INT,22),fill=(170,178,205))
footer(d,'Proibido: neon saturado, ciano puro, gradientes arco-íris. Cores funcionais (raridade, alerta) serão derivadas desta paleta.')
im.save('00-paleta.png')

# ---------- 01 tipografia
im=Image.new('RGB',(W,H),OBS); d=ImageDraw.Draw(im)
header(d,'TIPOGRAFIA','Orbitron (títulos curtos) + Inter (todo o resto) · ambas SIL Open Font License')
g=Image.new('RGB',(W,H),OBS); gd=ImageDraw.Draw(g)
gd.text((80,200),'ALIENYX',font=font(ORB,150,'Black'),fill=VIO)
g=g.filter(ImageFilter.GaussianBlur(18)); im=Image.blend(im,g,0.9); d=ImageDraw.Draw(im)
header(d,'TIPOGRAFIA','Orbitron (títulos curtos) + Inter (todo o resto) · ambas SIL Open Font License')
d.text((80,200),'ALIENYX',font=font(ORB,150,'Black'),fill=LIG)
d.text((86,375),'BEYOND THE GATE',font=font(ORB,40,'Medium'),fill=GOLD)
d.text((80,440),'Orbitron Black / Medium — logotipo, título de tela, número de destaque',font=font(INT,20),fill=(130,138,170))
# buttons
for i,(t,prim) in enumerate([('INICIAR EXPEDIÇÃO',True),('NEXUS',False),('CONFIGURAÇÕES',False)]):
    x=80+i*420; y=510
    d.rounded_rectangle((x,y,x+390,y+70),10,fill=COS if prim else OBS,outline=GOLD if prim else VIO,width=2)
    tw=d.textlength(t,font=font(ORB,24,'Bold')); d.text((x+(390-tw)/2,y+20),t,font=font(ORB,24,'Bold'),fill=LIG)
d.text((80,600),'Orbitron Bold — botões e rótulos curtos (só idiomas latinos ocidentais; demais caem para Inter)',font=font(INT,20),fill=(130,138,170))
d.text((80,660),'O Portal de Kael-Ir despertou.',font=font(INT,44,'SemiBold'),fill=LIG)
body=['As inscrições na pedra brilham quando a tripulação se aproxima. Ninguém sabe quem as',
      'escreveu — apenas que o mesmo símbolo aparece em todos os mundos ligados ao NEXUS.']
for k,l in enumerate(body): d.text((80,730+k*38),l,font=font(INT,26,'Regular'),fill=(190,200,225))
d.text((80,820),'Inter SemiBold / Regular — subtítulos, diálogos, descrições, menus longos',font=font(INT,20),fill=(130,138,170))
d.text((80,880),'Ressonância  87/100      Cristais  12      Chance de raro  18,4%',font=font(INT,30,'Medium'),fill=GOLD)
d.text((80,930),'Inter Medium com números tabulares — valores de jogo (vírgula decimal em pt-BR)',font=font(INT,20),fill=(130,138,170))
footer(d,'Fallback: Orbitron → Inter → Noto Sans CJK (japonês/chinês/coreano). Não usar símbolos como losango e estrelas em texto: usar ícones desenhados.')
im.save('01-tipografia.png')
