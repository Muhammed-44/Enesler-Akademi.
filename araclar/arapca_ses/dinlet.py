# dinlet.py klasor satir|kelime kac : kayitlari Arapca tanimaya dinletir, metinle karsilastirir, en kotuleri listeler
# Deepgram anahtari gerekir (ortam anahtari istege kendisi ekler); dosyada anahtar YOK
import os,sys
DEPO=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..'))+'/';CAL=os.environ.get('ARSES',os.path.join(os.path.expanduser('~'),'arapca_ses'))+'/'  # CAL: depo disinda calisma klasoru
import json,random,subprocess,re,time,concurrent.futures as cf
DIL='ar'
def n(t,kat=0):
    t=re.sub('[\u064B-\u0652\u0670\u0640]','',t);t=re.sub('[أإآٱ]','ا',t).replace('ى','ي').replace('ة','ه').replace('ؤ','و').replace('ئ','ي').replace('ء','');t=re.sub('[^\u0621-\u064A ]',' ',t)
    if kat:t=t.translate(str.maketrans('صطضظذثحخقعغ','ستدززسههكاك'))
    return re.sub(r'\s+',' ',t).strip()
def ed(a,b):
    p=list(range(len(b)+1))
    for i,x in enumerate(a,1):
        q=[i]
        for j,y in enumerate(b,1):q.append(min(p[j]+1,q[-1]+1,p[j-1]+(x!=y)))
        p=q
    return p[-1]
def dinle(f):
    if not os.path.exists(f):return None
    r=subprocess.run(['curl','-sS','-f','-m','60','--retry','2','-X','POST','https://api.deepgram.com/v1/listen?model=nova-3&language=%s&mip_opt_out=true'%DIL,'-H','Content-Type: audio/mpeg','--data-binary','@'+f],capture_output=True)
    if r.returncode:return 'HATA '+r.stderr.decode()[:150]
    return json.loads(r.stdout)['results']['channels'][0]['alternatives'][0]['transcript']
ks,tur,kac=sys.argv[1].rstrip('/')+'/',sys.argv[2],int(sys.argv[3]);J=json.load(open(CAL+'is.json'));A=J['ana'];V={j['k']:j['v'] for j in reversed(J['is'])}
T=[k for k in dict.fromkeys(j['k'] for j in J['is'] if j['t']==(tur=='kelime')) if os.path.exists(ks+k[-1]+'/'+k+'.mp3')]
if kac and kac<len(T):random.seed(5);T=random.sample(T,kac)
t0=time.time()
def b(k):
    r=dinle(ks+k[-1]+'/'+k+'.mp3');return k,r
with cf.ThreadPoolExecutor(12) as p:R=dict(p.map(b,T))
H=[k for k in R if R[k] is None or R[k].startswith('HATA')];S=[]
for k in R:
    if k in H:continue
    a,g=n(A[k]),n(R[k]);w=len(a.split());S.append((ed(a.split(),g.split()),w,ed(a,g),len(a),k,g))
W=sum(x[1] for x in S);C=sum(x[3] for x in S);print(tur,len(S),'istek hatasi',len(H),(R[H[0]] if H else ''),'%.0f sn'%(time.time()-t0))
if W:print('dogru soz %%%.1f  harf hatasi %%%.1f  kusursuz kayit %%%.0f'%(100-100*sum(x[0] for x in S)/W,100*sum(x[2] for x in S)/C,100*sum(x[2]==0 for x in S)/len(S)))
for v in sorted(set(V[x[4]] for x in S)):
    q=[x for x in S if V[x[4]]==v];print('  %-5s %4d kayit  soz %%%.1f  harf hatasi %%%.1f'%(v,len(q),100-100*sum(x[0] for x in q)/sum(x[1] for x in q),100*sum(x[2] for x in q)/sum(x[3] for x in q)))
S.sort(key=lambda x:-x[2]/max(1,x[3]));json.dump([[x[4],V[x[4]],A[x[4]],x[5],x[2]/max(1,x[3])] for x in S],open(CAL+'dinle_%s.json'%tur,'w'),ensure_ascii=False)
for x in S[:int(os.environ.get('KOTU','25'))]:print('%3d%% %s %s\n      metin: %s\n      duyulan: %s'%(100*x[2]/max(1,x[3]),x[4],V[x[4]],n(A[x[4]]),x[5]))
