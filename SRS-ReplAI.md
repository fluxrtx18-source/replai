# ReplAI — Kısa SRS (as-built)

Tarih: 2026-12-08 · Kaynak: repo head `518b445` (kirli ağaç: pbxproj, xcstrings) + App Store Connect (salt-okunur).
Amaç: Phase B "4C Midnight Editorial" tasarımını denetlemek için bugünkü davranışın referansı. Bu belge yeni gereksinim koymaz; kodda olanı yazar.

## 1. Ürün
- App: "ReplAI: AI Relationship Coach", ASC id 6761669871, bundle `com.huseyinataseven.replai`.
- Canlı: 1.0 `READY_FOR_SALE`, 35 locale, yaş 4+.
- Abonelik grubu "ReplAI Premium": `com.replai.weekly`, `.monthly`, `.yearly` (hepsi APPROVED).
- Platform: iOS 26+, Apple Intelligence cihazı. Tamamen on-device: Vision OCR + Foundation Models. Ağ çağrısı yok (StoreKit hariç).
- Görünüm: yalnız koyu (`.preferredColorScheme(.dark)`, `ReplAIApp.swift:14`).
- Mimari: SwiftUI + `@Observable` (TCA yok). Token kaynağı `AppDesign.swift`.

## 2. Fonksiyonel gereksinimler

| ID | Gereksinim | Kaynak |
|---|---|---|
| F-01 | Home: başlık "ReplAI", "Know what to say.", açıklama metni | `HomeHeaderView.swift` |
| F-02 | Free kullanıcıya usage badge: "Calm tone always free · Upgrade for all 6 + insights" | `UsageBadgeView.swift:12`, `HomeView.swift:19-21` |
| F-03 | Free kullanıcıya toolbar "Upgrade" → Paywall sheet. Abonede badge ve Upgrade yok | `HomeView.swift:34-40` |
| F-04 | "How it works" kartı, 3 adım | `HowItWorksCard.swift` |
| F-05 | CTA "Choose Screenshot" → PhotosPicker; yüklenirken spinner; hata alert'i | `MainActionButton.swift` |
| F-06 | Gizlilik satırı "Your data never leaves your device" | `HomeActionSection.swift:10` |
| F-07 | Share Extension → `replai://analyze` + nonce; foreground'da kurtarma; 120 sn'den eski görsel atılır | `HomeView.swift:71-127` |
| F-08 | Action Extension; `replai://paywall` Paywall açar | `HomeView.swift:81-83` |
| F-09 | Analiz durumları: `extractingText` "Reading your conversation...", `analyzing` "Finding the right words...", `complete`, `failed` | `AnalysisView.swift:54-58`, `AnalysisViewModel.swift` |
| F-10 | Hata: "Couldn't Read Screenshot" + mesaj + "Try Again" | `AnalysisErrorView.swift` |
| F-11 | Sonuç: duygusal özet kartı "What's happening" (yalnız abone; free'de bulanık teaser + "Emotional insight") | `AnalysisResultsView.swift`, `PaywallGate.swift` |
| F-12 | 6 ton kartı: Calm, Assertive, Heartfelt, Playful, Firm, Gentle. Metin runtime'da model üretir | `ReplyTone.swift`, `ConversationAnalysis.swift` |
| F-13 | Free: yalnız Calm açık; diğerleri bulanık + "Upgrade to unlock" → Paywall | `PaywallGate.swift:27` |
| F-14 | Model önerdiği tona "Suggested" rozeti | `ReplyCardView.swift:125` |
| F-15 | Karta dokun → kopyala; pano 120 sn sonra sona erer; "Copied" 2 sn | `AnalysisViewModel.swift:73-92` |
| F-16 | Paywall: başlık "Unlock ReplAI", "Unlimited analyses. Always the right words.", 4 özellik satırı | `PaywallHeaderView.swift`, `PaywallFeaturesCard.swift` |
| F-17 | Plan listesi StoreKit'ten, fiyata göre sıralı; yıllık ön seçili; yıllıkta "Best Value", aylık/yıllıkta haftalığa göre "save %" | `PaywallView.swift:67`, `PlanRowView.swift` |
| F-18 | Paywall durumları: yükleniyor (spinner), ürün yok ("Could not load plans" + Retry), satın alınıyor (CTA spinner), başarı (otomatik kapanır), hata (kırmızı metin), restore (spinner "Restoring...", sonuç yoksa "No active subscription found for this Apple ID.") | `PaywallView.swift`, `SubscriptionManager.swift` |
| F-19 | Footer: "Restore Purchases", "Subscription auto-renews. Cancel anytime in Settings.", "Privacy Policy · Terms of Service" | `PaywallFooterView.swift` |
| F-20 | Abonelik durumu App Group'a yazılır (extension için) ve her foreground'da yenilenir | `SubscriptionManager.swift:148`, `HomeView.swift:54` |

## 3. Kota
- Kota yok. Free kullanıcı sınırsız analiz yapar; sınır içerikte (F-11, F-13).
- `UsageTracker` haftalık sayaç tutar (yalnız free), ama hiçbir yerde gösterilmez veya kullanılmaz.

## 4. Fonksiyonel olmayan
- Gizlilik: analiz başına yeni `LanguageModelSession`; girdi 8.000 karakterle kesilir; prompt injection'a karşı `</conversation>` kırılır.
- OCR: görsel en uzun kenar 2048 px'e küçültülür.
- Erişilebilirlik (mevcut): kilitli kartlar VoiceOver'a metni okutmaz; Reduce Motion geçişte uygulanır. Eksik: birkaç sabit `.font(.system(size:))` (ReplyCardView 11-13 pt, PlanRowView 10-12 pt, footer `.caption`).

## 5. Tutarsızlıklar (tasarımdan bağımsız, karar gerekir)

| # | Bulgu | Kanıt |
|---|---|---|
| T-1 | Repo `metadata/` ve review notes "3 free analyses per week / unlimited" diyor; kodda kota yok | `metadata/version/1.0/en-US.json`, `metadata/review/notes.txt` |
| T-2 | Paywall "Unlimited analyses" vaat ediyor; free zaten sınırsız. Gerçek fark: 5 ton + duygusal özet | `PaywallHeaderView.swift:15` |
| T-3 | Üç farklı yasal alan adı: kod `fluxrtx18-source.github.io`, repo metadata `huseyinataseven.github.io`, canlı açıklama Terms `app-2.forvibe.app` | `PaywallFooterView.swift:8-9`, ASC en-US |
| T-4 | Canlı açıklama "Weekly Progress: Track your usage" diyor; uygulamada böyle ekran yok | ASC en-US description |
| T-5 | Review notes "Analyze a Screenshot" diyor; buton "Choose Screenshot" | `notes.txt`, `MainActionButtonLabel.swift:15` |

## 6. Phase B (4C) denetimi — 2026-12-08

Figma çağrıları: 6 `get_screenshot` (51:823 Handoff, 51:3 Home, 51:313, 51:331 Loading, 51:506 Paywall, 54:223 Kontrol). Results karesi okunmadı (prompt'ta node id yok).

| Ekran | Uyum | Sapma / risk |
|---|---|---|
| Home free | ✅ Hiyerarşi, tüm metinler kaynakla aynı; serif başlık + italik slogan; rozet tek satır; 01/02/03 mono numara | Upgrade görsel olarak düz metin: kodda 44pt hit alanı şart. Rozet mono ~12pt, AX boyutlarda 3+ satıra sarar (handoff kabul ediyor) |
| Home subscribed | ⚠ Kare görmedim; handoff "Home subscribed" çizildiğini söylüyor | — |
| Loading 1/2 | ✅ İki gerçek aşama sıralı, aktif vurgulu, yüzde yok, ekstra adım yok | Pasif aşama metni çok soluk (göz kararı ~1.5:1). Ortak kural metin ≥4.5:1 ister |
| Paywall | ✅ Başlık/özellik/footer metinleri aynı; seçili kart bakır çerçeve + tint; StoreKit yer tutucuları | ❌ "Best Value" rozeti çizilmemiş (prompt koru diyor). "save %" rozeti çizilmemiş. Header glifi kaldırılmış. Restore/Privacy/Terms görselde soluk, ölçülmedi. Özellik ikonları tire ile değişmiş |
| Results | ? | Handoff: ton renkleri kaldırıldı (yalnız metin etiketi). Prompt: "tone colours as in Phase B" → çelişkili değil ama handoff bunu açık karar olarak bırakmış |

Prompt ile kaynak arasında tasarım dışı çelişki: Paywall "Unlimited analyses" metni korunuyor ama free zaten sınırsız (T-2).

## 7. Kararlar — Hüseyin, 2026-12-08

| # | Karar |
|---|---|
| K-1 | Sonuç kartları: ton renkleri kalkar; ton adı metinle + tek bakır vurgu (Phase B konsepti) |
| K-2 | Paywall: "Best Value" (yıllık) ve hesaplanan "save %" rozetleri kalır (Figma'ya eklenmemiş olsa da kodda korunur) |
| K-3 | Paywall alt başlığı değişecek. Figma'ya önerilen metin kondu: "All 6 tones. Full emotional insight." (Claude + Gemini ortak). ~~Hüseyin onayı bekliyor.~~ → **Hüseyin 2026-12-08: onaylandı.** Kod ve 32 çeviri henüz değişmedi (§14) |
| K-4 | Paywall header glifi `heart.text.clipboard.fill` kalkar |
| K-5 | Kural gereği (soru değil): Loading pasif aşama metni ≥4.5:1 (textSecondary), Upgrade 44pt hit alanı, footer linkleri ≥13pt ≥4.5:1 |

## 8. Öneriler — Claude ve Gemini (2026-12-08)

| Soru | Claude | Gemini (Neon) |
|---|---|---|
| K-1 ton renkleri | Metin + bakır | Aynı |
| K-2 rozetler | İkisi de kalsın | Aynı |
| K-3 alt başlık | A, B ya da Gemini'ninki → Gemini'ninki | "All 6 tones. Full emotional insight." (36 karakter, çeviriye yer bırakır) |
| K-4 glif | Kaldır | Aynı |
| T-1 kota | Repo metadata + review notes düzelsin, kodda kota olmasın | Aynı. Review notes gerçek kilidi (Calm + özet) anlatsın |
| T-3 alan adları | Tek alan adı. Kodda canlı olan `huseyinataseven.github.io/replai` | Tek alan adı. forvibe sizinse o, değilse github.io. Uyumsuz link 3.1.2 ret riski |
| T-4 "Weekly Progress" | Açıklamadan çıkar | Aynı, 2.3 riski |
| T-5 buton adı | Review notes "Choose Screenshot" desin | Aynı |
| K-5 loading kontrast | textSecondary | Aynı + aktif aşamayı ağırlıkla ayır |

## 9. Figma değişiklikleri (2026-12-08)

- Paywall ×4 kare: Restore / Privacy / Terms artık text-secondary, 44pt satırlar. Alt başlık K-3 önerisiyle değişti. Kareler kaydırmanın tamamını gösteriyor.
- Plan row bileşeni: "Best Value" ve "Savings" özellikleri eklendi. Yıllıkta ikisi, aylıkta Savings açık.
- Reply card bileşeni: "Suggested" özelliği eklendi (mevcut gizli rozete bağlandı). 4 sonuç karesinde Calm'da açık.
- Loading 1/2: aktif aşama Semibold + text, pasif Regular + text-secondary.
- Yeni kareler (y=5140): Results free (kilitli), Action extension results, Paywall restoring, Restore — none found, Purchase error. Yeni token: `danger`.
- Handoff karesine "Update 2026-12-08" bölümü eklendi.

## 10. Tutarsızlık çözümü (2026-12-08)

Canlı URL kontrolü (curl): çalışan `fluxrtx18-source.github.io/replai/{privacy,terms}` ve `replai.forvibe.app` (+ `/terms-of-use`, `/privacy-policy`). Kırık (404): `app-2.forvibe.app` (34 dilde privacy, support, marketing, açıklamadaki Terms), `huseyinataseven.github.io/replai/*`, terms.html'deki Apple linki (`/dev/stattus/`).

Kanonik seçim (öneri, uygulandı yerelde): yasal = `fluxrtx18-source.github.io/replai` (kod zaten bunu kullanıyor, repo `docs/`), destek/pazarlama = `replai.forvibe.app`.

| # | Durum | Yapılan (yerel) |
|---|---|---|
| T-1 kota | ✅ yerel | `metadata/review/notes.txt` gerçek kilidi anlatıyor; `docs/terms.html` "limited number of times" → Calm ücretsiz + diğerleri abonelikle |
| T-3 alan adları | ✅ yerel | `metadata/app-info/*` privacy → fluxrtx18; `metadata/version/1.0.1/*` support/marketing → replai.forvibe.app, açıklamadaki Terms → fluxrtx18 terms (th'ye Terms satırı eklendi) |
| T-4 Weekly Progress | ✅ yerel | 35 dilde 6. madde silindi (`version/1.0.1`) |
| T-5 buton adı | ✅ yerel | review notes "Choose Screenshot" |
| Apple link | ✅ yerel | terms.html → `apple.com/legal/internet-services/itunes/` |

`metadata/version/1.0` = canlı ASC anlık görüntüsü (35 dil). `review-information.json` repoya alınmadı (kişisel iletişim bilgisi içeriyor).
Canlıya çıkması için: ASC'de yeni sürüm (1.0.1) + metadata apply + canlı review notes güncellemesi + `docs/` push. Hiçbiri yapılmadı.

## 11. Karar: yalnız GitHub linkleri (Hüseyin, 2026-12-08)

forvibe tamamen çıkarıldı. Bölüm 10'daki "destek/pazarlama = replai.forvibe.app" seçimi **aşıldı**.

| Alan | URL |
|---|---|
| Privacy | https://fluxrtx18-source.github.io/replai/privacy |
| Terms | https://fluxrtx18-source.github.io/replai/terms |
| Support | https://fluxrtx18-source.github.io/replai/support (yeni `docs/support.html`) |
| Marketing | https://fluxrtx18-source.github.io/replai/ (yeni `docs/index.html`) |

ASC 1.0.1: 35 dilde 4 link uygulandı ve geri okundu (forvibe = 0). Support ve marketing sayfaları `docs/` push edilene kadar 404 verir.

## 12. Tutarlılık taraması ve düzeltmeler (2026-12-08)

Workflow: 7 tarayıcı, 3 şüpheci/bulgu. Ham 73 → birleşik 62 → doğrulanan 56, çürütülen 6.

### ASC (uygulandı, geri okundu)

- 1.0.1 metadata: 35 dilde açıklama (ton adları uygulamayla aynı, "data-driven" kalktı, Weekly Progress kalktı), keywords (bozuk/İngilizce dolgu kelimeler temizlendi), whatsNew = "Bug fixes and improvements." çevirileri. Geri okuma 0 uyuşmazlık, forvibe 0.
- Özel EULA silindi → Apple standart EULA. Eski metin yedekte: `metadata/asc-backup/eula-custom-2026-12-08.txt` (forvibe URL/e-posta, "app" yer tutucusu, analitik iddiası, 18+, Kaliforniya hukuku içeriyordu).
- Abonelikler: 3 yeni abonelik sürümü, en-US açıklamalar "All 6 reply tones and emotional insight. …" (Unlimited analyses ve sabit %66 kalktı). 1.0.1 ile incelemeye gider.

### Repo (yerel, commit yok)

- docs: D11 Last updated set to December 8, 2026 in both (Effective date left unchanged).; D12 Section 2 screenshot line now says 'never uploaded or transmitted' plus the temporary App Group write with iOS file protection. The App Group section now says the file is deleted when ReplAI opens and reads it (discarded if older than 2 minutes) and is file-protected.; D13 The usage counter is now described as a weekly count plus week start date in App Group UserDefaults. Added that copied replies expire from the clipboard after 2 minutes.; D14 Section 5 now says 'unlock the other five reply tones and the emotional insight'. Section 6 now says 'circumvent any technical protections or the subscription paywall'.; D17 App Group section now says the Share Extension writes the file and nonce, and the Action Extension only reads subscription status.
- kod (24 düzeltme): D19 Wrapped all user-facing error literals in String(localized:); D20 Best Value badge uses String(localized:); D23 Added same-language instruction to prompt (not tried on device); D27 isSubscribed now derived from Transaction.currentEntitlements productIDs (activeProductIDs). App Group cache is written from that set. loadProducts calls refreshEntitlements before fetching products. restore() uses isSubscribed. activeSubscription kept for existing tests.; D28 downscaled works in pixels and renders with format.scale=1 and opaque=true; D29 Added static truncated() that keeps the suffix (newest messages); 2 tests; D30 Foreground hook now listens to didBecomeActiveNotification (fires on cold launch). Nonce consumption keeps it race-safe.; D31 Added purchaseNotice (neutral, non-red) set on .pending with the proposed text. No unit test: Product.purchase can't be mocked.; D33 request.automaticallyDetectsLanguage = true; D35 Static savingsPercent rounds plain to 0 digits and returns nil when pct <= 0; 2 tests; added import Foundation to the test file; D36 Added .localOnly: true to pasteboard options (contested 2-1, applied as proposed); D37 guard !Task.isCancelled after the sleep; D50 Added .isSelected trait to the plan button and hid SelectionIndicator from accessibility; D51 Added accessibilityLabel("Choose Screenshot") to the picker and hid the overlay from accessibility (minimal fix, no restructure); D52 Replaced fixed .system(size:) fonts with Dynamic Type styles via new AppDesign.Font.footnote and .caption (.caption minimum); D53 savings color changed to (0.10,0.50,0.25); badge font is now caption; D54 Added Color.accentText (0.68,0.55,1.0), used for Upgrade, Retry, summary label, lock chip and Suggested; D55 Removed opacity 0.7 from the subscription text and /week label; subscription text is .footnote; separator hidden from accessibility; D57 Retry gets minHeight 44 and contentShape; D58 frame(minHeight: 56); step circle uses @ScaledMetric (ViewThatFits for CTAs not added); D59 Title row uses ViewThatFits (HStack, then VStack) and the name has fixedSize vertical; D60 Accessibility label includes Suggested when recommended; copyReply posts an AccessibilityNotification.Announcement("Copied"); D61 Added .isHeader trait to the four headings; D62 Posts an Announcement when purchaseError or purchaseNotice changes (no scroll-to)
- Test: repo pbxproj'de ReplAITests hedefi yok (kirli pbxproj başkasının). xcodegen kopyasında 75 test geçti, SubscriptionManagerTests restore() simülatörde takıldığı için atlandı.

### Karar bekleyenler (durum 2026-12-08, §13 sonrası)

Açık (Hüseyin karar verecek):
- ~~K-3: Paywall alt başlığı.~~ → onaylandı 2026-12-08, kodda ve 32 dilde (§15).
- ~~Kod yeniden tasarımının zamanı.~~ → Hüseyin 2026-12-08: 1.0.1 (§15).
- ~~Uygulama ikonu.~~ → Hüseyin 2026-12-08: B (serif R + bakır çizgi). Harf New York fontundan değil, özgün vektör çizimden (§15).
- ~~Mağaza görselleri: pre-submission, ertelendi.~~ → Hüseyin 2026-12-08: yeni 5 slaytlık görseller 8 dilde yüklendi, iPad seti kaldırıldı (§15).
- ~~D7 (metadata, medium): 'Six reply tones' vaadi free/paid ayrımı olmadan veriliyor.~~ → Hüseyin 2026-12-08: 35 dilde açıklamaya Terms satırından önce bir paragraf eklendi (en: "Free and Premium: Calm replies are always free. A Premium subscription unlocks the other five tones and emotional insight."). Terimler uygulamanın çevirilerinden; bir çevirmen ve bir bağımsız denetçi ajan (13 dilde düzeltme). ASC'ye uygulandı, 35 dil geri okundu, fark yok; validate 0 engel. Görseller değişmedi. Riskli: fi ("ton" kelimesi düşük), he/ar-SA çift yönlü metin görünümü ASC'de bir kez bakılmalı.
- ~~D10 (asc, medium): Terms/Privacy 13+ diyor, ASC hesaplanan derece 4+.~~ → Hüseyin 2026-12-08: belgeler 4+'ya uydurulur. `docs/terms.html` §3 (asgari yaş yok; reşit olmayanlar veli izniyle, abonelikler Ask to Buy ile) ve `docs/privacy.html` §7 (kimseden kişisel veri toplanmıyor, çocuklar dahil) yeniden yazıldı. ASC derecesine dokunulmadı.
- D25 (code, low): NSPhotoLibraryUsageDescription yalnız İngilizceydi. → 2026-12-08: anahtar `ReplAI/App/Info.plist`'ten silindi (tek kullanım `MainActionButton` içindeki `PhotosPicker`; süreç dışı çalışır, izin istemez). Build 1.0.1 (6) Hüseyin onayıyla 2026-12-08'de arşivlendi ve yüklendi: ASC build `285656d2-a91b-4022-87cf-ad03e84bb61c`, VALID, şifreleme exempt. Arşiv kontrolü: uygulama + iki eklenti 1.0.1 (6), fotoğraf anahtarı yok, PrivacyInfo üçünde var. Hüseyin onayıyla 1.0.1 sürümüne bağlandı; geri okundu: build 6, VALID, sürüm PREPARE_FOR_SUBMISSION. App Review gönderimi yapılmadı. Simülatörde seçici testi yapılmadı.
- D45 (asc, low): Weekly/Monthly marketSettings = App Store + Apple Business + Apple School, Yearly = yalnız App Store. Hüseyin 2026-12-08: hepsi yalnız App Store. API reddetti: "Removing APPLE_BUSINESS or APPLE_SCHOOL churns existing customers and requires the Account Holder role" (API anahtarı Account Holder değil). Hüseyin ASC web'den Account Holder olarak kaldırmalı. Gönderimi engellemez. → Hüseyin 2026-12-08: olduğu gibi kalsın (bilgi notu).
- ~~D46b (asc, low): Abonelik görselleri yok.~~ → Hüseyin onayıyla 2026-12-08: 1024×1024 yazısız görseller (konuşma balonu + 6 ton noktası, süre = çubuk sayısı 1/2/3) weekly/monthly/yearly v2 sürümlerine yüklendi, üçü COMPLETE. `asc validate`: 0 hata, 0 uyarı, 4 bilgi.
- ~~D47 (asc, high): App Privacy yanlış beyan (Payment Info + Photos, Linked to You).~~ → Hüseyin 2026-12-08: ASC'de "Data Not Collected" olarak düzeltildi ve yayınlandı (Hüseyin'in 15:23 ekran görüntüsüyle doğrulandı: "Published a few seconds ago", Product Page Preview "Data Not Collected"). Yayın türü MANUAL (bilgi).

- ~~C-1 (code, medium, 2.1): Apple Intelligence yok/kapalıyken analiz yalnız "Analysis failed" diyordu.~~ → Hüseyin 2026-12-08 (uyum denetimi sonrası): `AICoachService` önce `SystemLanguageModel.default.availability` okur; deviceNotEligible / appleIntelligenceNotEnabled / modelNotReady (+ ileride eklenen nedenler) için açık mesaj atar. 3 yeni metin 32 dilde (`Localizable.xcstrings`, yalnız ekleme). Test `ReplAITests/AICoachServiceTests.swift`; tüm paket 89/89 geçti. Codex: ms çevirisi reddi → düzeltildi → APPROVE. Build 1.0.1 (7) yüklendi: `4086b857-6367-4ab2-b401-6c97e0350fc6`, VALID; arşivde 3 hedef 1.0.1 (7), tr metinleri doğrulandı. Gerçek cihazda Apple Intelligence kapalıyken görünüm denenmedi.
- ~~C-2 (code, low): Liquid Glass/hareket denetimi (2026-12-08): özel glass yok (doğru; sistem toolbar/sheet otomatik glass alır, düz koyu zemin). Tek bulgu: `ReplyCardView` "Suggested" rozetinin `.scale` geçişi Reduce Motion'a bağlı değildi.~~ → Hüseyin 2026-12-08: Reduce Motion açıkken `.opacity`. Build 1.0.1 (8) `275f65f4-4db8-48eb-8860-373e280d0cb9` VALID; tüm paket 89/89 (ilk koşu simülatör kapanması yüzünden düştü, kod hatası değil, tekrar koşu geçti). Hüseyin onayıyla 1.0.1'e bağlandı (build tarafından geri okundu; sürüm uç noktası Apple 500 veriyordu).
- **App Review gönderildi** (Hüseyin onayı 2026-12-08): review submission `36a1cc38-86e3-4572-9229-1ac2ba7dd93e`, 15:09 UTC, WAITING_FOR_REVIEW. İçerik: 1.0.1 build 8, abonelik v2 (weekly/monthly/yearly, tanıtım görselleri), CPP v2 (`replai://home`). Geri okuma: sürüm, 3 abonelik ve CPP v2 WAITING_FOR_REVIEW; CPP v1 onaylı ve yayında kalıyor. Yayın türü MANUAL: onaydan sonra `asc versions release` ile elle yayınlanır.
Kapandı: D9 (docs push), D18/D21/D22/D26 (§13 yerelleştirme), D40 (EULA silindi), D41 (yaş derecesi dolduruldu), D42 (1.0.1 (5)), D46 (abonelik yerelleştirmeleri), D48 (PrivacyInfo), D49 (şifreleme anahtarı).

### Çürütülenler

- D15: Abonelik şartları 3.1.2 için eksik: ücret zamanı, fiyat/süre, yönetim; paywall 'Cancel anytime' belirsiz
- D16: Tagline tutarsız: web 'Smart Reply Coach', ASC 'AI Relationship Coach'
- D24: '100% on-device' çevirileri '%%' içeriyor, anahtarda tek '%' var → **çürütme yanlıştı.** Simülatörde (de) ekranda "100 %% lokal" göründü; §13'te düzeltildi.
- D38: UsageTracker haftalık sayaç yazılıyor ama hiçbir kapıda okunmuyor (ölü kod)
- D39: Paywall/sheet açıkken gelen paylaşılan görsel nonce ve dosya tüketildikten sonra kaybolabiliyor
- D56: Ton rozeti metni kendi renginin %15 zemininde 2.8-4.0:1

### Bağımsız denetim (Codex, ISTJ) ve doğrulama

- Codex: REJECT, 2 madde. P1 `PlanRowView.savingsPercent` MainActor izolasyonu → `nonisolated static` yapıldı. P2 yeni `String(localized:)` metinlerinin xcstrings çevirisi yok → kilitli (xcstrings başkasının), karar bekliyor (D21/D22 ile aynı iş). → Kapandı: D21/D22 §13 yerelleştirmesinde çözüldü.
- Build: xcodegen kopyası (Swift 6, strict concurrency complete) TEST BUILD SUCCEEDED. ReplAITests: 75/75 geçti (SubscriptionManagerTests hariç).
- SubscriptionManagerTests: iki restore testinden biri simülatörde `AppStore.sync()` yüzünden bitmiyor; HEAD sürümünde de aynı → önceden var olan durum, bu değişiklikten değil.
- Simülatör klonları silindi, cihaz kapatıldı.

## 13. 35 dil, proje ve abonelikler (2026-12-08)

Uygulama (yerel, commit yok):
- `Localizable.xcstrings`: 78 anahtar × 32 dil (ar, ca, cs, da, de, el, es, fi, fr, he, hi, hr, hu, id, it, ja, ko, ms, nb, nl, pl, pt, pt-PT, ro, sk, sv, th, tr, uk, vi, zh-Hans, zh-Hant). Eksik çift 0. Workflow: 10 çevirmen + her dil için 1 doğrulayıcı, 32/32 onay. Birleştirme script'i format belirteçlerini ve mevcut çevirilerin değişmediğini denetledi.
- Kalkan 5 eski anahtar: "%@ reply: %@", "6 tone-matched reply options", "Calm tone always free · …", "Couldn't open ReplAI…", "Unlimited analyses every week".
- "100% on-device" anahtarı format string değil (`LocalizedStringKey` literal). `%%` ekranda iki işaret olarak görünüyordu (de/es/fr/it/pt'de önceden var olan hata). Tüm dillerde tek `%`. `save.percent` ise `String(format:)` ile geçtiği için `%%` kalır.
- Proje: 1.0.1 (5) uygulama ve iki extension'da; `generate_xcodeproj.py`, `project.yml`, pbxproj uyumlu. PrivacyInfo.xcprivacy üç hedefte (takip yok, veri toplanmıyor; UserDefaults CA92.1/1C8F.1, FileTimestamp C617.1 yalnız uygulamada). `ITSAppUsesNonExemptEncryption = NO`. knownRegions 27 yeni dil. ReplAITests hedefi repo projesinde.
- Codex P2 (önceden var olan): `refreshEntitlements` süresi geçmiş tarihli işlemleri eliyordu, bu yüzden Billing Grace Period'daki abone Premium'u kaybediyordu. Filtre kaldırıldı; `currentEntitlements` süresi dolanları zaten vermiyor.

ASC (uygulandı, geri okundu):
- 1.0.1 metadata: 53 alan (34 açıklama, 16 promo, 3 keywords). Ton adları uygulamanın çevirileriyle aynı, İngilizce kalıntılar ("insights", "on-device", "Share Extension", "Coach") ve bozuk çeviriler düzeltildi. Geri okuma: 35 dil, 0 uyuşmazlık.
- Abonelik v2 sürümleri (weekly 321b8567…, monthly 390f8226…, yearly bcf9424e…): 34 dil × ad + açıklama eklendi (ad ≤ 30, açıklama ≤ 55 karakter). Geri okuma: her biri 35 dil, 0 uyuşmazlık. Paywall'daki plan adları (`product.displayName`) artık dile göre gelir.

Doğrulama:
- Build (Swift 6, strict concurrency) geçti. ReplAITests 75/75 (SubscriptionManagerTests hariç, `AppStore.sync()` simülatörde takılıyor, HEAD'de de aynı).
- Simülatörde görüldü: de (Home + paywall tamamen Almanca, "100 % lokal"), ar (RTL yansıması doğru), ja (taşma yok).
- Görülmedi: Billing Grace Period çalışma zamanında denenmedi (StoreKit test oturumu yok); yerel `Configuration/StoreKit.storekit` plan adları yalnız İngilizce (simülatörde "Weekly" görünür, mağazada çeviri gelir).
- Codex (ISTJ) 2. tur: REJECT (P2 grace period) → düzeltme → APPROVE. Katalog bütünlüğü, PrivacyInfo, 1.0.1 (5) ve şifreleme anahtarı Codex tarafından da kontrol edildi.

## 14. Figma 4C tasarım sistemi (2026-12-08)

Kaynak: `Figma_Professional_Full_MCP_iOS_Raporu.md` yönergesi. Kararlar (Hüseyin): 4C görünüm korunur ve sisteme dönüşür; Dark + AX3 metin modu; K-3 onaylı; en fazla 30 ücretli Figma çağrısı (30 kullanıldı, ≤1/10 sn).

Figma (`6qQkUk6xh5pFLEFpGsRMJr`):
- Library `100:2`: `ReplAI / Semantic` değişkenleri (surface, text, accent, border, status, radius, space), `ReplAI / Type` (Default, AX3) ve 25 metin stili `ReplAI/T/<iOS stil>/…`. 14 bileşen; durumlar varyant, değişen metin TEXT özelliği. Açıklamalarda SwiftUI karşılığı var.
- Screens & Prototype `100:3`: 25 kare, 6 bölüm (Home, Analysis, Results, Paywall, Extensions, AX3). Yeni: Paywall pending (Ask to Buy) ve 3 AX3 karesi. Home'un üç hali artık aynı 4C düzeninde. 43 prototip bağlantısı, 4 akış başlangıcı.
- Handoff `100:4`: token + kontrast tablosu, bileşen → Swift haritası, kare node id'leri, paywall durum matrisi, erişilebilirlik kuralları, açık kararlar. 15 Dev Mode erişilebilirlik notu.
- Phase B sayfası `51:2` arşiv olarak duruyor.

Repo: `design/handoff/ReplAI-figma-handoff.md` + `figma-library.png`, `figma-screens.png`, `figma-handoff.png` (commit yok).

Doğrulama:
- Kontrast: tüm metin çiftleri ≥ 6.24:1 (en düşük accent/primary üstünde surface/raised).
- AX3: üç karede yatay taşma 0, kesilen metin 0 (script ölçümü + ekran görüntüsü).
- Handoff'taki 14 `dosya:satır` atfı ve paywall metinleri kodla karşılaştırıldı; yanlış iki token adı (`Color.error`, `Radius.card/control`) düzeltildi.
- Codex (ISTJ), 2 tur. 1. tur REJECT, 5 madde: ekran kenar boşluğu kodda `Spacing.md` (16), "Restoring...", Continue yalnız `selectedProduct != nil && !isPurchasing`, iki ayrı "plans unavailable" metni, VoiceOver'da hedef ile bugünkü durum. 2. tur REJECT, 2 P2: restore satırlarında Continue seçime bağlı; hata metinleri Release'e özel. İkisi de düzeltildi. Döngü sınırı nedeniyle 3. tur koşulmadı. Bu düzeltmeler yalnız md'de; Figma Handoff panosunda eski ifade kaldı (bütçe bitti). md esas alınır.

Açık:
- Adlandırılmış sürüm "4C System v1" elle kaydedilmeli (plugin API `saveVersionHistoryAsync` desteklemiyor).
- ~~Kod hâlâ eski mor paleti ve `.rounded` fontları kullanıyor.~~ → Hüseyin 2026-12-08: 4C 1.0.1'de kodda (§15).
- ~~K-3 kod + 32 çeviri. Home adım numarası.~~ → Yapıldı: K-3 kodda ve 32 dilde; Home adımları mono "01" (§15).

## 15. 4C kodda, 1.0.1 hazırlığı (2026-12-08)

Karar (Hüseyin, 2026-12-08): 4C tasarımı 1.0.1'de yayınlanır; yeni 4C ikonu (seçenekler çizilir, Hüseyin seçer); 6 dilde yeni mağaza görselleri; yeni What's New metni.

Kod (`ReplAI/`, iki eklenti):
- `AppDesign.swift`: 4C renkleri, `Radius.card` 10 / `control` 8, `Typography` + `.appFont()` (`@ScaledMetric`, AX5'e kadar ölçeklenir). Eklentiler aynı dosyayı derler.
- Home, Analysis (yükleme, hata, sonuç, yanıt kartı), Paywall, Share ve Action ekranları spec'e göre (`4c-spec.md`, Figma 103:*). Ton renkleri ve ikonları kalktı; kilitli kartta "Copy" gösterilmez.
- Tek metin değişikliği: paywall alt başlığı `All %lld tones. Full emotional insight.` (32 dil, çevirmen + bağımsız doğrulayıcı). Eski "Unlimited analyses…" anahtarı katalogdan silindi.
- Katalog düzeltmeleri: "Know what to say." de/es/fr dilbilgisi, de "Was gerade passiert", pt "Escolher captura de tela", pt rozet metni.
- DEBUG-only mağaza fikstürü: `-ScreenshotFixture analysis|paywall|home`, `-FixtureSubscribed YES` (`AnalysisViewModel.swift`, `HomeView`, `SubscriptionManager.isSubscribed`); Release'de derlenmez.
- Doğrulama: build yeşil; 84 birim testi geçti. `SubscriptionManagerTests` içindeki iki `restore()` testi simülatörde gerçek `AppStore.sync()` çağırıp Apple hesabı girişinde takılıyor (önceden var olan sorun); bu turda atlandı.
- Simülatör (iPhone 18 Pro): Home, Analysis (abone/ücretsiz), Paywall varsayılan ve AX3 boyutta; kesilme yok.
- Bağımsız denetim (Codex, ISTJ): 1. tur RET, 2 bulgu: (1) hata ekranı AX5'te kayamıyordu → `ScrollView` + `minHeight`, AX5'te mesaj ve "Try Again" kaydırınca erişilebilir; (2) Action eklentisi `.analyzing` durumunda "Finding the right words..." metnini kaybetmişti → duruma göre metin. 2. tur ONAY. Düzeltme sonrası build yeşil, 84 test geçti.

ASC 1.0.1 taslağı (gönderim yok):
- What's New 35 dilde yazıldı, geri okumada fark yok. "35 dil" yerine "33 dil" (en + 32).
- Ekran görüntüleri: gerçek simülatör yakalaması + deterministik birleştirme (`screenshots/pre-submission/v1.0.1/`). ~~**Durum: pre-submission, ertelendi (Hüseyin 2026-12-08).**~~ → Yerlerini editörle yapılan yeni görseller aldı (aşağıda, "Yeni mağaza görselleri"). Taslakta duruyorlar; App Review gönderiminden önce 1.0.1 ile çıkıp çıkmayacakları ayrıca kararlaştırılacak. IPHONE_67 (1320×2868): en-US, de-DE, es-ES, es-MX, fr-FR, fr-CA, it, pt-BR; en-US IPHONE_65 yeni görsellerle değiştirildi. Eski AI kompozitleri yalnız 1.0.1 taslağından silindi (1.0 canlı sürümde duruyor). en-US iPad seti eski tasarımda kaldı; uygulama yalnız iPhone (`TARGETED_DEVICE_FAMILY 1`).
- Build: 1.0.1 (5) arşivlendi (Release, `generic/platform=iOS`) ve Hüseyin onayıyla 2026-12-08'de yüklendi. ASC build `0c8da79c-aba8-455b-ab82-53fe948b2c23`, VALID, şifreleme exempt. Arşiv kontrolü: iki eklentide de 1.0.1 (5) ve PrivacyInfo var, `ITSAppUsesNonExemptEncryption` false, ikon yeni ikonla eşleşiyor, DEBUG fikstür metinleri Release ikilisinde yok (0 eşleşme), yeni alt başlık katalogda. Hüseyin onayıyla 1.0.1 sürümüne bağlandı (geri okundu: build 5, VALID, PREPARE_FOR_SUBMISSION). SDK iOS 27.2 (Xcode 27.2), minimum iOS 26.0. App Review gönderimi yapılmadı.
- `asc validate` (1.0.1): 0 hata, 0 engel, 7 uyarı, 3 bilgi.
  - Uyarılar: 3 abonelikte tanıtım görseli yok (D46b); el anahtar kelimeleri uygulama adını tekrarlıyor; "ReplAI Product Page" özel ürün sayfasının "smart", "scripts", "bot" anahtar kelimeleri en-US sürüm anahtar kelimelerinde yok.
  - Bilgi: yayın türü MANUAL (D47); App Privacy yayın durumu API'den doğrulanamıyor, gönderim öncesi ASC'de elle bakılmalı; SDK API'de görünmüyor ama arşivde 27.2.
- Anahtar kelime düzeltmesi (Hüseyin onayı, 2026-12-08), yalnız 1.0.1 taslağında:
  - el: "AI" uygulama adında zaten geçtiği için çıkarıldı. Boş kalan 49 karakter Yunanca terimlerle dolduruldu: `γνωριμίες,μηνύματα,φλερτ,απαντήσεις,αγάπη,σχέσεις,συμβουλές,ραντεβού,ζευγάρι,συναισθήματα,συνομιλία` (99/100).
  - en-US: canlı 1.0 değeri geri kondu (`…,smart,love,romance,scripts,bot`, 100/100). Böylece onaylı özel ürün sayfasının 13 anahtar kelimesi sürüm anahtar kelimeleriyle yine birebir aynı; canlı sayfaya dokunulmadı. smart/scripts/bot zayıf terimler. İleride çıkarılacaklarsa sürümden ve özel ürün sayfasından birlikte çıkarılmalı.
  - Seçim iki bağımsız öneri ajanı ve bir hakemle yapıldı. Gemini (agy) ajan modunda komut izni alamadı; karşı incelemeyi ajan kendisi yaptı ve onayladı. Plan 2 güncelleme gösterdi, uygulandı, geri okundu.
  - `asc validate` yeniden: 0 hata, 0 engel, 3 uyarı (yalnız abonelik tanıtım görselleri, D46b), 3 bilgi.
- Not: Özel ürün sayfasının derin bağlantısı (`deepLink`) hâlâ `https://replai.forvibe.app`. forvibe linkleri başka her yerden kaldırılmıştı. Değiştirilmesi için yeni bir sayfa sürümü ve inceleme gerekir. → Hüseyin 2026-12-08: uygulama ana ekranı. CPP v2 `f8462945-9440-484f-adab-6d6fc6119b05` oluşturuldu, deepLink `replai://home` (ASC çıplak `replai://`'yi geçersiz URL diye reddetti; `HomeView.handleIncomingURL` bilinmeyen host'u yok sayar, uygulama ana ekranda açılır). v2 ekran görüntülerini otomatik kopyaladı (iPhone 6.5 ×3, iPad ×4, eski 1.0 görselleri), arama anahtar kelimelerini kopyalamadı: v1'deki 13 kelime eklendi ve geri okundu. Durum PREPARE_FOR_SUBMISSION; incelemeye 1.0.1 ile birlikte gönderilmeli. v1 (forvibe) v2 onaylanana kadar yayında.
- Yeni mağaza görselleri (Hüseyin onayı, 2026-12-08: "Görseller güzel, kullanabilirsin"):
  - `/app-store-screenshots` editörüyle, repo dışında `~/Desktop/replai-store-screenshots/` (çıktı `exports/`). Tema uygulamanın 4C token'larından ("ReplAI 4C", Baskerville, bakır vurgu). 5 slayt: hero sonuçlar, açık zeminde tonlar, iki cihazlı akış, gizlilik, ton duvarı.
  - Çekimler güncel build'le birebir (fark 0.0). 6 dilde metin (en, de, es, fr, it, pt): her dilde bir yazar ve bir bağımsız ana dil denetçisi; ton adları uygulamadakiyle aynı. 220 px küçük resim testi geçti.
  - ASC 1.0.1 taslağı: IPHONE_67 (1320×2868) 8 dilde (en-US, de-DE, es-ES, es-MX, fr-FR, fr-CA, it, pt-BR) ve en-US IPHONE_65 (1284×2778): her sette 3 eski "pre-submission" görsel silindi, 5 yeni yüklendi. Geri okuma: 9 sette sıra ve MD5 yerel dosyalarla aynı, hepsi COMPLETE. Canlı 1.0'a dokunulmadı.
  - iPad: uygulama yalnız iPhone (proje `TARGETED_DEVICE_FAMILY = 1`, yüklenen arşivde `UIDeviceFamily = [1]`). Hüseyin kararı: iPad görseli yok. en-US'teki eski tasarımlı 4 iPad görseli `metadata/asc-backup/ipad-1.0.1-2026-12-08/` altına yedeklenip (gitignore'da) yalnız 1.0.1 taslağından silindi; boş kalan set validate'te engel olduğu için set de silindi.
  - `asc validate` sonrası: 0 hata, 0 engel, 3 uyarı (abonelik görselleri, D46b), 4 bilgi (iPad seti yok bilgisi dahil).
  - `screenshots/pre-submission/v1.0.1/` eski kompozitler; artık ASC'de değiller.

İkon seçenekleri (`design/icon/`): A2 kuyruğu sağda (giden yanıt) bakır balon + kalp, A kuyruğu solda, B serif "R" + bakır çizgi, C iki balon. Claude: A2 (60 pt'de en okunaklı, kalp eski ikonla bağı korur). Gemini: A, kuyruğu sağa çevirerek (A2 bu öneriden doğdu).

İkon kararı (Hüseyin, 2026-12-08): B ("3. İkon iyi"). New York fontunun lisansı yalnız arayüz mock-up'ına izin verdiği için ikon (logo) kullanımı bu iznin dışında kalıyor; harf font kullanılmadan özgün vektör olarak yeniden çizildi. Üç stil (Didone, Transitional, Editorial) çizildi, üç bağımsız jüri puanladı: Transitional 92, Didone 88, Editorial 75. Kazanan Transitional. Hiçbir çizim scripti font yüklemiyor (grep ile doğrulandı).
- `AppIcon.appiconset/icon-1024.png`: 1024×1024, RGB, alfa yok. Kaynak `design/icon/draw_r_transitional.py` ikonu birebir yeniden üretiyor. Font tabanlı ilk çizim `B-serif-R-font-reference-DO-NOT-SHIP.png` adıyla yalnız referans olarak duruyor.
- Build yeşil; uygulama paketindeki `AppIcon60x60@2x.png` yeni ikonla eşleşiyor (ortalama fark 1.0, eski ikonla 74.9).
