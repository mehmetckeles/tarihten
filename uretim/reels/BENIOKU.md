# Uzun Reels (2–2,5 dk, dikey 1080×1920)

Bölüm 13 "Tankın Altındaki Kap" için kuruldu (13 Aralık 2026). Fragman kalıbının (uretim/fragman, d18) uzun hâli; görsel dil aynı.

- Ses yeniden seslendirilmez: bölümün kendi ses dosyalarından (sahne sesleri, ikinci sessiz) cümleler seçilir, her sahnenin ortam sesiyle yeniden karılır, sahneler arası çapraz geçiş, sonda fragmanın onaylı müziği; -14 LUFS.
- hizala.py: sessizlik tespiti + metinle eşleme, cümle zamanlarını verir.
- ses.py: hangi cümlelerin alınacağı SAH listesinde; zaman.json'u ve ses.wav'ı üretir.
- sahne.html: RAW (ekranlar ve cümle zamanları), kapak olarak sitedeki gravür (kapak.jpg).
- `python3 render.py still 44,80` kontrol kareleri, `python3 render.py video <süre>`.
