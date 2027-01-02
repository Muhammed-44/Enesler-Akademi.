# Bilge'nin site tanitiminin yedek kayitlarini uretir (Piper tr_TR-fahrettin-medium, CC0). Tanitimi normalde secili ses okur (dogal Emre'nin kayitlari: tur_emre.py).
# Kullanim: python3 -I araclar/tur_ses.py <seslerin klasoru>   (icinde fahrettin/ modeli; piper-tts ve ffmpeg gerekir)
# Yazi index.html'deki eaTour adimlariyla ayni anlamdadir; kisaltmalar okundugu gibi yazilir. Anahtar = adimin k alani = dosya adi.
# Bittiginde yazdigi surumu eaTour'daki TV degiskenine yaz.
import sys, os, subprocess, hashlib, concurrent.futures as cf
KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
METIN = {
 'merhaba': "Merhaba! Ben Bilge. Enesler Dil Akademisi'ne hoş geldin. Neyin nerede olduğunu kısaca göstereyim.",
 'menu': "Bütün bölümler bu menüde. Dokununca yandan açılır. Şimdi sırayla bakalım.",
 'panel': "Öğretmen Paneli. Sınıflarını buradan açar, sınıf kodunu paylaşır, ödev verir ve öğrencilerini takip edersin.",
 'masa': "Çalışma Masası. Günlük hedefin, çalışma listen ve odak sayacın burada.",
 'odev': "Ödevlerim. Öğretmeninin verdiği ödevler burada. Ödevi yapınca kendiliğinden tamamlanır.",
 'sohbet': "Sınıfın ve arkadaşların. Sınıf sohbetinde öğretmenin ve arkadaşlarınla yazışırsın. Arkadaşlarını dürtebilir ya da Kelime Düellosu'na çağırabilirsin.",
 'okuma': "Arapçaya Okuma Kütüphanesi'yle başla. Doksan iki sesli diyalog var. Kelimeye dokun, anlamını gör. Kaydettiklerin Kelime Bankası'nda birikir.",
 'kuran': "Kuran Akademisi. Kuranı mealiyle oku ve dinle, aradığın ayeti fihristte bul. Harfler için Elif Ba, kurallar için Tecvid, ezber için Dua ve Sureler var.",
 'ingilizce': "İngilizce Dil Akademisi. Başlangıçtan en ileri seviyeye kadar sesli metinler, kelimeler ve alıştırmalar. Dil bilgisi konuları gremır bölümünde.",
 'ceviri': "Çeviri. On bir dil arasında çevirir. Yazabilir, konuşabilir ya da fotoğraf çekebilirsin.",
 'oyun': "Oyunlar. Enesler Vörs'te bütün sınıf aynı anda yarışır. Tabu, Kaydır, Puan Çarkı ve Hafıza Kartları da burada.",
 'seri': "Günlük serin. Her gün bir kez seriye bas. Serin uzar, yirmi puan kazanırsın.",
 'bilge': "Bana sor. Takıldığın her yerde bu düğmeye dokun. Dersleri ve uygulamayı sorabilir, benimle sesli konuşabilirsin.",
 'ust': "Üst çubuk. Kare kod düğmesiyle başka bir cihazda hesabını açarsın. Yanındaki düğme temayı değiştirir. Profil resmin ayarlarını açar.",
 'bitti': "Hazırsın! İyi çalışmalar. Bu tanıtımı ve tanıtım kartlarını Profil ve Ayarlar'da, Tercihler sekmesinden yeniden açabilirsin.",
}
HIZ = {'fahrettin': 1.0}  # sure carpani: buyudukce yavas okur
def uret(ses, dizin):
    from piper import PiperVoice, SynthesisConfig
    v = PiperVoice.load(os.path.join(dizin, ses, 'tr_TR-%s-medium.onnx' % ses)); hz = v.config.sample_rate
    hedef = os.path.join(KOK, 'tour', ses); os.makedirs(hedef, exist_ok=True); ara = bytes(2 * int(.22 * hz))
    for k, y in METIN.items():
        x = ara.join(p.audio_int16_bytes for p in v.synthesize(y, SynthesisConfig(length_scale=HIZ[ses])))
        x = bytes(2 * int(.12 * hz)) + x + bytes(2 * int(.2 * hz))
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(hz), '-ac', '1', '-i', '-', '-af', 'loudnorm=I=-17:TP=-2:LRA=9', '-ar', '22050',
                        '-c:a', 'libmp3lame', '-b:a', '48k', '-map_metadata', '-1', os.path.join(hedef, k + '.mp3')], input=x, check=True)
    return ses
if __name__ == '__main__':
    with cf.ProcessPoolExecutor(2) as p: print(list(p.map(uret, HIZ, [sys.argv[1]] * len(HIZ))))
    h = hashlib.md5()
    for s in sorted(HIZ):
        for k in METIN: h.update(open(os.path.join(KOK, 'tour', s, k + '.mp3'), 'rb').read())
    print('surum', h.hexdigest()[:8])
