# hece sinirlarini bulur: cv(x) = son hecenin [sessiz basi, unlu basi, unlu sonu];  vc(x) = ilk hecenin [unlu basi, sessiz basi, sessiz sonu]
import json,numpy as np
from bol import load,N,SR
HP=60
def mel(x,n=36):
    w=np.hanning(288);X=np.pad(x,(144,144));m=len(x)//HP;S=np.abs(np.fft.rfft(np.stack([X[i*HP:i*HP+288]*w for i in range(m)]),1024))**2
    f=np.fft.rfftfreq(1024,1/SR);M=lambda q:2595*np.log10(1+q/700);c=np.linspace(M(80),M(7000),n+2);c=700*(10**(c/2595)-1)
    B=np.stack([np.clip(np.minimum((f-c[i])/(c[i+1]-c[i]),(c[i+2]-f)/(c[i+2]-c[i+1])),0,None) for i in range(n)]);L=10*np.log10(S@B.T+1e-8)
    e=10*np.log10(S.sum(1)+1e-8);return L,e
def cv(x):
    L,e=mel(x);T=HP/SR;mx=np.percentile(e,97);E=np.where(e>mx-24)[0][-1];a=lambda s:int(round(s/T))
    V=L[max(0,E-a(.19)):max(1,E-a(.11))].mean(0);d=np.sqrt(((L-V)**2).mean(1));i0=max(0,E-a(.17));lo=max(0,i0-a(.24));mxd=d[lo:i0+1].max();i=i0
    while i>lo and d[i]<.5*mxd:i-=1
    vb=i;C=L[max(0,vb-a(.05)):max(1,vb-a(.012))].mean(0);dc=np.sqrt(((L-C)**2).mean(1));j=vb-a(.03);lo=max(0,j-a(.3));m2=dc[lo:j+1].max()
    while j>lo and dc[j]<.5*m2:j-=1
    return j*T,vb*T,E*T
def vc(x,ilk=(.03,.07),uz=(.16,.24)):
    L,e=mel(x);T=HP/SR;mx=np.percentile(e,97);B=np.where(e>mx-20)[0][0];a=lambda s:int(round(s/T))
    V=L[B+a(ilk[0]):B+a(ilk[1])].mean(0);C=L[B+a(uz[0]):B+a(uz[1])].mean(0);dv=((L-V)**2).mean(1);dc=((L-C)**2).mean(1)
    best=min(range(B+a(.05),min(len(L),B+a(uz[1]))),key=lambda k:dv[B+a(.02):k].sum()+dc[k:B+a(uz[1])].sum())
    E=np.where(e>mx-30)[0][-1];return B*T,best*T,E*T
SIRA='hmz h ayn H G X q k j S y D l n r T d t sad s z Z zel th f w b m'.split()
def dosya4(h,v):
    i=SIRA.index(h)*3+v+1
    if i<=30:return '04/Page7-%d'%i
    i-=30
    if i<=39:return '04/Page8-%d'%i
    return '04/Page9-%d'%(i-40)
