# kodla.py [cikti klasoru] : ham kayitlari kirpar, ses seviyesini esitler, mp3 yapar (24 kHz tek kanal, 32 kbit)
import os,sys
DEPO=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..'))+'/';CAL=os.environ.get('ARSES',os.path.join(os.path.expanduser('~'),'arapca_ses'))+'/'  # CAL: depo disinda calisma klasoru
import json,subprocess,time,multiprocessing as mp
K=CAL;import numpy as np
SR=24000;HED=-17.0
def seviye(x):
    n=len(x)//480
    if n<2:return -60.
    p=(x[:n*480].reshape(n,480)**2).mean(1);a=p[p>p.max()*1e-4*4];return 10*np.log10(a.mean()+1e-12)
def isle(x,tek):
    x=x.astype(np.float32)/32768;m=np.abs(x).max()
    if m<.01:return None
    # 10 ms'lik pencerelerle bas ve sondaki sessizligi bul
    w=240;n=len(x)//w;e=np.abs(x[:n*w]).reshape(n,w).max(1);a=np.where(e>m*.02)[0];b=max(0,a[0]*w-int(.05*SR));c=min(len(x),(a[-1]+1)*w+int((.14 if tek else .3)*SR));y=x[b:c].copy()
    g=10**((HED-seviye(y))/20);y*=min(g,.93/np.abs(y).max());f=int(.006*SR);y[:f]*=np.linspace(0,1,f);f=min(len(y)//3,int(.04*SR));y[-f:]*=np.linspace(1,0,f)
    ek=(c-(a[-1]+1)*w);lazim=int((.14 if tek else .3)*SR)-ek
    return np.concatenate([y,np.zeros(lazim,np.float32)]) if lazim>0 else y
def kodla(a):
    k,v,y,f=a;os.makedirs(os.path.dirname(f),exist_ok=True)
    r=subprocess.run(['ffmpeg','-v','error','-y','-f','s16le','-ar','24000','-ac','1','-i','-','-c:a','libmp3lame','-b:a','32k','-map_metadata','-1','-id3v2_version','0','-write_xing','0',f],input=(y*32767).astype('<i2').tobytes(),capture_output=True);return r.returncode
def parca(a):
    n,cik,kel=a;X=json.load(open(K+'ham/%d.json'%n));H=np.memmap(K+'ham/%d.i16'%n,dtype='<i2',mode='r');o=[0,0,0.]
    for k,v,b,l,tek,_ in X:
        if tek and v!=kel:continue
        y=isle(np.array(H[b:b+l]),tek)
        if y is None or kodla((k,v,y,cik+k[-1]+'/'+k+'.mp3')):o[1]+=1;continue
        o[0]+=1;o[2]+=len(y)/SR
    return o
if __name__=='__main__':
    t=time.time();cik=sys.argv[1].rstrip('/')+'/';kel=sys.argv[2] if len(sys.argv)>2 else 'sm3'
    with mp.Pool(4) as p:R=p.map(parca,[(n,cik,kel) for n in range(4)])
    print('dosya',sum(r[0] for r in R),'bos/hatali',sum(r[1] for r in R),'%.2f saat'%(sum(r[2] for r in R)/3600),'%.0f sn'%(time.time()-t))
