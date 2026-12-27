# Cezm kartlari: 'eX iX uX'.  ger = hocanin tek basina okudugu (gercek) hece
from kur import *
from tarif import kap,U
import tarif
def ger(f,a,b,va,vb):return ('ger',f,a,b,va,vb)
ek_e=P('10/Page19-21',2.194,2.265,vv=1);ib=lambda uz=.012,kes=.02:kap('12/Page25-5',4.022,4.105,uz,kes);ub=lambda uz=.012,kes=.02:kap('12/Page25-9',4.152,4.243,uz,kes)
ub1=P('12/Page25-9',4.152,4.215,vv=1);u1=U(3.047,3.115)
qs=lambda:P('11/Page23-19',1.725,1.985,ref=(1.545,1.62))
kp=lambda f,a,b,r:P(f,a,b,ses=0,kes=.018,ref=r)
fs=lambda:P('11/Page22-6',1.64,1.905,ses=0,ref=(1.505,1.59),xf=.012)
ns=lambda:P('13/Page27-8',5.10,5.36,xf=.06)
Z={
'G':[ger('11/Page22-5',1.322,1.765,1.35,1.48),[kap('10/Page19-18',3.164,3.295,.012,0),P('11/Page22-5',1.53,1.765)],[u1,P('11/Page21-36',1.42,1.735,v1=1.535)]],
'f':[ger('11/Page22-6',1.485,1.905,1.505,1.59),[ib(),fs()],[ub(),fs()]],
'q':[ger('11/Page23-19',1.522,1.985,1.545,1.62),[A('qi',.015,kes=.03),SUS(.07),qs()],[A('qu',.015,kes=.03),SUS(.07),qs()]],
'k':[[kap('11/Page22-7',1.455,1.555,.018,.02),SUS(.055),kp('04/Page7-22',.785,.848,(.90,1.02))],[kap('12/Page26-29',3.782,3.90),SUS(.055),kp('04/Page7-23',.765,.825,(.87,.99))],[kap('11/Page22-20',5.849,5.955),SUS(.055),kp('04/Page7-24',.785,.832,(.87,.99))]],
'l':[ger('11/Page22-8',1.418,1.785,1.44,1.51),[P('15/Page29-15',3.83,4.03,v1=3.945),P('11/Page22-8',1.57,1.785,xf=.05)],[u1,P('11/Page24-14',1.715,1.99,v1=1.80)]],
'm':[ger('11/Page21-38',1.472,1.875,1.495,1.57),[ib(.02,0),P('11/Page21-38',1.60,1.875,xf=.02)],[ub(.02,0),P('11/Page21-38',1.60,1.875,xf=.02)]],
'n':[[P('11/Page22-9',3.935,4.17,v1=4.04),ns()],[A('ni',.13),ns()],[u1,P('13/Page28-9',4.885,5.10,v1=4.948),ns()]],
'w':[[ek_e,P('13/Page27-47',3.655,3.80,v1=3.725),P('13/Page27-12',1.425,1.56,g=1.7,xf=.04)],[ib(.03,0),P('13/Page27-12',1.41,1.56,g=1.7,xf=.04)],[ub1,P('13/Page27-12',1.30,1.56,v1=1.39,g=1.5)]],
'y':[ger('13/Page27-40',1.268,1.64,1.29,1.38),ger('13/Page27-41',1.178,1.565,1.20,1.32),[u1,P('13/Page27-20',1.60,1.925,v1=1.665)]],
'h':[[ek_e,P('13/Page28-8',6.675,6.86,v1=6.745),P('11/Page20-23',1.52,1.74,xf=.05)],ger('11/Page20-23',1.278,1.74,1.30,1.41),[P('10/Page19-21',3.047,3.155,v1=3.145),P('13/Page27-55',6.17,6.46,xf=.045,kes=.13)]],
}
def cizgi(v,v1,T):
    a,b={0:(162,168),1:(178,176),2:(175,170)}[v];X=[0,v1,min(v1+.10,T-.05),T];Y=[a,b,150,128]
    from scipy.interpolate import PchipInterpolator as I;q=I(X,Y);return lambda t:float(q(min(max(t,0),T)))
import kur
def cz(v,S):
    if S[0]=='ger':
        _,f,a,b,va,vb=S;x=dosya(f)[int(a*SR):int(b*SR)].copy();x*=10**((-16-duz(dosya(f)[int(va*SR):int(vb*SR)]))/20);k=int(.004*SR);x[:k]*=np.linspace(0,1,k);k=int(.03*SR);x[-k:]*=np.linspace(1,0,k);return x,'gercek'
    es=kur.hedef;kur.hedef=lambda v,v1,v2,T,g:cizgi(v,v1,T)
    try:x,z,b=hece(v,S)
    finally:kur.hedef=es
    return x,b
def kart(L,ara=.38,bas=.06,son=.12):
    o=[np.zeros(int(bas*SR))]
    for i,x in enumerate(L):
        if i:o.append(np.zeros(int(ara*SR)))
        o.append(x)
    return np.concatenate(o+[np.zeros(int(son*SR))])
if __name__=='__main__':
    import soundfile as sf
    for h,L in Z.items():
        q=[]
        for v,S in enumerate(L):
            try:x,b=cz(v,S);q.append(x);sf.write('h/cz_%s%d.wav'%(h,v),x*.8,SR);print(h,v,'%.2f'%(len(x)/SR),b)
            except Exception as e:print(h,v,'HATA',repr(e))
        if len(q)==3:sf.write('h/kcz_%s.wav'%h,kart(q)*.8,SR)
