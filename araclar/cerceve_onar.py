# Cerceve resimlerini onarir: ustteki komsu resim kalintisi, zerreler, sert kesik kenarlar. Kullanim: cerceve_onar.py <asil klasor> <hedef>
import sys,glob,os
import numpy as np
from PIL import Image
from scipy import ndimage as N
for f in sorted(glob.glob(sys.argv[1]+'/*.webp')):
    v=np.array(Image.open(f).convert('RGBA')).astype(float);a=v[...,3];h,w=a.shape
    et,n=N.label(a>70,np.ones((3,3)));sil=np.zeros_like(a,bool)
    for i,s in enumerate(N.find_objects(et),1):
        m=et[s]==i;ust,alt=s[0].start,s[0].stop
        if (ust<=1 and alt<=h*.07) or m.sum()<16:sil[s]|=m
    kal=(a>70)&~sil
    yakin=N.gaussian_filter(kal.astype(float),3.2)
    a=np.where(sil,0,a)*np.clip(yakin*7,0,1)
    a=np.where(N.binary_dilation(sil,iterations=5)&~N.binary_dilation(kal,iterations=2),0,a)
    y=np.arange(h)[:,None];x=np.arange(w)[None,:]
    a*=np.clip((y+.5)/4,0,1)*np.clip((h-y-.5)/9,0,1)*np.clip((x+.5)/6,0,1)*np.clip((w-x-.5)/6,0,1)
    v[...,3]=a;Image.fromarray(v.round().astype('uint8')).save(os.path.join(sys.argv[2],os.path.basename(f)),quality=90,alpha_quality=95,method=6)
