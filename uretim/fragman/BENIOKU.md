# Bölüm fragmanı kalıbı (sosyal medya, dikey 1080×1920)

Bölüm 13 "Tankın Altındaki Kap" için kurulan ve onaylanan kalıp (11 Aralık 2026). Her yeni bölümde aynı düzen kullanılır.

Akış
1. Bölümün açılışı (soğuk açılış, ortam sesiyle) çalar; anlatılan cümleler ekrana kelime kelime, sesle eş zamanlı düşer (şarkı sözü ekranı gibi). Soldaki ince "kazı" çizgisinde bir nokta aşağı iner.
2. Bu sırada altta küçük bir çalar çubuğu durur: kapak (bölüm numarası), bölüm adı, "Târihten Köpekler · Bölüm N", duraklat düğmesi, ilerleyen çubuk. Dinlenen bir şey olduğu ilk saniyeden anlaşılır.
3. Anlatım bitince çalar, şarkı paylaşma ekranı gibi büyük bir karta dönüşür: büyük kapak (yıl · yer, bölüm adı), "Târihten Köpekler", "Bölüm N · Dinleniyor", süre, −15 / duraklat / +15. Bölümün müziği yavaşça girer.
4. Kapanış: site logosu (kare içinde amber "T" + "Tarihten Köpekler", "Köpekler" amber), "Kulaklığınızı takın, kazıya katılın.", "Dinlemek için mehmetcihatkeles.com". Görselde tam bağlantı verilmez; tam adres gönderi açıklamasına yazılır.

Kurallar
- Instagram'ın üstteki kullanıcı adı / "Orijinal ses" satırına ve alttaki açıklama alanına öğe konmaz (içerik y≈280–1470 arasında).
- Renkler: zemin #14120f, yazı #ece5d7, amber #d6a65e, soluk #a39a8a. Yazı tipi EB Garamond.
- Ses: bölümün karışımındaki açılış parçası + müziğin başı, çapraz geçişle; -14 LUFS.

Üretim
- sahne.html içinde RAW (cümleler ve ses zamanları), bölüm numarası/adı/yıl-yer/süre güncellenir. Zamanlar açılış sesinde silencedetect ile bulunur.
- ses.wav hazırlanır, sonra: `python3 render.py still 9.5,38` (kontrol kareleri) ve `python3 render.py video <süre>`.
