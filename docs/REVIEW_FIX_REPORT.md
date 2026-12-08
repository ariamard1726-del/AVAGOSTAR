# گزارش اصلاحات و راستی‌آزمایی

**تاریخ:** 2026-12-08  
**وضعیت شاخه:** `arena/7004f210-avagostar`

## تغییرات انجام‌شده

- بلوک `pluginManagement` در `settings.gradle.kts` به ابتدای فایل منتقل شد تا الزام ترتیب Gradle رعایت شود.
- workflow قدیمیِ ساخت Release به workflow ساخت **Debug APK** تبدیل شد؛ Actionها به SHA کامل pin شده‌اند و property صحیح `-Pabi=arm64-v8a` استفاده می‌شود. اکنون workflow بررسی رشته‌ها و APK hygiene را نیز اجرا می‌کند.
- امضای Release دیگر به کلید Debug fallback نمی‌کند؛ taskهای بسته‌بندی Release بدون متغیرها و keystore معتبر متوقف می‌شوند.
- چون این fork عمداً فاقد مجوز اینترنت است و متدهای بررسی به‌روزرسانی خالی بودند، کنترل‌های بی‌اثر «بررسی خودکار/بررسی به‌روزرسانی» از تنظیمات حذف شدند. صفحهٔ تنظیمات اکنون صفحهٔ انتشار رسمی را در مرورگر باز می‌کند؛ دانلود و نصب دستی است.
- متن حریم خصوصی انگلیسی و فارسی، README و توضیحات manifest با رفتار آفلاین هماهنگ شدند.
- مجوز `REQUEST_INSTALL_PACKAGES` و receiver نصبِ داخل برنامه که دیگر استفاده نمی‌شوند، از manifest حذف شدند. آزمون APK hygiene اکنون مجوز اینترنت را در allow-list مجاز نمی‌داند.

## بررسی‌های اجراشده

| بررسی | نتیجه |
|---|---|
| `python3 tools/check_strings.py` | موفق؛ ۹۷ کلید رشته میان انگلیسی و فارسی یکسان است. |
| `python3 tools/check_hardcoded.py` | موفق؛ رشتهٔ UI ممنوع پیدا نشد. |
| `python3 tools/versioning/version.py selftest` | موفق؛ هر ۹ آزمون سیاست نسخه‌گذاری پاس شد. |
| تجزیهٔ XML برای manifest، منابع انگلیسی/فارسی و network config | موفق؛ فایل‌های XML معتبرند. |
| `git diff --check` | موفق؛ خطای whitespace باقی نمانده است. |
| `./gradlew :app:testDebugUnitTest --no-daemon` | اجرا نشد؛ محیط فاقد Java/JDK است (`JAVA_HOME` تنظیم نیست و `java` در PATH وجود ندارد). |
| تست‌های C++ (`cmake ...`) | اجرا نشد؛ `cmake` در محیط نصب نیست. |
| ساخت APK / اجرای emulator | انجام نشد؛ Android SDK، JDK و ابزارهای ساخت در این محیط موجود نیستند. |

## آغاز مهاجرت Flutter

طبق انتخاب کاربر، مسیر مهاجرت با حفظ موتور صوتی C++ از طریق Dart FFI آغاز شد. رابط C ABI نسخه‌دار و binding اولیهٔ Dart برای probe، بارگذاری پروژه و کنترل پخش اضافه شده‌اند؛ JNI و برنامهٔ Kotlin عمداً حذف نشده‌اند تا برنامهٔ فعلی در میانهٔ مهاجرت از دسترس خارج نشود. برنامهٔ مرحله‌ای و محدودهٔ ناتمام در [docs/FLUTTER_MIGRATION.md](FLUTTER_MIGRATION.md) آمده است. چون Flutter، Dart و کامپایلر C++ در محیط حاضر نیستند، این binding هنوز build/run نشده است.

## وضعیت APK و کرش

در این محیط **APK ساخته نشد**؛ بنابراین امکان نصب، اجرای برنامه، اجرای تست‌های instrumentation یا تأیید «بدون کرش بودن» وجود نداشت. تغییرات کد و کنترل‌های متنی بررسی شده‌اند، اما موفقیت build یا نبود crash را نباید تأییدشده تلقی کرد.

برای ساخت و بررسی روی محیط Android SDK مجهز:

```bash
./gradlew :app:assembleDebug :app:verifyApkHygieneDebug -Pabi=arm64-v8a
./gradlew :app:testDebugUnitTest
```

برای آزمون crash واقعی، APK باید روی emulator/device نصب شود و تست‌های `connectedDebugAndroidTest` نیز اجرا شوند. workflow موجود در `.github/workflows/build.yml` برای ساخت APK آزمایشی arm64 به‌روزرسانی شده است.

## زبان و فناوری برنامه

این برنامه **Flutter نیست**. برنامهٔ Android بومی با **Kotlin و Jetpack Compose** است و موتور پردازش صوتی آن عمدتاً با **C++20** نوشته شده است.
