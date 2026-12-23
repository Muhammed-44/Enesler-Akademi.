# Arapca Okuma Kutuphanesi'ndeki (ak.html) 92 diyalogun Turkcesinden turkce/kitap/ dosyalarini uretir.
import json,re,os
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
s=open('ak.html',encoding='utf-8').read();dec=json.JSONDecoder()
D,_=dec.raw_decode(s[s.index('const D=[')+8:]);SPK,_=dec.raw_decode(s[s.index('SPK={"201"')+4:])
H=re.compile('[\u064B-\u0652\u0670\u0640]')
# ogrenilen dil olarak gecen "Arapca" -> "Turkce" (id, satir)
UY={(201,14),(206,13),(207,10),(207,12),(214,0),(214,14),(214,15),(215,7),(219,6)}
os.makedirs('turkce/kitap',exist_ok=True);L=[];eks=set()
for d in D:
    m=SPK.get(str(d['id']),{});c=[];n=0
    for i,l in enumerate(d['L'].split('\n')):
        k,a,t=l.split('|');h=H.sub('',k)
        kk=m.get(k) or m.get(h) or {'بلال':'Bilal','سلاوات':'Salavat','إسلام':'İslam'}.get(h)
        if not kk:eks.add((d['id'],h));kk=''
        t=re.sub(r'\. A$','.',t)
        if (d['id'],i) in UY:t=t.replace('Arapça da','Türkçe de').replace('Arapça','Türkçe');a=a.replace('الْعَرَبِيّ','التُّرْكِيّ').replace('عَرَبِيّ','تُرْكِيّ')
        if (d['id'],i)==(201,16):t='Evet, içinde kolay metinler var.';a='نَعَمْ، فِيهِ نُصُوصٌ سَهْلَةٌ.'
        n+=len(re.findall(r"[^\W\d_]+(?:['’][^\W\d_]+)?",t));c.append({'k':kk,'t':t,'ar':a})
    ds=d['ds'].replace('Arapça kitapları','kitaplar') if d['id']==201 else d['ds'].replace('Arapça ödev','Türkçe ödev') if d['id']==214 else d['ds']
    L.append({'id':d['id'],'lv':d['lv'],'ad':d['t'],'konu':d['c'],'oz':ds,'kel':n,'sat':len(c)})
    open('turkce/kitap/%d.json'%d['id'],'w',encoding='utf-8').write(json.dumps({'c':c},ensure_ascii=False,indent=0)+'\n')
open('turkce/kitap/liste.json','w',encoding='utf-8').write(json.dumps(L,ensure_ascii=False,indent=0)+'\n')
print(len(L),'metin; adi bulunamayan:',sorted(eks))
