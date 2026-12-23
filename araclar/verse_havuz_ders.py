# araclar/verse_ders/*.txt -> verse/d/<ders>.json   satir: k|kavram|tanim (dort tur soru uretir) ya da z[tur]|soru|...   (tur: yok=coktan secmeli ?=acik uclu ==eslestirme !=dogru/yanlis >=siralama)
import glob,hashlib,json,os,sys,re
os.makedirs('verse/d',exist_ok=True);H=[];OZ={}
for f in sorted(glob.glob('araclar/verse_ders/*.txt')):
    ad=os.path.basename(f)[:-4];C={};b=None;gor={};kv={}
    for n,l in enumerate(open(f,encoding='utf-8'),1):
        l=l.strip()
        if not l:continue
        if l[0]=='#':b=l[1:].strip();C.setdefault(b,[]);continue
        p=[x.strip() for x in l.split('|')];m=re.fullmatch(r'([123])([?=!>]?)',p[0])
        if p[0]=='k':
            if b is None or len(p)!=3 or len(p[1])>48 or len(p[2])>90:H.append('%s:%d kavram :: %s'%(ad,n,l));continue
            if p[1].lower() in kv and kv[p[1].lower()]!=b:H.append('%s:%d ayni kavram :: %s'%(ad,n,l))
            kv[p[1].lower()]=b;C[b].append([hashlib.md5(('k'+p[1]).encode()).hexdigest()[:8],0,'k',p[1],p[2]]);continue
        def h(s):H.append('%s:%d %s :: %s'%(ad,n,s,l[:90]))
        if not m or b is None:h('bicim');continue
        z,t=int(m[1]),m[2];q=p[1]
        if '|'.join(p[1:]) in gor:h('ayni soru (satir %d)'%gor['|'.join(p[1:])])
        gor['|'.join(p[1:])]=n
        if len(q)>300:h('uzun soru')
        if t=='':
            if len(p)!=6:h('sik sayisi %d'%(len(p)-2));continue
            if len({x if 'yaz' in q else x.lower() for x in p[2:]})!=4:h('ayni sik')
            r=[z,'',q,p[2:]]
        elif t=='?':
            if len(p)!=3:h('acik uclu alan');continue
            r=[z,'ac',q,[x.strip() for x in p[2].split('/')] if '//' not in p[2] else p[2].split('//')]
        elif t=='=':
            c=[x.split(':') for x in p[2:]]
            if len(c)!=3 or any(len(x)!=2 for x in c) or len({x[1] for x in c})!=3:h('eslestirme');continue
            r=[max(z,2),'es',q,[[a.strip(),d.strip()] for a,d in c]]
        elif t=='!':
            if len(p)!=4 or p[2] not in 'DY':h('dogru/yanlis');continue
            r=[z,'dy',q,1 if p[2]=='D' else 0,p[3]]
        else:
            if len(p)!=6 or len(set(p[2:]))!=4:h('siralama');continue
            r=[max(z,2),'si',q,p[2:]]
        if any(len(str(x))>110 for x in p[2:]):h('uzun secenek')
        C[b].append([hashlib.md5('|'.join(p[1:]).encode()).hexdigest()[:8]]+r)
    for k in C:
        if not re.fullmatch(r'(9|10|11|12)\.[12]|A[0-2]|B[12]|C1',k):H.append(ad+' bolum '+k)
    json.dump(C,open('verse/d/%s.json'%ad,'w',encoding='utf-8'),ensure_ascii=False,separators=(',',':'))
    OZ[ad]={k:len(v) for k,v in C.items()}
for a in OZ:print(a,sum(OZ[a].values()),OZ[a])
print('\n'.join(H) or 'hata yok')
