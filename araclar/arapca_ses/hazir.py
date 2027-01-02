# hazir.py : kaydedilecek butun satir ve kelimeler -> CAL/is.json (k: dosya adi, v: ses, s: hiz, i: simge, b: vurgu)
# Yeni konusan eklenince adini harekesiz olarak sesler.json'a yaz (ayni diyalogdaki kisiye verilmeyen bir ses)
import os,sys
DEPO=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..'))+'/';CAL=os.environ.get('ARSES',os.path.join(os.path.expanduser('~'),'arapca_ses'))+'/'  # CAL: depo disinda calisma klasoru
import json,re,collections
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import seslet as s
def nrm(t):
    t=re.sub('[^\u0621-\u063a\u0641-\u0652\u0670\u0671\u067eA-Za-z0-9]',' ',t.replace('\u0640',''))
    t=re.sub('[\u064b-\u0652]{2,}',lambda m:''.join(sorted(m.group(0),key=lambda c:(c!='\u0651',c))),t);return re.sub(' +',' ',t).strip()
def fnv(t):
    h=2166136261
    for c in t:h=((h^ord(c))*16777619)&0xffffffff
    o='';b='0123456789abcdefghijklmnopqrstuvwxyz'
    while h:o=b[h%36]+o;h//=36
    return o or '0'
SES=json.load(open(DEPO+'araclar/arapca_ses/sesler.json',encoding='utf-8'));AD=lambda w:re.sub('[\u064b-\u0652\u0670]','',w)
def diyalog():
    t=open(DEPO+'ak.html',encoding='utf-8').read();D=json.JSONDecoder().raw_decode(t[t.index('const D=[{"id": 201')+8:])[0]
    return [(d['id'],d['lv'],[l.split('|') for l in d['L'].split('\n')]) for d in D]
HIZ={'A0':.9,'A1':.93,'A2':.97};IS=[];ANA={};cak=[]
def ekle(met,v,hz,tek):
    n=nrm(met);h=fnv(n)
    if h in ANA:
        if ANA[h]!=n:cak.append((ANA[h],n))
        return
    if tek:
        L=[]
        for j,w in enumerate(n.split()):
            p,vs=s.kelime(s.hazirla(w).strip(),not L,False);p=s.kalin(p);L.append(p)
        sm=['<bos>'];vr=[0]
        for j,p in enumerate(L):
            if j:sm.append('<sp>');vr.append(0)
            u=s.vurgu(p);sm+=p;vr+=[int(i==u) for i in range(len(p))]
        sm+=['.','<eos>'];vr+=[0,0]
    else:sm,vr=s.cevir(met)
    if len(sm)<4 or len(sm)>500:print('ATLANDI',met,len(sm));return
    ANA[h]=n
    for x in(v if isinstance(v,list) else [v]):IS.append({'k':h,'v':x,'s':hz,'i':[s.ID[y] for y in sm],'b':vr,'t':int(tek)})
if __name__=='__main__':
    D=diyalog();W=collections.OrderedDict()
    for i,lv,L in D:
        for l in L:
            a=AD(l[0])
            if a not in SES:sys.exit('sesler.json icinde yok: %s (diyalog %s)'%(a,i))
            ekle(l[1],SES[a],HIZ.get(lv,1.0),False)
    for i,lv,L in D:
        for l in L:
            for w in l[1].split():
                if re.search('[\u0621-\u063a\u0641-\u064a]',w) and not re.search('[A-Za-z0-9]',w):W[nrm(w)]=1
    for x in json.load(open(DEPO+'soz.json',encoding='utf-8'))['l'].split('\n'):
        b=x.split('|')[0]
        if (re.search('[\u064b-\u0652\u0670]',b) or b in 'لا ما ها يا الآن آيا'.split()) and not re.search('[A-Za-z0-9]',b) and nrm(b):W[nrm(b)]=1
    # oyun kelimeleri (var W=[[..]]) ve gunun kelimesi (dvJs "w"). Gunun ayeti, hadisi ve dualar ALINMAZ: onlari yapay ses okumaz
    t=open(DEPO+'index.html',encoding='utf-8').read();L=re.findall('var W=\\[\\["[\u0621-\u0652].*?\\]\\]',t,re.S);i=t.index('<script id="dvJs">');m=re.search('"w":\\s*\\[\\[.*?\\]\\]',t[i:t.index('</script>',i)],re.S);assert L and m
    for w in re.findall('\\["([\u0621-\u0652\u0670 ]{2,40})",\\s*"',' '.join(L)+m.group(0)):
        if re.search('[\u064b-\u0652]',w):W[nrm(w)]=1
    for w in W:
        try:ekle(w,['sm3'],.88,True)
        except Exception as e:print('HATA',w,repr(e)[:90])
    os.makedirs(CAL,exist_ok=True);json.dump({'is':IS,'ana':ANA},open(CAL+'is.json','w'),ensure_ascii=False);print('satir',sum(len(L) for _,_,L in D),'anahtar',len(ANA),'is',len(IS),'cakisma',cak)
