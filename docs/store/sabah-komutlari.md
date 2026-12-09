# Sabah komutları — 2.0.0 (4) yayına hazırlık

Yazıldığı gün: 2026-12-09. Hiçbiri çalıştırılmadı; her adım Salih'in onayıyla. Sıra önemli: Worker çalışmadan build yüklenmez, build bağlanmadan mesaj gönderilmez.

## 1. Worker (Cloudflare)

Dizin: `proxy/`. Yerelde geçenler: `npm run check` (tsc, vitest 27/27, `wrangler deploy --dry-run`).

```bash
cd proxy && npm ci && npm run check

# Secret: değeri Salih girer (istemde yapıştırılır, komut satırına yazılmaz).
# Worker henüz yoksa wrangler "yeni Worker oluşturulsun mu" diye sorar: evet.
npx wrangler secret put YT_API_KEY

npx wrangler deploy --message "ilk yayın: 2.0.0 (4) için"
```

`wrangler.jsonc` içinde `secrets.required: ["YT_API_KEY"]` var; secret'ı deploy'dan önce koymak bu yüzden. Deploy "secret eksik" derse sıra doğru, değer girilmemiştir.

### Uçtan uca test

```bash
B=https://api.salihgencer.com/playlist-url-extractor
curl -s -w '\nHTTP %{http_code}\n' "$B/health"
# beklenen: {"ok":true}  HTTP 200
curl -s -w '\nHTTP %{http_code}\n' "$B/playlist?id=PLOU2XLYxmsIIAOskSyap13n9W-xOt_GP5" | cut -c1-400
# beklenen: HTTP 200, "playlist":{"id":…,"title":…}, dolu "items"
curl -s -w '\nHTTP %{http_code}\n' "$B/playlist?id=PLdoesnotexist000"
# beklenen: {"error":"PLAYLIST_NOT_FOUND",…}  HTTP 404
curl -s -w '\nHTTP %{http_code}\n' "$B/playlist?id=WL"
# beklenen: {"error":"PLAYLIST_UNSUPPORTED",…}  HTTP 400
# kahve-fali bozulmadı mı:
curl -s -w '\nHTTP %{http_code}\n' https://api.salihgencer.com/health
# beklenen: HTTP 200, "service":"kahve-fali"
```

`/health` hâlâ `{"error":{"code":"NOT_FOUND",…}}` dönüyorsa yol rotası devreye girmemiştir (aşağıdaki "Rota" bölümü). Yedek deneme adresi deploy çıktısındaki `*.workers.dev` adresidir (önek olmadan da çalışır: `/health`, `/playlist?id=…`).

### Geri alma

```bash
npx wrangler deployments list          # sürümleri gör
npx wrangler rollback [version-id]     # önceki sürüme dön (ikinci ve sonraki deploy'larda)
npx wrangler delete                    # ilk deploy'da dönülecek sürüm yok: Worker'ı ve rotasını kaldırır
```

`wrangler delete` Worker ile birlikte secret'ı da siler; yeniden deploy'dan önce `secret put YT_API_KEY` tekrarlanır. `wrangler delete` sonrası yol yine kahve-fali Worker'ına düşer (bugünkü durum). Uygulama o durumda "The service is temporarily unavailable" gösterir.

### Rota: hangisi kazanır

Yalnız yerel dosyalardan çıkarım; Cloudflare panelinden doğrulanmadı.

- `kahve-fali/backend/wrangler.jsonc`: `{"pattern": "api.salihgencer.com", "custom_domain": true}`. Custom domain, host'un tamamını (bütün yolları) o Worker'a bağlar; bu Worker host için origin gibi davranır.
- `proxy/wrangler.jsonc`: `{"pattern": "api.salihgencer.com/playlist-url-extractor/*", "zone_name": "salihgencer.com"}`. Yol rotası.
- kahve-fali yapılandırmasındaki not aynı tasarımı öngörüyor: "İleride başka Worker: route pattern `api.salihgencer.com/diger/*` ile path bazlı ayrılır."
- Beklenti: yol rotası custom domain'in önünde çalışır, yani `/playlist-url-extractor/*` bu Worker'a, geri kalan her şey kahve-fali'ye gider. İki yapılandırma çakışan aynı desen değil; deploy'un reddedilmesi beklenmez.
- Bugünkü 404'ün açıklaması rota çakışması değil, bu Worker'ın hiç deploy edilmemiş olması: yanıt gövdesi kahve-fali'nin (`backend/src/index.ts:201` ve `:619`, `NOT_FOUND` / "İstenen uç bulunamadı.").
- Bilinen boşluk: desen `/playlist-url-extractor/*`; sondaki eğik çizgisiz `/playlist-url-extractor` kahve-fali'ye gider. Uygulama yalnız `/playlist-url-extractor/playlist` çağırır, etkilenmez.

Beklenti tutmazsa (rota eklendi ama yanıt hâlâ kahve-fali'den): kahve-fali'ye dokunma; workers.dev adresiyle Worker'ın kendisini doğrula ve durumu Salih'e bildir.

## 2. Build 2.0.0 (4)

Arşiv gece alındı: `.build/PlaylistURLExtractor.xcarchive` (worktree `fix-10-build4`), sürüm 2.0.0, build 4, takım A6R928V6HS. ASC'de 4 numaralı build yok (yalnız `2.0.0` ve `3`, ikisi de 2026-08-04, süresi dolmuş).

Dışa aktarma gece **yapılamadı**:

```
error: exportArchive No signing certificate "Mac Installer Distribution" found
error: exportArchive No profiles for 'com.salihgencer.PlaylistURLExtractor' were found
```

Bu Mac'in anahtar zincirinde yükleyici sertifikası yok; ASC API'sinde de listelenmiyor (yalnız DEVELOPMENT, DISTRIBUTION, IOS_DISTRIBUTION). Xcode'un bunu çözmesi için `-allowProvisioningUpdates` gerekir; bu, Kerim Öz takımında yönetilen sertifika/profil oluşturur. Başkasının hesabında değişiklik olduğu için gece yapılmadı; Salih'in onayı gerekir.

Onay varsa (Worker testi geçtikten sonra):

```bash
cd ~/developments/worktrees/playlist-url-extractor/fix-10-build4
make archive          # gece alınan arşiv duruyorsa atlanabilir

# Yükler: ExportOptions.plist içinde destination=upload.
xcodebuild -exportArchive \
  -archivePath .build/PlaylistURLExtractor.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath .build/export \
  -allowProvisioningUpdates
# Xcode'da A6R928V6HS hesabı açık değilse şunları ekle (değerleri Salih verir):
#   -authenticationKeyPath <AuthKey.p8 yolu> -authenticationKeyID <KEY_ID> -authenticationKeyIssuerID <ISSUER_ID>

asc builds list --app 6797833220 --build-number 4          # işlenmesini bekle (VALID)
asc versions attach-build --app 6797833220 --version 2.0.0 --build-number 4
asc versions view --version-id 13b4a804-030f-476a-9934-fadaf4f27505 --include-build   # geri oku
```

Yalnız yerelde `.pkg` üretmek (yüklemeden) için `ExportOptions.plist` kopyasında `destination` değerini `export` yap; aynı sertifika gereksinimi geçerlidir.

Alternatif: Xcode Organizer'da arşivi aç (`open .build/PlaylistURLExtractor.xcarchive`), Distribute App → App Store Connect.

Yüklemeden sonra yayın derlemesiyle elle dene: yapıştır → Extract Links → Copy All → Save as Text File; sonra `PLdoesnotexist000`.

## 3. ASC metinleri (öneri; gece hiçbir şey yazılmadı)

Ayrıntı ve gerekçe: `resolution-center-4-3a-draft.md`, "Metadata önerileri".

## 4. Resolution Center

Mesaj: `resolution-center-4-3a-draft.md`, "Message to paste". 1 ve 2 bitmeden gönderilmez.
