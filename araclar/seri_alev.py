# 3B seri alevi: silueti sisirip (Poisson yukseklik) isiklandirir -> seri-alev.webp
import sys,re,numpy as np
from PIL import Image,ImageDraw,ImageFilter
from scipy.sparse import diags,csr_matrix
from scipy.sparse.linalg import spsolve
from scipy.ndimage import gaussian_filter
N=560
def bez(P,n=60):
    o=[];c=P[0]
    for a,b,d in P[1:]:
        for t in np.linspace(0,1,n,endpoint=False):o.append(tuple((1-t)**3*np.array(c)+3*(1-t)**2*t*np.array(a)+3*(1-t)*t*t*np.array(b)+t**3*np.array(d)))
        c=d
    return o
def maske(P,k=5.6):
    im=Image.new('L',(N*2,N*2));ImageDraw.Draw(im).polygon([(x*k*2,y*k*2) for x,y in bez(P)],fill=255)
    return np.asarray(im.filter(ImageFilter.GaussianBlur(5)).resize((N,N),Image.LANCZOS))/255.
def sis(m,guc):
    d=m>.5;ix=-np.ones(d.shape,int);n=d.sum();ix[d]=np.arange(n);yy,xx=np.nonzero(d);R=[np.arange(n)];C=[np.arange(n)];V=[np.full(n,4.)]
    for dy,dx in((0,1),(0,-1),(1,0),(-1,0)):
        j=ix[yy+dy,xx+dx];o=j>=0;R.append(np.arange(n)[o]);C.append(j[o]);V.append(np.full(o.sum(),-1.))
    h=spsolve(csr_matrix((np.concatenate(V),(np.concatenate(R),np.concatenate(C))),shape=(n,n)).tocsc(),np.ones(n));H=np.zeros(d.shape);H[d]=np.sqrt(np.maximum(h,0)*4);return H*guc
def renk(t,D):
    D=[(p,np.array([int(c[i:i+2],16) for i in(1,3,5)])/255.) for p,c in D];o=np.zeros(t.shape+(3,))
    for i in range(3):o[...,i]=np.interp(t,[p for p,_ in D],[c[i] for _,c in D])
    return o
def norm(v):return v/np.linalg.norm(v,axis=-1,keepdims=True)
def isik(H,taban,parlak):
    H=np.asarray(H);h=gaussian_filter(H,2.2)
    gy,gx=np.gradient(h);n=norm(np.dstack([-gx,-gy,np.full(h.shape,.8)]));L=norm(np.array([-.5,-.65,.62]));dif=np.clip((n*L).sum(-1),0,1)
    hv=norm(L+np.array([0,0,1.]));sp=np.clip((n*hv).sum(-1),0,1);fr=(1-n[...,2])
    L2=norm(np.array([.8,.35,.35]));kr=np.clip((n*L2).sum(-1),0,1)**2.2
    c=taban*(.5+.68*dif)[...,None];c+=np.array([1,.62,.2])*(kr*fr*.85)[...,None];c+=(sp**38*.85*parlak+sp**9*.13*parlak)[...,None]
    return np.clip(c,0,1)
y=np.linspace(0,1,N)[:,None]*np.ones((1,N))
dis=[(54,5),((50,24),(26,33),(17,54)),((8,76),(24,95),(50,95)),((78,95),(92,74),(82,52)),((78,43),(73,38),(71,31)),((69,41),(65,45),(60,47)),((65,31),(63,16),(54,5))]
ic=[(51,43),((49,54),(33,58),(32,73)),((32,84),(40,90),(51,90)),((63,90),(70,82),(68,71)),((67,66),(65,63),(63,60)),((62,64),(60,66),(57,67)),((58,58),(56,50),(51,43))]
co=[(50,65),((48,71),(41,74),(41,80)),((41,85),(45,88),(50,88)),((56,88),(60,84),(59,78)),((58,73),(53,71),(50,65))]
M=[maske(p) for p in(dis,ic,co)]
c=isik(sis(M[0],1.0),renk(y,[(0,'#ffc21f'),(.3,'#ff9a0a'),(.6,'#ff6a00'),(.95,'#e93400')]),1.0)
g=np.asarray(Image.fromarray((M[1]*255).astype('u1')).filter(ImageFilter.GaussianBlur(16)))/255.
c=c*(1-.55*g[...,None])+np.array([1,.72,.1])*.55*g[...,None]
for m,D,p in((M[1],[(.4,'#fff07a'),(.7,'#ffd21c'),(.95,'#ffa800')],.9),(M[2],[(.6,'#fffdf0'),(.75,'#fff6b8'),(.9,'#ffe27a')],.5)):
    k=isik(sis(m,.9),renk(y,D),p);c=c*(1-m[...,None])+k*m[...,None]
im=Image.fromarray((np.dstack([np.clip(c,0,1),M[0]])*255).astype('u1'),'RGBA').crop((50,10,520,550));im=im.resize((300,345),Image.LANCZOS)
im.save(sys.argv[1],quality=88,method=6)
