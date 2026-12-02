# PowerX — Bağımsız kurulum rehberi

Bu klasördeki PowerX, Claude'dan ve claude.ai'den **tamamen bağımsız** çalışır:

- Veriler **sizin** Google hesabınızdaki Firebase veritabanında durur.
- Her değişiklik anında buluta kaydedilir; elle "kaydet" demeniz gerekmez.
- İnternet kesilirse telefon çalışmaya devam eder, bağlantı gelince kendiliğinden eşitler.
- Giriş, PowerX'in kendi ekranından e-posta + şifre ile yapılır.

Toplam süre: yaklaşık 20 dakika. Bilgisayar daha rahattır ama telefondan da yapılabilir.

---

## 1. Firebase projesi aç (ücretsiz)

1. **console.firebase.google.com** adresine Google hesabınızla girin.
2. **Proje oluştur** › ad: `powerx` › Google Analytics'i **kapatın** › Oluştur.

## 2. Giriş sistemini aç

1. Sol menü **Derleme › Authentication** › **Başlayın**.
2. **E-posta/Şifre** › ilk anahtarı **Etkinleştir** › Kaydet.
3. **Templates (Şablonlar)** sekmesi › sağ üstteki kalem › dil: **Türkçe**. Şifre sıfırlama e-postaları Türkçe gider.

## 3. Veritabanını aç

1. Sol menü **Derleme › Firestore Database** › **Veritabanı oluştur**.
2. Konum: **eur3 (Europe)** ya da **europe-west3 (Frankfurt)**. Veriler AB'de durur, KVKK açısından en uygunu budur. Bu seçim sonradan değişmez.
3. **Üretim modunda başlat** › Oluştur.
4. **Kurallar (Rules)** sekmesini açın, içini tamamen silin, bu klasördeki **`firestore.rules`** dosyasının içeriğini yapıştırın › **Yayınla**.

> Bu kurallar şunu garanti eder: davet etmediğiniz hiç kimse verileri göremez; personel kasada onaylı kayıt oluşturamaz, ayarları ve maaşları değiştiremez, kendini yönetici yapamaz.

## 4. Bağlantı bilgilerini al

1. Sol üstte ⚙ **Proje ayarları** › **Genel** › aşağıda **Uygulamalarınız** › **</>** (Web) simgesi.
2. Uygulama takma adı: `powerx` › Firebase Hosting kutusunu **işaretlemeyin** › Uygulamayı kaydet.
3. Çıkan `firebaseConfig = { apiKey: ..., authDomain: ..., ... }` bloğundaki değerleri **`firebase-config.js`** dosyasındaki tırnakların içine yazın.

> Bu değerler gizli şifre değildir, her web sitesinin kodunda açıkça durur. Güvenliği 3. adımdaki kurallar sağlar.

## 5. Siteyi yayına al

### Seçenek A — GitHub Pages (önerilen, ücretsiz)

1. GitHub'da yeni bir depo açın: ad `powerx`, **Public**. Depo **Private** olursa ücretsiz planda Pages çalışmaz.
2. **Add file › Upload files** ile bu klasördeki tüm dosyaları yükleyin (`KURULUM.md` dahil olabilir) › Commit.
3. Depo **Settings › Pages** › Source: **Deploy from a branch** › Branch: **main**, klasör **/(root)** › Save.
4. 1-2 dakika sonra adresiniz hazır: `https://KULLANICIADINIZ.github.io/powerx/`

> Depo herkese açık olsa da içinde yalnızca uygulamanın kodu var. Müşteri ve kasa verileriniz depoda değil, Firebase'de ve kurallarla korunuyor.

### Seçenek B — Netlify

1. **app.netlify.com/drop** adresini açın.
2. Bu klasörü olduğu gibi sürükleyip bırakın. Hemen bir adres verilir; Site settings'ten adı `powerx-...` yapabilirsiniz.

### Son ayar (iki seçenekte de şart)

Firebase › **Authentication › Settings › Yetkilendirilmiş alanlar (Authorized domains)** › **Alan ekle** › sitenizin alan adını yazın:

- GitHub için: `KULLANICIADINIZ.github.io`
- Netlify için: `....netlify.app`

Bunu yapmazsanız giriş ekranı hata verir.

## 6. İlk giriş: yönetici hesabı

1. Sitenizi açın › e-postanızı ve bir şifre yazın › **Hesap oluştur**.
2. **İlk hesabı açan kişi otomatik olarak yönetici olur.** Sonrasında kimse kendini yönetici yapamaz.
3. Adınızı yazın.

## 7. Verileri taşı

1. Eski PowerX'te (claude.ai) **Ayarlar › Panel & Veri › Yedek indir**, ya da Orbitix'ten aldığınız yedek dosyası.
2. Yeni PowerX'te **Ayarlar › Panel & Veri › Yedekten geri yükle** › dosyayı seçin › Yükle.

Orbitix yedeği de doğrudan yüklenir, otomatik dönüştürülür.

## 8. Personeli ekle

1. **Ayarlar › Ekip & Yetkiler › Kullanıcı davet et** › personelin e-postası, adı, yetkisi (**Personel** / **Yönetici**).
2. Personele site adresini gönderin. Personel adresi açıp **aynı e-postayla** "Hesap oluştur" der ve kendi şifresini belirler.
3. İşten ayrılan kişiyi aynı ekrandan **Pasif** yapın; ekranı o anda kilitlenir.

**Personel yetkisi:**

- Yapabildikleri: iş, randevu, müşteri, araç, stok, garanti, izin ve not girmek.
- Kasaya girdiği kayıt "Onay bekliyor" olarak düşer; siz onaylayınca bakiyeye eklenir.
- Göremedikleri: kasa bakiyesi, hakediş ve maaşlar, raporlar, tedarikçi cari hesapları, ayarlar, aktivite logu.

## 9. Telefona uygulama gibi kur

- **Android (Chrome):** siteyi açın › sağ üst ⋮ › **Ana ekrana ekle** / **Uygulamayı yükle**.
- **iPhone (Safari):** Paylaş simgesi › **Ana Ekrana Ekle**.

PowerX simgesiyle tam ekran açılır.

---

## Yedekleme: verileriniz nasıl korunur?

| Katman | Ne yapar | Sizin işiniz |
|---|---|---|
| **Firebase bulutu** | Her değişiklik anında Google'ın sunucularında, birden fazla kopya halinde saklanır. Telefon kaybolsa da veri gitmez. | Yok |
| **Otomatik günlük yedek** (önerilir) | Firebase her gece tüm veritabanının yedeğini alır, 7 gün (veya daha uzun) saklar. Biri yanlışlıkla bir şey silerse o günün yedeğine dönülür. | Bir kez açmak (aşağıda) |
| **Haftalık dosya yedeği** | PowerX, yöneticinin cihazında 7 günden uzun süre yedek alınmadıysa ana sayfada **"Yedek indir"** hatırlatması gösterir. İnen `.json` dosyasını Google Drive'a atın. | Haftada 1 dokunuş |

### Otomatik günlük yedeği açmak

Otomatik yedek, Firebase'in kullandıkça öde planı **Blaze**'i ister. Atölye ölçeğinde ücretsiz kotanın altında kalırsınız; yedek depolaması ayda birkaç kuruş tutar. Bütçe uyarısı koyarak sürpriz faturayı önlersiniz.

1. Firebase konsolu sol alt **Spark › Yükselt** › **Blaze** › kart ekleyin.
2. Aynı ekranda **bütçe uyarısı** koyun: örneğin aylık 1 $. Aşılırsa e-posta gelir.
3. **Firestore Database** › **Olağanüstü durum kurtarma (Disaster recovery)** › **Yedekler** › **Program oluştur**: Günlük, saklama 7 gün (isterseniz 14).

Geri yükleme gerekirse aynı ekrandaki yedeği seçip **Geri yükle** dersiniz.

> Blaze'e geçmek istemezseniz haftalık dosya yedeği tek başına da yeterli bir güvencedir.

---

## Sık sorulanlar

**Claude'a ya da bir yazılımcıya bağlı mıyım?**
Hayır. Site sizin GitHub/Netlify hesabınızda, veri sizin Firebase hesabınızda. Kod tek bir `index.html` dosyası; ileride istediğiniz yazılımcı üzerinde çalışabilir.

**Ücret ne kadar?**
Firebase'in ücretsiz planı günde 50.000 okuma ve 20.000 yazma verir; tek atölye bunun çok altında kalır. GitHub Pages ve Netlify ücretsizdir. Kendi alan adınızı (örn. `powerx.com.tr`) isterseniz yıllık alan adı ücreti ödersiniz.

**Şifremi unuttum?**
Giriş ekranında **Şifremi unuttum** düğmesine basın; e-postanıza sıfırlama bağlantısı gelir.

**Kendi alan adımı bağlayabilir miyim?**
Evet. GitHub Pages › Custom domain alanına (veya Netlify › Domain settings) alan adınızı yazın, alan adı firmanızdaki DNS'e verilen kaydı ekleyin. Alan adını Firebase'deki yetkilendirilmiş alanlara da ekleyin.
