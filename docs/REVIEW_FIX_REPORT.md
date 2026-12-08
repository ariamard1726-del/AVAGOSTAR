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
| `./gradlew :app:testDebugUnitTest --no-daemon` در محیط محلی | اجرا نشد؛ محیط فاقد Java/JDK است (`JAVA_HOME` تنظیم نیست و `java` در PATH وجود ندارد). |
| تست‌های C++ (`cmake ...`) در محیط محلی | اجرا نشد؛ `cmake` در محیط نصب نیست. |
| بررسی‌های محلی XML/ترجمه/سیاست نسخه | موفق؛ فایل‌های XML معتبر، ۹۷ رشته همسان، رشته UI ممنوع صفر، و ۹ تست نسخه‌گذاری پاس شدند. |

## نتایج GitHub Actions

پس از push روی شاخهٔ جاری، CI کامل روی commit `9da3751` اجرا شد و همهٔ jobها موفق شدند:

- [CI کامل — همه jobها موفق](https://github.com/ariamard1726-del/AVAGOSTAR/actions/runs/48136642623): تست واحد JVM، تست‌های یکپارچه‌سازی روی emulator، تست native DSP، version guard، build و APK hygiene.
- [ساخت APK آزمایشی arm64 — موفق](https://github.com/ariamard1726-del/AVAGOSTAR/actions/runs/48136614987): artifact با نام `TarangFX-arm64-v8a-debug` ساخته و در GitHub Actions بارگذاری شد. APK آزمایشی است و امضای release ندارد؛ آن را از بخش Artifacts همان run دریافت کنید.

یک اجرای اولیه به‌علت شکست jobهای تست کامل نشد؛ اجرای بعدی روی همان کد سبز شد. workflow اکنون جزئیات خطاهای تست JVM را نیز در صورت شکست در summary ثبت می‌کند. تست‌های emulator پاس‌شده مربوط به اپ فعلی Android هستند و معادل آزمون جامع تمام مسیرهای کاربری یا تضمین عدم crash در همه دستگاه‌ها نیستند.

## ادامهٔ مهاجرت Flutter و اعتبارسنجی FFI

طبق انتخاب کاربر، مهاجرت به‌صورت مرحله‌ای با حفظ موتور صوتی C++ از طریق Dart FFI پیش می‌رود. رابط C ABI نسخه‌دار و bindingهای Dart اکنون APIهای probe، بارگذاری پروژه و کنترل پخش، استخراج peakهای waveform، remux، رندر آفلاین، metadata و cover art، ضبط و بررسی دسترس‌پذیری denoiser را پوشش می‌دهند. این مرحله ۳۷ نماد C ABI را به binding Dart متصل می‌کند. JNI و برنامهٔ Kotlin عمداً حذف نشده‌اند تا برنامهٔ فعلی در میانهٔ مهاجرت از دسترس خارج نشود؛ Flutter هنوز جایگزین UI جاری نیست. دامنه و مراحل بعدی در [docs/FLUTTER_MIGRATION.md](FLUTTER_MIGRATION.md) آمده است.

اعتبارسنجی GitHub Actions روی commit `84df47b` موفق بود:

- [CI کامل](https://github.com/ariamard1726-del/AVAGOSTAR/actions/runs/48139807254): jobهای JVM، native DSP، build APK، تست emulator، version guard و **Dart FFI binding (`dart pub get` و `dart analyze`)** همگی موفق شدند.
- [ساخت Debug APK arm64-v8a](https://github.com/ariamard1726-del/AVAGOSTAR/actions/runs/48139802780): build و بارگذاری artifact با نام `TarangFX-arm64-v8a-debug` موفق شدند (حدود 49 MiB).

Flutter/Dart و toolchain Android/C++ برای اجرای محلی همچنان در محیط حاضر نصب نیستند؛ به همین دلیل build، تحلیل Dart و native Android build برای این تغییرات بر مبنای اجرای GitHub Actions تأیید شده‌اند، نه اجرای محلی.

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
