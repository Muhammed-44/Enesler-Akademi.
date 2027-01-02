# seslet.py : harekeli Arapcayi ses birimlerine cevirir. Kendi kodum; indirilen hicbir kodu calistirmaz.
# Simge sirasi ve genel kurallar: tiny-voca-arabic belgeleri (Apache-2.0). Farklari: ellezi/elleti ailesi,
# "lam + vasl elifi" (el-ictihad), on ekli vasl (ve'stahdeme, bismi), iltiqa gibi kokler, on ekli haza/zalike/lakin.
import re,unicodedata
F,D,K,S,H='\u064e','\u064f','\u0650','\u0652','\u0651'
FN,DN,KN,A='\u064b','\u064c','\u064d','\u0670'
UN={F:'a',D:'u',K:'i'};TN={FN:'a',DN:'u',KN:'i'};VO={F,D,K,S,FN,DN,KN};MR=VO|{H,A}
CONS={"ء":"ʔ","أ":"ʔ","إ":"ʔ","ؤ":"ʔ","ئ":"ʔ","ب":"b","ت":"t","ث":"θ","ج":"dʒ","ح":"ħ","خ":"x","د":"d","ذ":"ð","ر":"r","ز":"z","س":"s","ش":"ʃ","ص":"sˤ","ض":"dˤ","ط":"tˤ","ظ":"ðˤ","ع":"ʕ","غ":"ɣ","ف":"f","ق":"q","ك":"k","ل":"l","م":"m","ن":"n","ه":"h","و":"w","ي":"j","ة":"t"}
SUN=set("تثدذرزسشصضطظلن");EMP={"sˤ","dˤ","tˤ","ðˤ","q","lˤ"};BACK={"x","ɣ","r"}
V=["a","i","u","aː","iː","uː","ɑ","ɑː"];LONG={"aː","iː","uː","ɑː"};KIS={"aː":"a","iː":"i","uː":"u","ɑː":"ɑ"}
SYM=['<pad>','<bos>','<eos>','<sp>','<unk>',',','.','?','!',';',':','…','b','d','dʒ','dˤ','f','h','j','k','l','lˤ','m','n','q','r','s','sˤ','t','tˤ','w','x','z','ð','ðˤ','ħ','ɣ','ʃ','ʔ','ʕ','θ','a','i','u','aː','iː','uː','ɑ','ɑː'];ID={s:i for i,s in enumerate(SYM)}
NK={'،':',',',':',','.':'.','؟':'?','?':'?','!':'!','؛':';',':':':','–':','}
ISIM=('اسم','ابن','ابنة','اثن','امرأ','امرؤ')
# bastaki harf + elif + cezm vasl degil, gercek uzun a (yabanci adlar)
UZUN_A=('كاشغر','باشقير','بارك','فارس','كارت','لاند','بانك','كازان','باتيغ','كارل','باشكورد','وان','بايت','كالتا','كاه','كامغال','بايكونور','كارباز')
PAUSE_TUT=re.compile('^[وف]?(هو|هي|أنت|نحن)$')
def duz(t):
    t=unicodedata.normalize('NFC',t)
    # lam-elif bitisik harfinde kaymis isaretler: l + iki hareke + isaretsiz elif
    def f(m):
        a,b,e,son=m.group(1),m.group(2),m.group(3),m.group(4);x={a,b}
        if son:return 'ل'+son                       # elif kendi isaretini tasiyor, dokunma
        return m.group(0)
    def g(m):
        x=set(m.group(1));e=m.group(2);kalan=m.group(3)
        if len(x&VO)<2:return m.group(0)
        lam=F if kalan=='' or not re.match('[\u0621-\u064a]',kalan) else K
        o=(x&VO)-{lam}
        return 'ل'+(H if H in x else '')+lam+e+''.join(o)+kalan
    t=re.sub('ل(['+''.join(MR)+']{2,3})([أاإ])((?![' +''.join(MR)+'])[\u0621-\u064a]?)',g,t)
    return t
def hazirla(t):
    t=duz(t);t=t.replace('ـ','').replace('پ','ب').replace('A1','إِيهْ وَانْ').replace('إلْ','إِلْ').replace('آملُ','آمُلُ').replace('قَرَه ','قَرَا ')
    t=re.sub('م'+K+'ائ','م'+K+'ئ',t)                 # mi'e: elif okunmaz
    t=re.sub('[«»"“”()\']','',t);t=re.sub('\\s*[–—]\\s*','، ',t);t=t.replace('-',' ')
    return re.sub('\\s+',' ',t).strip()
def bol(t):
    p=re.split('([،,.؟?!؛:]+)',t);o=[]
    for i in range(0,len(p),2):
        a=p[i].strip();n=NK[p[i+1][0]] if i+1<len(p) else ''
        if a:o.append((a,n))
    return o
def harf(w):
    o=[]
    for c in w:
        if c in MR:
            if not o:raise ValueError('bassiz isaret '+w)
            o[-1][1].add(c)
        elif c in CONS or c in 'اىآٱ':o.append(('ا' if c=='ٱ' else c,set()))
        else:raise ValueError('taninmayan %r %s'%(c,w))
    for b,m in o:
        if len(m&VO)>1 or (S in m and H in m):raise ValueError('cakisan isaret '+w)
    for i,(b,m) in enumerate(o):                      # tenvin elifi: isaret onceki harfe
        if b in 'اى' and i and (FN in m or FN in o[i-1][1]):
            m.discard(FN);o[i-1][1].add(FN);m.add('destek')
    return o
def ses(m,d=None):
    if S in m:return None
    if A in m:return 'aː'
    return next((UN[x] for x in UN if x in m),d)
def hancer(k,g):                                       # yazilmayan uzun a
    def ek(i):
        if F in g[i][1] or not(g[i][1]&VO):g[i][1].add(A);g[i][1].discard(F)
    m=re.match('^([وفبكلس]{0,2})(هذا|هذه|هذان|هذين|هذي|هؤلاء|هكذا|ههنا|ذلك|ذلكم|ذلكما)$',k)
    if m:return ek(len(m.group(1)))
    m=re.match('^([وف]?)لكن(ه|ها|هم|هن|هما|ك|كم|نا|ني|ي)?$',k)
    if m and K in g[len(m.group(1))+1][1]:return ek(len(m.group(1)))
    m=re.match('^([وفبكل]?)أولئك$',k)
    if m:g[len(m.group(1))+1][1].add('sus');return ek(len(m.group(1))+2)
    m=re.match('^(.{0,4}?)(رحمن|سموات)$',k)
    if m:return ek(len(m.group(1))+2 if m.group(2)=='رحمن' else len(m.group(1))+1)
    m=re.match('^([وفبكل]{0,2}(?:ال)?)إله(ي|نا|كم|ه|ها|هم|ين)?$',k)
    if m:return ek(len(m.group(1))+1)
UYARI={}
def uyar(n,w):UYARI.setdefault(n,{}).setdefault(w,0);UYARI[n][w]+=1
def kelime(w,basta,sonda):
    """(ses birimleri, vasl mi)"""
    g=harf(w);k=''.join(b for b,_ in g);hancer(k,g);o=[];i=0;vasl=False
    # Allah lafzi
    m=re.match('^([وفبتلك]{0,2})(ا?)لله(م?)$',k)
    if m and len(g)>=3:
        n=len(m.group(1))
        if not m.group(2) and n==0:o+=['l','i','l','l','aː','h'];j=2        # lillah
        elif not m.group(2):
            for b,q in g[:n]:o+=[CONS[b],ses(q,'a')]
            o+=['l','i','l','l','aː','h'];j=n+2
        else:
            for b,q in g[:n]:o+=[CONS[b],ses(q,'a')]
            if n==0:
                vasl=True
                if basta:o+=['ʔ','a']
            o+=['l','l' if o and o[-1]=='i' else 'lˤ','aː','h'];j=n+3
        s=ses(g[j][1])
        if m.group(3):o+=['u','m','m']+([] if sonda else ['a'])
        elif s and not sonda:o.append(s)
        return o,vasl
    b=k;of=0
    if b[:1] in 'وف' and len(b)>3:of=1
    if b[of:of+1] in('ب','ك') and b[of+1:of+3]=='ال':of+=1
    def onek(n):
        for c,q in g[:n]:o.extend([CONS[c],ses(q,'i' if c in 'بل' else 'a')])
    durum=''
    if b[of:of+2]=='ال' and len(g)>of+2:
        la,sn=g[of+1][1],g[of+2];el=g[of][1]
        if el&{K,D}:durum=''
        elif H in la:durum='elle'
        elif sn[0]=='ا' and not sn[1]&MR and not la&{F}:durum='elvasl'
        elif la&{F,K,D}:durum='';uyar('ال harekeli lam',w)
        elif S in la and sn[0] in SUN and H not in sn[1]:durum='';uyar('iltiqa turu',w)
        else:durum='el'
        if durum:
            onek(of);vasl=of==0
            if vasl and basta:o+=['ʔ',ses(el,'a')]
            i=of+1
    if not durum:
        o.clear();vasl=False;of=1 if b[:1] in 'وف' and len(b)>3 and b[1:3]=='لل' else 0
        if b[of:of+2]=='لل' and len(g)>of+2 and g[of][1]&{K,F}:
            la,sn=g[of+1][1],g[of+2]
            if H in la:durum='elle'
            elif sn[0]=='ا' and not sn[1]&MR and not la&{F}:durum='elvasl'
            elif la&{F,K,D}:durum='';uyar('لل harekeli lam',w)
            else:durum='el'
            if durum:onek(of+1);i=of+1
            if durum=='elle':uyar('lille',w)
    if durum=='el':
        i+=1
        if g[i][0] in SUN:
            if H not in g[i][1]:uyar('gunes harfi seddesiz',w)
            g[i][1].add(H);g[i][1].discard(S)
        else:o.append('l')
    elif durum=='elvasl':uyar('el+vasl',w);o+=['l',ses(g[i][1]) or 'i'];i+=2
    elif not durum:
        o.clear();i=0;vasl=False
        m=re.match('^([وفبكلس]{0,2})ا(.)',b)
        if g[0][0]=='ا':
            vasl=True;i=1
            if basta:
                d='i'
                if not b.startswith(ISIM) and len(g)>2 and ((S in g[1][1] and D in g[2][1]) or(H in g[1][1] and D in g[1][1])):d='u';uyar('basta u',w)
                o+=['ʔ',ses(g[0][1],d)]
        elif m and m.group(1) and len(g)>len(m.group(1))+1:
            n=len(m.group(1));e,q=g[n][1],g[n+1]
            on=all(ses(x[1]) for x in g[:n])
            if on and not e&MR and 'destek' not in e:
                wsl=S in q[1] or(H in q[1] and q[0] in 'تدطذ' and not(q[1]&{S}) )
                if wsl and not b[n-1:].startswith(UZUN_A) and not b.startswith(UZUN_A):
                    uyar('on ekli vasl',w)
                    for c,q2 in g[:n]:o.extend([CONS[c],ses(q2)])
                    i=n+1
    N=len(g)
    while i<N:
        c,m=g[i];pr=o[-1] if o else '';son=i==N-1 or(i==N-2 and 'destek' in g[i+1][1])
        if 'sus' in m:i+=1;continue
        if c in 'اى':
            if 'destek' in m:pass
            elif pr in('a','ɑ'):o[-1]='aː'
            elif pr=='aː':pass
            elif c=='ا' and i==N-1 and i and g[i-1][0]=='و' and pr in('uː','w','u'):pass
            elif pr in('i','u','iː','uː'):uyar('elif '+pr+' sonrasi',w);o.append('aː')
            else:
                if pr and c=='ا':uyar('elif unsuz sonrasi',w)
                o.append('aː')
        elif c=='آ':o+=['ʔ','aː']
        elif c in 'وي' and not m&(VO-{S}|{H,A}) and pr=={'و':'u','ي':'i'}[c] and not(not m&{S} and not son and g[i+1][0]=='ا' and i+1<N-1):o[-1]=pr+'ː'
        else:
            if c=='ة' and son and(sonda and not(FN in m and k in ZARF) or not m&VO):
                if pr not in V:o.append('a')
                i+=1;continue
            x=CONS[c];o.append(x)
            if H in m:o.append(x)
            t=next((TN[z] for z in TN if z in m),None)
            if t:
                if son and sonda and not(t=='a' and k in ZARF):
                    if t=='a':o.append('aː')
                else:o+=[t,'n']
            else:
                s=ses(m)
                if s is None and not m&{S,H} and not son:uyar('isaretsiz harf',w)
                if s:
                    if son and sonda and s in('a','i','u') and not tut(k,g):pass
                    else:o.append(s)
        i+=1
    return o,vasl
# cumle sonunda da son sesi okunan kadina hitaplar (erkege hitaptan ayrilsin)
TUT=set()
TUT_AD='أَحْسَنْتِ شِئْتِ صَدَقْتِ أُوَافِقُكِ لَكِ دِرَاسَتُكِ لِعَرْضِكِ بَحْثِكِ رَأْيِكِ مَعَكِ'.split()
# durakta da -en okunan zarflar ve selamlar (gunluk fasih Arapcada sukran, ciddan, eydan)
ZARF=set('جدا أيضا تماما معا حقا شكرا كثيرا طبعا أولا ثانيا دائما جزيلا عفوا تقريبا عادة حسنا قليلا غدا مساء فعلا أصلا يمينا يسارا صباحا أبدا أحيانا ليلا نهارا مستقبلا جيدا رسميا سنويا يوميا شتاء صيفا مباشرة مرارا مرحبا أهلا سهلا وسهلا مثلا حاليا إلكترونيا يدويا عاطفيا مؤقتا قرونا ارتجالا نقلا أخيرا خاصة فجأة فورا هنيئا'.split())
def tut(k,g):
    if PAUSE_TUT.match(k):return True
    return ''.join(c+''.join(sorted(m&MR)) for c,m in g) in TUT
def vurgu(p):
    v=[i for i,x in enumerate(p) if x in V]
    if not v:return None
    h=[]
    for j,i in enumerate(v):
        c=max(0,(v[j+1]-i-2) if j+1<len(v) else len(p)-i-1);u=p[i] in LONG
        h.append((i,1 if not u and c==0 else 2 if u+c==1 else 3))
    if len(h)==1:return h[0][0]
    if h[-1][1]==3:return h[-1][0]
    if h[-2][1]>=2 or len(h)==2:return h[-2][0]
    return h[-3][0]
def kalin(p):
    o=list(p)
    for i,x in enumerate(o):
        if x in('a','aː') and((o[i-1] if i else '') in EMP|BACK or(o[i+1] if i+1<len(o) else '') in EMP):o[i]='ɑ' if x=='a' else 'ɑː'
    return o
HUM={'هم','أنتم','لكم','عليهم','بكم','منهم','كم','إليهم','فيهم','لهم'}
def cevir(t):
    """satir -> (simgeler, vurgu)"""
    sm,vr=['<bos>'],[0]
    for a,n in bol(hazirla(t)):
        L=[];ww=a.split()
        for j,w in enumerate(ww):
            p,vs=kelime(w,not L,j==len(ww)-1)
            if not p:continue
            if vs and L:
                e,q=L[-1]
                if q[-1] in KIS:q[-1]=KIS[q[-1]]
                elif q[-1] not in V:
                    y=''.join(c for c in e if c not in MR);q.append('u' if y in HUM else 'a' if y in('من','ومن') else 'i')
                if q[-1]=='i':p=['l' if x=='lˤ' else x for x in p]
            L.append((w,p))
        for j,(w,p) in enumerate(L):
            if j:sm.append('<sp>');vr.append(0)
            p=kalin(p);u=vurgu(p);sm+=p;vr+=[int(i==u) for i in range(len(p))]
        if L and n:sm.append(n);vr.append(0)
    sm.append('<eos>');vr.append(0);return sm,vr
def yaz(sm):return ''.join(sm).replace('<sp>',' ').replace('<bos>','').replace('<eos>','')

TUT.update(''.join(c+''.join(sorted(m&MR)) for c,m in harf(w)) for w in TUT_AD)
