# Kampüs Sofra

YTÜ Davutpaşa yemekhanesi ile KYK İstanbul yurt menülerini tek ekranda gösteren
Flutter uygulaması. Android, iOS ve web'de aynı kodla çalışır.

> Resmi bir uygulama değildir. YTÜ menüsü [sks.yildiz.edu.tr](https://sks.yildiz.edu.tr/yemek-menusu)'den alınır.

<p align="center"><img src="docs/screenshot.png" alt="Kampüs Sofra: açık temada öğle, koyu temada akşam menüsü" width="620"></p>

## Kullan

- **Web:** https://senadirgen.github.io/yemekhane_app/
- **Android:** [Releases](https://github.com/Senadirgen/yemekhane_app/releases/latest) sayfasından son `.apk` dosyasını indirip kur. Telefon "bilinmeyen kaynak" uyarısı verirse kurulum için izin ver. Yeni sürümler eskisinin üzerine kurulur.

## Veri nereden geliyor?

```
YTÜ SKS API ──(GitHub Actions, günde 2 kez)──► data/ytu/ytu-YYYY-MM.json ─┐
                                                                         ├─► Uygulama (mobil + web)
KYK aylık listesi ──(elle, ayda 1 kez)────────► data/kyk/kyk-YYYY-MM.csv ─┘
```

Uygulama YTÜ'nün sitesine **doğrudan gitmez**. YTÜ API'si tarayıcıdan gelen
isteklere izin vermediği (CORS) için web sürümü çalışmazdı. Bunun yerine her iki
kaynak bu repodaki `data/` klasörüne konur, uygulama oradan okur
(`raw.githubusercontent.com`). Son başarılı yanıt cihazda saklanır, internet
yoksa o gösterilir.

## Çalıştırma

```bash
flutter pub get
flutter run                          # gerçek veri (GitHub'daki data/ klasörü)
flutter run --dart-define=MOCK=true  # internetsiz sahte veri
flutter run -d chrome                # web
flutter test                         # testler
```

## Her ay yapılacak iş: KYK menüsünü girmek

1. KYK İstanbul'un yeni ay listesini `data/kyk/kyk-YYYY-MM.csv` dosyasına gir:
   ```
   tarih,ogun,yemek,kcal
   2026-12-01,kahvalti,Haşlanmış Yumurta,80
   2026-12-01,aksam,Mercimek Çorbası,170
   ```
   `ogun` yalnızca `kahvalti` veya `aksam`. `kcal` boş kalabilir.
2. Dosyada `# ORNEK_VERI` satırı varsa uygulama KYK kartında "ÖRNEK VERİ" yazar.
   Gerçek liste girilince bu satırı sil.
3. `main`'e push et. Uygulama bir sonraki açılışta yeni menüyü gösterir;
   yeni sürüm yayınlamaya gerek yok.

> **Şu an:** `data/kyk/kyk-2026-12.csv` örnek veridir. Gerçek Aralık listesi gelince değiştirilecek.

## Otomatik işler (`.github/workflows/`)

| Dosya | Ne yapar | Ne zaman |
| --- | --- | --- |
| `sync-ytu.yml` | `tool/sync_ytu.py` ile YTÜ menüsünü `data/ytu/`'ya yazar, değiştiyse commit atar | Her gün 07:17 ve 13:17 (İstanbul), elle de çalıştırılabilir |
| `ci.yml` | `flutter analyze` + `flutter test` | Her PR ve `main` push'u |
| `deploy-web.yml` | Web sürümünü GitHub Pages'e yayınlar | `lib/` veya `web/` değişince |
| `release.yml` | İmzalı APK derleyip Releases'a ekler | `v*` tag'i push edilince |

**İlk kurulumda bir kez:**
- Settings → Actions → General → Workflow permissions → **Read and write permissions** (sync işi commit atabilsin diye).
- Settings → Pages → Source → **GitHub Actions**. Site adresi: `https://senadirgen.github.io/yemekhane_app/`

## Yeni Android sürümü çıkarmak

1. `pubspec.yaml`'daki `version` satırını artır. `+`'dan sonraki sayı her sürümde
   bir artmalı (ör. `1.0.0+1` → `1.1.0+2`), yoksa telefon güncellemeyi kurmaz.
2. Commit + push, sonra tag at:
   ```bash
   git tag v1.1.0
   git push origin v1.1.0
   ```
3. Actions sekmesinde "Android sürümü yayınla" biter, APK Releases sayfasına düşer.

### İmza anahtarı (sadece bir kez, ilk sürümden önce)

Tüm sürümler aynı anahtarla imzalanmalı; yoksa telefonlar güncellemeyi reddeder
ve kullanıcı uygulamayı silip yeniden kurmak zorunda kalır. Anahtar **asla** repoya
konmaz, GitHub Secrets'ta durur.

1. Anahtarı üret (Java/Android Studio kurulu bir bilgisayarda; şifre sorar, unutma):
   ```bash
   keytool -genkeypair -v -keystore upload-keystore.jks -storetype PKCS12 \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload -dname "CN=Kampus Sofra"
   ```
2. Dosyayı base64 metne çevir:
   - Windows PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes("upload-keystore.jks")) | Set-Clipboard`
   - Linux/macOS: `base64 -w0 upload-keystore.jks`
3. Repo sahibi Settings → Secrets and variables → Actions → **New repository secret** ile üçünü ekler:

   | Secret | Değer |
   | --- | --- |
   | `ANDROID_KEYSTORE_BASE64` | 2. adımdaki metin |
   | `ANDROID_KEYSTORE_PASSWORD` | 1. adımda girilen şifre |
   | `ANDROID_KEY_ALIAS` | `upload` |
4. `upload-keystore.jks` dosyasını ve şifreyi güvenli bir yerde sakla (ör. şifre
   yöneticisi). Kaybolursa mevcut kullanıcılar güncelleme alamaz.

## Klasör yapısı

```
lib/
  main.dart                          Uygulama girişi, hangi repository'nin kullanılacağı
  core/
    config/app_config.dart           Veri adresleri
    theme/                           Tema ve açık/koyu mod
  features/menu/
    data/
      models/daily_menu_model.dart   FoodItem, MealMenu, YtuMenu, KykMenu, DailyMenuModel
      food_normalizer.dart           "TAVUK BAGET(el.dil.pat) (350 kcal)" → temiz yemek
      sources/ytu_menu_parser.dart   YTÜ JSON'unu okur
      sources/kyk_csv_parser.dart    KYK CSV'sini okur
      repositories/
        menu_repository.dart         Arayüz: Cubit sadece bunu bilir
        remote_menu_repository.dart  Gerçek veri (GitHub + cihaz önbelleği)
        mock_menu_repository.dart    Sahte veri
    logic/                           MenuCubit + MenuState (BLoC)
    presentation/pages/home_page.dart  Ekran
data/                                Menü verisi (uygulama buradan okur)
tool/sync_ytu.py                     YTÜ senkron script'i
test/                                Parser ve Cubit testleri
```

Katmanlar tek yönlü: **Ekran → Cubit → MenuRepository → veri kaynağı.**
Ekran veri kaynağını bilmez, Cubit de verinin GitHub'dan mı sahte listeden mi
geldiğini bilmez.

## Bilinen sınırlar

- Yemeklerin kategori, vejetaryen ve protein etiketleri yemek adından kelime
  eşleştirmeyle tahmin edilir (`food_normalizer.dart`). Yanlış etiket görürsen
  oradaki listelere kelime ekle ve `test/menu_parsers_test.dart`'a bir test yaz.
- YTÜ menüyü gün gün yayınlıyor; ileri tarihlerde "henüz yayınlamadı" yazması normal.
