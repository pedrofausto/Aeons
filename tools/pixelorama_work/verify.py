import sys, json
from PIL import Image
orig, out, flat = sys.argv[1], sys.argv[2], json.load(open(sys.argv[3]))
a=Image.open(orig).convert('RGBA'); b=Image.open(out).convert('RGBA')
assert a.size==b.size, (a.size,b.size)
exp={(flat[i],flat[i+1]):tuple(int(flat[i+2][k:k+2],16) for k in (1,3,5))+(255,) for i in range(0,len(flat),3)}
ap,bp=a.load(),b.load(); bad=[]; diff=0; semi=0
for y in range(a.height):
    for x in range(a.width):
        if 0<bp[x,y][3]<255: semi+=1
        want=exp.get((x,y),ap[x,y])
        if ap[x,y][3]==0 and bp[x,y][3]==0: continue
        if bp[x,y]!=want: bad.append((x,y,ap[x,y],bp[x,y],want))
        if bp[x,y]!=ap[x,y]: diff+=1
print(out.split('/')[-3:], 'size',b.size,'changed',diff,'planned',len(exp),'unexpected',len(bad),'semi-alpha',semi, bad[:3])
