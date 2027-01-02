# sureler.py klasor : her satirin kayit suresini ak.html'deki NAD tablosuna yazar (sure cubugu dogru ilerlesin)
import os,sys
DEPO=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..'))+'/';CAL=os.environ.get('ARSES',os.path.join(os.path.expanduser('~'),'arapca_ses'))+'/'  # CAL: depo disinda calisma klasoru
import json,re
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from hazir import nrm,fnv
ns={'nrm':nrm,'fnv':fnv}
ks,ak=(sys.argv[1] if len(sys.argv)>1 else DEPO+'ses/ar').rstrip('/')+'/',DEPO+'ak.html';t=open(ak,encoding='utf-8',newline='').read();i=t.index('const D=[{"id": 201');D=json.JSONDecoder().raw_decode(t[i+8:])[0]
def b36(n):
    s='0123456789abcdefghijklmnopqrstuvwxyz';return s[n//36]+s[n%36]
def sure(f):return max(1,round(os.path.getsize(f)*8/32000*10))  # 32 kbit sabit hiz
O={};yok=0
for d in D:
    r=''
    for l in d['L'].split('\n'):
        k=ns['fnv'](ns['nrm'](l.split('|')[1]));f=ks+k[-1]+'/'+k+'.mp3'
        if os.path.exists(f):r+=b36(min(1295,sure(f)))
        else:r=None;yok+=1;break
    if r:O[d['id']]=r
t,n=re.subn(r'const NAD=\{[^}]*\};','const NAD={'+','.join('%d:"%s"'%x for x in O.items())+'};',t);assert n==1
open(ak,'w',encoding='utf-8',newline='').write(t);print('diyalog',len(O),'eksik',yok,'tablo',sum(len(v) for v in O.values()),'harf')
