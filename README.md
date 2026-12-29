<p align="center">
  <img src="docs/kapak.jpg" alt="Sweet Orbit kapak görseli" width="480">
</p>

# Sweet Orbit

Küçük uzaylı Lumi ile şekerden bir gezegende 100 donut topla!

**Tarayıcıda oyna:** https://rabutuseless.itch.io/sweet-orbit

## Proje Hakkında

Sweet Orbit, Godot 4.7 ile yapılmış 2D bir platform oyunudur. Donut atıştırmayı seven Lumi, uzayda gezerken şekerden bir gezegen keşfeder. Oyunun temel fikri, iki tanıdık dünyayı bir araya getirmektir: uzay keşfi ve tatlılar.

Oyun, 7-14 yaş arası çocuklar düşünülerek tasarlandı. Kontroller basit, bölümler kısa, zorluk kademelidir.

Proje, İstanbul Medipol Üniversitesi Görsel İletişim Tasarımı bölümünde, Oyun İçin Programlama dersinin final çalışması olarak hazırlandı.

## Oynanış

Amaç, beş bölümde toplam 100 donutu toplayıp oyunu bitirmektir. Her bölüm aynı döngüyle ilerler:

1. **Keşfet:** Koşup zıplayarak platformlarda ilerle.
2. **Topla:** Bölümdeki 20 donutun hepsini al.
3. **Kaçın:** Dikenlerden, döner tuzaklardan ve cupcake düşmanlardan uzak dur.
4. **Anahtarı al:** Anahtar, bütün donutlar toplanınca alınabilir hâle gelir.
5. **Kapıdan geç:** Donutlar ve anahtar tamamsa sonraki bölüm açılır.

Cupcake'lerin üstüne atlayarak onları yenebilirsin. Yandan dokunursan veya tuzağa değersen bölüm baştan başlar, önceki bölümlerde topladıkların korunur.

| Bölüm | Donut | Cupcake | Döner tuzak |
|:-----:|:-----:|:-------:|:-----------:|
| 1 | 20 | 0 | 0 |
| 2 | 20 | 1 | 2 |
| 3 | 20 | 2 | 2 |
| 4 | 20 | 2 | 2 |
| 5 | 20 | 3 | 3 |

## Kontroller

| Tuş | İşlev |
|-----|-------|
| `A` / `D` | Sola / sağa yürü |
| `Boşluk` | Zıpla, havada tekrar basınca çift zıpla |
| `Esc` | Duraklatma menüsü |
| Fare | Menü düğmeleri |

## Özellikler

- Zorluğu kademeli artan beş bölüm
- Çift zıplama ve kendi animasyonları olan ana karakter
- Platform kenarında geri dönen, üstüne atlanınca eriyen düşmanlar
- İki farklı son: bütün cupcake'leri yenen oyuncu gizli pastayı bulur
- Altı sayfalık resimli hikâye
- Ana menü, duraklatma menüsü, ayrı müzik ve efekt sesi ayarı
- Bölümler arasında animasyonlu yükleme ekranı

## Ekran Görüntüleri

| | |
|---|---|
| ![Ana menü](docs/ana_menu.jpg) Ana menü | ![Hikâye](docs/hikaye.jpg) Resimli hikâye |
| ![Bölüm 2](docs/bolum_2.jpg) Bölüm 2: ilk düşman | ![Bölüm 3](docs/bolum_3.jpg) Bölüm 3 |
| ![Bölüm 5](docs/bolum_5.jpg) Bölüm 5 | ![Final](docs/final.jpg) Final ekranı |

## Kurulum ve Çalıştırma

1. [Godot 4.7](https://godotengine.org/download) veya daha yeni bir sürümü indir.
2. Bu sayfada **Code › Download ZIP** ile projeyi indir ve zip'i klasöre çıkar.
3. Godot'u aç, **Import** düğmesine bas ve klasördeki `project.godot` dosyasını seç.
4. İlk açılışta dosyaların içe aktarılmasını bekle, sonra `F5` ile oyunu başlat.

### Proje yapısı

```
Assets/    görseller, sesler, fontlar ve videolar
Scenes/    menü, hikâye, final ekranı, bölümler ve nesneler
Scripts/   ortak kodlar
docs/      README görselleri
```

| Dosya | Görevi |
|-------|--------|
| `Scripts/player.gd` | Yürüme, çift zıplama, animasyonlar ve ölüm |
| `Scenes/Prefabs/enemy.gd` | Cupcake'in devriyesi ve yenilmesi |
| `Scripts/Coin.gd` | Donut ve anahtar toplama |
| `Scripts/LevelFinishDoor.gd` | Kapının koşulları ve bölüm geçişi |
| `Scripts/GameManager.gd` | Donut ve cupcake sayaçları |
| `Scripts/Cake.gd` | Gizli pasta |
| `Scenes/ending.gd` | Final videosu ve iki son |

## Teknolojiler

- **Oyun motoru:** Godot 4.7.2
- **Kodlama dili:** GDScript
- **Görsel ve video üretimi:** ChatGPT, Canva

## Kaynaklar ve Krediler

**Tasarım ve geliştirme:** Kübra Köntek (Konteks Studio)

| İçerik | Kaynak | Lisans |
|--------|--------|--------|
| Başlangıç projesi | [2D Platformer Starter Kit](https://github.com/AdilDevStuff/2D-Platformer-Starter-Kit), Games2Play Studios | MIT |
| Zemin ve süs karoları | [Platformer Art Candy](https://kenney.nl/assets/platformer-art-candy), Kenney | CC0 |
| Tuzak karoları | [Kenney](https://kenney.nl) (başlangıç projesiyle geldi) | CC0 |
| Karakter, düşman, nesne ve sahne görselleri | ChatGPT ile üretildi | Yapay zekâ üretimi |
| Pasta görseli | Claude ile üretildi | Yapay zekâ üretimi |
| Final ve yükleme videoları | Canva, ChatGPT | Canva içerik lisansı |
| Müzik | [Trainer's Anthem (Pokémon Lofi)](https://pixabay.com/music/lofi-trainers-anthem-pok%C3%A9mon-lofi-462741/), Turning_Pages (yapay zekâ üretimi) | Pixabay içerik lisansı |
| Oyun içi ses efektleri | [gdfxr](https://github.com/timothyqiu/gdfxr) (başlangıç projesiyle geldi) | MIT |
| Düğme sesi | [Envato](https://envato.com) | Envato lisansı |
| Baloo Da 2 fontu | [Ek Type](https://fonts.google.com/specimen/Baloo+Da+2) | SIL OFL 1.1 |
| Star Choco fontu | [Khurasan](https://www.fontspace.com/star-choco-font-f99858) | Freeware |
| Kod desteği | ChatGPT (hata çözümü), Claude (final ekranı, pasta ve düzeltmeler) | |

`LICENSE` dosyasındaki MIT lisansı, projenin temelini oluşturan başlangıç projesine aittir. Görsel, ses ve fontlar tabloda yazan kendi lisanslarına tabidir.
