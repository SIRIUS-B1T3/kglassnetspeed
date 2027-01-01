# KGlassNetSpeed

**KGlassNetSpeed**, KDE Plasma 6 için geliştirilmiş; cam efektli (glassmorphism), 12×8 sürükle-bırak ızgara sistemine sahip, modüler ve yüksek düzeyde özelleştirilebilir bir ağ hızı göstergesi (Plasmoid) bileşenidir.

---

## Özellikler

- **Modüler 12×8 Izgara & Sürükle-Bırak Düzenleme:** Masaüstü modunda **Ağ İkonu**, **Hız Metni** ve **Analog Kadran** bloklarını sürükleyip yeniden boyutlandırarak kendi kart tasarımınızı oluşturun.
- **6 Hazır Düzen Modu (`Mod 1` – `Mod 6`):** Tek tıkla farklı yerleşim, kapsül (mini ada) ve kadran kombinasyonları arasında geçiş yapın.
- **Gerçek KWin 6 Arka Plan Bulanıklığı & Kontrast (`KF6::WindowSystem`):** Yerel `QQmlExtensionPlugin` (`kglassblur`) ile Wayland (`org_kde_kwin_blur_manager`) ve X11 (`_KDE_NET_WM_BLUR_BEHIND_REGION`) üzerinde gölge boşluğunu (`shadowPad`) düşerek piksel satırı taramalı (scanline) yuvarlatılmış köşe maskesi uygular; köşelerden taşma (blur bleed) yapmaz, tema değişimlerinde kademeli (60/380/900 ms) olarak kendini yeniler.
- **Otomatik Açık / Koyu Tema Uyumu:** KDE Plasma renk şemanızı canlı olarak algılar; koyu temada koyu cam, açık temada açık cam görünümüne otomatik geçer (isterseniz ayarlardan kapatıp tamamen özel renkler kullanabilirsiniz).
- **Cam Efekti & Derinlik:** Ayarlanabilir arka plan şeffaflığı, köşe yuvarlama, kenarlık kalınlığı/rengi, yumuşak cam parlaklığı (`enableBlur`) ve bağımsız kart/kapsül gölgeleri.
- **Akıcı Çift Yaylı Analog Kadran:** Dış yayda indirme (Download), iç yayda yükleme (Upload) hızını akıcı animasyonlarla gösteren yarım daire analog gösterge.
- **Esnek Hız Metni ve Birim Seçimi:**
  - `Byte/s` (`B/s`, `KB/s`, `MB/s`, `GB/s`) veya `Bit/s` (`bps`, `Kbps`, `Mbps`, `Gbps`) birim desteği.
  - Alt alta veya yan yana dizilim, indirme/yükleme sıralaması, özel önekler (`▼` / `▲`), yazı tipi, boyut ölçeği, kalınlık ve hizalama ayarları.
- **Ağ Arayüzü Seçimi:** Varsayılan **Otomatik** modda sanal/konteyner arayüzlerini (`lo`, `docker*`, `veth*`, `virbr*`, `br-*`, `tun*`, `wg*` vb.) hariç tutarak çift sayımı önler; dilerseniz tek bir ağ arayüzünü (örn. `wlan0`, `enp3s0`, `wg0`) doğrudan seçebilirsiniz.
- **Akıllı Panel Desteği:** Masaüstünde tam 12×8 modüler ızgara düzeniyle çalışırken, KDE Plasma paneline eklendiğinde taşma yapmayan kompakt panel düzenine otomatik geçer.
- **JSON İçe / Dışa Aktarma:** Oluşturduğunuz özel tasarımları JSON olarak kopyalayıp yedekleyin veya başka bir yapılandırmayı yapıştırıp anında uygulayın.
- **Hızlı Ağ Ayarları Erişimi:** Bileşene tıklayarak doğrudan KDE Ağ Yönetimi ayarlarını açın; fareyle üzerine gelindiğinde aktif bağlantı adı ve anlık hız özetini görün.

---

## Gereksinimler

- **KDE Plasma 6.0+** (`X-Plasma-API-Minimum-Version: 6.0`)
- **Qt 6** (`QtQuick`, `QtQuick.Controls`, `QtQuick.Effects`)
- **Kirigami** & **Plasma NetworkManagement** (`org.kde.plasma.networkmanagement`)

---

## Kurulum

### 1. Sürüm Paketinden Kurulum (Önerilen)

[Releases](https://github.com/SIRIUS-B1T3/kglassnetspeed/releases) sayfasından en güncel `kglassnetspeed-v1.2.1.plasmoid` dosyasını indirin ve aşağıdaki komutla kurun:

```bash
kpackagetool6 --type Plasma/Applet --install kglassnetspeed-v1.2.1.plasmoid
```

Güncellemek için:

```bash
kpackagetool6 --type Plasma/Applet --upgrade kglassnetspeed-v1.2.1.plasmoid
```

> Alternatif olarak Masaüstüne sağ tıklayıp **Araç Takımı Ekle → Yeni Araç Takımları Al → Yerel Dosyadan Kur...** menüsünden `.plasmoid` dosyasını seçebilirsiniz.

### 2. Kaynak Koddan Derleme ve Kurulum

Yerel `KF6::WindowSystem` blur eklentisini derlemek için `cmake`, `ninja`, `qt6-declarative` ve `kwindowsystem` (KF6) geliştirme paketleri gerekir:

```bash
git clone https://github.com/SIRIUS-B1T3/kglassnetspeed.git
cd kglassnetspeed
./build.sh
kpackagetool6 --type Plasma/Applet --install dist/kglassnetspeed-v1.2.0.plasmoid
```

Güncellemek için depo klasöründe:

```bash
git pull
./build.sh
kpackagetool6 --type Plasma/Applet --upgrade dist/kglassnetspeed-v1.2.0.plasmoid
```

### Kaldırma

```bash
kpackagetool6 --type Plasma/Applet --remove org.sirius.plasmoid.networkspeed
```

---

## Kullanım ve Özelleştirme

1. Masaüstüne veya panele sağ tıklayıp **Araç Takımı Ekle** seçeneğini açın.
2. **KGlassNetSpeed** bileşenini arayıp ekleyin.
3. Bileşene sağ tıklayıp **KGlassNetSpeed Yapılandır...** penceresini açın:
   - **Ana Kart Görünümü:** Hazır düzen modları (`Mod 1`–`Mod 6`), 12×8 sürükle-bırak düzenleme kipi, izlenen ağ arayüzü, güncelleme sıklığı, kart şeffaflığı, cam parlaklığı, gölge ve renkler.
   - **Ağ İkonu Bloğu:** İkon görünürlüğü, sistem tema rengi / özel renk, kapsül (mini ada) görünümü ve ızgara koordinatları.
   - **Hız Metinleri Bloğu:** `Byte/s` / `Bit/s` birim seçimi, alt alta / yan yana dizilim, önekler, font, ölçek, hizalama ve kapsül ayarları.
   - **Analog Gösterge:** Kadran görünürlüğü, maksimum hız ölçeği (Mbps), minimum görünür bar oranı, renkler ve kapsül ayarları.
   - **İçe / Dışa Aktar:** Tüm yapılandırmanızı JSON formatında yedekleme veya paylaşma.

---

## Proje Yapısı

```text
kglassnetspeed/
├── metadata.json
├── LICENSE
├── README.md
└── contents/
    ├── config/
    │   ├── config.qml
    │   └── main.xml
    └── ui/
        ├── main.qml
        ├── AnalogGauge.qml
        ├── ConfigCard.qml
        ├── ConfigIcon.qml
        ├── ConfigText.qml
        ├── ConfigGauge.qml
        └── ConfigJsonExport.qml
```

---

## Lisans

Bu proje **GNU General Public License v3.0 (GPL-3.0)** ile lisanslanmıştır. Ayrıntılar için [LICENSE](LICENSE) dosyasına bakın.
