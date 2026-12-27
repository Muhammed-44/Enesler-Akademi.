import os,subprocess,sys,numpy as np,soundfile as sf
from concurrent.futures import ProcessPoolExecutor
from kur import *
import tarif,cezm
AD={'hmz':1,'th':4,'H':6,'X':7,'d':8,'zel':9,'r':10,'z':11,'s':12,'S':13,'sad':14,'D':15,'T':16,'Z':17,'ayn':18,'G':19,'f':20,'q':21,'k':22,'l':23,'m':24,'n':25,'w':26,'h':27,'y':29}
DOG={'th1':('ger','12/Page26-11',3.538,4.33,3.56,3.64),'th2':('ger','12/Page26-15',3.618,4.36,3.64,3.73)}
def cik(x,f):
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac','1','-i','-','-af','loudnorm=I=-18:TP=-2','-ar','48000','-c:a','aac','-b:a','64k',f],input=x.astype(np.float32).tobytes(),check=True)
def sd(h):
    q=[]
    for v in range(3):
        k=h+str(v)
        if k in DOG:q.append(cezm.cz(v,DOG[k])[0]);continue
        v_,S,kw=tarif.R[k];q.append(hece(v_,S,**kw)[0])
    cik(cezm.kart(q,ara=.46)*.8,'cik/sd_%02d.m4a'%AD[h]);return h
def cz(h):
    cik(cezm.kart([cezm.cz(v,S)[0] for v,S in enumerate(cezm.Z[h])],ara=.40)*.8,'cik/cz_%02d.m4a'%AD[h]);return 'cz_'+h
if __name__=='__main__':
    os.makedirs('cik',exist_ok=True)
    with ProcessPoolExecutor(4) as p:a=[p.submit(sd,h) for h in AD]+[p.submit(cz,h) for h in cezm.Z];print(' '.join(x.result() for x in a))
