# Dikiş Payı — Atölye 13

Flutter (stable, Dart 3) ile geliştirilen 2D interaktif hikaye ve katmanlı giydirme (Stardoll benzeri) mobil oyunu (iOS + Android + Web).

## Özellikler (MVP)
- **Katmanlı Karakter Sistemi (`CharacterView`)**: Tüm katmanlar aynı `1024x2048` şeffaf PNG canvas'ında `Stack(Positioned.fill)` ve `RepaintBoundary` içinde 60 FPS hedefli çizilir. Gri tonlu katmanlar cache'li `ColorFiltered(BlendMode.modulate)` ile boyanır.
- **Karakter Yaratma Ekranı**: Nötr kel temel mankenle başlar; Ten, Yüz, Gözler, Kaşlar, Burun, Dudak, Saç, Makyaj, Kıyafet sekmeleri, otomatik yüz yakınlaştırma + pinch-zoom, hazır renk paletleri + serbest HSV renk seçici, Rastgele, Geri Al / İleri Al ve otomatik kayıt içerir.
- **Veri Odaklı Hikaye Motoru (`assets/story/chapter_01.json`)**: `dialogue`, `choice`, `timedChoice`, `clientStyling`, `selfStyling`, `mirrorTransition`, `condition`, `jump`, `setFlag`, `end` node tipleri. Kod değişmeden yeni bölüm JSON'u eklenebilir.
- **Bölüm 1 — "Kaçak Gelin"**: Liman Kenti'ne varış, Atölye 13 ve sihirli boy aynası, Aras Vey ile tanışma, Selin'i giydirme (`clientStyling`), ayna geçişi, düğünde süreli seçim, trait-kilitli seçim, premium elmas seçimi ve ilk ana gizem ipucu.
- **Atölye 13, Gardırop, Bölümler & İlişkiler**: Müşteri vitrini, ipucu panosu, kumaşla parça açma, gardırop, Aras/Deniz/Lale kalp barları ve `SharedPreferences` ile otomatik kayıt.

## Magenta (`#FF00FF`) Arka Plan Kesme Boru Hattı
Her katmandan yalnızca 1 adet gri tonlu PNG üretilir ve gerçek çizimler eklendiğinde aynı komutla şeffaf PNG'ye dönüştürülebilir:

```bash
# 1. Ham magenta arka planlı katmanları üret (isteğe bağlı)
python3 tools/generate_raw_assets.py

# 2. Magenta (#FF00FF) arka planı despill + yumuşak kenarla keserek assets/character/ içine yaz
python3 tools/remove_magenta_bg.py [girdi_klasoru] [cikti_klasoru]
```

## Çalıştırma
```bash
flutter pub get
flutter gen-l10n
flutter run -d chrome   # veya iOS / Android cihaz
```
