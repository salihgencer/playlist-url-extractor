# Resolution Center itirazı — Guideline 4.3(a)

Durum: **TASLAK (gönderilmedi). Bugünkü haliyle gönderilemez; aşağıdaki iki engel önce kapanmalı.**

Uygulama: Playlist URL Extractor (macOS), ASC app `6797833220`, sürüm `13b4a804-030f-476a-9934-fadaf4f27505` (2.0.0, `REJECTED`), submission `6f5ba947-eb11-4299-a204-2c921b3f74ff` (gönderim 2026-10-24, red 2026-10-26). Issue: #10.

## Önce bunu oku: "yeni build yok" itirazı burada doğru yazılamıyor

Zap TV Player kalıbı (aynı build'i yeniden değerlendirin, yeni build yüklemiyoruz) bu uygulamaya uymuyor. 2026-12-08'de doğrulananlar:

1. **İncelenen ikili, depodaki 2.0.0 kodu değil.** Reddedilen sürüme bağlı build `886b50e6-0b89-42b7-94a3-047cf6304b11`: 2.0.0 (3), yükleme 2026-08-04. ASC'de build 4 yok (hesapta bu uygulama için yalnız iki build var, ikisi de 2026-08-04 tarihli). Build 3'ün paketindeki çalıştırılabilir dosya `YouTubeExtractor.app/Contents/MacOS/YouTubeExtractor`, dili yalnız `tr`. Resmi YouTube Data API'ye geçiş, yeni ad/ikon ve İngilizce `1a62ea9` ile 2026-11-24'te, yani redden sonra yazıldı. O tarihten önceki kaynak (`9913bd4`) `YouTubeFetcher.fetchHTML` + `ytInitialData` ayrıştırması, yani HTML kazıma. Build 3'ün tam kaynağı git'te yok (o günkü `Info.plist` başka bir bundle ID taşıyor), ama paket bilgisi eski nesil ikili olduğunu gösteriyor.
2. **Worker yayında değil.** `https://api.salihgencer.com/playlist-url-extractor/playlist?id=…` ve `/health` HTTP 404 dönüyor; yanıtı bu Worker değil, aynı host'taki başka servis veriyor (`{"error":{"code":"NOT_FOUND","message":"İstenen uç bulunamadı."}}`). PR #9 da "Worker deploy EDİLMEDİ, canlı uçtan uca test yapılmadı" diyor. Build 4 bugün yüklense bile "Extract Links" hata verir; bu 2.1 reddi demektir.
3. **ASC'deki inceleme notları ve açıklama build 4'ü anlatıyor**, bağlı build ise 3. "The app no longer reads or parses web pages" cümlesi incelenen ikili için doğrulanamıyor.

Sonuç: "resmi API, kazıma yok, anahtar uygulamada değil" iddialarını build 3 için yazarsak doğrulanamayan, büyük olasılıkla yanlış bir beyan göndermiş oluruz; Extended Review uyarısı altında bu, reddin kendisinden daha risklidir. Aşağıdaki mesaj bu yüzden **build 4 ile birlikte** gönderilmek üzere yazıldı. Görev tanımındaki "yeni build yüklemeyeceğimizi belirt" maddesinden bilerek sapıldı; karar Salih'in.

## Göndermeden önce (sırayla)

- [ ] Worker'ı deploy et, `YT_API_KEY` secret'ı yerinde olsun. `curl -s https://api.salihgencer.com/playlist-url-extractor/health` → `{"ok":true}`; inceleme notundaki liste (`PLOU2XLYxmsIIAOskSyap13n9W-xOt_GP5`) 200 ve dolu `items` dönsün; `PLdoesnotexist000` → 404 `PLAYLIST_NOT_FOUND`.
- [ ] Build 4'ü arşivle, yükle, sürüme bağla. Yayın derlemesiyle uçtan uca dene (yapıştır → Extract Links → Copy All → Save as Text File).
- [ ] ASC ekran görüntülerinin build 4 arayüzünü gösterdiğini kontrol et (bu çalışmada ASC'deki görseller incelenmedi, yalnız depodakiler).
- [ ] Aşağıdaki dört adresi ve Worker'ı gönderim günü yeniden ölç.
- [ ] Mesajı mevcut thread'e Salih onayıyla gönder; sonucu #10'a yaz.

## Message to paste

Hello App Review team,

Thank you for reviewing Playlist URL Extractor 2.0.0 for Mac. We understand the rejection under Guideline 4.3(a): the app was found to share a similar binary, metadata, and/or concept with apps submitted by us or by other developers.

The build you reviewed was 2.0.0 (3). We have replaced it with 2.0.0 (4) in this submission, and everything below describes build 4.

Build 4 is one native macOS menu bar app, written in Swift with SwiftUI and AppKit. It has no Dock icon and no main window; clicking the list icon in the menu bar opens a popover. It is not a web wrapper and contains no web view. We have not submitted this binary under any other bundle ID. Our only other Mac app is StatusAppBar, a CPU and memory monitor.

The app does one thing. You paste the link or ID of a public playlist and press "Extract Links". It shows each video's title and watch link, and you can press "Copy All" or "Save as Text File…". It does not download, play, or store video or audio. There is no account, no sign-in, and no purchase.

Playlist data comes from the official YouTube Data API v3 (playlistItems.list and playlists.list). The app does not read or parse web pages. It calls our own server at api.salihgencer.com, which holds the API key and returns only video IDs and titles. The popover shows "Uses YouTube API Services. Not affiliated with YouTube or Google.", and the gear menu links to the YouTube Terms of Service and the Google Privacy Policy.

To test: paste https://www.youtube.com/playlist?list=PLOU2XLYxmsIIAOskSyap13n9W-xOt_GP5 and press "Extract Links".

We understand that other apps also list the links in a playlist. If this decision matched a specific app, name, or screen, please tell us which one. We would rather correct a real overlap than guess.

Thank you for taking another look.

## Dayandığı kanıtlar

Hepsi 2026-12-08'de, `73df040` üzerinde kontrol edildi. Kaynak iddiaları build 4 içindir.

| İddia | Kanıt |
| --- | --- |
| Native menü çubuğu uygulaması, Dock simgesi yok | `Sources/PlaylistURLExtractorKit/AppDelegate.swift:24` (`NSStatusItem`), `:34-37` (`NSPopover` + `NSHostingController`); `App.swift:13` (`.accessory`); `project.yml:53` (`LSUIElement: true`) |
| SwiftUI + AppKit, web view yok | Kaynaktaki tüm `import` satırları: Foundation, AppKit, SwiftUI, OSLog, ServiceManagement, UniformTypeIdentifiers, ImageIO. `WebKit`, `AVKit`, `AVFoundation` yok |
| Resmi YouTube Data API v3 | `proxy/src/index.ts:26` (`https://www.googleapis.com/youtube/v3`), `:168` (`playlistItems`), `:171` (`playlists`) |
| Sayfa okuma/ayrıştırma yok | Uygulamanın tek ağ çağrısı `ProxyPlaylistSource.swift:43`; hedefi `:6`. Eski `YouTubeFetcher.swift` ve `PlaylistParser.swift` `1a62ea9` ile silindi |
| API anahtarı uygulamada yok | `Sources` ve `App` altında anahtar yok (arama boş); `proxy/src/index.ts:130` anahtarı Worker'da ekler; `proxy/wrangler.jsonc` `secrets.required: ["YT_API_KEY"]` |
| Sunucu yalnız kimlik ve başlık döndürür | `proxy/src/index.ts:161-162` (`fields` süzgeci), `:186` |
| Video indirmez, oynatmaz | Diske tek yazma `ExtractorViewModel.swift:135`: bağlantı metni (`:40`), `NSSavePanel` ile seçilen yere (`PopoverView.swift:199-200`, yalnız `.plainText`). Kopyalama `ExtractorViewModel.swift:128` |
| Hesap, giriş, satın alma yok | StoreKit ve kimlik doğrulama kodu yok; yetkiler yalnız sandbox, `network.client`, `files.user-selected.read-write` (`App/PlaylistURLExtractor.entitlements`) |
| Atıf ve bağlantılar | `PopoverView.swift:190`; `ExternalLinks.swift:6-7` |
| Başka bundle ID ile gönderilmedi | `asc apps list`: hesapta 22 uygulama, bundle ID `com.salihgencer.PlaylistURLExtractor` tek. macOS uygulaması iki tane: bu ve StatusAppBar (`6797466071`, sistem monitörü). Zap TV Player tvOS, diğer 19'u iOS. Oynatma listesi, bağlantı çıkarma veya YouTube ile ilgili başka uygulama yok |
| Hedefler | Xcode hedefi `PlaylistURLExtractor` (`App/main.swift`); SwiftPM: `PlaylistURLExtractorKit` (15 Swift dosyası), `PlaylistURLExtractorDev` (1), `PlaylistURLExtractorKitTests` (6) |

Mağaza metinleri (`asc localizations list --version 13b4a804-…`, en-US ve tr) `docs/appstore/metadata.md` ile aynı. Ad "Playlist URL Extractor", alt başlık "Video link lists in one click" / "Video bağlantıları tek tıkla".

Bu çalışmada test koşulmadı (yalnız belge değişti) ve Apple'ın red mesajının tam metni okunmadı; alıntı görev tanımından.

### Adres kontrolleri — 2026-12-08 17:56 UTC

| Adres | Sonuç |
| --- | --- |
| `https://salihgencer.com/playlist-url-extractor/support/` | 200 |
| `https://salihgencer.com/playlist-url-extractor/destek/` | 200 |
| `https://salihgencer.com/playlist-url-extractor/privacy/` | 200; "Last updated: 27 November 2026", vekil sunucu ve Data API'yi anlatıyor |
| `https://salihgencer.com/playlist-url-extractor/gizlilik/` | 200 |
| `https://github.com/salihgencer/playlist-url-extractor` (pazarlama) | 200, herkese açık |
| `https://api.salihgencer.com/playlist-url-extractor/health` | **404** |
| `https://api.salihgencer.com/playlist-url-extractor/playlist?id=PLOU2XLYxmsIIAOskSyap13n9W-xOt_GP5` | **404** |
| `https://api.salihgencer.com/health` | 200, ama başka servis (`"service":"kahve-fali"`) |

Gizlilik sayfası bugün yayında olmayan bir sunucuyu anlatıyor; Worker deploy edilince tutarlı olur.

## 4.3 sinyali olabilecek metadata

- **Ad ve kavram.** "Playlist URL Extractor" genel bir ad; "playlist link extractor / downloader" kalabalık bir kategori. 4.3(a)'nın "concept" ayağı büyük olasılıkla buraya bakıyor. Mağazadaki benzer adlar bu çalışmada taranmadı.
- **İncelenen ikilinin adı.** Build 3'ün çalıştırılabilir dosyası `YouTubeExtractor`. Mağaza adında "YouTube" yok, ama ikilide vardı.
- **"YouTube" kullanımı.** Ad, alt başlık ve anahtar kelimelerde yok. Açıklamada yalnız "How it works" paragrafında ve bağlantısızlık beyanında geçiyor; kabul edilebilir.
- **Anahtar kelimeler.** `export`, `bulk`, `save`, `collect` indirici çağrışımı yapabilir. Açıklama "does not download" diyor, ama anahtar kelimeler tek başına okunur.
- **Pazarlama adresi GitHub deposu.** Depo herkese açık; README Türkçe ve "MIT License" diyor (depoda LICENSE dosyası yok). Geçmişinde "YouTube URL Extractor" adı, Go ikilisi ve HTML kazıma var. Kaynağı açık bir uygulama "başkası da aynı ikiliyi gönderebilir" okumasına açık. Ürün sayfası `salihgencer.com/playlist-url-extractor/` olsa daha temiz olur.
- **Notlar ile build uyuşmazlığı.** Yukarıda; build 4 bağlanınca kapanır.
- **Dar işlev.** Tek işlevli araç; 4.3 kapansa bile 4.2 (asgari işlev) gündeme gelebilir.

Bu maddeler için ASC'de değişiklik yapılmadı.

## Bilerek dışarıda bırakılanlar

- Geliştirici hesabının adı ve takım kimliği.
- Başka bir hesaptan gönderme planı veya ihtimali.
- Extended Review uyarısına tepki.
- Satır, dosya ve commit sayıları; depo geçmişinin kısalığı özgünlük kanıtı değildir.
- Zap TV Player'ın aynı reddi aşmış olması.
- Önceki red (2026-08-08, Guideline 1.5 destek/gizlilik adresi) ve eski sürümün HTML kazıdığı. Mesaj yalnız "incelediğiniz build 3'tü, yerine 4 geldi" diyor; sorulursa doğru yanıtlanır.
- Kaynak kodun açık olduğu.

## Risk notu

İtiraz kabul edilmezse seçenekler, tercih sırasıyla:

1. **Eşleşmeyi sor, hedefli düzelt.** Apple bir uygulama, ad veya ekran söylerse yalnız onu değiştir (ad, anahtar kelimeler, pazarlama adresi). En ucuz yol.
2. **App Review Board.** Thread yanıtı reddedilirse tek seferlik resmi itiraz. Aynı kanıtlarla, build 4 ve çalışan Worker ile. Extended Review altında süre uzar.
3. **Kapsamı değiştir.** Uygulamayı "bağlantı listesi"nden ayıran gerçek işlev ekle (CSV/Markdown dışa aktarma, başlıkla birlikte kopyalama, liste karşılaştırma, geçmiş). Yeni build ve yeni inceleme gerekir; 4.2 riskini de azaltır.
4. **Bırak.** Mac App Store dışında, Developer ID ile imzalı ve notarize edilmiş olarak dağıt (depo zaten açık). Hesaptaki diğer 21 uygulamayı Extended Review baskısından korur. Aynı ikiliyi ad değiştirip yeniden göndermek veya başka hesaptan göndermek seçenek değildir; 4.3(a)'nın tam olarak cezalandırdığı şey budur.
