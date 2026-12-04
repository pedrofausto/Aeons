# Marcial masculino com Rabo de Cavalo: herda o Marcial e soma poligonos em volta do rabo desenhado a mao.
import runpy, os
globals().update({k:v for k,v in runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)),'cfg_masc_martial.py')).items() if k.isupper()})
SRC='core/ui/art/protagonist_v2/masculino/martial_rabo_de_cavalo/base'; WORK='tools/pixelorama_work/s4_masc_martial_rabo'
BPOLY=BPOLY+[[(88,0),(160,0),(158,40),(158,80),(160,120),(140,120),(132,90),(126,40),(100,30),(86,26)]]
# poses: selecao do Marcial original + tudo que o piloto pintou com cor de cabelo (contorno e amarrador ficam)
DIFF_REF='core/ui/art/protagonist_v2/masculino/martial/base'; DIFF_KEEP=[(0,0,2),(155,90,82),(13,17,23)]
