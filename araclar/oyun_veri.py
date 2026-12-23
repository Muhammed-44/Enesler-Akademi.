#!/usr/bin/env python3
"""araclar/oyun/*.txt -> oyun/*.json   satır: kelime|anlam|cümle|çeviri|yasak1,yasak2,yasak3,yasak4"""
import json,os,re
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.makedirs(B+'/oyun',exist_ok=True)
for d in('kuran','turkce','edebiyat','ingilizce'):
    L=[];lv=''
    for n,s in enumerate(open(f'{B}/araclar/oyun/{d}.txt',encoding='utf-8'),1):
        s=s.strip()
        if not s:continue
        if s[0]=='#':lv=s[1:];continue
        p=s.split('|')
        if len(p)!=5:print('HATA',d,n,s);continue
        y=[a.strip() for a in p[4].split(',')]
        if len(y)!=4:print('YASAK',d,n,s)
        if d in('turkce','ingilizce'):
            k=p[0].lower()[:max(3,len(p[0])-2)]
            if k not in p[2].lower().replace('i̇','i') and d=='ingilizce':print('CUMLE',d,n,p[0],'/',p[2])
        L.append([lv,p[0],p[1],p[2],p[3],y])
    for l in dict.fromkeys(x[0] for x in L):
        g=[x for x in L if x[0]==l];m=[x[2] for x in g];t=[x[1] for x in g]
        if len(set(m))<len(m) or len(set(t))<len(t):print('TEKRAR',d,l,[x for x in m+t if (m+t).count(x)>1])
    json.dump(L,open(f'{B}/oyun/{d}.json','w',encoding='utf-8'),ensure_ascii=False,separators=(',',':'))
    from collections import Counter;print(d,len(L),dict(Counter(x[0] for x in L)))
