# Confere olhos dos sprites: rosto ampliado com retangulo ER (verde) e bloco escolhido (azul), original ao lado.
import sys, runpy, json
sys.path.insert(0,'tools/pixelorama_work')
from PIL import Image, ImageDraw
C=runpy.run_path(sys.argv[1]); out=sys.argv[2]
P=Image.open(C['SRC']+'_poses.png').convert('RGBA')
fl=json.load(open(C['WORK']+'/preto_azul_poses.json')); P2=P.copy()
for i in range(0,len(fl),3): P2.putpixel((fl[i],fl[i+1]),tuple(int(fl[i+2][k:k+2],16) for k in (1,3,5))+(255,))
k=10; c=Image.new('RGBA',(7*260,2*260+20),(30,30,30,255)); d0=ImageDraw.Draw(c)
for f,(x0,y0,x1,y1) in C['ER'].items():
    box=(f*256+x0-6,y0-8,f*256+x0+20,y0+18)
    for j,im in enumerate((P,P2)):
        cr=im.crop(box); bg=Image.new('RGBA',cr.size,(60,60,70,255)); bg.alpha_composite(cr); big=bg.resize((260,260),Image.NEAREST); d=ImageDraw.Draw(big)
        d.rectangle([(6*k,8*k),((x1-x0+7)*k-1,(y1-y0+9)*k-1)],outline=(0,255,0))
        c.paste(big,(f*260,20+j*260))
    d0.text((f*260+4,4),f'f{f} x{box[0]-f*256} y{box[1]}',fill=(255,255,0))
c.save(out)
