# k_<sv>.txt + oz_<sv>.txt -> turkce/sozluk/k-<sv>.json (bicim) + turkce/dil/<l>/k-<sv>.json (anlam)
import json,sys,os,re
KARA=set('altıncı ikindi göre neden et diye birazdan bizce oysa kala alan alanı alanında gelin geline yazın yazı yazıyı yazıları yaz ata kala bakım dolma dizi açı yüzey sürü biri birisi birer birden biraz'.split())
B='../../turkce/';LS='en zh hi es fr ar bn pt ru ur'.split()
d=json.load(open('lem.json'));F,R=d['F'],d['R'];SV=['a0','a1','a2','b1','b2','c1']
low=lambda w:w.replace('I','ı').replace('İ','i').lower()
bic={};an={l:{} for l in LS};LEM={}
for a in('a0','a1'):
    q=json.load(open(B+'sozluk/%s.json'%a));bic.update(q['bicim']);
    for k in q['kelime']:LEM.setdefault(low(k),k)
for sv in SV:
    if not os.path.exists('k_%s.txt'%sv):break
    b={};A={l:{} for l in LS};acik={}
    for n,x in enumerate(open('k_%s.txt'%sv,encoding='utf-8')):
        p=x.rstrip('\n').split('|')
        if len(p)!=11:print(sv,n+1,'SUTUN',len(p),x[:80]);continue
        h,_,f=p[0].partition('=');h=h.strip()
        for l,v in zip(LS,p[1:]):
            if not v.strip():print(sv,n+1,'BOS',l)
            A[l][h]=v.strip()
        LEM[low(h)]=h
        for w in f.split(','):
            if w:
                if w not in F:print(sv,'yok bicim',h,w)
                acik[w]=h
    oz=set(open('oz_%s.txt'%sv,encoding='utf-8').read().split())
    for w in oz:
        if w not in F:print('oz yok',w)
    eks=[]
    for w in F:
        if w in bic:continue
        if w in acik:b[w]=acik[w];continue
        if w in oz:b[w]=0;continue
        c=[w]+[low(a) for a,_ in R[w]]
        if F[w][1].lower()>sv and (F[w][2]==F[w][0] or len({x for x in c[1:]}-{w})>1):continue
        h=next((LEM[a] for a in c if a in LEM),None)
        if h is None:h=next((LEM[a.replace('â','a').replace('î','i').replace('û','u')] for a in c if a.replace('â','a').replace('î','i').replace('û','u') in LEM),None)
        if h is not None and F[w][1].lower()>sv and (w in KARA or re.search(r'(l[ıiuü][kğ]|[cç][ıiuü]|l[ıiuü]|s[ıiuü]z|sel|sal)',w[max(2,len(low(h).replace('mek','').replace('mak',''))-1):])):continue
        if h is not None:b[w]=h
        elif F[w][1].lower()<=sv:eks.append(w)
    bic.update(b)
    print(sv,'kelime',len(A['en']),'bicim',len(b),'EKSIK',len(eks),' '.join(eks))
    if '-y' in sys.argv:
        json.dump(b,open(B+'sozluk/k-%s.json'%sv,'w',encoding='utf-8'),ensure_ascii=False,separators=(',',':'))
        for l in LS:json.dump(A[l],open(B+'dil/%s/k-%s.json'%(l,sv),'w',encoding='utf-8'),ensure_ascii=False,separators=(',',':'))
        if '-g' in sys.argv:print({w:h for w,h in b.items() if w not in acik and h and low(h)!=w and F[w][1].lower()>sv})
SAY={}
for w in F:SAY.setdefault(F[w][1],[0,0]);SAY[F[w][1]][0]+=1;SAY[F[w][1]][1]+=w in bic
print(SAY)
