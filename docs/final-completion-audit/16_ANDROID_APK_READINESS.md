# HumRah — Android APK readiness

Audit date: 6 December 2026 (Asia/Karachi). Current source and the owner’s final FYP scope override historical reports. Audit only: no application implementation changes. SOURCE, BUILD, TEST, LIVE and DEVICE are separate evidence levels. An unexecuted scenario is NOT VERIFIED, not a passing test.

## Debug build

Fresh flutter build apk --debug --no-pub succeeded (128.9s Gradle output).

## Release-build feasibility

Fresh flutter build apk --release --no-pub succeeded (328.6s Gradle output). Existing release configuration uses the debug signing configuration; this proves FYP demo artifact build feasibility, not a store-ready signed release. No signing/key/dependency change was made.

| Artifact | Bytes | SHA256 |
| --- | --- | --- |
| [app-debug.apk](<D:/fyp/build/app/outputs/flutter-apk/app-debug.apk>) | 222735919 | 48010e75643e054e7cd4c4ce37c1e6feb9c8335ab7d3a5011559c1542e786e7c |
| [app-release.apk](<D:/fyp/build/app/outputs/flutter-apk/app-release.apk>) | 96326745 | 5ee6ae89db3e878a4fde98726e530bda3bbfe450cc97925a7bb34f72b65d7888 |

## Current device/backend configuration

ApiConfig.baseUrl is a compile-time HUMRAH_API_URL with default http://127.0.0.1:5275. These unoverridden audit APKs therefore target5275, not the isolated API5285. Main5275 is stopped in this audit; only Testing5285 was started. Do not claim the generated APK has completed a live journey on its configured target.

The phone’s loopback is the phone. A USB demonstration requires an existing appropriate adb reverse mapping; LAN demonstration requires an intentionally reachable backend URL/bind/network setup. Do not expose local private infrastructure or weaken authorization just to make the demo connect. No device/emulator is attached (adb devices empty) and no reverse mapping was configured by this audit. The main manifest declares Internet and coarse/fine location permissions; actual permission prompts, Android HTTP transport policy and GPS/background behaviour remain unverified. Minimum SDK is24. App label/applicationId remain existing fyp/com.example.fyp; rebranding is optional presentation scope.

## Offline meaning

Android uses native MapLibre with local backend style/MBTiles/glyph/sprite/search and local OSRM. Internet access is not required for those services after local dependencies are available. Connectivity to the local backend/infrastructure is required for maps, routing and business data. The app is not claimed fully functional with no network/backend connectivity. Fresh local resource/search/routing HTTP checks passed; cold device renderer, permissions and physical GPS were not tested. Web engine CDN/native-file-upload/Web Locks limitations are separate and do not automatically block Android.

## Verdict

APK BUILD FEASIBLE; DEVICE/DEMONSTRATION SIGN-OFF PENDING. Resolve the two API edit-scope violations, finish the prioritized final regression/physical checks, select the intended API target and install/test the final artifact. The APK files already exist; no need to redesign the build system or install new dependencies. Store distribution signing and enterprise hosting are outside current FYP scope.

## Current Web-only source recheck

Installed maplibre_gl_web0.28.1 js_loader.dart lines42/46 uses unpkg default JS/CSS; app web/index.html has no local engine override. ApiService line227 uses MultipartFile.fromPath for native multipart. These were checked against current installed code, not inferred solely from old reports; cold Web/browser upload execution remains NOT TESTED.
