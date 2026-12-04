# Secao 4 - feminino/armor/tranca: 2 cabelos x 3 olhos. Gera flat JSON por variacao (busto e poses).
import sys, json, colorsys
sys.path.insert(0,'tools/pixelorama_work')
from PIL import Image
from hairsel import select, select_sprite, poly_mask
from iris import iris_edits, iris_block_sprite, EYES
SRC='core/ui/art/protagonist/armor/hair_tranca'; W='tools/pixelorama_work/s4_fem_armor'
HAIR={'preto':['#0d0c10','#1c1a1f','#2b2a33','#3d3f4d','#5a6070'],'marrom':['#1e120b','#3a2414','#5c3821','#7a4e2e','#9c6b43']}
TH=[0.06,0.14,0.24,0.36]
def tone(c):
    l=colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)[1]
    return sum(l>=t for t in TH)
# --- busto
B=Image.open(SRC+'_bust.png').convert('RGBA')
BPOLY=[[(20,30),(60,8),(100,8),(125,18),(140,45),(142,80),(150,85),(165,100),(178,115),(186,127),(192,138),(192,166),(186,174),(178,170),(171,160),(169,140),(166,135),(158,128),(147,118),(137,108),(128,100),(115,100),(108,96),(95,102),(85,98),(60,98),(40,98),(18,92),(12,60)]]
bsel=set(select(B,BPOLY,lmax=0.58))
pm=poly_mask(B.size,BPOLY).load()
SHEEN={(0x67,0x60,0x69),(0x95,0x82,0x80),(0xaf,0xa1,0x9d)}   # brilhos do cabelo no alto da cabeca
bsel|={(x,y) for y in range(44) for x in range(192) if pm[x,y] and B.getpixel((x,y))[:3] in SHEEN}
BR=[(60,67,67,68),(40,67,43,67),(42,68,44,68)]; BP={(63,67),(64,67),(42,67)}   # iris so na abertura do olho (sem palpebra/sobrancelha)
# --- poses
P=Image.open(SRC+'_poses.png').convert('RGBA')
POLY={0:[(124,42),(140,40),(158,48),(162,60),(163,72),(159,84),(140,84),(132,87),(112,90),(100,92),(104,82),(112,68),(118,52)],
1:[(108,52),(122,52),(134,60),(140,70),(144,80),(145,90),(140,98),(128,93),(112,93),(98,94),(86,94),(92,84),(100,72),(104,60)],
2:[(110,58),(124,58),(136,66),(144,74),(148,84),(148,96),(141,103),(130,100),(112,99),(98,97),(90,95),(96,86),(104,74),(106,64)],
3:[(165,4),(186,2),(200,12),(206,24),(204,40),(196,48),(178,50),(170,46),(160,40),(140,38),(120,38),(100,40),(90,36),(100,27),(120,25),(145,25),(158,18)],
4:[(145,31),(160,31),(172,39),(181,50),(181,62),(175,72),(160,72),(150,72),(138,72),(128,72),(132,62),(140,47)],
5:[(142,107),(158,103),(170,111),(177,122),(177,140),(173,150),(165,152),(150,152),(142,150),(140,135),(138,120)],
6:[(145,145),(158,145),(170,151),(179,162),(181,175),(177,186),(165,188),(152,188),(145,182),(142,168),(140,156)]}
ER={0:(142,68,151,71),1:(118,78,127,81),2:(124,84,133,87),3:(182,32,191,35),4:(158,56,169,59),5:(154,132,163,135),6:(156,170,165,173)}
def grid(fr):
    for ox in (0,1):
        for oy in (0,1):
            if sum(1 for y in range(oy,255,2) for x in range(ox,255,2) if len({fr.getpixel((x+a,y+b)) for a in (0,1) for b in (0,1)})>1)<50: return ox,oy
frames=[]
for f in range(7):
    fr=P.crop((f*256,0,f*256+256,256)); g=grid(fr)
    frames.append((f,fr,g,select_sprite(fr,[POLY[f]],g)))
import os; os.makedirs(W,exist_ok=True); stats={}
for hair,ramp in HAIR.items():
    bh=[(x,y,ramp[tone(B.getpixel((x,y)))]) for x,y in sorted(bsel)]
    ph=[]
    for f,fr,g,sel in frames: ph+=[(x+f*256,y,ramp[tone(fr.getpixel((x,y)))]) for x,y in sel]
    for eye in EYES:
        be=bh+iris_edits(B,BR,BP,eye)
        pe=list(ph)
        for f,fr,g,sel in frames: pe+=[(x+f*256,y,c) for x,y,c in iris_block_sprite(fr,ER[f],eye,g)]
        for name,ed in (('bust',be),('poses',pe)):
            flat=[v for e in ed for v in e]; json.dump(flat,open(f'{W}/{hair}_{eye}_{name}.json','w'))
        stats[f'{hair}_{eye}']=(len(be),len(pe))
print('cabelo busto',len(bsel),'cabelo poses',[len(s) for _,_,_,s in frames]); print(stats)
