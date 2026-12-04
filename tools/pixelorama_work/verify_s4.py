# Confere as 6 variacoes de um modelo: tamanho, so pixels planejados, sem semi-alfa, 4x4 = SHEET_ROWS(poses).
# uso: verify_s4.py <src_prefix> <work_dir> <out_dir> [pecas extras: combat]
import sys, json
from PIL import Image
src,wd,out=sys.argv[1:4]; extra=sys.argv[4:]
rows=[[0,0,1,0],[3,4,3,4],[1,2,2,1],[6,5,6,0]]
vis=lambda a,b:(a[3]!=b[3]) or (a[3] and a[:3]!=b[:3])
ok=True
def check(o_path,n_path,flat_path):
    o=Image.open(o_path).convert('RGBA'); n=Image.open(n_path).convert('RGBA'); fl=json.load(open(flat_path))
    exp={(fl[i],fl[i+1]):tuple(int(fl[i+2][k:k+2],16) for k in (1,3,5)) for i in range(0,len(fl),3)}
    on,nn=o.load(),n.load(); W,H=o.size
    ch=[(x,y) for y in range(H) for x in range(W) if vis(on[x,y],nn[x,y])]
    bad=sum(1 for p in ch if p not in exp or nn[p][:3]!=exp[p]); miss=sum(1 for p,c in exp.items() if nn[p][:3]!=c)
    semi=sum(1 for v in n.getdata() if 0<v[3]<255)
    return n, (o.size==n.size and not bad and not miss and not semi), f'{n.size[0]}x{n.size[1]} trocados={len(ch)} inesperados={bad} faltando={miss} semi={semi}'
for hair in ('preto','marrom'):
    for eye in ('verde','azul','castanho'):
        b=f'{hair}_{eye}'; line=[b]
        for piece in ['bust','poses']+extra:
            n,good,msg=check(f'{src}_{piece}.png',f'{out}/{b}_{piece}.png',f'{wd}/{b}_{piece}.json'); ok&=good; line.append(f'{piece} {msg}')
            if piece=='poses': P=n
        if 'combat' not in extra or True:
            g=Image.open(f'{out}/{b}_4x4.png').convert('RGBA')
            if '4x4' in extra: pass
            else:
                gp,pp=g.load(),P.load()
                d=sum(vis(gp[c*256+x,r*256+y],pp[rows[r][c]*256+x,y]) for r in range(4) for c in range(4) for y in range(256) for x in range(256))
                semi=sum(1 for v in g.getdata() if 0<v[3]<255); ok&=(d==0 and not semi); line.append(f'4x4 difSHEET={d} semi={semi}')
        print(' | '.join(line))
print('TUDO OK' if ok else 'PROBLEMA')
