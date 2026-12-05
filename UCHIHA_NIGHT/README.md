# Uchiha Night — Flutter source project

**Package / application ID:** `com.uchiha.night`  
**Minimum Android target:** Android 13+ is supported (the app also declares minSdk 23).  
**Tema:** hitam + merah, desain modern tanpa emoji. Semua ikon ada di `lib/ui/icons.dart` (satu file, mudah diganti ke Phosphor/Lucide).

## 1. Add your media manually

Put these files inside `media/` using the exact filenames:

- `background.mp4`
- `splash.mp4`
- `baner.mp4`
- `loading.mp4`
- `A FOR A.ttf`
- `icon.jpg`

The project intentionally includes only `media/.gitkeep`. Until you add the files, video/image widgets use safe fallbacks.
After adding `A FOR A.ttf`, you can register it under `flutter: fonts:` in `pubspec.yaml` and set the title text styles to `fontFamily: 'AForA'`. The app uses the Android system sans-serif font by default. The banner video is displayed in a 16:9 frame; the loading video uses a black 16:9 stage.


## 2A. Build engine (local / Windows / Linux)

Build helper scripts are included:

**Windows**
```bat
scripts\build_android.bat release
```

**Linux / macOS**
```bash
chmod +x scripts/build_android.sh
./scripts/build_android.sh release
```

Use `debug` instead of `release` for a debug APK. Requirements: Flutter stable SDK, Android SDK, and JDK 17. The script generates missing Android wrapper/platform files, downloads packages, checks the Android application ID, then builds the APK.

## 2B. Build APK automatically with GitHub Actions

Upload this project to a GitHub repository. Open **Actions → UCHIHA NIGHT Android Build → Run workflow**, choose `release` or `debug`, then download the APK from the completed run's **Artifacts** section. Pushes to `main` also trigger a release build.

## 2. Build

Jalankan `flutter create` lebih dulu: perintah ini membuat `local.properties`, `gradlew` dan file wrapper yang dibutuhkan Gradle. Perlu JDK 17.

Install Flutter SDK and Android SDK, then run:

```bash
flutter create --platforms=android --org com.uchiha .
flutter pub get
flutter build apk --release
```

The Android application ID is set to `com.uchiha.night` in the supplied Gradle file. If `flutter create` regenerates Android files, verify that `applicationId` and `namespace` remain `com.uchiha.night`.

APK output:
`build/app/outputs/flutter-apk/app-release.apk`

This chat environment packages the source project; it does not run the Android/Flutter toolchain, so an APK is not attached.

## 3. Important integration notes

### Authentication, access requests and approvals
The requested `padill / 102030` developer account is included as a **local demo account** so the UI can be tested. Local credentials and local approval records are not secure, are not shared between devices, and can be extracted from an APK. Do not use this as production authentication.

For a real paid-access system, connect a backend with:
- password hashing (Argon2id/bcrypt), rate limiting and HTTPS;
- unique username enforcement at database level;
- pending / approved / rejected order states;
- server-side role and expiry checks;
- developer-only authorization for the order approval endpoints.

The app currently stores demo users and orders on-device with `shared_preferences`. Replace `AuthStore` in `lib/services/auth_store.dart` with your authenticated backend before selling access.

### Worker proxy / API tools
The API base URL is configured in `lib/services/api_service.dart`:
`https://proxy.alyzsaderz.workers.dev`

The Free Fire, TikTok, Wink, Remove Background and MediaFire tools call the supplied NexaDev endpoints through the configured worker proxy. The worker must actually forward those paths and query parameters. CORS is a browser restriction; native Flutter HTTP does not use browser CORS, but the proxy is retained as requested. If the Worker does not forward a route, configure it there.

### Spotify
Spotify search and playback require a Spotify Developer app, OAuth authorization and (for full in-app playback) a supported Spotify SDK / Premium account. No client secret is embedded in this project. The home screen includes a search interface and a safe placeholder until you configure OAuth and a backend Spotify search endpoint. Do not put a Spotify client secret in Flutter source.

### Downloads and Android permissions
Downloaded files are saved inside the app-specific external files directory, under `files/UCHIHA_NIGHT/`. Android 13+ does not require broad media/storage permissions for this app-specific location. Files remain private to this app and are removed when the app is uninstalled. The app does not silently write into another app's private directory.

The manifest includes Internet, network-state, wake-lock and media-playback declarations. Notification permission is requested only if you later add a media playback foreground service. A real background Spotify player needs a dedicated media session/foreground service implementation.

## 4. Demo account
- Username: `padill`
- Password: `102030`
- Role: Developer

Change these before production and replace local demo authentication with a server-side system.

## 5. Struktur kode

- `lib/ui/` — tema, ikon, logo, dan komponen bersama (tombol, kartu, field)
- `lib/screens/` — alur splash/login, tab Beranda, Tools, Akun, dan halaman tool
- `lib/services/` — API proxy dan penyimpanan akun lokal
- `lib/tools.dart` — daftar tool; tambah tool baru di sini
