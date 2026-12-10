import sys,numpy as np
from PIL import Image
from lab import *
for base in sys.argv[1:]:
    a,m=carregar(base); b=np.asarray(Image.open(base+'_DESLIGADAS.jpg').convert('RGB')).astype(float)
    LB,_,_=lab_lin(lin(b)); LA,_,_=lab_lin(lin(a))
    lb=LB[m]
    print(base.split('/')[-1], 'LB pcts 1/5/10/25/50:',np.round(np.percentile(lb,[1,5,10,25,50]),1),
      '| %% LB<13: %.1f  LB<18: %.1f'%((lb<13).mean()*100,(lb<18).mean()*100))
