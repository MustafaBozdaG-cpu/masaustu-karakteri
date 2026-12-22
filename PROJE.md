# Masaüstü Karakteri

Mac masaüstünde yaşayan küçük, 3B Claude Code karakteri. İkinci Beyin'in masaüstündeki hâli: gezer, hareketler yapar ve dışarıdaki havaya göre davranır.

**Durum (22 Aralık 2026):** Tasarım aşaması. 3B taslak hazırlandı, uygulamanın yapımına başlanmadı. Yapım Mustafa'nın onayıyla başlayacak.

## Kesinleşenler

- **Görünüm:** Gerçek 3B. Turuncu, köşeleri hafif yuvarlak blok gövde; küt kollar; dördü önde, dördü arkada sekiz kısa bacak; kabartma siyah `> <` gözler.
- **Referans:** MakerWorld'deki "Claude Code Mascot" 3B baskı modelinin fotoğrafı.
- **Boyut:** Dock'taki uygulama simgelerinden biraz küçük.
- **Hava efektleri:** Animasyon filmi havasında. Güneş ya da bulut hemen karakterin tepesinde durur; yağmur bütün ekrana değil, yalnızca karakterin üstündeki alana yağar.
- **Güneşli hava:** Dock'un kenarına geçer, şemsiyesini getirip açar ve güneşlenir.
- **Yağmurlu hava:** Şemsiyesiyle bekler.

## Taslaktaki öneriler

| Durum | Ne yapar |
|---|---|
| Güneşli | Kırmızı-beyaz şemsiye açılır, güneş gözlüğüyle şezlonga uzanır, yanında içeceği durur |
| Yağmurlu | Sarı-mavi şemsiyeyle dolaşır, sonra durup bekler; damlalar şemsiyeden seker, yerde su birikir |
| Karlı | Bere ve atkı takar, kardan adam yapar |
| Gece | Uyku şapkasıyla battaniyesinde uyur, tepesinde ay durur |
| Diğer zamanlar | Yürür, zıplar, kendi çevresinde döner, dans eder, el sallar |

İlk çizimde gösterilen, 3B taslakta henüz olmayanlar: esneme, Dock'un arkasından bakma, kod yazma, fareyle taşınma.

## Karar bekleyenler

Karar verilmezse "öneri" sütunuyla ilerlenecek.

| # | Soru | Öneri |
|---|---|---|
| 1 | Gözler hep `> <` mi kalsın, ruh hâline göre değişsin mi? | Değişsin: neşeliyken `> <`, bakınırken açık, uyurken çizgi |
| 2 | Nerede gezsin? | Dock'un üstü ve ekranın altı; çalışırken önüne çıkmasın |
| 3 | Ne kadar hareketli olsun? | Sakin: çoğunlukla dursun, arada bir hareket yapsın |
| 4 | İkinci Beyin'le ne yapsın? | Sağ tıkla Beyin'i açsın; görevler ekranda görünmesin |
| 5 | Hava hangi şehirden gelsin? | Sabit Bursa; konum izni istemez |
| 6 | Gece yağmur yağarsa? | Uyusun, tepesinde yağmur bulutu dursun |
| 7 | Ses olsun mu? | Olmasın |
| 8 | Mac açılınca kendiliğinden başlasın mı? | Hayır, menüden açılabilsin |
| 9 | Adı ne olsun? | Mustafa seçecek |

## Yapım planı

1. Karakteri ve hareketleri Mac'e özgü bir uygulama olarak yapmak.
2. Dock'un yerini ve boyutunu algılayıp karakteri oraya oturtmak. Boş alanlara tıklamayı engellememek.
3. Hava durumunu bağlamak: Open-Meteo, ücretsiz, hesap gerektirmez. Servise şehrin yaklaşık konumu gider.
4. Menü çubuğu simgesi: gizle, havayı elle dene, kapat.
5. Her havayı ve hareketi gerçek ekranda denemek; işlemci ve pil kullanımını ölçmek.

## Bilinen teknik bilgiler

- MacBook ekranı 1680 × 1050, Dock altta ve hep görünür, simge boyutu 57.
- Swift derleyicisi kurulu; uygulama bu Mac'te derlenebilir.
- Open-Meteo bu Mac'ten denendi, yanıt veriyor.
