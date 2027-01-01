# 12 yuvarlak profil cercevesi (2027-01-02): kullanicinin EKSIKSIZ kare cizimleri (1024 px) gercek daireye bukulur.
# Her acida karenin ic kenari R'ye, dis kenari D'ye tasinir; delige tasan susler disa itilir, ince kirintilar silinir, bosluklara koyu taban konur.
# Girdi: S/buyut/asil/*.png ; cikti: S/cv/u_<ad>.png -> 1476x1024 kucultulup araclar/cerceve_ana/<ad>.webp -> cerceve_kucult.py -> cerceve.py Y tablosu
# Kullanim: python3 araclar/cerceve_daire.py S ad ad ...
import sys,json,numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as N
S=sys.argv.pop(1);CW,CH,R=1900,1320,340.
T0=np.linspace(-np.pi,np.pi,1440,endpoint=False)
def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def sinir(a,cx,cy,pen=46):
    al=a[...,3]>128;t=np.linspace(-np.pi,np.pi,1440,endpoint=False);rr=np.arange(40,760,1.)
    X=cx+rr[None]*np.cos(t)[:,None];Y=cy+rr[None]*np.sin(t)[:,None];v=N.map_coordinates(al.astype(np.float32),[Y,X],order=1,cval=0)>.5
    ic=np.array([rr[np.argmax(l)] if l.any() else 330 for l in v]);dis=np.array([rr[len(l)-1-np.argmax(l[::-1])] if l.any() else 450 for l in v])
    w=int(pen*4);ic=N.grey_erosion(N.grey_dilation(ic,w,mode='wrap'),w,mode='wrap');ic=N.gaussian_filter1d(ic,26,mode='wrap');dis=N.gaussian_filter1d(dis,10,mode='wrap');return t,ic,dis
def kare(a,p,ax=1.0,ay=1.0):                         # yuvarlak koseli kare (superelips) yaricapi; a yari kenar
    c,s=np.abs(np.cos(T0))/ax,np.abs(np.sin(T0))/ay;return a/(c**p+s**p)**(1/p)
def maske(pol,yum=1.3,n=1024):
    m=Image.new('L',(n,n));d=ImageDraw.Draw(m)
    for q in pol:
        if isinstance(q,tuple):d.ellipse((q[0]-q[2],q[1]-q[2],q[0]+q[2],q[1]+q[2]),fill=255)
        else:d.polygon(q,fill=255)
    return N.gaussian_filter(np.array(m)/255.,yum)
def ayna(pol,w):return [(w-q[0],q[1],q[2]) if isinstance(q,tuple) else [(w-x,y) for x,y in q] for q in pol]
def doldur(a,pol,yon,genis=5):                       # kesilen yerin altini ahsap/metal yonunde tamamla
    m=N.binary_dilation(maske(pol,.1)>.3,iterations=genis);pm=a.copy();A=pm[...,3:]/255;pm[...,:3]*=A
    if yon=='d':pm=pm.transpose(1,0,2);m=m.T
    o=pm.copy();x=np.arange(1024)
    for i in np.where(m.any(1))[0]:
        g=~m[i]
        for c in range(4):o[i,m[i],c]=np.interp(x[m[i]],x[g],N.uniform_filter1d(pm[i,:,c],5)[g])
    o=np.where(m[...,None],N.gaussian_filter(o,(1.2,1.2,0)),o)
    if yon=='d':o=o.transpose(1,0,2)
    A=o[...,3:]/255;return np.dstack([np.where(A>.004,o[...,:3]/np.maximum(A,.004),0),o[...,3]]).clip(0,255)
def kes(a,pol):
    o=a.copy();o[...,3]*=maske(pol);o[...,:3]*=o[...,3:]/255;return o        # on carpilmis
def koy(p,tut,hedef,olc,don=0,ay=False):
    y,x=np.mgrid[0:CH,0:CW].astype(np.float32);u=(x-CW/2-hedef[0])/olc;v=(y-CH/2-hedef[1])/olc;c,s=np.cos(np.radians(don)),np.sin(np.radians(don));u,v=u*c+v*s,-u*s+v*c
    if ay:u=-u
    return np.dstack([N.map_coordinates(p[...,i],[v+tut[1],u+tut[0]],order=1,cval=0) for i in range(4)])
def ust(alt,u,g=.6):
    h=N.gaussian_filter(np.roll(u[...,3],(8,5),(0,1))/255,8)[...,None]*g;alt=alt.copy();alt[...,:3]*=1-h*1.0;return alt*(1-u[...,3:]/255)+u
def sil(a,pol):
    o=a.copy();o[...,3]*=1-maske(pol,1.2);return o
def tasi(a,cx,cy,ic,dis,D,tas=1.35):
    y,x=np.mgrid[0:CH,0:CW].astype(np.float32);u=x-CW/2;v=y-CH/2;r=np.hypot(u,v)+1e-3;k=(np.arctan2(v,u)+np.pi)/(2*np.pi)*1440
    f=lambda q:N.map_coordinates(q,[k.ravel()],order=1,mode='grid-wrap').reshape(r.shape);ri=f(ic);ro=f(dis);D=D if np.isscalar(D) else f(D);w=(r-R)/(D-R);q=ri+(ro-ri)*w;q=np.where(w>1,ro+(r-D)*ro/D*tas,q);q=np.where(r<R,ri*r/R,q);pm=a.copy();pm[...,:3]*=pm[...,3:]/255
    return np.dstack([N.map_coordinates(pm[...,c],[cy+q*v/r,cx+q*u/r],order=1,cval=0) for c in range(4)])
def isikla(h):
    gy,gx=np.gradient(h);n=1/np.sqrt(gx*gx+gy*gy+1);L=np.array([-.52,-.62,.59]);d=(-gx*L[0]-gy*L[1]+L[2])*n;V=L+[0,0,1];V/=np.linalg.norm(V);return np.clip(d,0,1.5),np.clip((-gx*V[0]-gy*V[1]+V[2])*n,0,1)**26
def halka(tur,r0,r1,renk):                          # ic kenardaki temiz halka (cizimin ALTINDA durur)
    y,x=np.mgrid[0:CH,0:CW].astype(np.float32);u=x-CW/2;v=y-CH/2;r=np.hypot(u,v)+1e-3;th=np.arctan2(v,u);m=(r0+r1)/2;h=(r1-r0)/2;t=(r-m)/h;g=np.sqrt(np.clip(1-t*t,0,1))*h*.95
    if tur=='halat':
        f=(th*46+t*1.15)%(np.pi);b=np.abs(np.sin(f));g=g*(.62+.38*b**.55)
    d,s=isikla(N.gaussian_filter(g,1.3));o=np.array(renk,np.float32)*(.30+1.25*d[...,None])+s[...,None]*(70 if tur=='halat' else 110)
    A=ss(r0-1.2,r0+1.2,r)*ss(r1+1.2,r1-1.2,r);return np.dstack([o.clip(0,255)*A[...,None],A*255])
def bitir(p,can=1.14,gam=.88,hale=.42,parla=.42):
    y,x=np.mgrid[0:CH,0:CW].astype(np.float32);u=x-CW/2;v=y-CH/2;r=np.hypot(u,v)
    A=p[...,3]/255;A=ss(.42,.80,N.gaussian_filter(A,2.6))                                                       # tirtikli siyah kenar duzlesir
    et,n=N.label(A>.3);ar=N.sum(A>.3,et,range(1,n+1));A=A*np.isin(et,[i+1 for i,g in enumerate(ar) if g>.02*max(ar)]);A*=ss(R*.975-1.5,R*.975+1.5,r)
    c=np.where(p[...,3:]>2,p[...,:3]/np.maximum(p[...,3:]/255,.01),0).clip(0,255)
    yer=np.dstack([N.gaussian_filter(c[...,i],14) for i in range(3)]);c=(c+(c-yer)*.22).clip(0,255)            # yerel belirginlik
    g=c.mean(2,keepdims=True);c=(g+(c-g)*can).clip(0,255);c=255*(c/255)**gam
    yon=np.clip((-.45*u-.7*v)/(R*1.4),-1,1)[...,None];c=c*(1+.13*yon)                                           # sol ustten gelen isik
    dt=N.distance_transform_edt(A>.5);b=9.;e=np.clip(1-dt/b,0,1);gy,gx=np.gradient(N.gaussian_filter(np.minimum(dt,b),1.5));kn=np.clip(-.55*gx-.75*gy,0,1)*e;kg=np.clip(.55*gx+.75*gy,0,1)*e
    kn=np.clip(gx*.55+gy*.75,0,1)*e;kg=np.clip(-gx*.55-gy*.75,0,1)*e
    c=c*(1-.45*kg[...,None])+kn[...,None]*(c*.35+26)                                                            # kenar: isik alan yan acik, golgede kalan koyu
    sat=c.max(2)-c.min(2);par=(np.clip(c-105,0,255)*ss(40,110,sat)[...,None])*A[...,None];c=c+np.dstack([N.gaussian_filter(par[...,i],13) for i in range(3)])*parla
    gp=np.dstack([N.gaussian_filter(par[...,i],26) for i in range(3)]);gt=gp.max(2);ga=np.clip(gt/255*1.5,0,hale)*(r>R*.975);gc=gp/np.maximum(gt,1e-3)[...,None]*255;gc=gc*.8+51*(gc.max(2)>0)[...,None]
    T=A+(1-A)*ga;o=(c.clip(0,255)*A[...,None]+gc*((1-A)*ga)[...,None])/np.maximum(T,1e-3)[...,None];return np.dstack([o.clip(0,255),T*255]).astype(np.uint8)
def oku(s):return np.array(Image.open(S+'/buyut/asil/%s.png'%s).convert('RGBA')).astype(np.float32)
def kapat(m,r):
    p=np.pad(m,r+2);d=N.distance_transform_edt(~p)<=r;e=N.distance_transform_edt(d)>r;return (e|p)[r+2:-r-2,r+2:-r-2]
def olcu(a,rk=62,itme=55):                            # delik merkezi, ic sinir (cikintilari disa iter), karenin dort kenari
    al=a[...,3]>128;et,n=N.label(~al);h=kapat(et==et[512,512],rk);yy,xx=np.where(h);cx,cy=(xx.min()+xx.max())/2,(yy.min()+yy.max())/2
    q=al[:,170:850];ust_=np.median(q.argmax(0));alt=np.median(1023-q[::-1].argmax(0));q=al[170:850];sol=np.median(q.argmax(1));sag=np.median(1023-q[:,::-1].argmax(1))
    rr=np.arange(60,700,1.);X=cx+rr[None]*np.cos(T0)[:,None];Y=cy+rr[None]*np.sin(T0)[:,None];f=lambda m:rr[(N.map_coordinates(m.astype(np.float32),[Y,X],order=1,cval=1)>.5).argmax(1)]
    ic=N.gaussian_filter1d(f(~h),12,mode='wrap');dr=np.clip(ic-f(al),0,itme);dr=N.gaussian_filter1d(N.maximum_filter1d(dr,40,mode='wrap'),30,mode='wrap')
    c,s=np.cos(T0),np.sin(T0);bx=np.where(c>0,sag-cx,cx-sol);by=np.where(s>0,alt-cy,cy-ust_);p=26;dis=((np.abs(c)/bx)**p+(np.abs(s)/by)**p)**(-1/p);return cx,cy,ic,dr,dis
RNK=dict(tea=(74,64,100),ilim=(128,82,40),sakura=(128,28,56),simya=(112,76,34),kasif=(140,96,40),gok=(160,114,38),defne=(140,90,32),ejder=(58,86,128),tac=(160,106,32),stu=(62,52,98),alev=(104,34,16),kaptan=(92,62,38))
KAY=dict(tea='tea',ilim='bronz',sakura='gumus',simya='altin',kasif='zumrut',gok='gece',defne='ates',ejder='elmas',tac='efsane')
SIS=dict(tac=[(-158,27,.46),(-22,27,.46)],ejder=[(160,26,.34),(20,26,.34)],defne=[(-172,34,.20),(-8,34,.20)],stu=[(-150,20,.20),(-30,20,.20)],alev=[(-176,13,.14),(-4,13,.14)])
def sis(k,D):return D+R*sum(a*np.exp(-(((np.degrees(T0)-c+180)%360-180)/w)**2) for c,w,a in SIS.get(k,[(0,1,0)]))
def govde(k,o,D,tur='metal',r1=1.05,dis=True):        # cizimin altina ic ve dis temiz halka: daire hicbir yerde kopmaz
    z=halka('metal',R*.98,D*.992,[v*.46 for v in RNK[k]])                                                        # bosluk kalmasin diye koyu taban
    if dis:z=ust(z,halka('metal',D-R*.05,D,RNK[k]),.3)
    return ust(ust(z,o,.5),halka(tur,R*.975,R*(1.07 if tur=='halat' else 1.045),(150,104,60) if tur=='halat' else [min(255,v*1.25) for v in RNK[k]]),.45)
def temiz(o,D,izin,tam=False,kal=9):                  # dairenin disina tasan ince kirintilar gider; izin: tasmasina izin verilen aci araliklari
    y,x=np.mgrid[0:CH,0:CW].astype(np.float32);u=x-CW/2;v=y-CH/2;r=np.hypot(u,v);th=np.degrees(np.arctan2(v,u));A=o[...,3]>110
    k=(r<=D+2)
    for p,q in izin:k|=(th>p)&(th<q)
    if not tam:E=N.distance_transform_edt(A)>kal;k|=N.distance_transform_edt(~E)<=kal+1
    return o*N.gaussian_filter(k.astype(np.float32),1.2)[...,None]
TAS=dict(tea=1.0,tac=1.0,ejder=1.1,defne=1.1);IZN=dict(ilim=[(-100,-80),(80,100)],sakura=[(80,100)],simya=[(-130,-60)],kasif=[(-100,-80),(80,100)],gok=[(-103,-77),(77,103)])
def genel(k,D=1.37):
    a=oku(KAY[k]);cx,cy,ic,dr,dis=olcu(a);ic=(ic-dr)*.965;P=[]
    if k=='gok':                                      # gezegenler bukulunce yumurta gibi uzuyor: kesilip tam yuvarlak geri konur
        b=(a[...,2]>95)&(a[...,2]>a[...,0]+45)&(a[...,3]>200);b=N.binary_opening(b,iterations=4);et,n=N.label(N.binary_closing(b,iterations=6));ar=N.sum(b,et,range(1,n+1))
        for i in np.argsort(ar)[::-1][:3]:
            yy,xx=np.where(et==i+1);X,Y=(xx.min()+xx.max())/2,(yy.min()+yy.max())/2;q=min(np.ptp(xx),np.ptp(yy))/2+5;print('gezegen',round(X),round(Y),round(q));p=[(X,Y,q)];g=kes(a,p);a=doldur(a,[(X,Y,q+4)],'d' if abs(X-cx)>abs(Y-cy) else 'y',3)
            t=np.arctan2(Y-cy,X-cx);j=int((t+np.pi)/(2*np.pi)*1440)%1440;P.append((g,(X,Y),t,q))
    o=tasi(a,cx,cy,ic,dis,sis(k,R*D),TAS.get(k,1.35))
    if k in IZN:o=temiz(o,R*D,IZN[k],k=='gok')
    o=govde(k,o,R*D)
    for (g,tt,t,q),b in zip(P,(88,74,58)):o=ust(o,koy(g,tt,(np.cos(t)*(R*1.055+b),np.sin(t)*(R*1.055+b)),b/q))
    return o
def stu():
    a=oku('stu');UK=[[(511,8),(540,60),(568,128),(540,185),(512,240),(484,185),(454,128),(482,60)]];AK=[[(510,780),(545,838),(574,886),(546,945),(512,1014),(479,945),(450,886),(478,838)]]
    SO=[[(128,372),(143,410),(166,460),(190,494),(218,517),(190,541),(165,582),(145,622),(128,652),(112,622),(92,582),(62,541),(34,517),(62,499),(90,468),(112,418)]];SA=[[(894,372),(910,410),(932,460),(955,490),(988,517),(955,541),(925,578),(907,617),(892,652),(878,622),(860,582),(835,547),(806,517),(835,499),(860,468),(880,418)]]
    P=[kes(a,q) for q in(UK,AK,SO,SA)];t,i0,d0=sinir(a,510,520)
    for q,y in((UK,'y'),(AK,'y'),(SO,'d'),(SA,'d')):a=doldur(a,q,y)
    o=govde('stu',tasi(a,510,520,i0*.955,olcu(oku('stu'))[4],sis('stu',R*1.36)),R*1.36)
    z=1.02
    for p,tut,hd in((P[0],(511,124),(0,-R*1.265)),(P[1],(512,896),(0,R*1.27)),(P[2],(126,517),(-R*1.235,-4)),(P[3],(897,517),(R*1.235,-4))):o=ust(o,koy(p,tut,hd,z))
    return o
def alev():
    a=oku('elektrik');a=sil(a,[[(40,625),(70,625),(72,695),(40,695)]])
    k=N.binary_dilation(maske([[(140,112),(285,112),(285,160),(175,205),(140,205)]],.1)>.5);bos=k&(a[...,3]<200);a[bos]=(30,25,30,255);a[...,:3]=np.where(N.binary_dilation(bos,iterations=4)[...,None],N.gaussian_filter(a[...,:3],(3,3,0)),a[...,:3])
    t,i0,d0=sinir(a,510,500);w=lambda m,g:np.exp(-((np.degrees(T0)-m)/g)**2);ic=i0*.97-w(-90,26)*16-w(90,24)*12
    return govde('alev',tasi(a,510,500,ic*.985,olcu(oku('elektrik'))[4],sis('alev',R*1.36)),R*1.36)
CAPA=[(239,671,34),[(156,692),(176,682),(292,741),(285,762),(262,758),(158,707)],[(220,700),(249,706),(188,872),(144,868)],[(95,722),(117,776),(109,802),(126,832),(150,850),(182,860),(222,850),(258,828),(258,806),(319,793),(305,850),(291,885),(272,867),(244,892),(205,905),(172,912),(152,934),(140,905),(118,880),(98,850),(84,812),(70,808)]]
CAPS=[(776,672,36),[(735,742),(746,760),(862,709),(853,688)],[(786,735),(832,722),(886,880),(862,925),(826,880)],[(708,792),(720,888),(742,884),(780,908),(880,928),(908,872),(952,802),(927,692),(888,798),(908,804),(888,842),(860,862),(820,868),(772,858),(768,832)]]
DUMEN=[(513,158,99)]+[(513+np.cos(t)*q,158+np.sin(t)*q,16) for t in np.radians(np.arange(0,360,45)-90) for q in (100,112,124,132)]
def temizahsap(a):                                   # cizimdeki tahtalarin renginden bos ahsap cerceve (capa ve dumenin alti icin)
    r,g,b=a[...,0],a[...,1],a[...,2];kah=(a[...,3]>200)&(r>g+4)&(g>b-2)&(r-b>14)&(r-b<85)&(r>38)&(r<190)
    def prof(yatay,x0,x1,y0,y1):
        o=np.zeros((1024,3),np.float32);d=(range(y0,y1) if yatay else range(x0,x1));K=[]
        for k in d:
            m=kah[k,x0:x1] if yatay else kah[y0:y1,k];c=(a[k,x0:x1] if yatay else a[y0:y1,k])[m][:,:3]
            if len(c)>18:o[k]=np.median(c,0);K.append(k)
        K=np.array(K)
        for c in range(3):o[:,c]=np.interp(np.arange(1024),K,o[K,c])
        return o
    U,A,So,Sa=prof(1,215,810,98,206),prof(1,320,700,842,942),prof(0,98,200,250,830),prof(0,826,926,240,830)
    y,x=np.mgrid[0:1024,0:1024];dx,dy=x-512,y-523;yt=np.abs(dy)>np.abs(dx);ng=np.random.default_rng(3);G=ng.normal(size=(1024,1024)).astype(np.float32)
    gh=N.gaussian_filter(G,(1.0,40));gv=N.gaussian_filter(G.T,(40,1.0));gh/=gh.std();gv/=gv.std()
    o=np.where(yt[...,None],np.where((dy<0)[...,None],U[y],A[y]),np.where((dx<0)[...,None],So[x],Sa[x]));o=o*(1+.10*np.where(yt,gh,gv))[...,None]
    m=(np.abs(dx)<424)&(np.abs(dy)<424)&((np.abs(dx)>311)|(np.abs(dy)>314));e=np.minimum(np.minimum(424-np.abs(dx),424-np.abs(dy)),np.maximum(np.abs(dx)-311,np.abs(dy)-314));o=o*(.30+.70*ss(0,11,e))[...,None]
    return np.dstack([o,N.gaussian_filter(m.astype(np.float32),1)*255])
def kaptan():
    a=oku('karanlik');PD,PC=kes(a,DUMEN),kes(a,CAPA);W=temizahsap(a)
    a=sil(a,[[(203,240),(238,236),(290,262),(290,410),(203,400)],[(975,760),(1000,760),(1000,785),(980,785)]])
    a=doldur(a,[[(926,688),(938,724),(955,800),(932,806),(908,806),(886,799),(906,764)],[(908,800),(936,800),(926,838),(905,880),(884,934),(866,934),(866,876),(888,846)]],'d',4)   # dalganin ustundeki capa kolu: su olarak tamamla
    k=N.binary_dilation((maske(DUMEN+CAPA+CAPS[:3],.1)>.3)|((maske(CAPS[3:],.1)>.3)&(np.arange(1024)[None]<868)),iterations=9)
    k|=maske([[(205,830),(350,830),(352,850),(402,908),(205,908)],[(674,830),(832,830),(832,900),(700,908),(622,908),(672,850)],(404,264,24),(624,264,24),(513,300,22)],.1)>.3;k|=maske([[(365,142),(412,142),(412,178),(365,178)],[(612,142),(664,142),(664,178),(612,178)],[(205,790),(262,800),(262,868),(205,868)],[(770,790),(812,790),(812,872),(770,872)]],.1)>.3
    sm=N.gaussian_filter(k.astype(np.float32),1.6)[...,None];A=a[...,3:]/255*(1-sm);o=a[...,:3]*A+W[...,:3]*(W[...,3:]/255)*(1-A);T=A+W[...,3:]/255*(1-A);a=np.dstack([np.where(T>.004,o/np.maximum(T,.004),0),T*255])
    o=govde('kaptan',tasi(a,512,523,kare(300,14),kare(424,26),R*1.37),R*1.37,'halat',1.085)
    for w in(0,1):o=ust(o,koy(PC,(190,790),((-1 if not w else 1)*R*.925,R*.79),.66,-57 if not w else 57,w==1))
    return ust(o,koy(PD,(513,158),(0,-R*1.30),.80))
if __name__=='__main__':
    for k in sys.argv[1:]:Image.fromarray(bitir(globals()[k]() if k in('stu','alev','kaptan') else genel(k)),'RGBA').save(S+'/cv/u_%s.png'%k)
