# ENESLER VERSE soru kaynagi: ak.html (diyaloglar D, alistirmalar EX) + soz.json -> verse/<seviye>.json
# Sorulari js/verse.js her yarismada bu kaynaktan yeniden kurar.
# Calistir: python3 araclar/verse_havuz.py   (metin ya da sozluk degisince)
import json,re,collections
s=open('ak.html',encoding='utf-8').read();J=json.JSONDecoder()
D=J.raw_decode(s[s.find('const D=')+8:])[0]
i=s.find('const EX={"201"');EX=J.raw_decode(s[i+9:])[0]
Z=json.load(open('soz.json',encoding='utf-8'))
H=re.compile('[\u064B-\u0652\u0670\u0640]');PN=re.compile('[،؛؟!.:«»"“”()\\-–…]')
bare=lambda w:H.sub('',PN.sub('',w)).strip()
norm=lambda w:re.sub('[أإآٱ]','ا',bare(w))
SZ=[];FM=collections.defaultdict(set)
for n,l in enumerate(Z['l'].split('\n')):
    p=l.split('|');SZ.append((p[0],p[1],Z['t'][int(p[2])]))
    for f in p[3].split():FM[f].add(n)
def lem(w):
    w=PN.sub('',w).strip()
    if w in Z['h']:return Z['h'][w]
    q=FM.get(bare(w),());return next(iter(q)) if len(q)==1 else None
LV=['A0','A1','A2','B1','B2','C1']
T=[]
for d in D:
    L=[l.split('|') for l in d['L'].split('\n') if l.count('|')>=2]
    T.append(dict(id=d['id'],lv=d['lv'],t=d['t'],ds=d['ds'],L=[(a.strip(),b.strip(),c.strip()) for a,b,c in (x[:3] for x in L)],ex=EX.get(str(d['id']),{})))
mean=lambda m:{x.strip().lower() for x in re.split('[,;/]',re.sub(r'\([^)]*\)','',m)) if x.strip()}
def zit():
    P='كَبِير صَغِير|جَدِيد قَدِيم|طَوِيل قَصِير|سَهْل صَعْب|قَرِيب بَعِيد|حَارّ بَارِد|جَمِيل قَبِيح|سَرِيع بَطِيء|كَثِير قَلِيل|قَوِيّ ضَعِيف|غَنِيّ فَقِير|ثَقِيل خَفِيف|لَيْل نَهَار|صَبَاح مَسَاء|دَاخِل خَارِج|فَوْقَ تَحْتَ|قَبْلَ بَعْدَ|أَمَامَ خَلْفَ|دَخَلَ خَرَجَ|فَتَحَ أَغْلَقَ|بَدَأَ اِنْتَهَى|بَاعَ اِشْتَرَى|سَأَلَ أَجَابَ|رَخِيص غَالٍ|سَعِيد حَزِين|صَيْف شِتَاء|شَمَال جَنُوب|شَرْق غَرْب|حَرْب سَلَام|نَجَاح فَشَل|أَوَّل أَخِير|وَاسِع ضَيِّق|نَظِيف وَسِخ|عَدُوّ صَدِيق|حَيَاة مَوْت|يَمِين يَسَار|سُؤَال جَوَاب|ذَهَبَ رَجَعَ|تَذَكَّرَ نَسِيَ|قَدِيم حَدِيث|عَامّ خَاصّ|سَلْبِيّ إِيجَابِيّ|مُمْكِن مُسْتَحِيل|بِدَايَة نِهَايَة|حَاضِر غَائِب|مَاضٍ مُسْتَقْبَل|ضَحِكَ بَكَى|نَامَ اِسْتَيْقَظَ|وَصَلَ غَادَرَ|زَادَ نَقَصَ|رَبِحَ خَسِرَ|فَرَح حُزْن|عِلْم جَهْل|حُلْو مُرّ|شَابّ شَيْخ'
    return [x.split() for x in P.split('|')]
KAL={'selam':('Biriyle karşılaştın ve selam vermek istiyorsun. Hangisini söylersin?',['السلام عليكم','صباح الخير','مساء الخير','مرحبا','اهلا وسهلا']),
'tesekkur':('Birine teşekkür etmek istiyorsun. Hangisini söylersin?',['شكرا','اشكرك','جزاك الله']),
'veda':('Ayrılırken vedalaşmak istiyorsun. Hangisini söylersin?',['مع السلامة','الى اللقاء','في امان الله']),
'rica':('Birinden kibarca bir şey rica ediyorsun. Hangisi uygundur?',['من فضلك','لو سمحت']),
'ozur':('Birinden özür dilemek istiyorsun. Hangisini söylersin?',['اسف','اعتذر','عذرا','المعذرة']),
'tanisma':('Yeni tanıştığın birine adını söylemek ya da sormak istiyorsun. Hangisi uygundur?',['ما اسمك','انا اسمي','تشرفت'])}
kat=lambda a:[c for c,(q,W) in KAL.items() if any(re.search('(^| )[وف]?'+w+'( |$)',' '.join(norm(a).split())) for w in W)]
PR={'في','من','الى','على','عن','مع'};TT_=['isim','fiil','sıfat','zarf'];onceki=set();tix={}
for n,z in enumerate(SZ):tix.setdefault(z[0],n)
kok=lambda v:{re.sub('^(وال|بال|فال|ال|لل|و|ب|ل|ف)','',norm(w))[:4] for w in v.split() if len(norm(w))>2}
df=collections.Counter()
for t in T:df.update({y for _,a,_ in t['L'] for w in a.split() for y in [lem(w)] if y is not None})
for lv in LV:
    W={};O=[];bu=set()
    for t in [t for t in T if t['lv']==lv]:
        L=[]
        for sp,a,tr in t['L']:
            ws=a.split();x=[lem(w) for w in ws];b=[norm(w) for w in ws];k=kat(a)
            for y in x:
                if y is not None:
                    bu.add(y)
                    if SZ[y][2] in TT_ and ' ' not in SZ[y][0] and len(SZ[y][1])<34:W[y]=[SZ[y][0],SZ[y][1],TT_.index(SZ[y][2]),0 if y in onceki else 1,df[y]]
            j=next((j for j in range(1,len(ws)-1) if b[j] in PR and not PN.sub('',ws[j]).startswith('مَن')),0)
            if not(j and x[0] is not None and SZ[x[0]][2]=='fiil' and 4<=len(ws)<=9 and not re.search('[،؟!]',a)):j=0
            L.append([sp,a,tr,[-1 if y is None or y not in W else y for y in x],k[0] if len(k)==1 and len(ws)<=11 else ('-' if k else ''),j])
        Q=[]
        for qa,qt,op,c in t['ex'].get('q',[]):
            A=kok(op[c]);S0=kok(qa);z=-1
            if A:
                m,z=max((len(A&kok(l[1]))/len(A)*2+len(S0&kok(l[1]))/max(1,len(S0)),z) for z,l in enumerate(t['L']))
                if len(A&kok(t['L'][z][1]))/len(A)<.6:z=-1
            Q.append([qa,qt,op,c,z])
        O.append(dict(id=t['id'],t=t['t'],ds=t['ds'],L=L,m=t['ex'].get('m',[]),q=Q,d=[x[:3] for x in t['ex'].get('t',[])]))
    Zt=[[tix[a],tix[b]] for a,b in zit() if a in tix and b in tix and (tix[a] in bu or tix[b] in bu)]
    for a,b in Zt:
        for y in(a,b):W.setdefault(y,[SZ[y][0],SZ[y][1],TT_.index(SZ[y][2]) if SZ[y][2] in TT_ else 0,0,df[y]])
    json.dump(dict(l=lv,T=O,W=W,z=Zt,s={c:v[0] for c,v in KAL.items()}),open('verse/%s.json'%lv.lower(),'w',encoding='utf-8'),ensure_ascii=False,separators=(',',':'))
    print(lv,len(O),'diyalog',len(W),'kelime',sum(w[3] for w in W.values()),'yeni',len(Zt),'zit');onceki|=bu
