# Resolution Center itirazı — Guideline 4.3(a)

Durum: **TASLAK (gönderilmedi).** Son güncelleme 2026-12-09: build 4 arşivlendi, yüklenmedi; Worker yayında değil. Sabah sırası: `sabah-komutlari.md`.

Uygulama: Playlist URL Extractor (macOS), ASC app `6797833220`, sürüm `13b4a804-030f-476a-9934-fadaf4f27505` (2.0.0, `REJECTED`), submission `6f5ba947-eb11-4299-a204-2c921b3f74ff` (gönderim 2026-10-24, red 2026-10-26, `UNRESOLVED_ISSUES`). Thread `4bbaad6c-0c51-3b3f-8f19-187c11382402`, `canDeveloperAddNote: true`. Issue: #10.

## Apple ne dedi (tam metinden, 2026-10-26)

- "shares a similar binary, metadata, and/or concept as apps submitted to the App Store **by you or other developers**, with only minor differences." Yani iddia yalnız "başkalarına benziyor" değil, "sizin başka uygulamalarınıza benziyor" olasılığını da içeriyor.
- **Extended Review** notu: "Repeated submissions of apps with these issues will result in extended review times. Accounts that repeatedly submit apps … face removal from the Apple Developer Program."

Sonuçları:

1. Her yeni gönderim sayılır. Yarım hazır bir gönderim (Worker kapalı, build bağlı değil) bir hak yakar ve hesaptaki öteki uygulamaların inceleme süresini uzatır. Tek, eksiksiz gönderim.
2. Hesap Kerim Öz takımında; yaptırım riski bu uygulamayla sınırlı değil.
3. Mesaj savunma tonu taşımaz, uyarıya değinmez; ne değiştiğini ve nasıl sınanacağını söyler, eşleşen uygulamayı sorar.

## İncelenen ikili neydi: build 3 ile build 4 farkı

ASC'de bu uygulamanın iki build'i var: `2.0.0` ve `3`, ikisi de 2026-08-04'te yüklendi, ikisinin de süresi dolmuş. Reddedilen sürüme bağlı olan `886b50e6-…` (2.0.0 build 3). Build 4 hiç yüklenmedi.

| | Build 3 dönemi (`9913bd4`, 2026-10-19 ve öncesi) | Build 4 (`1a62ea9`, 2026-11-24 ve sonrası) |
| --- | --- | --- |
| Paket / çalıştırılabilir | SwiftPM paketi `YouTubeExtractor`, hedefler `YouTubeExtractor` + `YouTubeExtractorLib`; `Makefile:4` `BINARY_NAME = YouTubeExtractor`. ASC'deki build 3 paketinde de `YouTubeExtractor.app/Contents/MacOS/YouTubeExtractor` | Xcode hedefi `PlaylistURLExtractor`; arşivde `Playlist URL Extractor.app`, `CFBundleExecutable` = `Playlist URL Extractor` |
| Veri kaynağı | `YouTubeFetcher.fetchHTML()` ile sayfa HTML'i, `PlaylistParser` ile `ytInitialData` ayrıştırma (o günkü `CLAUDE.md:47-49`) | Resmi YouTube Data API v3, kendi Worker'ımız üzerinden; `Sources`, `App`, `proxy/src` içinde `fetchHTML`, `ytInitialData`, `WebKit` araması boş |
| Dil | yalnız `tr` | `en` + `tr` |
| Fark | | `git diff --stat 9913bd4 HEAD -- Sources App`: 41 dosya, +1724 / −525; eski `Sources/YouTubeExtractorLib/*` tümüyle silindi |

Doğrulama komutları:

```bash
git ls-tree -r --name-only 9913bd4
git show 9913bd4:Package.swift
git grep -n -E "fetchHTML|ytInitialData|YouTubeExtractor" 9913bd4 -- .
git grep -n -E "fetchHTML|ytInitialData|WebKit|WKWebView" HEAD -- Sources App proxy/src   # boş
```

Sınır: git, build 3'ün tam olarak `9913bd4`'ten derlendiğini kanıtlamaz (build 2026-08-04'te yüklendi; o günkü `Info.plist` başka bir bundle ID taşıyor). Kanıtladığı: build 4'ten önce depodaki tek Swift kaynağı HTML kazıyordu ve adı `YouTubeExtractor`'dı; build 3'ün paket adı bununla örtüşüyor. Mesajda bu yüzden build 3 hakkında teknik iddia yok, yalnız "yerine 4 geldi" var.

## Somut ayrışma (binary / metadata / concept)

- **Binary.** Şablon, çapraz platform çatı, web view yok. Tek hedef, 15 Swift dosyası, AppKit `NSStatusItem` + `NSPopover`, SwiftUI içerik. Üçüncü taraf bağımlılık yok (`Package.swift` paket bağımlılığı tanımlamıyor). Hesaptaki başka hiçbir uygulamayla kaynak paylaşmaz; bu bundle ID tek.
- **Metadata.** Ad, alt başlık ve anahtar kelimelerde üçüncü taraf markası yok. İkon özgün (liste kâğıdı + zincir halkası; kırmızı ve oynat üçgeni yok). Ekran görüntüleri gerçek arayüzden, kurgusal örnek veriyle üretiliyor (`make screenshots`).
- **Concept.** İndirici değil: video/ses indirmez, oynatmaz, saklamaz. Çıktısı düz metin bağlantı listesi (pano ya da `.txt`). Veri resmi API'den gelir, kazıma yok. Menü çubuğunda yaşar; pencere ve Dock simgesi yok.
- **Zayıf nokta, açıkça.** "Bir listedeki bağlantıları ver" kavramı tek başına özgün değil; mağazada benzerleri var ve hangisiyle eşleştiğimizi bilmiyoruz (mağaza taraması yapılmadı). Bu savunma "aynı ikili/şablon değil" ayağında güçlü, "kavram" ayağında orta. Reddedilirse seçenek 3 (gerçek işlev ekleme) hazır tutulmalı.

## Göndermeden önce (sırayla)

- [x] Build 4 testleri: `swift test` 35/35; Worker `npm run check` (27/27 + dry-run).
- [x] Worker yokken dürüst hata: kodsuz 404 artık "service temporarily unavailable" (önceden yanlışlıkla "Playlist not found" gösteriyordu). Canlı uçtan alınan gövdeyle test edildi.
- [x] Yeni ikon AppIcon setinde; arşivdeki `AppIcon.icns` içinden çıkarılıp bakıldı.
- [x] Arşiv: 2.0.0 (4), takım A6R928V6HS.
- [x] ASC ekran görüntüleri (en-US 3, tr 3, 2880×1800) indirildi; build 4 arayüzüyle aynı. Yeni set gerekmez.
- [ ] Worker deploy + uçtan uca curl (`sabah-komutlari.md` §1).
- [ ] Dışa aktarma ve yükleme: yükleyici sertifikası yok, `-allowProvisioningUpdates` Salih onayı ister (§2). Build'i sürüme bağla, geri oku.
- [ ] Yayın derlemesiyle elle uçtan uca deneme.
- [ ] Metadata önerilerinden kabul edilenleri ASC'ye yaz, geri oku.
- [ ] Destek/gizlilik adreslerini ve Worker'ı gönderim günü yeniden ölç.
- [ ] Mesajı mevcut thread'e Salih onayıyla gönder; sonucu #10'a yaz.

## Message to paste

Hello App Review team,

Thank you for reviewing Playlist URL Extractor 2.0.0 for Mac. We understand the rejection under Guideline 4.3(a), and we took the note about extended review seriously. We have not resubmitted until the app was complete.

The build you reviewed was 2.0.0 (3). This submission replaces it with 2.0.0 (4), which is a different binary. Everything below describes build 4.

What build 4 is:
- One native macOS menu bar app, written by us in Swift with SwiftUI and AppKit. It is not built from a template or a cross-platform framework, has no web view, and uses no third-party libraries.
- It has no Dock icon and no main window. Clicking the list icon in the menu bar opens a popover.
- It has a new original icon and is localized in English and Turkish.

What it does:
- You paste the link or ID of a public playlist and press "Extract Links". The app shows each video's title and watch link. "Copy All" puts the links on the clipboard and "Save as Text File…" writes them to a .txt file you choose.
- It does not download, play, or store video or audio. There is no account, sign-in, or purchase.
- Playlist data comes only from the official YouTube Data API v3 (playlistItems.list and playlists.list). The app does not read or parse web pages. It calls our own server at api.salihgencer.com, which holds the API key and returns only video IDs and titles.

Regarding similarity to our own apps: this is the only app we have submitted with this function, and this binary has not been submitted under any other bundle ID or from any other account. Our only other Mac app is StatusAppBar, a CPU and memory monitor with a separate codebase.

To test: launch the app (the popover opens on first launch), paste https://www.youtube.com/playlist?list=PLOU2XLYxmsIIAOskSyap13n9W-xOt_GP5 and press "Extract Links".

We know other apps also list the links in a playlist. If this decision matched a specific app, name, icon, or screen, please tell us which one, and we will change that rather than guess.

Thank you for taking another look.

### Mesajdaki iddiaların gönderim günü doğru olması için

- "different binary": build 4 yüklenmiş ve sürüme bağlı olmalı.
- "It calls our own server": Worker yayında ve curl testleri geçmiş olmalı.
- "from any other account": Salih doğrulamalı (bu çalışma yalnız Kerim Öz takımındaki 22 uygulamaya baktı). Özellikle bakılacak: `9913bd4` dönemindeki `Resources/Info.plist` bundle kimliği `com.youtube-extractor.app`, adı "YouTube URL Extractor". Bu kimlikle ya da adla başka bir hesaptan (Salih'in kendi hesabı dahil) gönderim yapıldıysa cümle yanlış olur ve Apple'ın "by you" ile "across multiple accounts" ifadeleri tam bunu kastediyor olabilir; o durumda cümleyi çıkar, durumu açıkça yaz.
- "a separate codebase" (StatusAppBar): yerel `StatusAppBar` deposuyla dosya düzeyinde karşılaştırıldı; ortak kaynak dosyası yok, aynı adlı iki dosya (`App.swift`, `PopoverView.swift`) içerik olarak farklı. Görsel varlıklar karşılaştırılmadı.
- "uses no third-party libraries": `Package.swift` bağımlılıksız; doğru.

## Dayandığı kanıtlar

Hepsi 2026-12-08'de `73df040` üzerinde kontrol edildi; 2026-12-09'da `fix/10-build4` dalında satır numaraları yeniden doğrulandı. Kaynak iddiaları build 4 içindir.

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

2026-12-09: testler koşuldu (yukarıdaki liste) ve Apple'ın red mesajının tam metni okundu.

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

## Metadata önerileri (ASC'ye yazılmadı)

ASC'de 2026-12-09'da okunan değerler `docs/appstore/metadata.md` ile aynı. Aşağıdakiler öneri; kabul edilenler sabah yazılır ve geri okunur.

| Alan | Bugün | Öneri | Neden |
| --- | --- | --- | --- |
| Anahtar kelimeler en-US | `links,list,export,copy,clipboard,menu bar,txt,collect,bulk,watch,channel,course,research,save` | `links,list,copy,clipboard,menu bar,txt,watch,channel,course,research,study,notes,syllabus,reference` (99) | `export`, `bulk`, `save`, `collect` tek başına okununca indirici/toplayıcı çağrışımı yapar; yerine kullanım amacını anlatan kelimeler |
| Anahtar kelimeler tr | `liste,dışa aktar,kopyala,pano,menü çubuğu,txt,toplu,kanal,kurs,araştırma,kaydet,izleme` | `liste,kopyala,pano,menü çubuğu,txt,kanal,kurs,araştırma,izleme,ders,not,kaynakça,müfredat` (89) | Aynı gerekçe: `dışa aktar`, `toplu`, `kaydet` çıkar |
| Pazarlama adresi (iki dil) | `https://github.com/salihgencer/playlist-url-extractor` | Boş bırak (alan isteğe bağlı) ya da ürün sayfası açılınca `https://salihgencer.com/playlist-url-extractor/` | Açık kaynak depo "aynı kaynak kod başkasınca da gönderilebilir" okumasına açık; depo geçmişinde eski ad ve kazıma var. Ürün sayfası adresi bugün **404**, o yüzden şimdilik boş bırakmak tek güvenli seçenek |
| İnceleme notu | "New original app icon (a list sheet with a link badge)" | "(a list sheet with a chain link)" | İkon değişti; depodaki `metadata.md` güncellendi |
| What's New | "New app icon and refreshed design" | Kalsın | Doğru |
| Açıklama, ad, alt başlık | | Kalsın | "YouTube" yalnız atıf ve beyan paragrafında; "does not download" açık |

Önerilmeyenler: adı değiştirmek (Apple eşleşen adı söylemeden tahminle değiştirmek yeni bir benzerlik riski), açıklamaya rakip adı ya da "unique" gibi savunma cümleleri eklemek.

Depo tarafında yapılanlar: `LICENSE` (MIT) eklendi; README'ye İngilizce özet, ikon, ekran görüntüsü, destek/gizlilik bağlantıları kondu. Depo pazarlama adresi olarak kalırsa inceleyenin göreceği ilk şey artık bunlar.

Kalan riskler:

- **Ad ve kavram.** "Playlist URL Extractor" genel bir ad; benzer adlı uygulamalar taranmadı.
- **Depo geçmişi.** Eski ad, Go ikilisi ve kazıma herkese açık geçmişte duruyor. Geçmişi yeniden yazmak önerilmez (yıkıcı, ayrıca gizleme gibi görünür).
- **Dar işlev.** 4.3 kapansa bile 4.2 (asgari işlev) gündeme gelebilir.

## Bilerek dışarıda bırakılanlar

- Geliştirici hesabının adı ve takım kimliği.
- Başka bir hesaptan gönderme planı veya ihtimali.
- Extended Review uyarısına itiraz ya da savunma. Mesaj yalnız "ciddiye aldık, eksiksiz olana kadar göndermedik" der.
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
