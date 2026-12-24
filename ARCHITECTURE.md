# Mimari

SimulCraft, egui/wgpu masaüstü uygulamasını ortak Rust simülasyon
çekirdeğinden ayıran bir workspace’tir. Masaüstü kabuğu egui/wgpu kullanır.

## Çalışma alanı

| Dizin | Sorumluluk |
| --- | --- |
| `crates/simulcraft` | Yerel egui/wgpu masaüstü arayüzü. |
| `crates/cs-engine` | Devre modeli, düzenleme/geçmiş, dosya biçimleri, çizim, analog ve dijital simülasyon, bileşenler ve başlıksız CLI. |
| `crates/cs-mcu` | Rust mikrodenetleyici işlemci ve çevre birimi modelleri. |
| `crates/cs-qemu` | Harici QEMU süreçleriyle ortak bellek üzerinden haberleşme. |
| `crates/cs-script` | C++ AngelScript motoruna Rust bağlantısı. |

Uygulama kabuğu Rust tabanlı olsa da tüm bağımlılıklar saf Rust değildir:
AngelScript C++ kullanır ve QEMU harici bir süreçtir.

## egui uygulaması

Dosyalar `crates/simulcraft/src` altındadır. `Viewer` ve başlangıç kodu
`main.rs` içinde kalır; farklı dosyalardaki `impl Viewer` blokları aynı
uygulama durumunu yönetir.

| Dosya | Sorumluluk |
| --- | --- |
| `main.rs` | Başlatma, ortak `Viewer` durumu ve uygulama yaşam döngüsü. |
| `app_state.rs` | Platforma uygun dizinde pencere geometrisi ve uygulama durumu. |
| `app_update.rs` | Her egui karesinin sırası, menü/araç çubuğu ve pencerelerin eşgüdümü. |
| `app_document.rs` | Yeni/aç/kaydet/kapat akışı, bekleyen işlemler ve belge diyalogları. |
| `file_actions.rs` | Devre ve cihaz dosyalarının doğrulanması, okunması, kaydı ve görüntü dışa aktarımı. |
| `app_simulation.rs` | İşçinin başlatılması/durdurulması ve olayların UI’ya aktarılması. |
| `simulation.rs` | Ayrı iş parçacığındaki simülasyon, komutlar, olaylar ve canlı kare. |
| `canvas_view.rs` | Canvas olayları, komut sonuçları ve çizimin sunulması. |
| `canvas_input.rs` | Seçim, sürükleme, yol çizimi, gezinme ve canlı girdiler. |
| `canvas_render.rs` | Vello sahnesinin paylaşılan GPU dokusuna çizimi ve önbelleği. |
| `main_menu.rs`, `editor_menu.rs`, `status_bar.rs` | Menüler, düzenleme komutları ve durum çubuğu. |
| `properties.rs`, `circuit_settings.rs`, `app_settings.rs` | Özellikler ve ayarlar. |
| `monitor.rs`, `peripheral_monitor.rs`, `memory.rs` | MCU, seri çevre birimi ve bellek izleyicileri. |
| `instruments.rs`, `simulation_info.rs` | Ölçüm pencereleri ve telemetri. |
| `ac_sweep.rs`, `dc_sweep.rs` | AC ve DC analizleri. |

## Temel veri akışı

1. **Belge:** Dosya işlemleri ortak `Canvas` üzerinde yürür. Açma önce kopya
   üzerinde denenir; başarısız işlem açık belgeyi korur. Kaydedilmemiş
   değişiklikler bekleyen belge işlemlerini kullanıcı onayına kadar erteler.
2. **Düzenleme:** `app_update.rs` önce işçi olaylarını tüketir. `canvas_input.rs`
   olayları `Canvas` API’sine çevirir; değişiklikler ve geçmiş çekirdeğe aittir.
   Simülasyon çalışırken veya duraklatılmışken devre düzenlemesi kilitlidir.
3. **Simülasyon:** İşçi ayrı bir `Canvas` oluşturur. UI ile komut/olay kanalları
   ve tek son-kare yuvası paylaşılır; `Canvas` iş parçacıkları arasında taşınmaz.
4. **Çizim:** Vello, egui ile aynı wgpu cihazındaki dokuya çizer. Normal görüntü
   yolunda GPU’dan CPU’ya geri okuma yapılmaz.
5. **Uygulama durumu:** Pencere konumu ve boyutu `directories::ProjectDirs`
   ile belirlenen platform dizinine kapanışta yazılır, açılışta uygulanır.

## Doğrulama

```sh
cargo fmt --all
cargo check -p simulcraft
cargo test --workspace
```

GPU’ya bağlı çizim testleri uygun cihaz yoksa atlanabilir. Yerel dosya seçicileri
ve etkileşimli pencere davranışları ayrıca elle doğrulanmalıdır.
