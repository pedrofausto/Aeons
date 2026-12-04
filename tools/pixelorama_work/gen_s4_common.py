import colorsys
from iris import EYES
HAIR={'preto':['#0d0c10','#1c1a1f','#2b2a33','#3d3f4d','#5a6070'],'marrom':['#1e120b','#3a2414','#5c3821','#7a4e2e','#9c6b43']}
TH=[0.06,0.14,0.24,0.36]
def tone(c): return sum(colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)[1]>=t for t in TH)
