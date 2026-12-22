# Masaüstü Karakteri

Mac masaüstünde yaşayan küçük, 3B Claude Code karakteri. İkinci Beyin'in masaüstündeki hâli: gezer, ruh hâline göre davranır, sevilince tepki verir ve dışarıdaki havaya uyar.

**Durum (22 Aralık 2026):** Sürüm 1.0 çalışıyor.
**Kod:** GitHub'da gizli depo, `MustafaBozdaG-cpu/masaustu-karakteri`

## Kullanım

- **Açmak:** `Masaüstü Karakteri.app` dosyasına çift tıkla. İstersen Dock'a sürükleyip oradan aç.
- **Kapatmak, gizlemek:** Menü çubuğundaki küçük karakter simgesi.
- **Sevmek:** Fareyi üstünde ileri geri gezdir.
- **Tıklamak:** Ruh hâline göre tepki verir. Çok dürtersen küser.
- **Taşımak:** Tutup sürükle. Bırakınca düşer, sonra köşesine döner.

## Kararlar

| Konu | Karar |
|---|---|
| Görünüm | Gerçek 3B, MakerWorld'deki Claude Code maskotu referans. Dock simgelerinden biraz küçük |
| Hava efektleri | Güneş, bulut, yağmur hemen tepesinde; yağmur yalnızca onun üstüne yağar |
| Gözler | Ruh hâline göre değişir |
| Kişilik | Evcil hayvan gibi. Her günün bir ruh hâli var: zıpır, neşeli, sakin ya da uykucu |
| Yeri | Çoğunlukla sağ alt köşede. Arada Dock'un tamamını gezer, sen yazarken geziye çıkmaz |
| Tıklama | Tepki verir, İkinci Beyin'i açmaz |
| İkinci Beyin | 35-70 dakikada bir konuşur; bazen Beyin'den bilgi, bazen havadan sudan |
| Konum | Bulunduğun yer; istersen menüden şehir girilir |
| Ses | Yok |
| Açılış | Kendiliğinden açılmaz; istenirse menüden açılır |
| İsim | Karakterin adı yok |

## Havaya göre

| Hava | Ne yapar |
|---|---|
| Güneşli | Şemsiyesini açar, gözlüğünü takıp şezlonga uzanır |
| Yağmurlu | Şemsiyesiyle bekler, damlalar şemsiyeden seker |
| Fırtına | Şimşek çakınca irkilir |
| Karlı | Bere ve atkı takar, kardan adam yapar |
| Bulutlu | Tepesinde küçük bir bulutla oyalanır |
| Gece | Akşam ay çıkar; gece yarısına doğru uyur, 07.30'da uyanır |

## Beyin'den ne okur

Açık görevler, `Threads.md`'deki etkin konular, `Last-Session.md`'deki son kart, müzik, belgesel ve film listeleri. Yalnızca okur, hiçbir şeyi değiştirmez ve internete göndermez. Claude kullanım limitinden harcamaz.

`Core.md` ve `Journal.md` okunmaz. Para, telefon, e-posta ya da bağlantı geçen cümleler söylenmez.

## Bilinmesi gerekenler

- Tam ekran uygulamalarda görünmez.
- Hava Open-Meteo'dan 20 dakikada bir gelir. Servise yalnızca yaklaşık (1 km) konum gider.
- Konum izni verilmezse Bursa'nın havasını kullanır.
- Dock'un genişliği simge sayısından hesaplanır; birkaç nokta sapabilir.
- Köşede dururken işlemci kullanımı tek çekirdeğin %5-6'sı, bellek 57 MB (M1'de ölçüldü).

## Geliştirme

- Derlemek: `./derle.sh`. Her derlemeden sonra macOS konum iznini yeniden sorabilir.
- Denemek: `"Masaüstü Karakteri.app/Contents/MacOS/karakter" --etkilesim` (fare ve gezinme), `--gun` (hızlandırılmış gün), `--kare resim.png` (bütün sahneler), `--beyin` (söyleyebileceği cümleler).
- Dosyalar (`Kaynak/`): `Sahne` 3B görüntü, `Karakter` davranış, `Beyin` notlar, `Hava` hava ve konum, `Baloncuk` konuşma, `main` pencere ve menü.
