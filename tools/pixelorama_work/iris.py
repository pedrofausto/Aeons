# Secao 4: iris escolhida a mao (retangulo por olho), mapeada por luminosidade para a rampa sombra/base/brilho.
# Brilho branco do olho e pele ficam; pupila (lista de pixels) fica preta.
import colorsys
EYES={'verde':['#1b5a2b','#339e4d','#6ccb7f'],'azul':['#1d3f80','#3875e0','#7fa8f0'],'castanho':['#3e2410','#73451f','#a06a3a']}
def iris_edits(im, rects, pupils, eye):
    sh,base,hi=EYES[eye]; out=[]
    for (x0,y0,x1,y1) in rects:
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):
                if (x,y) in pupils: continue
                c=im.getpixel((x,y))
                if c[3]!=255: continue
                h,l,s=colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)
                if l>0.85: continue                                  # brilho branco
                if (h<50/360 or h>340/360) and l>0.55 and s>0.35: continue  # pele
                out.append((x,y, sh if l<0.04 else base if l<0.35 else hi))
    return out

def iris_edits_sprite(im, rect, eye):
    # sprite: dentro do retangulo do olho, tons medios-escuros (0.08<=l<=0.5) viram iris; preto (pupila/cilio) e pele ficam
    sh,base,hi=EYES[eye]; out=[]; x0,y0,x1,y1=rect
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            c=im.getpixel((x,y))
            if c[3]!=255: continue
            h,l,s=colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)
            if 0.08<=l<=0.5: out.append((x,y, sh if l<0.2 else base))
    return out

def iris_block_sprite(im, rect, eye, grid=(0,0)):
    # um unico bloco 2x2 (o mais a frente do rosto, que olha para a direita) recebe a cor-base da iris
    cand=iris_edits_sprite(im, rect, eye)
    blocks={}
    for x,y,_ in cand:
        bx,by=x-((x-grid[0])%2), y-((y-grid[1])%2); blocks.setdefault((bx,by),[]).append((x,y))
    full=[b for b,v in blocks.items() if len(v)==4] or list(blocks)
    if not full: return []
    bx,by=max(full,key=lambda b:(b[0],-b[1]))
    base=EYES[eye][1]
    return [(x,y,base) for x,y in blocks[(bx,by)]]
