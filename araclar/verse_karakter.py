# Karakter ve sus sayfalarini (beyaz zeminli 4x4 resimler) seffaf webp parcalara ayirir: python3 araclar/verse_karakter.py susler.jpg karakterler.jpg
import sys,numpy as np
from PIL import Image
from scipy import ndimage as N
def oku(p):return np.asarray(Image.open(p).convert('RGB')).astype(float)
def kes(I,box,taban=False,tohum=(),cam=()):
    x0,y0,x1,y1=box;c=I[y0:y1,x0:x1].copy();h,w=c.shape[:2];mn=c.min(2);bg=mn>240
    if taban:
        r=np.where((mn<215).sum(1)>6)[0].max();c=c[:r];mn=mn[:r];bg=bg[:r];h=r
        k=np.where(mn[h-4:h].min(0)<200)[0];bg[h-3:,k.min():k.max()+1]=False
    L,n=N.label(bg);S=set()
    for e in (L[0],L[:,0],L[:,-1])+(() if taban else (L[-1],)):S|=set(np.unique(e))
    if taban:S|=set(np.unique(L[-1]))
    for a,b in tohum:S.add(L[b-y0,a-x0])
    S.discard(0);Z=np.isin(L,list(S));d=N.distance_transform_edt(~Z)
    koyu=N.minimum_filter(mn,5);a=np.ones((h,w));e=(d<=2.6)&~Z
    if taban:e[h-4:]&=d[h-4:]<0
    a[Z]=0;a[e]=np.clip((250-mn[e])/np.maximum(250-koyu[e],25),0,1)
    out=c.copy();q=a[e][:,None];out[e]=np.clip((c[e]-255*(1-q))/np.maximum(q,.12),0,255)
    for a_,b_ in cam:
        g=N.binary_dilation(L==L[b_-y0,a_-x0],iterations=1) if L[b_-y0,a_-x0] else np.zeros_like(Z);a[g]=.35
    lb,n=N.label(a>.15);z=N.sum(a>.15,lb,range(1,n+1))
    for i,v in enumerate(z):
        if v<14:a[lb==i+1]=0
    ys,xs=np.where(a>.05);t,b,l,r=ys.min(),ys.max()+1,xs.min(),xs.max()+1
    return Image.fromarray(np.dstack([out,a*255]).round().astype('uint8'),'RGBA').crop((l,t,r,b)),(x0+l,y0+t)
def hacim(im,R,g):
    # yumusak 3B hacim: maskeden sisirilmis yukseklik, sol ustten isik
    w,h=im.size;im=im.resize((round(w*1.5),round(h*1.5)),Image.LANCZOS);p=np.array(im).astype(float);a=p[...,3]/255
    m=np.pad(a>.5,1);d=N.distance_transform_edt(m)[1:-1,1:-1];z=np.minimum(d/R,1);z=R*np.sqrt(np.maximum(0,1-(1-z)**2));z=N.gaussian_filter(z,R*.16)
    gy,gx=np.gradient(z);n=np.sqrt(gx*gx+gy*gy+1);l=(-gx*-.45-gy*-.62+.64)/n
    k=np.clip((l-.64)*g,-.34,.26);sp=np.clip(l-.93,0,1)*2.2*g
    c=p[...,:3];c=np.where(k[...,None]>0,c+(255-c)*(k*.75+sp)[...,None],c*(1+k[...,None]));p[...,:3]=np.clip(c,0,255)
    return Image.fromarray(p.round().astype('uint8'),'RGBA')
A=oku(sys.argv[1]);C=oku(sys.argv[2]);bilgi=[]
Y=[(30,270),(290,510),(515,750),(765,1000)];X=[(20,262),(265,517),(517,752),(752,1010)]
for r in range(4):
    for k in range(4):
        im,o=kes(C,(X[k][0],Y[r][0],X[k][1],Y[r][1]),True);hacim(im,34,.62).save('verse/k/k%d.webp'%(r*4+k),quality=86,method=6);bilgi.append(('k',r*4+k,o,im.size))
Y=[(40,270),(285,515),(540,735),(765,1000)]
for r in range(4):
    for k in range(4):
        i=r*4+k;im,o=kes(A,(X[k][0],Y[r][0],X[k][1],Y[r][1]),False,{9:[(388,632)],10:[(594,643),(675,643)]}.get(i,()))
        if i==14:
            p=np.array(im);yy,xx=np.mgrid[0:p.shape[0],0:p.shape[1]];yy=yy+o[1];xx=xx+o[0]
            for cx in (587,683):
                g=((xx-cx)**2+(yy-873)**2<33**2)&(p[...,:3].min(2)>150);p[g,3]=95
            im=Image.fromarray(p)
        if i==6:
            # goz bandi gozlukle cakisiyor: yalniz sapka kalir, alt kenar basa oturan yay
            p=np.array(im);yy,xx=np.mgrid[0:p.shape[0],0:p.shape[1]]*1.5
            p[(xx>58)&(xx<249)&(yy>138+24*((xx-153)/95)**2),3]=0;p=p[:109];im=Image.fromarray(p)
        if i==4:
            p=np.array(im)[:398-o[1]].astype(float);n=p.shape[0];p[n-16:,:,3]*=np.linspace(1,0,16)[:,None];im=Image.fromarray(p.astype('uint8'))
        if i==15:
            p=np.array(im);yy,xx=np.mgrid[0:p.shape[0],0:p.shape[1]];yy=yy+o[1];xx=xx+o[0]
            p[(((xx-876)/71)**2+((yy-810)/30)**2<1)|(yy<812),3]=0;im=Image.fromarray(p)
        hacim(im,16,.5).save('verse/k/s%d.webp'%i,quality=86,method=6);bilgi.append(('s',i,o,im.size))
for t in 'ks':print([[int(z) for z in (*o,*s)] for q,i,o,s in bilgi if q==t])
