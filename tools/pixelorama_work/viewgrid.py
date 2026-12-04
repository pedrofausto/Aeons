# Ferramenta de inspecao: recorte ampliado com grade numerada (coordenadas do quadro).
import sys
from PIL import Image, ImageDraw
def grid(im, box, k, step, out):
    c=im.crop(box); big=c.resize((c.width*k,c.height*k),Image.NEAREST)
    bg=Image.new('RGBA',big.size,(60,60,70,255)); bg.alpha_composite(big); d=ImageDraw.Draw(bg)
    for x in range(box[0],box[2]+1):
        if x%step==0: d.line([((x-box[0])*k,0),((x-box[0])*k,bg.height)],fill=(255,0,0)); d.text(((x-box[0])*k+1,1),str(x),fill=(255,255,0))
    for y in range(box[1],box[3]+1):
        if y%step==0: d.line([(0,(y-box[1])*k),(bg.width,(y-box[1])*k)],fill=(255,0,0)); d.text((1,(y-box[1])*k+1),str(y),fill=(255,255,0))
    bg.save(out)
def frame_heads(poses, out_prefix, k=5, w=90, h=70):
    p=Image.open(poses).convert('RGBA'); boxes={}
    for f in range(7):
        fr=p.crop((f*256,0,f*256+256,256)); top=fr.getbbox()[1]
        xs=[x for x in range(256) for y in range(top,top+6) if fr.getpixel((x,y))[3]]; cx=sum(xs)//len(xs)
        box=(max(0,cx-w//2),max(0,top-4),min(256,cx+w//2),min(256,top-4+h)); boxes[f]=box
        grid(fr,box,k,10,f'{out_prefix}{f}.png')
    return boxes
if __name__=='__main__':
    print(frame_heads(sys.argv[1], sys.argv[2]))
