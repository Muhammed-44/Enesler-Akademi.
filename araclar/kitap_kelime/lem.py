import json,re,collections,time,logging,sys
logging.disable(logging.CRITICAL)
B='../../turkce/'
low=lambda w:w.replace('I','ı').replace('İ','i').lower()
RX=r"[A-Za-zÇĞİÖŞÜçğıöşüâîû]+(?:'[a-zçğıöşü]+)?"
bic={}
for a in('a0','a1'):bic.update(json.load(open(B+'sozluk/%s.json'%a))['bicim'])
F={};O={}
L=json.load(open(B+'kitap/liste.json'))
for x in L:
    for l in json.load(open(B+'kitap/%d.json'%x['id']))['c']:
        for m in re.finditer(RX,l['t']):
            w=low(m.group());
            if w in bic:continue
            f=F.setdefault(w,[0,x['lv'],0]);f[0]+=1
            if m.start()and m.group()[0].isupper():f[2]+=1
            O.setdefault(w,l['t'])
import zeyrek
z=zeyrek.MorphAnalyzer();t=time.time();R={}
for w in F:
    if time.time()-t>100:print('SURE',len(R));break
    r=[]
    try:
        for p in z.analyze(w.replace("'",''))[0]:r.append((p.lemma,p.pos))
    except Exception:pass
    R[w]=list(dict.fromkeys(r))
json.dump({'F':F,'O':O,'R':R},open('lem.json','w'),ensure_ascii=False)
print(len(F),len(R),time.time()-t,'bos',sum(1 for w in R if not R[w] or R[w][0][0]=='Unk'),'ozel',sum(1 for w in F if F[w][2]==F[w][0]))
one=collections.Counter()
for w in R:
    if R[w]:one[sorted(set(a for a,b in R[w]),key=len)[-1]]+=1
print('yaklasik yalin',len(one));print([(w,R[w]) for w in list(R)[:25]])
