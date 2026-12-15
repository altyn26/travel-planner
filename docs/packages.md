# Packages

Data from each package's pub.dev page (snapshot of October 2026). Pub points are out of 160.

| Package | Why it is here | Publisher | Version used (latest) | Last release | Points | Verdict |
|---|---|---|---|---|---|---|
| http | HTTP requests in `ApiClient` | dart.dev | 1.6.0 (1.6.0) | Nov 10, 2025 | 160 | Official Dart package and the course standard; all platforms. |
| provider | `ChangeNotifier` → widgets (`watch` / `read` / `select`) | dash-overflow.net | 6.1.5+1 (6.1.5+1) | Aug 19, 2025 | 150 | Stable, widely used (11k likes), recommended in the Flutter docs; no release needed for a finished API. |
| shared_preferences | Theme, display name, photo path | flutter.dev | 2.5.6 (2.5.6) | Oct 5, 2026 | 160 | Official plugin for small key–value settings; not for secrets or lists. |
| flutter_secure_storage | The auth token | steenbakker.dev | 11.2.0 (11.2.0) | Sep 16, 2026 | 160 | Keychain / Keystore under the hood — the right place for a token; actively maintained. |
| path_provider | Documents directory for the countries cache and the photo | flutter.dev | 2.1.6 (2.1.6) | Jun 15, 2026 | 160 | Official plugin; no web support, which is why the cache is off on web (`kIsWeb`). |
| url_launcher | Open the country on Google Maps | flutter.dev | 6.3.3 (6.3.3) | Oct 2, 2026 | 160 | Official plugin; returns a bool we check. |
| image_picker | Profile photo from camera or gallery | flutter.dev | 1.2.4 (1.2.4) | Oct 6, 2026 | 160 | Official plugin; the returned file is temporary, so we copy it to documents. |
| permission_handler | Camera permission statuses, open settings | baseflow.com | 12.0.1 (13.0.2) | Sep 4, 2026 | 160 | Handles `permanentlyDenied` and `openAppSettings()`; pinned to 12.0.1 — the major update to 13 is left for after the defence. |
| package_info_plus | Version and build number on the About screen | fluttercommunity.dev | 10.2.2 (10.2.2) | Oct 1, 2026 | 150 | Flutter Community plugin, current. |
| flutter_launcher_icons (dev) | Generates the app icons | fluttercommunity.dev | 0.14.4 (0.14.4) | Jun 10, 2025 | 150 | Dev dependency only — not in the APK. |
| flutter_native_splash (dev) | Generates the native splash (Android 12 included) | jonhanson.net | 2.4.8 (2.4.8) | May 29, 2026 | 150 | Dev dependency only — not in the APK. |

`pubspec.lock` is committed, so every build uses exactly these versions.
