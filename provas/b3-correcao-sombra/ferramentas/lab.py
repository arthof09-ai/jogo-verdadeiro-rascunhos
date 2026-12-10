import numpy as np
from PIL import Image
def lin(c8):
    c=c8/255.0
    return np.where(c<=0.04045,c/12.92,((c+0.055)/1.055)**2.4)
def srgb(l):
    l=np.clip(l,0,1)
    return np.where(l<=0.0031308,l*12.92,1.055*l**(1/2.4)-0.055)
M=np.array([[0.4124,0.3576,0.1805],[0.2126,0.7152,0.0722],[0.0193,0.1192,0.9505]])
W=np.array([0.95047,1.0,1.08883])
def f(t): return np.where(t>216/24389,np.cbrt(t),(24389/27*t+16)/116)
def lab_lin(l):
    xyz=l@M.T/W
    fx,fy,fz=f(xyz[...,0]),f(xyz[...,1]),f(xyz[...,2])
    return 116*fy-16,500*(fx-fy),200*(fy-fz)
def metr(l):
    # mirror tool: quantise via sRGB8 first
    s8=np.round(srgb(l)*255)
    L,a,b=lab_lin(lin(s8))
    p5=np.percentile(L,5); cr=np.median(np.hypot(a,b))
    h=np.degrees(np.arctan2(b,a)); r=np.radians(h)
    hm=(np.degrees(np.arctan2(np.median(np.sin(r)),np.median(np.cos(r))))+360)%360
    hm2=(np.degrees(np.arctan2(np.sin(r).mean(),np.cos(r).mean()))+360)%360
    return p5,cr,hm2,(L<5).mean()*100
def carregar(base):
    a=np.asarray(Image.open(base+'_LIGADAS.jpg').convert('RGB')).astype(float)
    m=np.asarray(Image.open(base+'_MASCARA.png').convert('RGB')).astype(int)
    red=(m[...,0]==255)&(m[...,1]==38)&(m[...,2]==25)
    return a,red
