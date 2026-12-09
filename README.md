# Playlist URL Extractor

<img src="docs/appstore/icon-1024.png" width="128" alt="Playlist URL Extractor icon">

**English.** A native macOS menu bar app (Swift, SwiftUI, AppKit; macOS 13+) that turns a public playlist into a plain list of video links you can copy or save as a `.txt` file. It reads playlists through the official YouTube Data API v3 via a small proxy (`proxy/`), so no API key ships in the app. It does not read web pages and does not download, play or store video. Independent app; not affiliated with YouTube or Google. [Support](https://salihgencer.com/playlist-url-extractor/support/) · [Privacy](https://salihgencer.com/playlist-url-extractor/privacy/) · [MIT License](LICENSE)

![Playlist URL Extractor](docs/appstore/screenshots/en-1-results.png)

---

Herkese açık bir oynatma listesindeki tüm video bağlantılarını listeleyen native macOS menü çubuğu uygulaması (Mac App Store, macOS 13+).

- Veri kaynağı: resmi **YouTube Data API v3** (`playlistItems.list`, sayfalama ile tüm öğeler). HTML kazıma yok.
- API anahtarı uygulamada **yok**: istekler `proxy/` altındaki Cloudflare Worker'dan geçer
  (`https://api.salihgencer.com/playlist-url-extractor/playlist?id=…`), anahtar Worker secret'ı `YT_API_KEY`.
- Video indirmez; yalnızca bağlantıları kopyalar veya `.txt` olarak kaydeder.
- İngilizce + Türkçe (String Catalog).

## Geliştirme

```bash
swift test                 # Swift birim testleri
swift run PlaylistURLExtractorDev   # geliştirme için menü çubuğu uygulaması
make xcode                 # xcodegen → PlaylistURLExtractor.xcodeproj (git'e girmez)
make archive               # imzalı App Store arşivi
make screenshots           # docs/appstore/screenshots (2880x1800, en+tr)
make icon                  # docs/appstore/icon-1024.png → App/Assets.xcassets/AppIcon (sips)
make strings               # Localizable.xcstrings'i scripts/gen_strings.py'den üret
make proxy-test            # Worker: typecheck + vitest + wrangler dry-run
```

## Yapı

```
App/                         Xcode uygulama hedefi (main.swift, Info.plist, entitlements, ikon, PrivacyInfo)
project.yml                  xcodegen tanımı (2.0.0 / build 4, sandbox, LSUIElement)
Sources/PlaylistURLExtractorKit/   Uygulama mantığı + SwiftUI arayüz (SwiftPM kütüphanesi)
Sources/PlaylistURLExtractorDev/   `swift run` girişi
Tests/PlaylistURLExtractorKitTests/
proxy/                       Cloudflare Worker (YouTube Data API vekili)
docs/appstore/               ASC metadata taslağı, ikon kaynağı, ekran görüntüleri
```

## Sunucu erişilemezse

Uygulamanın tek ağ çağrısı Worker'a gider. Worker yanıt vermezse ya da tanınmayan bir yanıt dönerse uygulama "The service is temporarily unavailable. Please try again later." gösterir; "liste bulunamadı" yalnız Worker `PLAYLIST_NOT_FOUND` kodunu yolladığında söylenir.

## Lisans

[MIT](LICENSE). Bağımsız bir uygulamadır; YouTube veya Google ile bağlantılı değildir.
