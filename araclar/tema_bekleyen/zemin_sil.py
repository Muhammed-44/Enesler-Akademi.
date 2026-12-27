import sys,os
import numpy as np
from PIL import Image
from scipy import ndimage as N
G=dict.fromkeys('altin ates bronz efsane elektrik elmas gece gumus karanlik stu tea zumrut'.split(),0)
B=1024
def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def disk(r):
    y,x=np.ogrid[-r:r+1,-r:r+1];return x*x+y*y<=r*r
os.makedirs('asil',exist_ok=True)
for k in sys.argv[1:]:
    v=np.asarray(Image.open('up2/%s.png'%k).convert('RGB')).astype(float);h,w=v.shape[:2];bg=np.median(v[:30].reshape(-1,3),0)
    fark=np.abs(N.gaussian_filter(v,(.8,.8,0))-bg).max(2);yak=fark<9
    # zemin: disaridan ve ortadan dolan bolge; 6 pikselden dar sizintilar kapali
    p=np.pad(yak,12,constant_values=True);ic=N.distance_transform_edt(p)>6;et,n=N.label(ic)
    al=N.sum(ic,et,range(1,n+1));fo=N.mean(np.pad(fark,12),et,range(1,n+1))
    dis=et[0,0];ort=et[p.shape[0]//2,p.shape[1]//2];sec={dis,ort}|{i+1 for i in range(n) if al[i]>1100 and fo[i]<3.2}
    z=(N.distance_transform_edt(~np.isin(et,list(sec-{0})))<=7)&p;z=z[12:-12,12:-12]
    kat=~z;e2,n2=N.label(kat);a2=N.sum(kat,e2,range(1,n2+1));kat&=~np.isin(e2,[i+1 for i,q in enumerate(a2) if q<90])
    al=np.clip(N.gaussian_filter(kat.astype(float),1.4)*1.6-.45,0,1);a3=np.maximum(al,.15)[...,None]
    c=np.where(al[...,None]>.97,v,(v-bg*(1-a3))/a3).clip(0,255)
    ys,xs=np.where(al>.5);cx,cy=(xs.min()+xs.max())/2,(ys.min()+ys.max())/2;H=max(xs.max()-xs.min(),ys.max()-ys.min())/2
    gx,gy=np.meshgrid(np.linspace(-1.03,1.03,B),np.linspace(-1.03,1.03,B));m=np.maximum(abs(gx),abs(gy));D=2*abs(gx*gy)/(gx**2+gy**2+1e-9)
    s=1-G[k]*D**2*(1-ss(.6,.84,m))
    pm=np.dstack([c*al[...,None],al*255]);o=np.dstack([N.map_coordinates(pm[...,i],[cy+gy*s*H,cx+gx*s*H],order=3,cval=0) for i in range(4)]).clip(0,255)
    A=o[...,3:]/255;o[...,:3]=np.where(A>.004,o[...,:3]/np.maximum(A,.004),0).clip(0,255)
    Image.fromarray(o.round().astype('uint8')).save('asil/%s.png'%k)
