# SiriGlow for iOS 12 (rootful)

Bu sürüm, Siri etkinleştirildiğinde Dynamic Island/Siri ışık ovaline benzeyen koyu ovali yay ve ışık hareketiyle açar; Siri kapandığında animasyonla gizler. Siri'nin normal iOS 12 yanıtlarını değiştirmez; yanıt içeriği Apple'ın kendi Siri arayüzünde kalır. Görünümün Siri ekranının üstünde görünmesi iOS 12 cihaz ve jailbreak düzenine göre değişebilir.

## Ayarlar

Ayarlar > SiriGlow > Etkin anahtarıyla görünümü açıp kapatın. Değişiklik SpringBoard yeniden başlatılmadan uygulanır.

## Derleme ve kurulum

Theos ve iOS 12 SDK bulunan macOS/Linux ortamında bu klasörde `make package` çalıştırın. Oluşan rootful `.deb` paketini cihaza aktararak paket yöneticinizle kurun. Paket `PreferenceLoader` ve `MobileSubstrate` gerektirir.

Siri durumu iOS 12'de `SBAssistantController` görünürlük özelliği izlenerek belirlenir. Bu özel API jailbreak ve iOS derlemesine göre değişebildiğinden cihazda doğrulama gerekir. Kaldırmak için `com.codex.siriglow` paketini paket yöneticisinden silin.
