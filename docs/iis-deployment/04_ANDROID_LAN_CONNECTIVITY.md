# HumRah IIS Phase 1 — Android LAN connectivity

Date: 8 December 2026, Asia/Karachi. No APK build, source/network/certificate changes, USB configuration or adb reverse command was performed.

## Actual laptop network

| Item | Actual value |
|---|---|
| Computer hostname | Talals-Laptop |
| Active adapter | Wi-Fi, interface index 2 |
| IPv4 | 192.168.18.81 |
| Prefix | /24 |
| Gateway | 192.168.18.1 |
| Address origin | DHCP |
| Network category | Public |
| Connectivity | Internet |
| Other interface | WSL Hyper-V 172.20.192.1; not the phone-facing API address |
| Proposed API origin | https://192.168.18.81:8443, provisional only |
| Proposed local subnet scope | 192.168.18.0/24, subject to the phone actually being on this network |

443 and 8443 had no listener. Wildcard IPv4 HTTP.sys certificate probes on these ports returned not found. This does not rule out every reservation/SNI binding; administrator inspection is required. TCP80 is already occupied by HTTP.sys and should not be repurposed blindly.

Use a router DHCP reservation for 192.168.18.81 if available and owner-approved; otherwise select a stable DNS name/address and matching certificate before building. Talals-Laptop is the machine hostname, but Android name resolution was not tested. A hostname alone is not a DNS guarantee. Switching to a phone hotspot can change the IP/subnet; this proposed address is for the current Wi-Fi network only. Do not hardcode a manual static address without checking the router's range.

No phone-side LAN, Wi-Fi isolation or trust testing was performed. Same SSID/hotspot is not proof of peer reachability.

## Existing Flutter configuration

- ApiConfig reads the compile-time HUMRAH_API_URL with default http://127.0.0.1:5275.
- ApiService uses that default; realtimeBaseUrl returns the same baseUrl.
- RealtimeService builds the authorized hub URL by resolving /hubs/humrah against the origin. It rejects non-root API paths; prefer a dedicated site at the HTTPS origin root rather than /humrah/api sub-app hosting.
- MapStyleService fetches /maps/styles/humrah-light.json?v=4, then rewrites glyph, sprite and vector-tile URLs using ApiConfig.baseUrl.
- Source style JSON uses relative map/tile paths. No independent localhost map-resource URL was found in the inspected flow.
- JourneySharingService resolves the backend's relative /journey-share#token=... URL against the configured API origin. The viewer fetches /api/safety/shared-journeys/read relatively.
- A search across all lib Dart source found loopback values only in ApiConfig and the journey-sharing local-host warning list. Warning strings are not separate connection destinations.
- Search found no badCertificateCallback, HttpOverrides, SecurityContext or trustedCertificates overrides in lib.
- Changing the compile-time API origin should propagate to REST, SignalR, map style/glyphs/sprites/tiles and generated journey-sharing links. Actual Android resource loading is NOT TESTED.
- Share recipients must reach the same LAN API and trust its certificate. Local sharing links do not become Internet-accessible.

The same application already selects Driver/Rider behaviour using the account mode; no separate APK or API address is required for each. Simultaneous two-phone operation remains unverified for the proposed IIS origin.

## Android security and signing

- Main manifest declares INTERNET and coarse/fine location permissions.
- minSdk is 24.
- Debug manifest references a network security XML allowing HTTP only for 127.0.0.1. Other cleartext is denied.
- Main/release manifest has no custom network security configuration; a production-trusted HTTPS origin is the intended path.
- Release build currently uses signingConfigs.getByName("debug"). This can support a controlled sideloaded FYP demo, but a proper release signing key is required before real distribution. Existing-install upgrade compatibility depends on matching signatures.
- No trust bypass was found or introduced.

The only machine Personal-store certificate found is CN=localhost with DNS localhost and a private key, expiring 15 July 2031. It does not match 192.168.18.81 and is not proof of Android trust. The machine WebHosting store is empty. The user Personal store contains three development/user certificates; their listed DNS names also do not include this LAN IP.

Certificate choices:
1. Use an owned DNS name with a publicly trusted certificate and LAN DNS resolution to the laptop, if such a domain is available. None was identified.
2. For a local-only FYP, plan a local CA plus a server certificate with an IP SAN for 192.168.18.81 (or the finally chosen DNS SAN). Scope trust to the intended application/host. Do not disable hostname or chain verification.

Installing a user CA on Android is not enough to assume app trust: apps targeting Android 7+ normally trust system CAs by default. A reviewed scoped Android trust configuration may be necessary. Dart REST/SignalR and native MapLibre may use different TLS stacks, so platform configuration alone must not be declared sufficient without physical-device verification. Test both. Certificate/private-key creation and trust changes were NOT performed.

Reference: [Android network security configuration](https://developer.android.com/privacy-and-security/security-config?authuser=56).

## Minimum network exposure

Allow only phone-to-API HTTPS on TCP8443, bound to the selected Wi-Fi address. Keep SQL/LocalDB, OSRM5000, development5275, Testing5285 and private storage inaccessible directly from phones. Do not create router WAN forwarding or expose a database port.

Existing IIS TCP80/443 firewall rules allow Any profile and Any remote address. They do not create an 8443 rule and should be reviewed in the context of existing sites, not changed blindly. A filtered exact-port/program inspection is not an exhaustive audit of all range/Any rules.

After review, a proposed narrow firewall rule would use Wi-Fi, local address 192.168.18.81, TCP8443 and remote subnet 192.168.18.0/24. The current profile is Public; changing the network category is not mandatory if a correctly scoped Public-profile rule is deliberately chosen. Do not enable unrestricted Public inbound access.

## Verification sequence after backend selection

1. Confirm the phone's Wi-Fi IP is in the intended subnet and peer isolation is disabled.
2. From the phone browser, open the final HTTPS origin without accepting an invalid-certificate bypass. Verify a known public map resource; an unauthenticated /api/Auth/me should respond 401 once the application is healthy.
3. Confirm REST and map resources from the signed APK, then SignalR connect/reconnect and sharing viewer behaviour.
4. Verify session restoration, logout/login, Driver/Rider mode selection and two-device communication using approved isolated test data.
5. Disconnect USB entirely and repeat.
6. Restart the laptop/OSRM and verify startup and certificate/address stability.
7. Only then build/distribute the final APK.

Future command, NOT executed and not authorized until the address is verified:

~~~powershell
cd D:\fyp
flutter build apk --release --dart-define=HUMRAH_API_URL=https://192.168.18.81:8443
~~~

Native Android needs no CORS. Cross-origin browser deployment is a separate requirement; do not add permissive CORS for Android.

## Frontend Git status before report generation

HEAD ca01da7edc8a496f243f0f784f5143a75644433d.

~~~text
 M lib/Screens/Driver/driverbookings.dart
 M lib/Screens/Rider/ridermytrips.dart
 M lib/services/api_service.dart
 M lib/services/booking_service.dart
?? docs/final-completion-audit/
?? docs/pre-implementation-audit/
?? lib/Screens/Common/booking_details_screen.dart
?? test/booking_details_service_test.dart
~~~

All existing work was preserved. Phase 1 adds only the requested report directory.
