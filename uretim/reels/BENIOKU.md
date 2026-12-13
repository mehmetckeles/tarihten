# Uzun Reels (2–2,5 dk, dikey 1080×1920)

Bölüm 13 "Tankın Altındaki Kap" için kuruldu (13 Aralık 2026). Fragman kalıbının (uretim/fragman, d18) uzun hâli; görsel dil aynı.

- Ses yeniden seslendirilmez: bölümün kendi ses dosyalarından (sahne sesleri, ikinci sessiz) cümleler seçilir, her sahnenin ortam sesiyle yeniden karılır, sahneler arası çapraz geçiş, sonda fragmanın onaylı müziği; -14 LUFS.
- hizala.py: sessizlik tespiti + metinle eşleme, cümle zamanlarını verir.
- ses.py: hangi cümlelerin alınacağı SAH listesinde; zaman.json'u ve ses.wav'ı üretir.
- sahne.html: RAW (ekranlar ve cümle zamanları), kapak olarak sitedeki gravür (kapak.jpg).
- `python3 render.py still 44,80` kontrol kareleri, `python3 render.py video <süre>`.

## Bölüm 13 malzemeleri (uretim/reels/13)
- ses.mp3: 2:33'lük ses (bölümün kendi kayıtlarından seçilmiş cümleler + ortam sesi; 2:21'den sonra kapanış müziği), -14 LUFS.
- zaman.json: her cümlenin Reels içindeki başlangıç/bitiş saniyesi (soğuk açılış 2.4–33.25 arası, sahne.html'deki RAW'da).
- reels-13.mp4: podcast fragman diliyle yapılmış ilk sürüm (Instagram'daki Tarihten Köpekler serisinin görsel dili DEĞİL — seri formatıyla yeniden giydirilecek).
