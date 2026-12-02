# PowerX — Supabase kurulumu (Google gerekmez)

PowerX, verilerini **sizin Supabase hesabınızda** tutar. Her değişiklik anında buluta kaydedilir; telefon ve bilgisayar aynı veriyi görür. Toplam süre yaklaşık 10 dakika. Kart istenmez.

## 1. Proje aç

1. **supabase.com** › **Start your project** › **Continue with GitHub**.
2. **New project**:
   - **Name:** `powerx`
   - **Database Password:** **Generate a password** deyin ve şifreyi bir yere not edin (günlük kullanımda gerekmez).
   - **Region:** **Central EU (Frankfurt)**. Veriler AB'de durur, KVKK açısından en uygunu budur.
   - **Plan:** Free
   - **Create new project**. 1-2 dakika hazırlanır.

## 2. Veritabanını kur (tek yapıştırma)

1. Sol menü **SQL Editor** › **New query**.
2. `kurulum.sql` dosyasının **tamamını** yapıştırın › **Run** (veya Ctrl+Enter).
3. Altta **"PowerX kurulumu tamam ✔"** yazısını görmelisiniz.

> "This query has destructive operations" uyarısı çıkarsa **Run this query** deyin. Metin yalnızca eski kuralları yenileriyle değiştirir; veri silmez.

Bu adım şunları kurar:

- Tablolar.
- Yetki kuralları:
  - Davetsiz kimse hiçbir şeyi göremez.
  - Personelin kasa kaydı onaya düşer.
  - Personel ayarlara ve maaşlara dokunamaz, kendini yönetici yapamaz.
- **"İlk hesabı açan yönetici olur"** kuralı.
- Canlı güncelleme: bir telefonda yapılan değişiklik diğerinde anında görünür.

## 3. Giriş adresini ayarla

Sol menü **Authentication › URL Configuration**:

- **Site URL:** `https://hijyenexpress.github.io/Hijyenexpress/` › **Save**
- **Redirect URLs** › **Add URL** › aynı adres › Save

> Bu ayar olmazsa hesap onay ve şifre sıfırlama e-postalarındaki bağlantılar yanlış yere gider.

## 4. Bağlantı bilgilerini ver

Sol alt **Project Settings › API** (bazı hesaplarda **Data API** ve **API Keys** olarak ayrı sayfalar) sayfasından:

- **Project URL**, örneğin `https://abcd1234.supabase.co`
- **anon public** anahtarı (`eyJ...` ile başlayan uzun metin ya da `sb_publishable_...`)

Bu ikisini `supabase-config.js` dosyasına yazın. Ya da Claude'a gönderin, o yazıp yükler. **Bu ikisi gizli değildir.**

> **service_role / secret anahtarını kimseye vermeyin ve bu dosyaya yazmayın.** O yalnızca gece yedeği için GitHub'ın gizli alanına girer.

## 5. İlk giriş: yönetici hesabı

1. `https://hijyenexpress.github.io/Hijyenexpress/` adresini açın › e-posta ve şifre yazın › **Hesap oluştur**.
2. E-postanıza **"Confirm your signup"** iletisi gelir › bağlantıya tıklayın › PowerX açılır.
3. **İlk hesabı açan kişi yönetici olur.** Adınızı yazın.

## 6. Verileri yükle

**Ayarlar › Panel & Veri › Yedekten geri yükle** › Orbitix ya da PowerX yedek dosyası › Yükle.

## 7. Personeli ekle

1. **Ayarlar › Ekip & Yetkiler › Kullanıcı davet et** › e-posta, ad, yetki.
2. Personel adresi açıp **aynı e-postayla** "Hesap oluştur" der, e-postasını onaylar ve girer.
3. Ayrılan personeli **Pasif** yapın; erişimi anında kesilir.

## 8. Telefona kur

- **Android:** Chrome › ⋮ › **Ana ekrana ekle**
- **iPhone:** Safari › Paylaş › **Ana Ekrana Ekle**

---

## Bilmeniz gerekenler

- **Ücretsiz plan uykusu:** Supabase, 7 gün hiç kullanılmayan ücretsiz projeyi uyutur. Her gün kullandığınızda ya da gece yedeğini kurduğunuzda bu olmaz. Uyursa Supabase panelinden **Restore** ile uyandırılır, veri kaybolmaz.
- **Yedek:** `PowerX-github-yedek.zip` içindeki rehberle gizli bir GitHub deposuna her gece otomatik yedek alınır. Ayrıca PowerX, 7 gündür yedek indirilmediyse ana sayfada hatırlatır.
- **E-posta dili:** Onay e-postaları İngilizce gelir. Türkçe yapmak isterseniz **Authentication › Emails** bölümünden metinleri değiştirebilirsiniz.
- **Ücretsiz plan sınırı:** Supabase'in yerleşik e-postası saatte birkaç ileti gönderir; personel eklerken arka arkaya çok hesap açılırsa biraz beklemek gerekebilir.
