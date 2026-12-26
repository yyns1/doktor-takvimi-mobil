# Doktor Takvimi · Flutter

Doktor arama ve randevu planlama için geliştirilmiş Türkçe mobil istemci prototipi. Hasta ve doktor aynı uygulamadan farklı ekranlara yönlendirilir.

| Kullanıcı | Akış |
| --- | --- |
| Hasta | Doktor ara, profil ve hizmetleri incele, uygun bir saat seç, randevu özetini kontrol et. |
| Doktor | Hizmetleri, muayene adreslerini ve çalışma saatlerini düzenle. |

[Hasta ekranları](lib/hasta) · [Doktor ekranları](lib/doktor) · [API istemcisi](lib/services/api_service.dart)

## Android üzerinde deneme

Flutter ve Dart 3.9.2 veya uyumlu daha yeni bir Dart 3 sürümü, Android SDK ve bir emülatör gerekir.

```sh
flutter pub get
flutter analyze lib
flutter run
```

Sunucu adresi verilmeden giriş ekranlarını inceleyebilirsiniz. Oturum açma ve randevu işlemleri uyumlu bir test API'si gerektirir. Aşağıdaki örnek adresi kendi HTTPS test sunucunuzla değiştirin.

```sh
flutter run --dart-define=API_BASE_URL=https://example.invalid
```

## Kapsam

Bu depo Android istemcisini içerir. Sunucu kodu, veritabanı, kullanıcı kayıtları ve erişim bilgileri dahil değildir. Doktor ana ekranındaki takvim bölümü geliştirme aşamasındadır. Yalnızca sentetik verilerle deneyin. Gerçek hasta bilgileriyle kullanım için hazırlanmamıştır.
