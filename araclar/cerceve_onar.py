# Yuvarlak profil cercevelerinin onarimi (2027-01-01). stu, alev ve kaptan artik cerceve_uc.py ile uretilir; bu dosyadaki halleri KULLANILMAZ. Kullanici yeni cizim ISTEMEDI: eski cizimler aynen durur, silinmis koyu govdeler
# tamamlanir, elips halka tam daireye cevrilir (susler ezilmez), ustune golge ve hafif isik eklenir.
# Girdi (S klasoru): buyut/up_g/y_<ad>.png = git da7b981 icindeki ilk resimler, siyah zeminde 40 px payla 4 kat buyutulmus (Real-ESRGAN x4plus),
# buyut/asil/*.png = kullanicinin kare cerceve resmi (kule, capa, dumen parcalari), cv/halka.json = her resmin ic elipsi.
# Cikti: S/cv/y/<ad>.png. Buyuk kopyalari araclar/cerceve_ana/ icinde (delik yaricapi 264 px, merkez resmin ortasi); kucultmek icin cerceve_kucult.py yeter.
import sys,json,numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as N
S=sys.argv[1];H=json.load(open(S+'/cv/halka.json'));P=40*4
def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def disk(r):
    y,x=np.ogrid[-r:r+1,-r:r+1];return x*x+y*y<=r*r
def kapa(m,r):
    p=np.pad(m,r+2);d=N.distance_transform_edt(~p)<=r;e=N.distance_transform_edt(d)>r;return (e|p)[r+2:-r-2,r+2:-r-2]
def isikla(h):
    gy,gx=np.gradient(h);n=1/np.sqrt(gx*gx+gy*gy+1);L=np.array([-.52,-.62,.59]);d=(-gx*L[0]-gy*L[1]+L[2])*n
    V=L+[0,0,1];V/=np.linalg.norm(V);s=np.clip((-gx*V[0]-gy*V[1]+V[2])*n,0,1)**26;return np.clip(d,0,1.5),s
def ay(w,*q): return [list(q)]+[[t,[(w-a,b) for a,b in p],*z] for t,p,*z in [q]]       # aynalanmis cift
# ad: kapama yaricapi, halka dis orani, halka rengi, govde koyulugu, canlilik, ek sekiller
T=(58,50,78);DM=(50,42,50);AH=(74,48,26);CM=(40,44,46);PR=(112,76,34);KU=(78,10,14);SE=(74,52,48);KG=(66,42,24)
A={'tac':(9,1.13,(168,112,34),.42,1.1,[['s',[(160,-4),(187.5,-4),(182,14),(184.5,23),(160,21)]],['s',[(193.5,-4),(222,-4),(222,21),(196.5,23),(199,14)]],['l',[(74,210),(92,206),(110,207)],3,(168,112,34)],['l',[(92,220),(108,214)],3,(168,112,34)],['l',[(296,210),(280,206),(266,208)],3,(168,112,34)]]),
 'sakura':(9,1.14,(128,28,56),.42,1.12,[['s',[(24,213),(51,213),(51,242),(24,242)]]]),
 'ejder':(20,1.10,(58,86,128),.45,1.12,[]),
 'gok':(5,1.075,(176,126,40),.45,1.15,[['k',54,55,28.5],['k',75,164,27.5],['k',304,175,34]]),
 'defne':(9,1.10,(150,98,34),.42,1.12,ay(398,'p',[(50,27),(74,30),(100,44),(113,64),(109,92),(97,120),(96,150),(104,172),(78,182),(62,206),(44,226),(20,216),(27,189),(4,170),(18,146),(38,140),(44,110),(38,84),(52,62),(74,56)],KU)+ay(398,'p',[(39,191),(62,178),(86,174),(112,171),(140,175),(165,187),(180,199),(178,213),(152,207),(122,201),(98,201),(76,208),(55,221),(65,204)],SE)+ay(398,'p',[(84,223),(108,214),(150,214),(180,222),(186,234),(150,240),(132,228),(106,224)],(122,84,28))+[['s',[(184,234),(215,234),(215,248),(184,248)]]]),
 'ilim':(12,1.15,(128,82,40),.42,1.1,[['p',[(44,119),(50,116),(81,128),(108,121),(133,178),(106,185),(84,196),(72,193)],(70,50,30)],['p',[(322,138),(367,140),(361,160),(349,176),(363,197),(360,214),(317,214),(318,196),(335,176),(322,160)],(44,52,64)],['l',[(312,132),(303,210)],6,KG],['l',[(368,138),(358,210)],6,KG],['p',[(306,111),(376,120),(377,133),(364,141),(311,136),(303,127)],(96,62,34)],['p',[(297,205),(364,211),(357,227),(303,227)],(96,62,34)],['s',[(103,18),(115,18),(115,31),(103,31)]],['p',[(300,58),(312,33),(330,33),(372,51),(370,66),(350,66),(350,80),(333,113),(318,101),(290,105),(302,70)],(92,66,36)],['l',[(26,160),(14,178),(24,196),(44,208),(70,216),(92,225),(116,222)],8,KG],['p',[(30,95),(23,120),(28,150),(42,186),(47,160),(45,130),(37,105)],(52,54,70)],['p',[(98,194),(138,177),(178,191),(190,206),(150,216),(116,214)],KG],['p',[(200,206),(212,188),(240,181),(264,192),(266,213),(230,216)],KG],['l',[(44,40),(58,76),(76,112)],5,(58,48,24)],['p',[(255,182),(275,148),(301,153),(287,186)],(84,60,34)],['l',[(316,86),(290,148)],8,(70,60,50)]]),
 'kasif':(11,1.10,(148,100,40),.42,1.12,[['p',[(38,35),(74,23),(100,62),(62,76)],(74,54,32)],['p',[(325,8),(373,26),(347,92),(298,74)],(28,44,50)],['p',[(24,138),(36,128),(68,143),(95,138),(122,190),(97,198),(70,203),(56,196)],(74,52,30)],['p',[(252,197),(290,143),(308,149),(348,142),(354,166),(324,222),(312,200),(282,202)],(74,52,30)],['p',[(94,202),(130,182),(160,186),(182,196),(186,218),(122,216)],KG],['p',[(206,196),(230,184),(254,189),(264,200),(282,206),(270,224),(222,224),(206,208)],KG],['p',[(2,148),(14,160),(42,186),(32,200),(52,214),(92,221),(150,220),(152,229),(80,231),(38,227),(18,207),(24,190),(8,172)],(14,48,110)],['p',[(98,37),(130,27),(165,5),(172,24),(152,36),(128,46),(112,56)],(18,50,104)],['p',[(292,34),(262,26),(229,5),(222,24),(243,36),(268,46),(284,56)],(18,50,104)],['s',[(60,88),(82,88),(82,116),(60,116)]],['s',[(64,116),(74,116),(74,133),(64,133)]],['s',[(315,98),(335,98),(335,137),(315,137)]],['s',[(336,190),(372,190),(372,230),(336,230)]],['s',[(374,172),(392,172),(392,192),(374,192)]],['s',[(90,43),(101,43),(101,58),(90,58)]],['s',[(286,43),(302,43),(302,60),(286,60)]],['s',[(108,12),(119,12),(119,25),(108,25)]],['s',[(282,10),(295,10),(295,27),(282,27)]],['s',[(6,58),(23,60),(8,92)]],['s',[(26,58),(40,58),(40,80)]]]),
 'alev':(12,1.10,(96,30,20),.42,1.12,ay(368,'p',[(27,11),(68,66),(54,70)],DM)+ay(372,'p',[(0,110),(36,118),(72,147),(44,141)],DM)+ay(372,'p',[(26,96),(56,68),(70,92),(46,112)],DM)+ay(372,'p',[(64,54),(92,24),(136,12),(160,20),(150,44),(112,44)],DM)+ay(372,'p',[(36,176),(44,160),(58,178),(66,198),(104,206),(150,206),(150,224),(104,226),(70,216),(36,214),(46,200)],(92,18,10))),
 'kaptan':(11,1.15,(132,84,42),.42,1.12,[['s',[(150,-5),(232,-5),(232,40),(150,40)]],['b',[(26,60),(112,60),(124,110),(130,182),(70,186),(26,150)]],['b',[(262,80),(330,80),(318,150),(318,190),(256,190),(256,120)]],['l',[(108,14),(98,42),(70,58),(56,66)],7,AH],['l',[(278,14),(288,46),(300,64),(306,90)],7,AH],['l',[(86,54),(66,49),(44,49)],7,AH],['l',[(264,42),(290,48)],6,AH],['l',[(302,80),(312,88),(328,86)],6,AH],['p',[(40,40),(64,40),(70,70),(60,100),(62,136),(40,120),(38,70)],(16,46,92)],['l',[(96,70),(90,112),(94,132)],9,(16,46,92)]]),
 'stu':(13,1.13,(84,70,124),.5,1.12,[]),
 'tea':(9,1.15,(78,68,104),.5,1.12,ay(425,'p',[(147,8),(153,40),(140,44)],T)+ay(425,'p',[(121,70),(138,42),(168,24),(195,10),(212,4),(212,24),(190,32),(160,44),(136,64)],T)+[['s',[(-9,-9),(134,-9),(130,48),(112,72),(104,100),(104,130),(112,158),(128,180),(140,240),(-9,240)]],['s',[(434,-9),(291,-9),(295,48),(313,72),(321,100),(321,130),(313,158),(297,180),(285,240),(434,240)]],['s',[(140,194),(196,194),(196,240),(140,240)]],['s',[(229,194),(290,194),(290,240),(229,240)]]]),
 'simya':(10,1.15,PR,.42,1.12,[['p',[(60,92),(95,92),(97,126),(111,152),(108,172),(97,180),(48,180),(41,168),(44,150),(60,128)],(22,44,26)],['p',[(70,40),(82,40),(84,62),(101,66),(101,82),(92,93),(62,93),(50,82),(50,66),(68,62)],(74,66,60)],['l',[(76,42),(78,28),(92,22),(104,32),(110,46),(126,50)],10,PR],['p',[(32,80),(36,98),(48,102),(50,120),(49,160),(20,161),(17,120),(16,104),(28,98)],(84,46,18)],['p',[(28,177),(141,177),(141,193),(98,196),(98,207),(28,207)],(72,52,32)],['l',[(18,212),(300,212)],13,PR],['p',[(110,142),(114,124),(120,124),(124,146),(137,166),(130,179),(106,179),(100,166)],(22,44,26)],['p',[(318,96),(349,96),(351,120),(349,138),(368,158),(368,172),(303,172),(303,158),(322,138),(320,118)],(50,40,40)],['p',[(318,54),(341,54),(349,70),(349,96),(320,96),(322,70)],(94,54,20)],['l',[(286,50),(300,34),(310,24),(324,21),(336,32),(339,54)],10,PR],['p',[(300,170),(369,170),(367,221),(299,221)],(72,52,32)],['l',[(350,76),(366,66),(378,64),(378,98),(392,106),(384,118)],6,PR],['l',[(377,128),(377,214)],7,PR],['l',[(42,62),(42,84)],5,PR],['l',[(16,168),(8,190),(16,204)],6,PR],['p',[(170,221),(178,200),(178,186),(187,186),(188,200),(198,221)],(22,44,26)]])}
def yap(k,CW=1900,CH=1320):
    rc,ro,hr,koyu,can,EK=A[k];im=Image.open(S+'/buyut/up_g/y_%s.png'%k).convert('RGB');a=np.array(im).astype(np.float32);hs,ws=a.shape[:2]
    cx,cy,ra,rb=[v*4 for v in H[k]['ic']];cx+=P;cy+=P;R=float(np.sqrt(ra*rb));CX,CY=CW/2,CH/2
    em=Image.new('L',(ws,hs));er=Image.new('RGB',(ws,hs));sm=Image.new('L',(ws,hs));bm=Image.new('L',(ws,hs));d4=ImageDraw.Draw(bm);d1,d2,d3=ImageDraw.Draw(em),ImageDraw.Draw(er),ImageDraw.Draw(sm);kur=np.zeros((hs,ws,4),np.float32)
    yy,xx=np.mgrid[0:hs,0:ws].astype(np.float32);Q=lambda p:[(x*4+P,y*4+P) for x,y in p]
    for e in EK:
        if e[0]=='p':d1.polygon(Q(e[1]),fill=255);d2.polygon(Q(e[1]),fill=e[2])
        if e[0]=='l':
            d1.line(Q(e[1]),fill=255,width=e[2]*4,joint='curve');d2.line(Q(e[1]),fill=e[3],width=e[2]*4,joint='curve')
            for X,Y in Q(e[1]):w=e[2]*2;d1.ellipse((X-w,Y-w,X+w,Y+w),fill=255);d2.ellipse((X-w,Y-w,X+w,Y+w),fill=e[3])
        if e[0]=='s':d3.polygon(Q(e[1]),fill=255)
        if e[0]=='b':d4.polygon(Q(e[1]),fill=255)
        if e[0]=='k':
            X,Y,q=e[1]*4+P,e[2]*4+P,e[3]*4;u=(xx-X)/q;v=(yy-Y)/q;rr=u*u+v*v;nz=np.sqrt(np.clip(1-rr,0,1));df=np.clip(-.52*u-.6*v+.6*nz,0,1);ri=np.clip(.62*u+.66*v-.15,0,1)**2*np.clip(rr,0,1)
            kur[...,:3]+=(np.array([10,26,86])+df[...,None]*np.array([30,92,190])+ri[...,None]*np.array([40,150,210]))*(rr<1)[...,None];kur[...,3]+=ss(1.02,.97,np.sqrt(rr))*255;d1.ellipse((X-q,Y-q,X+q,Y+q),fill=255)
    a*=(1-N.gaussian_filter(np.array(sm)/255.,3))[...,None];a*=(1-N.gaussian_filter(((np.array(bm)>0)&(N.gaussian_filter(a[...,2]-a[...,0],3)<14)).astype(np.float32),2))[...,None]
    y,x=np.mgrid[0:CH,0:CW].astype(np.float32);u=x-CX;v=y-CY;r=np.hypot(u,v)+1e-3;c,s=u/r,v/r
    re=ra*rb/np.sqrt((rb*c)**2+(ra*s)**2);q=np.where(r<R,re*r/R,re+(r-R));KY=[cy+q*s,cx+q*c];al_=lambda m,o=1:N.map_coordinates(np.asarray(m).astype(np.float32),KY,order=o,cval=0)
    art=np.dstack([al_(a[...,i]) for i in range(3)]).clip(0,255);ekm=N.gaussian_filter(al_(em),3)>127;ekc=np.dstack([al_(np.array(er)[...,i],0) for i in range(3)]);ku=np.dstack([al_(kur[...,i]) for i in range(4)]) if kur.any() else None
    L=art.max(2);m=L>42
    et,n=N.label(N.binary_dilation(m,disk(4)));ar=N.sum(m,et,range(1,n+1));tem=N.maximum(ekm,et,range(1,n+1));art[np.isin(et,[i+1 for i,g in enumerate(ar) if g<520 and not tem[i]])]=0
    art[r<R*.985]=0;L=art.max(2);m=(L>42)&(r>R*.985)
    hal=(r>R*.985)&(r<R*ro);g=kapa(m|hal|ekm,rc)&(r>R*.985)
    dl,n=N.label(~g);ar=N.sum(~g,dl,range(1,n+1));g|=np.isin(dl,[i+1 for i,t in enumerate(ar) if t<2600])
    et,n=N.label(g);ar=N.sum(g,et,range(1,n+1));g=np.isin(et,[i+1 for i,t in enumerate(ar) if t>1500])
    f=N.gaussian_filter((N.distance_transform_edt(~g)<=5).astype(np.float32),4.5);f=np.where(r<R*.985,0,f);sil=ss(.36,.62,f)*ss(R*.985-1.5,R*.985+1.5,r)
    al=ss(14,78,L)
    if ku is not None:al=np.where(ku[...,3]>128,N.gaussian_filter(al,11)*ss(0,40,L),al)
    al=al[...,None]
    w=(ss(40,120,L)*.9+1e-4);o1=[N.gaussian_filter(art[...,i]*w,16)for i in range(3)];w1=N.gaussian_filter(w,16);o2=[N.gaussian_filter(art[...,i]*w,70)for i in range(3)];w2=N.gaussian_filter(w,70)
    yak=np.dstack([(p+t*.02)/(w1+w2*.02+1e-6) for p,t in zip(o1,o2)]);ort=yak.mean(2,keepdims=True);yak=np.clip(ort+(yak-ort)*1.3,0,255)*koyu*(.55+.45*ss(70,8,np.clip(r-R*ro,0,None))[...,None])
    vm=(ekc.max(2)>0).astype(np.float32);gm=N.gaussian_filter(vm,7)+1e-4;ekc=np.where((vm>0)[...,None],np.dstack([N.gaussian_filter(ekc[...,i]*vm,7)/gm for i in range(3)]),ekc)
    em2=N.gaussian_filter(ekm.astype(np.float32),2)[...,None];yak=yak*(1-em2*.8)+ekc*em2*.8*(ekc.max(2)>0)[...,None]+yak*em2*.8*(ekc.max(2)==0)[...,None]
    hm=ss(R*ro+8,R*ro-6,r)[...,None]*.88;hrk=np.array(hr,np.float32)[None,None]*np.ones((CH,CW,1),np.float32);th=np.arctan2(v,u);oyuk=0
    if k=='kaptan':
        ng=np.random.default_rng(5);G=N.gaussian_filter(ng.normal(size=(64,2400)),(1.1,34),mode='wrap');G/=G.std();ix=((th/np.pi+1)*1199.5);iy=np.clip((r-R*.985)/(R*(ro-.985)),0,1)*63;hrk*=(1+.17*N.map_coordinates(G,[iy,ix],order=1))[...,None];q12=np.abs(((th/(np.pi/6))+.5)%1-.5)*np.pi/6*r;oyuk=ss(4.5,1,q12)*5
    if k=='tea':
        ro2=(R*.985+R*ro)/2;n1=np.where(r<ro2,0,.5);q12=np.abs(((th/(np.pi/14))+n1)%1-.5)*np.pi/14*r;oyuk=np.maximum(ss(4,1,q12),ss(4,1,np.abs(r-ro2)))*4.5
    yak=yak*(1-hm)+hrk*hm
    dt=N.distance_transform_edt(sil>.5).astype(np.float32);b=24.;e=np.minimum(dt,b)/b;hh=np.sqrt(np.clip(1-(1-e)**2,0,1))*b*.8
    if ekm.any():de=N.distance_transform_edt(ekm).astype(np.float32);e=np.minimum(de,b)/b;hh+=np.sqrt(np.clip(1-(1-e)**2,0,1))*b*.55
    Rm=R*(.985+ro)/2;hw=R*(ro-.985)/2;t=np.clip(1-((r-Rm)/hw)**2,0,1);hh=np.maximum(hh,np.sqrt(t)*hw*.95+(t>0)*4);hh=hh-oyuk*(t>.02);hh=hh+N.gaussian_filter(L,2.2)*.05
    d,sp=isikla(N.gaussian_filter(hh,2.2));bod=yak*(.40+1.28*d[...,None])+sp[...,None]*(55+yak*.6)
    bod+=np.dstack([N.gaussian_filter(art[...,i],9)for i in range(3)])*.20
    cz=(np.exp(-((r-R*1.018)/2.6)**2)+np.exp(-((r-(R*ro-7))/2.6)**2))[...,None]*(.3+.9*np.clip(-.55*c-.65*s+.35,0,1))[...,None];bod+=cz*np.array(hr,np.float32)*1.0                     # halkanin parlak kenar cizgileri
    if ku is not None:kk=ku[...,3:]/255;bod=bod*(1-kk)+ku[...,:3]*kk
    g1=art.mean(2,keepdims=True);re1=np.clip(g1+(art-g1)*can,0,255);re1=255*(re1/255)**.94;re1*=(.86+.26*d[...,None])
    o=bod*(1-al)+re1*al
    par=np.clip(art-120,0,255)*((art.max(2)-art.min(2))>60)[...,None];o+=np.dstack([N.gaussian_filter(par[...,i],15)for i in range(3)])*.5
    o*=1-ss(9,1.5,dt)[...,None]*.55;o*=(1-.35*ss(1.05,.985,r/R))[...,None]
    gp=np.dstack([N.gaussian_filter(par[...,i]*sil,24) for i in range(3)]);gt=gp.max(2);ga=np.clip(gt/255*1.15,0,.42)*(r>R*.985);gc=gp/np.maximum(gt,1e-3)[...,None]*255;gc=gc*.75+255*.25*(gc.max(2)>0)[...,None]
    AA=sil+(1-sil)*ga;o=(o.clip(0,255)*sil[...,None]+gc*((1-sil)*ga)[...,None])/np.maximum(AA,1e-3)[...,None]
    return np.dstack([o.clip(0,255),AA*255]).astype(np.uint8),R
def parca(src,pol,olc,hedef,tut,ayna=False,don=0,CW=1900,CH=1320):   # pol: kaynakta kesim; tut: kaynakta tutma noktasi -> hedef (merkeze gore)
    a=np.array(Image.open(S+'/buyut/asil/%s.png'%src).convert('RGBA')).astype(np.float32);m=Image.new('L',(1024,1024));d=ImageDraw.Draw(m)
    for q in pol:
        if isinstance(q,tuple):d.ellipse((q[0]-q[2],q[1]-q[2],q[0]+q[2],q[1]+q[2]),fill=255)
        else:d.polygon(q,fill=255)
    a[...,3]*=N.gaussian_filter(np.array(m)/255.,1.3);a[...,:3]*=a[...,3:]/255;y,x=np.mgrid[0:CH,0:CW].astype(np.float32);u=(x-CW/2-hedef[0])/olc[0];v=(y-CH/2-hedef[1])/olc[1];c,s=np.cos(np.radians(don)),np.sin(np.radians(don));u,v=u*c+v*s,-u*s+v*c
    if ayna:u=-u
    o=np.dstack([N.map_coordinates(a[...,i],[v+tut[1],u+tut[0]],order=1,cval=0) for i in range(4)]);return o                 # on carpilmis
def ustune(alt,ust,golge=.55):                                   # alt: RGBA (duz), ust: on carpilmis
    A=alt[...,3:]/255;pm=alt[...,:3]*A;g=N.gaussian_filter(np.roll(ust[...,3],(9,7),(0,1))/255,9)[...,None]*golge;pm=pm*(1-g);B=ust[...,3:]/255;pm=pm*(1-B)+ust[...,:3];A=A+B-A*B
    return np.dstack([np.where(A>.004,pm/np.maximum(A,.004),0),A*255]).clip(0,255)
CAPA=[(239,671,33),[(158,692),(176,683),(290,741),(283,760),(262,757),(160,706)],[(220,700),(248,706),(186,870),(146,866)],[(95,724),(116,776),(108,802),(126,832),(150,850),(182,860),(222,850),(258,828),(258,806),(318,794),(304,850),(290,884),(272,866),(244,890),(196,904),(162,912),(128,886),(100,848),(86,812),(70,808)]]
DUMEN=[(513,158,99)]+[(513+np.cos(t)*q,158+np.sin(t)*q,16) for t in np.radians(np.arange(0,360,45)-90) for q in (100,112,124,132)]
KULE=[[(-9,-9),(172,-9),(181,100),(190,160),(203,235),(212,300),(213,395),(232,402),(232,445),(216,455),(214,735),(222,745),(222,815),(245,822),(245,975),(-9,975)]]
TABAN=[[(196,822),(330,822),(330,790),(376,772),(424,800),(424,822),(606,822),(606,795),(650,772),(698,800),(698,822),(830,822),(830,972),(196,972)]]
MUCEVHER=[[(512,742),(578,845),(560,960),(512,1014),(465,960),(448,845)]]
def birlestir(k,o,R):
    o=o.astype(np.float32)
    if k=='tea':
        e=np.zeros_like(o);s=R/342
        e=ustune(e,parca('tea',TABAN,(1.22*s,1.0*s),(0,R*1.10),(513,822)))
        for w in (0,1):e=ustune(e,parca('tea',KULE,(.98*s,.98*s),((-1 if not w else 1)*R*1.02,R*1.10),(213,822),w==1))
        pm=o.copy();pm[...,:3]*=pm[...,3:]/255;o=ustune(e,pm,.7);o=ustune(o,parca('tea',MUCEVHER,(.9*s,.9*s),(0,R*1.17),(512,860)))
    if k=='kaptan':
        s=R/310
        for w in (0,1):o=ustune(o,parca('karanlik',CAPA,(1.12*s,1.12*s),((-1 if not w else 1)*R*1.13,R*.78),(190,780),w==1,(-8 if w else 8)*1))
        o=ustune(o,parca('karanlik',DUMEN,(.84*s,.84*s),(0,-R*1.23),(513,158)))
    return o.round().astype(np.uint8)
if __name__=='__main__':
    for k in sys.argv[2:]:
        o,R=yap(k);o=birlestir(k,o,R);Image.fromarray(o,'RGBA').save(S+'/cv/y/%s.png'%k);a=o[...,3];ys,xs=np.where(a>20);json.dump(dict(R=R,CW=o.shape[1],CH=o.shape[0]),open(S+'/cv/y/%s.json'%k,'w'));print(k,'R',round(R),'kutu',xs.min(),xs.max(),ys.min(),ys.max(),o.shape,flush=True)
