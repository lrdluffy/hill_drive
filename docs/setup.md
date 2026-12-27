# نصب و اجرا
پیش‌نیاز: Flutter 3.38.1 (stable)، Android SDK و JDK 17.

    flutter create --platforms=android --org ir.mugiwaras --project-name hill_drive .
    flutter pub get
    flutter test
    flutter run
    flutter build apk --release

CI روی push تست‌ها را اجرا می‌کند و فقط پس از موفقیت APK می‌سازد. tag با `v` یک Release می‌سازد.
