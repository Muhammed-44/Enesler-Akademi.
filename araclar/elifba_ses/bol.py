# her kelime dosyasini sessizliklerden soylenislere ayirir; son soylenis = kelimenin tamami
import subprocess,glob,re,json,sys,os
import numpy as np
from concurrent.futures import ThreadPoolExecutor
SR=24000;H=240
import os
N=os.environ.get('NOORANI','noorani-master/sounds/')   # kullanicinin verdigi arsivin sounds klasoru
def load(f):
    b=subprocess.run(['ffmpeg','-v','error','-i',f,'-ac','1','-ar',str(SR),'-f','f32le','-'],capture_output=True).stdout
    return np.frombuffer(b,np.float32).copy()
def bol(x,db=-34,bos=0.22,enaz=0.12):
    n=len(x)//H;e=np.sqrt(np.mean(x[:n*H].reshape(n,H)**2,1)+1e-12);e=np.convolve(e,np.ones(3)/3,'same');t=np.percentile(e,98)*10**(db/20)
    on=e>t;o=[];i=0
    while i<n:
        if on[i]:
            j=i;son=i
            while j<n and j-son<=bos*100:
                if on[j]:son=j
                j+=1
            if (son-i+1)/100>=enaz:o.append((round(i/100,2),round((son+1)/100,2)))
            i=j
        else:i+=1
    return o
if __name__=='__main__':
    F=sorted(sum([glob.glob(N+'chapter%d/Page*.m4a'%c) for c in (11,12,13,14,15,16)],[]),key=lambda f:[int(x) for x in re.findall(r'\d+',f.split('/')[-2]+f.split('/')[-1][:-4])])
    R={}
    def is_(f):
        x=load(f);return '/'.join(f.split('/')[-2:])[7:-4],bol(x),float(len(x)/SR)
    with ThreadPoolExecutor(4) as p:
        for k,o,d in p.map(is_,F):R[k]=o
    json.dump(R,open('bol.json','w'))
    for k,o in R.items():
        if not k.startswith('11') and not k.startswith('12'):print(k,' '.join('%.2f-%.2f'%q for q in o))
