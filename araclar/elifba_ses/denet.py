# yeni kartlari gercek sedde kartlariyla sayisal karsilastirir
import sys,glob,numpy as np,parselmouth
from bol import load,SR
from parca import mel
E='/home/user/enesler-akademi./ses/eb/'
def olc(f):
    x=load(f);L,e=mel(x);T=60/SR;mx=np.percentile(e,97);on=e>mx-45;S=[];i=0
    while i<len(on):                                   # heceler (en az .3 sn sessizlikle ayrilir)
        if on[i]:
            j=son=i
            while j<len(on) and (j-son)*T<.36:
                if on[j]:son=j
                j+=1
            if (son-i)*T>.12:S.append((i,son))
            i=j
        else:i+=1
    p=parselmouth.Sound(x.astype(float),SR).to_pitch_ac(.005,75,very_accurate=True,pitch_ceiling=350);F=p.selected_array['frequency'];t=p.xs();o=[]
    for a,b in S:
        d=np.sqrt(((L[a+6:b]-L[a:b-6])**2).mean(1));g=F[(t>=a*T)&(t<=b*T)];g=g[g>0];r=np.abs(np.diff(12*np.log2(g))) if len(g)>3 else np.array([0]);nk=0;k=a
        u=e[a:b]>mx-14;nk=int(((u[1:]==1)&(u[:-1]==0)).sum()+u[0]);o.append((round((b-a)*T,2),nk,round(float(np.sort(d)[-30:].mean()),1),round(float(np.sort(r)[-3:].mean()),1)))
    return o
for f in sys.argv[1:]:print(f.split('/')[-2][:4]+'/'+f.split('/')[-1][:-4],olc(f))
