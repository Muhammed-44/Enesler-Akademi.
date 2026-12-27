# seddeli heceleri kurar: hocanin kendi kayitlarindan [unlu + sessizin basi] ... [sessizin sonu + unlu]
import json,sys,os,numpy as np,parselmouth
from parselmouth.praat import call
from functools import lru_cache
from bol import load,N,SR
_s=json.load(open('sinirlar.json'));MA=_s['A'];MB=_s['B']
import kay
@lru_cache(None)
def dosya(f):return load(N+'chapter'+f+'.m4a').astype(float)
class P:
    """f dosya, a-b sinir; vb/ve: bu parcada unlunun bittigi/basladigi an; g: sessizi uzatma katsayisi"""
    def __init__(s,f,a,b,v1=None,v2=None,g=1.0,xf=.03,ses=1,kes=0,vv=0,ref=None):s.ref=ref;s.f,s.a,s.b,s.v1,s.v2,s.g,s.xf,s.ses,s.kes,s.vv=f,a,min(b,len(dosya(f))/SR-.002),v1,v2,g,xf,ses,kes,vv
def A(ad,ca,**k):on,vc,e=MA[ad];f=kay.A[ad][0];return P(f,on-.008,vc+ca,v1=vc,**k)
def B(ad,cb=.11,**k):
    f,c,u,e=MB[ad];return P(f,max(c+.012,u-cb),e+.05,v2=u,**k)
def SUS(t):return ('sus',t)
TON={0:(160,161,190,188),1:(181,172,199,191),2:(172,168,197,191)}
def hedef(v,v1,v2,T,gunne):
    a,b,c,d=TON[v]
    if gunne:X=[0,v1,v1+.05,v2-.02,v2+.05,T-.08,T];Y=[a+8,b+10,(b+c)/2+4,(b+c)/2+6,c,d,d*.97]
    else:
        m=min(.07,(v2-v1)*.35);X=[0,v1,v1+m,v2-m,v2+.012,v2+.05,T-.08,T];Y=[a,b,154,152,c*.955,c,d,d*.97]
    X=np.maximum.accumulate(np.array(X)+np.arange(len(X))*1e-4);from scipy.interpolate import PchipInterpolator as I;q=I(X,Y);return lambda t:float(q(min(max(t,0),T)))
def ton(x,f,t0,g=None):
    """x parcasini hedef perdeye getirir; t0: parcanin son zaman cizgisindeki basi (x icindeki 0 ani); g: [(t,katsayi)]"""
    s=parselmouth.Sound(x,SR);m=call(s,'To Manipulation',.005,75,330);d=len(x)/SR;p=call('Create PitchTier','p',0,d)
    for t in np.arange(0,d,.008):call(p,'Add point',float(t),f(t0+t))
    call([p,m],'Replace pitch tier')
    if g:
        q=call('Create DurationTier','q',0,d)
        for t,k in g:call(q,'Add point',float(t),float(k))
        call([q,m],'Replace duration tier')
    y=call(m,'Get resynthesis (overlap-add)').values[0]
    if not g and (not np.isfinite(y).all() or abs(y).max()>2.5*abs(x).max()):print('  ham birakildi, tepe',abs(y).max(),abs(x).max());return x
    return y
def duz(x):return 20*np.log10(np.sqrt((x**2).mean())+1e-7)
def birlestir(a,b,n,ses):
    """son n ornegi carpraz gecirir; sesliyse titresimleri ust uste getirir"""
    if ses:
        P_=int(SR/150);T=b[:n];best=(-9,0)
        for l in range(0,P_+4):
            u=a[len(a)-n-l:len(a)-l];c=(u*T).sum()/np.sqrt((u*u).sum()*(T*T).sum()+1e-12)
            if c>best[0]:best=(c,l)
        l=best[1];a=a[:len(a)-l];w=.5-.5*np.cos(np.pi*(np.arange(n)+.5)/n);w1,w2=1-w,w;kor=best[0]
        if kor<.5:w1,w2=np.sqrt(w1),np.sqrt(w2)
    else:w=(np.arange(n)+.5)/n;w1,w2=np.cos(w*np.pi/2),np.sin(w*np.pi/2);kor=0;l=0
    return np.concatenate([a[:-n],a[-n:]*w1+b[:n]*w2,b[n:]]),kor,l
def hece(v,S,gunne=0,ayr=0):
    L=[];t=0;v1=v2=None;Y=[]
    for i,s in enumerate(S):                      # zaman cizgisi
        if isinstance(s,tuple):Y.append((t,s[1]));t+=s[1];continue
        d=s.b-s.a
        if s.g!=1:c0=s.v1 if s.v1 else s.a;c1=s.v2 if s.v2 else s.b;d+=(c1-c0)*(s.g-1)
        if Y and not isinstance(S[i-1],tuple):t-=s.xf
        Y.append((t,d))
        if s.v1:v1=t+(s.v1-s.a)
        if s.v2:v2=t+d-(s.b-s.v2)
        t+=d
    T=t;f=hedef(v,v1,v2,T,gunne);out=None;bilgi=[];G=[]
    for i,s in enumerate(S):
        if isinstance(s,tuple):G.append(None);continue
        x=dosya(s.f);pad=.05;a0=max(0,s.a-pad);y=x[int(a0*SR):int((s.b+pad)*SR)];o=s.a-a0
        if s.g!=1:
            c0=(s.v1 if s.v1 else s.a)-a0+.012;c1=(s.v2 if s.v2 else s.b)-a0-.012;g=[(c0-.004,1),(c0,s.g),(c1,s.g),(c1+.004,1)]
        else:g=None
        z=ton(y,f,Y[i][0]-o,g);z=z[int(o*SR):int(o*SR)+int(Y[i][1]*SR)];G.append(z)
    # duzey: iki unlu ayni, sessiz birlesim yerlerinde esit
    H=-16.;gg=[None]*len(S)
    for i,s in enumerate(S):
        if G[i] is None:continue
        if s.v1:q=(s.v1-s.a);u=G[i][int(max(.012,q-.075)*SR):int((q-.012)*SR)];gg[i]=H-duz(u)
        if s.v2:q=len(G[i])/SR-(s.b-s.v2);u=G[i][int((q+.03)*SR):int((q+.15)*SR)];gg[i]=H-duz(u)
    for i,s in enumerate(S):
        if G[i] is not None and gg[i] is None:
            n=int(.03*SR);A_=[]
            if s.ref:gg[i]=H-duz(dosya(s.f)[int(s.ref[0]*SR):int(s.ref[1]*SR)]);continue
            if s.vv:gg[i]=H-duz(G[i][int(.01*SR):]);continue
            if i and G[i-1] is not None and gg[i-1] is not None:A_.append(gg[i-1]+duz(G[i-1][-n:])-duz(G[i][:n]))
            if i+1<len(S) and G[i+1] is not None and gg[i+1] is not None:A_.append(gg[i+1]+duz(G[i+1][:n])-duz(G[i][-n:]))
            gg[i]=np.mean(A_) if A_ else 0
    E=[None if z is None else np.full(len(z),gg[i]) for i,z in enumerate(G)]
    for i in range(1,len(S)):
        if G[i] is None or G[i-1] is None or S[i-1].kes:continue
        n=int(.03*SR);m=(gg[i-1]+duz(G[i-1][-n:]))-(gg[i]+duz(G[i][:n]))
        p,s=S[i-1],S[i];la=int(((p.b-p.v1) if p.v1 else (p.b-p.a)*.9)*SR);la=min(la,len(G[i-1])-1);lb=int(((s.v2-s.a) if s.v2 else (s.b-s.a)*.9)*s.g*SR);lb=min(lb,len(G[i])-1)
        if s.v1 and not s.v2:lb=int((s.v1-s.a)*.5*SR)
        r=lambda k:.5-.5*np.cos(np.pi*np.arange(k)/k)
        if la>10:E[i-1][-la:]+=-m/2*r(la)
        if lb>10:E[i][:lb]+=m/2*r(lb)[::-1]
        bilgi.append('fark %.1f'%m)
    for i,s in enumerate(S):
        if G[i] is None:
            out=np.concatenate([out,np.random.RandomState(1).randn(int(s[1]*SR))*2e-5]);continue
        z=G[i]*10**(E[i]/20)
        if i and isinstance(S[i-1],tuple):k=int(.003*SR);z[:k]*=np.linspace(0,1,k)
        if s.kes:k=int(s.kes*SR);z[-k:]*=.5+.5*np.cos(np.pi*np.arange(k)/k)
        if out is None:k=int(.004*SR);z[:k]*=np.linspace(0,1,k);out=z
        elif isinstance(S[i-1],tuple):out=np.concatenate([out,z])
        else:
            out,kor,l=birlestir(out,z,int(s.xf*SR),s.ses);bilgi.append('uyum %.2f'%kor)
    k=int(.03*SR);out[-k:]*=np.linspace(1,0,k)
    return out,(v1,v2,T),' '.join(bilgi)
