import sys,numpy as np
from PIL import Image
from lab import *
P=sys.argv[5] if len(sys.argv)>5 else 'D:/RPG_Local/b3-correcao-sombra-2/clone/provas/b3-sombra-diferencial/b3-diferencial_'
h,r,thr,out=sys.argv[1],sys.argv[2],float(sys.argv[3]),sys.argv[4]
a,red=carregar(P+h+'_'+r+'_rumo0')
L,_,_=lab_lin(lin(a))
o=(a*0.5).astype(np.uint8)
o[red]=[0,90,200]
o[red&(L<thr)]=[255,255,0]
Image.fromarray(o).save(out)
ys,xs=np.nonzero(red&(L<thr)); print(len(ys), 'y range',np.percentile(ys,[5,50,95]),'x',np.percentile(xs,[5,50,95]))
