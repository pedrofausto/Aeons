# Armadura masculina com Tranca: herda a Armadura; a selecao vem do original + pixels repintados com cor de cabelo.
import runpy, os
globals().update({k:v for k,v in runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)),'cfg_masc_armor.py')).items() if k.isupper()})
SRC='core/ui/art/protagonist_v2/masculino/armor_tranca/base'; WORK='tools/pixelorama_work/s4_masc_armor_tranca'
DIFF_REF='core/ui/art/protagonist_v2/masculino/armor/base'
DIFF_KEEP=[(0,0,2),(13,17,23),(0,0,0),(0xa8,0x72,0x68)]                       # contornos, linhas e amarrador
BDIFF_KEEP=DIFF_KEEP+[(0xa0,0xa0,0xb2),(0x53,0x31,0x33),(0xd0,0xc6,0xc4)]      # reflexo frio e amarrador do busto
