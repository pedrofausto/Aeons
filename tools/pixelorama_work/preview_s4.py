# Previa: aplica <variacao> (JSON) em PIL e monta busto + cabecas dos 7 quadros, original x resultado.
import sys, json
from PIL import Image
src, work, var, out = sys.argv[1:5]
def apply(im, fl):
    im=im.copy()
    for i in range(0,len(fl),3): im.putpixel((fl[i],fl[i+1]),tuple(int(fl[i+2][k:k+2],16) for k in (1,3,5))+(255,))
    return im
B=Image.open(src+'_bust.png').convert('RGBA'); P=Image.open(src+'_poses.png').convert('RGBA')
B2=apply(B,json.load(open(f'{work}/{var}_bust.json'))); P2=apply(P,json.load(open(f'{work}/{var}_poses.json')))
c=Image.new('RGBA',(384*2+7*200,400),(48,48,58,255))
c.alpha_composite(B.resize((384,384),Image.NEAREST),(0,0)); c.alpha_composite(B2.resize((384,384),Image.NEAREST),(384,0))
for f in range(7):
    fr=P.crop((f*256,0,f*256+256,256)); top=fr.getbbox()[1]
    xs=[x for x in range(256) for y in range(top,top+6) if fr.getpixel((x,y))[3]]; cx=sum(xs)//len(xs)
    box=(f*256+cx-30,max(0,top-4),f*256+cx+20,max(0,top-4)+50)
    for j,im in enumerate((P,P2)):
        cr=im.crop(box); bg=Image.new('RGBA',cr.size,(60,60,70,255)); bg.alpha_composite(cr)
        c.paste(bg.resize((200,200),Image.NEAREST),(768+f*200,j*200))
c.save(out)
