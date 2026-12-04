# Manto masculino com Longo Solto: herda o Manto; a selecao vem do original + pixels repintados com cor de cabelo.
import runpy, os
globals().update({k:v for k,v in runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)),'cfg_masc_robe.py')).items() if k.isupper()})
SRC='core/ui/art/protagonist_v2/masculino/robe_longo_solto/base'; WORK='tools/pixelorama_work/s4_masc_robe_longo'
DIFF_REF='core/ui/art/protagonist_v2/masculino/robe/base'
DIFF_KEEP=[(0,0,2),(13,17,23),(0,0,0)]                              # contornos e linhas
BDIFF_KEEP=DIFF_KEEP+[(0x8b,0x79,0x74),(0xb7,0xa1,0x95)]            # reflexos rosados ficam como no original
