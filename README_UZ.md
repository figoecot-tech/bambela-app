# KATALOG — Android orqali APK yig‘ish

## Telefonda APK olish
1. GitHub hisobiga kiring yoki yarating: https://github.com
2. `New repository` bosing, nomini `katalog-app` qiling, `Public` yoki `Private` tanlang, `Create repository` bosing.
3. `Add file` → `Upload files` orqali ZIP ichidagi BARCHA fayl va papkalarni yuklang. `.github` papkasi ham yuklanishi shart.
4. `Commit changes` bosing.
5. Repository ichida `Actions` bo‘limiga kiring.
6. `Build KATALOG Android APK` workflow'ini tanlab `Run workflow` bosing (yoki main'ga yuklagandan keyin avtomatik ishga tushadi).
7. Ish tugagach, bajarilgan workflow sahifasini oching. Pastdagi `Artifacts` bo‘limidan `KATALOG-APK` ni yuklab oling.
8. Yuklangan ZIP ichidan `app-release.apk` faylini chiqaring va Android'ga o‘rnating.

## Hozirgi holat
Bu — dastlabki APK build skeleti. Katalog/kosinka interfeysi va Telegram buyurtma matnini Telegram ilovasida ochish prototipi mavjud.
Hozircha haqiqiy admin login, mahsulot rasmini bulutga yuklash, qurilmalararo sinxronlash, buyurtmalar tarixi va avtomatik Telegram bot yuborishi ulanmagan.

## Keyingi ishlab chiqish
- Firebase Authentication: admin uchun login.
- Cloud Firestore: mahsulotlar va buyurtmalar.
- Firebase Storage: mahsulot rasmlari.
- Telegram Bot + server funksiyasi: avtomatik xabar yuborish.
- Firestore Security Rules: faqat admin mahsulotlarni boshqarishi.
