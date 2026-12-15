# Thời tiết (Flutter, Android)

Ứng dụng thời tiết: dự báo theo giờ / theo ngày / theo địa điểm, widget màn hình chính
hiển thị **đồng thời °C và °F**, nền động theo thời tiết hiện tại.

- Dữ liệu: [Open-Meteo](https://open-meteo.com) (không cần API key)
- State: Riverpod · Điều hướng: go_router · HTTP: Dio
- Widget: `home_widget` + `AppWidgetProvider` (Kotlin) · Cập nhật nền: `workmanager` (30 phút)

## Cấu trúc

```
lib/
├─ app/                 App, router, theme
├─ core/                constants, network, errors, utils, services (GPS, nền)
├─ features/
│  ├─ weather/          data / domain / presentation (+ animated_background)
│  ├─ locations/        tìm kiếm, địa điểm đã lưu, GPS
│  ├─ settings/         đơn vị nhiệt độ chính
│  └─ home_widget/      đẩy dữ liệu ra widget Android
└─ l10n/                chuỗi tiếng Việt
android/app/src/main/   AndroidManifest, WeatherWidgetProvider.kt, layout/xml/drawable của widget
.github/workflows/      android-build.yml (build APK trên GitHub Actions)
```

## Chạy local

```bash
flutter create --platforms=android --project-name weather_app --org com.example .
flutter pub get
flutter run
```

Lệnh `flutter create` chỉ bổ sung file Gradle còn thiếu. Nếu hỏi ghi đè
`AndroidManifest.xml` hoặc `MainActivity.kt`, hãy giữ bản của repo này
(hoặc chạy `git checkout android/app/src/main`).

## Build trên GitHub

Đẩy code lên nhánh `main`: workflow sẽ chạy analyze, test, build APK và đưa
file vào mục **Artifacts** của tab Actions. Thư mục `android/` chỉ chứa phần
tuỳ biến; workflow tự sinh phần Gradle còn thiếu.

### Ký APK phát hành (để cài đè không cần gỡ bản cũ)
Android chỉ cho cập nhật khi bản mới **cùng chữ ký** và có `versionCode` cao hơn.

1. Chạy một lần trên máy có JDK: `./tools/generate_keystore.sh` (tạo `release.jks`).
2. Thêm 4 secrets vào GitHub (Settings → Secrets and variables → Actions):
   `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`
   (script in sẵn giá trị cần dán).
3. **Sao lưu `release.jks` và mật khẩu.** Mất khoá thì không thể cập nhật app đã cài.
4. Push lên `main`. Workflow vá Gradle (`tools/setup_signing.py`), ký release và
   tự tăng `versionCode` bằng số lần chạy (`--build-number`). Bước "Show signing
   certificate" in SHA-256 của chứng chỉ; giá trị này phải giữ nguyên qua các bản build.

Bản cài trước đó được ký bằng khoá debug nên **cần gỡ đúng một lần**; từ bản
ký này trở đi cài đè bình thường.

## Thêm widget
Nhấn giữ màn hình chính → Widget → **Thời tiết**. Widget luôn có cả °C và °F.
Widget cập nhật mỗi khi mở app và mỗi ~30 phút qua tác vụ nền.

## Lưu ý
- Quyền vị trí chỉ dùng khi mở app; tác vụ nền dùng địa điểm gần nhất đã lưu.
- Phiên bản package trong `pubspec.yaml` chưa được biên dịch thử trong môi
  trường tạo mã; nếu `flutter pub get` báo xung đột, hãy nâng/hạ phiên bản tương ứng.
