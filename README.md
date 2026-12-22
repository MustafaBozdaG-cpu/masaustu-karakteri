# Masaüstü Karakteri

Mac masaüstünde yaşayan küçük, 3B bir karakter. Dışarıdaki havaya uyar, sevilince mutlu olur, çok dürtersen küser.

*A tiny 3D character that lives on your Mac desktop and reacts to the local weather. The interface is in Turkish.*

![Karakterin farklı havalardaki ve ruh hâllerindeki görünümleri](gorsel/sahneler.png)

## Neler yapar

- **Havaya uyar:** Güneşte şezlonga uzanır, yağmurda şemsiye açar, karda kardan adam yapar.
- **Ruh hâli var:** Her gün zıpır, neşeli, sakin ya da uykucu olur. Gece uyur.
- **Tepki verir:** Fareyi üstünde gezdirirsen sevinir, tıklarsan tepki verir, tutup taşıyabilirsin.
- **Ayak altında dolaşmaz:** Pencereler ekranı kaplayınca gizlenir.

## Kurulum

Gerekenler: M serisi işlemcili bir Mac, macOS 14 veya üstü ve Apple'ın komut satırı araçları. Araçlar yoksa Terminal'de önce şunu çalıştır:

```sh
xcode-select --install
```

Sonra:

```sh
git clone https://github.com/MustafaBozdaG-cpu/masaustu-karakteri.git
cd masaustu-karakteri
./derle.sh
open "Masaüstü Karakteri.app"
```

Kapatmak, gizlemek ya da şehir seçmek için menü çubuğundaki küçük karakter simgesine tıkla. Silmek için uygulamayı kapatıp klasörü çöpe at.

## Gizlilik

- Hava bilgisi [Open-Meteo](https://open-meteo.com)'dan gelir. Bunun için servise yaklaşık konumun (1 km kadar) gider. İzin vermezsen Bursa'nın havası kullanılır; menüden elle şehir de girebilirsin.
- Karakter, ev klasöründe `Ikinci Beyin` adlı bir not klasörü varsa oradaki bazı notlardan kısa cümleler söyler. Notları yalnızca okur, hiçbir yere göndermez. Menüden kapatılabilir. Klasör yoksa bu özellik devreye girmez.

## Proje hakkında

Yazılımcı değilim, Uluslararası İlişkiler okuyorum. Bu projeyi yapay zekâ araçlarını ve Git'i öğrenmek için, kodu yapay zekâ yardımıyla yazarak yaptım. Hata bulursan ya da önerin varsa Issues bölümüne yazabilirsin.

Alınan kararlar ve teknik ayrıntılar [PROJE.md](PROJE.md) dosyasında.

## Lisans ve karakter

Kod [MIT lisansıyla](LICENSE) paylaşılıyor. Karakterin görünümü Anthropic'in Claude Code maskotundan esinlendi. Bu resmî olmayan bir hayran projesidir, Anthropic ile bağlantısı yoktur. Maskotun hakları Anthropic'e aittir ve MIT lisansının kapsamında değildir.
