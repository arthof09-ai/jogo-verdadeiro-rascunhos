import sys,numpy as np
from PIL import Image
from lab import *
base=sys.argv[1]; thr=float(sys.argv[2])
a,m=carregar(base); b=np.asarray(Image.open(base+'_DESLIGADAS.jpg').convert('RGB')).astype(float)
LA,_,_=lab_lin(lin(a)); LB,_,_=lab_lin(lin(b))
print('p5 rumo0', np.percentile(LA[m],5), 'n',m.sum())
d=m&(LA<thr)
print('escuros',d.sum(),'LA med',np.median(LA[d]),'LB med',np.median(LB[d]))
ys,xs=np.nonzero(d)
H,W=m.shape
# grid 4x4 histogram
hist=np.zeros((4,4),int)
np.add.at(hist,(ys*4//H,xs*4//W),1); print(hist)
print('rgb med escuros',np.median(a[d],axis=0))
