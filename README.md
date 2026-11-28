# Eşya Takası

[![Flutter CI](https://github.com/ademkrks/esya_takasi/actions/workflows/flutter-ci.yml/badge.svg?branch=main)](https://github.com/ademkrks/esya_takasi/actions/workflows/flutter-ci.yml)

Eşya Takası, öğrencilerin kullanmadıkları eşyalar için ilan yayımlayabildiği ve birbirlerine takas teklifi gönderebildiği bir Flutter uygulamasıdır. Hesaplar Firebase Authentication ile yönetilir. Profil, ilan ve teklif kayıtları Cloud Firestore’da saklanır.

## Özellikler

- E-posta ve şifreyle kayıt ve giriş, oturum kapatma.
- İlan yayımlama, aktif ilanları listeleme ve ilan ayrıntılarını görüntüleme.
- Ürün adı, açıklama veya takas tercihine göre arama ve kategoriye göre filtreleme.
- Kendi aktif ilanlarından birini seçerek takas teklifi gönderme, gelen ve gönderilen teklifleri görüntüleme, gelen teklifleri kabul etme veya reddetme. Kabul akışı, takasa konu olan iki ilanı da pasife alır.
- Profil bilgilerini ve kullanıcının kendi ilanlarını görüntüleme.

## Teknoloji yığını

- **Flutter 3.50.0** ve **Dart 3.14.0**
- Arayüz için **Material UI 1.0.0**, durum yönetimi için **Provider**
- Kimlik doğrulama için **Firebase Authentication**, veri saklama için **Cloud Firestore**
- Android derlemesi için **JDK 17**, **Gradle 9.5.0**, **Android Gradle Plugin 9.3.2** ve **Kotlin 2.4.20**

## Kurulum ve Firebase yapılandırması

Android geliştirme ortamında Flutter 3.50.0, JDK 17, Android SDK Platform 36 ve Android NDK 28.2.13676358 gerekir. Gradle’ı JDK 17 ile çalışacak şekilde yapılandırın. Uygulamanın asgari Android sürümü Android 7.0’dır (API 24).

```bash
git clone https://github.com/ademkrks/esya_takasi.git
cd esya_takasi
```

Depoda `com.ogrenci.esya_takas` uygulama kimliğine ait `android/app/google-services.json` bulunur. Kendi Firebase projenizle çalışacaksanız aşağıdaki adımları uygulayın.

1. Firebase Console’da `com.ogrenci.esya_takas` paket adıyla bir Android uygulaması kaydedin. İndirdiğiniz `google-services.json` dosyasını yerel kopyanızda `android/app/` dizinine yerleştirin.
2. Firebase Authentication’da **E-posta/Şifre** sağlayıcısını etkinleştirin.
3. Bir Cloud Firestore veritabanı oluşturun. Uygulama `kullanicilar`, `ilanlar` ve `teklifler` koleksiyonlarını kullanır. Erişim kurallarını uygulamanın okuma ve yazma işlemlerine göre Firebase projenizde tanımlayın. Depoda Firestore kural dosyası bulunmaz.

Bağımlılıkları kilit dosyasına göre yükleyin ve bir Android cihazı veya emülatörü bağlıyken uygulamayı başlatın.

```bash
flutter pub get --enforce-lockfile
flutter run
```

## Proje yapısı

```text
.github/workflows/flutter-ci.yml  GitHub Actions doğrulaması
android/                         Android projesi ve Firebase istemci yapılandırması
ios/                             iOS proje dosyaları
lib/
├── main.dart                    Firebase başlatma ve uygulama girişi
├── ekranlar/                     Uygulama ekranları
├── enumlar/                      Kategori, ürün ve teklif durumları
├── gezinme/                      Ekranlar arası gezinme
├── modeller/                     Kullanıcı, ilan ve teklif modelleri
├── sabitler/                     Renkler, metin stilleri ve diğer sabitler
├── saglayicilar/                 Uygulama durumu
├── servisler/                    Kimlik, ilan ve teklif işlemleri
└── widgetlar/                    Ortak arayüz bileşenleri
test/                            Widget ve regresyon testleri
```

## Analiz, test ve derleme

```bash
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release --no-pub
```

APK, `build/app/outputs/flutter-apk/app-release.apk` yolunda oluşturulur. **Flutter CI** iş akışı bu dört komutu `main` dalına yapılan gönderimlerde ve `main` hedefli pull request’lerde çalıştırır. İş akışı yalnızca doğrulama yapar.

## Sınırlamalar

- İlan fotoğrafı yükleme servisi yer tutucudur. Firebase Storage entegrasyonu henüz tamamlanmadı.
- Depodaki Firebase istemci yapılandırması Android içindir. iOS için ayrıca Firebase yapılandırması gerekir.
- Release APK mevcut yapılandırmada debug anahtarıyla imzalanır. Widget testleri, gerçek cihazdaki Firebase akışlarını kapsamaz.
