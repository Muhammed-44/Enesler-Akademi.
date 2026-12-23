# edebiyat_sozluk.txt (bicim|yalin|anlam) -> turkce/edebiyat/sozluk.json ; metindeki zor kelimeler icin
import json
o={}
for x in open('araclar/edebiyat_sozluk.txt',encoding='utf-8'):
    b,y,a=x.strip().split('|');o[b]=[y,a]
json.dump(o,open('turkce/edebiyat/sozluk.json','w',encoding='utf-8'),ensure_ascii=False,separators=(',',':'))
print(len(o))
