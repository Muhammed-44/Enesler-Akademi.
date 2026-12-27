# fonts/naskh-ar.woff2: seddeli harfte esre ve iki esre harfin ALTINDA dursun (Turkce Elif Ba ve mushaf yazimi).
# Yazi tipi sedde+esre'yi tek sekil yapip harfin ustune koyuyordu; o dort birlesme kuralini kaldirir.
# Gerekir: fonttools, brotli.   python3 araclar/yazi_sedde.py
import os,sys
from fontTools.ttLib import TTFont
F=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','fonts','naskh-ar.woff2')
f=TTFont(F);n=0
for l in f['GSUB'].table.LookupList.Lookup:
    for st in l.SubTable:
        st=getattr(st,'ExtSubTable',st)
        if not hasattr(st,'ligatures'):continue
        for a in list(st.ligatures):
            k=[q for q in st.ligatures[a] if q.LigGlyph not in('uni06510650','uni0651064D')]
            n+=len(st.ligatures[a])-len(k)
            if k:st.ligatures[a]=k
            else:del st.ligatures[a]
if n:f.flavor='woff2';f.save(F)
print('kaldirilan kural',n)
