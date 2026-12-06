# HUMRAH — Offline Map Implementation Guide for a New Chat

Prepared 6 December 2026. This describes the existing implementation, not a request to rebuild or redesign it. Source/configuration and local SQLite metadata were inspected. No application or database change was made.

## Architecture and meaning of offline

The phone uses locally hosted ASP.NET Core services on the development computer. Pakistan vector tiles, named-location search and road routes come from local datasets. The phone still needs USB reverse or an approved network connection to that computer. The datasets are not bundled inside the Android app; independent routing after losing the API connection is not implemented.

~~~mermaid
flowchart TD
    P[Pakistan OSM PBF] --> B[Planetiler / OpenMapTiles]
    B --> T[Local pakistan.mbtiles]
    P --> I[Existing LocationIndexBuilder]
    I --> L[locations.db / FTS5]
    P --> O[Processed OSRM files]
    O --> S[Local OSRM HTTP / 5000]
    F[Flutter services and screens] --> A[ASP.NET API / 5275 or isolated 5285]
    A --> T
    A --> L
    A --> S
    A --> R[wwwroot style / glyphs / sprites]
    A --> Q[SQL Server business data]
    M[OfflineMap / MapLibre] --> A
    F --> M
    G[Device GPS / geolocator] --> F
~~~

Tiles draw the map; SQLite finds named places; OSRM calculates road geometry, distance and duration. SQL Server holds users, rides, bookings, tracking and navigation state. These are separate responsibilities.

## Existing locations

| Component | Path |
| --- | --- |
| Flutter | D:/fyp |
| Backend | D:/fyp_Humrah/fyp_Humrah |
| Infrastructure | D:/HumRah.Infrastructure |
| Original Pakistan OSM | data/osm/pakistan-261124.osm.pbf |
| OSRM input and processed files | data/osrm/pakistan-261124.osm.pbf and pakistan-261124.osrm.* |
| MBTiles | data/tiles/pakistan.mbtiles |
| Search SQLite | data/locations/locations.db |
| Index builder | tools/LocationIndexBuilder/Program.cs |
| Backend style | wwwroot/maps/styles/humrah-light.json |
| Backend glyphs | wwwroot/maps/fonts/{fontstack}/{range}.pbf |
| Backend sprites | wwwroot/maps/sprites/sprite.json, sprite.png and @2x variants |

Infrastructure-relative paths above start at D:/HumRah.Infrastructure; wwwroot paths start at the backend.

Read-only checks on 6 December: MBTiles is 331714560 bytes with 289911 tile rows through its tiles view; locations.db is 45338624 bytes with 221532 Locations rows. Tile metadata: OpenMapTiles 3.16.0, vector PBF, gzip, zoom 0–14, bounds 60.82168,23.3763,77.22427,37.10667. Embedded Planetiler version is 0.10.2. Its buildtime metadata is the tool-build timestamp, not proof of the tileset generation time.

## How the local data was prepared

Pakistan OSM was processed with Planetiler into the existing OpenMapTiles-compatible MBTiles file. Exact historical command flags/JAR path were not recovered; do not invent them or claim they were executed. No ordinary app-development task needs another Pakistan download or tile build.

The MBTiles dataset has tiles_shallow and tiles_data tables plus a tiles VIEW. MapTileService queries that view. Lack of a physical tiles table is not a broken dataset.

The existing LocationIndexBuilder uses OsmSharp and Microsoft.Data.Sqlite. It reads the hardcoded OSM path and builds a temporary locations.db.building database before final publication. It refuses to overwrite an existing output/temporary file. It creates:

~~~sql
CREATE TABLE Locations (
    Id INTEGER PRIMARY KEY,
    Name TEXT NOT NULL,
    Aliases TEXT NOT NULL,
    Category TEXT NOT NULL,
    Latitude REAL NOT NULL,
    Longitude REAL NOT NULL
);
CREATE VIRTUAL TABLE LocationSearch
USING fts5(Name, Aliases, tokenize='unicode61');
~~~

Inspect the full builder before an explicitly requested rebuild. Do not delete current files just to run it.

OSRM companion files include partition/cells/cell_metrics/mldgr, indicating the existing MLD dataset family. Keep files together and reuse the matching existing container/service configuration. The expected container name is humrah-osrm, but container identity/image/arguments were not verified because Docker CLI was unavailable during the audit. A direct OSRM request did return HTTP 200. Do not recreate a container or regenerate its graph as the first troubleshooting step.

## Backend configuration and services

Existing non-secret appsettings values:

~~~json
{
  "MapTiles": {
    "DatabasePath": "D:/HumRah.Infrastructure/data/tiles/pakistan.mbtiles",
    "MinZoom": 0,
    "MaxZoom": 14
  },
  "OSRM": {
    "BaseUrl": "http://127.0.0.1:5000/",
    "TimeoutSeconds": 20
  },
  "LocationSearch": {
    "DatabasePath": "D:/HumRah.Infrastructure/data/locations/locations.db"
  }
}
~~~

Forward slashes above express the same Windows paths without JSON backslash escaping.

Program.cs registers IMapTileService → MapTileService; IRoutingService → OsrmRoutingService through a configured HttpClient; ILocationService → LocationService; and PlannedStopRouteService. Static wwwroot files are served, with .pbf mapped to application/x-protobuf. TilesController itself returns application/vnd.mapbox-vector-tile. Preserve existing authentication, rate limits, authorization and HTTP/HTTPS rules.

### Tiles

GET /api/tiles/{zoom}/{x}/{y}.pbf is anonymous. Coordinates must satisfy the configured zoom range and 0 ≤ x,y < 2^zoom.

The renderer uses XYZ; MBTiles rows are TMS. MapTileService converts exactly once:

~~~text
tmsY = 2^zoom - 1 - xyzY
~~~

It opens SQLite ReadOnly and parameterizes SELECT tile_data FROM tiles by zoom/x/tmsY. Invalid coordinates return 400; absent tiles return 404. TilesController sends Content-Encoding:gzip only when stored bytes have gzip magic 1f8b. Do not flip Y again in Flutter or double-compress/decode the PBF as JSON.

### Search and reverse

GET /api/locations/search?query=Islamabad requires JWT. Input is 2–100 characters. LocationService builds a parameterized FTS MATCH query, ranks by bm25 and returns at most 20 locations. SQLite failures return 503.

GET /api/locations/reverse?latitude=33.6844&longitude=73.0479 also requires JWT. It validates coordinates and selects the nearest named location within 5000 metres using the existing distance logic. No nearby name returns 404. This is not a complete street-address or postal geocoder; retain selected coordinates and do not fabricate successful addresses.

### Routing

POST /api/routing/routes and GET /api/routing/limits require JWT. Example request, not a recorded test:

~~~json
{
  "pickup": {"latitude":33.6844,"longitude":73.0479},
  "destination": {"latitude":33.6995,"longitude":73.0689},
  "stopovers": [],
  "baselineRouteIndex": 0,
  "includeAlternatives": true,
  "includeSteps": false
}
~~~

RoutingController delegates through PlannedStopRouteService. Public stopovers are capped at five. It preserves the selected original baseline, validates the stopover corridor and bounds extra road distance. MatchingOptions defaults include 3km corridor, 25% extra distance and 20km absolute extra distance; effective values come from configuration and /limits. Do not hardcode them into new UI. Internal matching anchors have their own 60-waypoint limit; they are not additional user stopovers.

OsrmRoutingService sends pickup→stopovers→destination using invariant-culture longitude,latitude coordinates. It calls route/v1/driving with overview=full, geometries=geojson, requested steps and 1000m snap radiuses. Alternatives are requested only without intermediate stops. The response contains straightLineDistanceMeters, alternativesRequested, routes and snapped waypoints. Each route has routeIndex, distanceMeters, durationSeconds, geometry and legs.

Handle actual errors: 400 invalid selection, 422 no driving route, 502 invalid upstream response, 503 unavailable, 504 timeout. Do not substitute a straight line as a successful road route. Backend OSRM timeout is 20s; Flutter route timeout is 45s.

## Flutter implementation

Active rendering is maplibre_gl 0.28.1, not a raster flutter_map TileLayer. Inspect these existing files under D:/fyp/lib:

| File | Responsibility |
| --- | --- |
| config/api_config.dart | HUMRAH_API_URL, default http://127.0.0.1:5275 |
| services/map_style_service.dart | Fetch style; rewrite local resource URLs |
| widgets/offline_map.dart | MapLibre, markers, selected/alternative routes, bounds and errors |
| services/location_service.dart | Protected location search/reverse |
| services/routing_service.dart | Route and limits requests; errors |
| models/route_result.dart | Parse GeoJSON and route metrics |
| models/routing_limits.dart | Parse server limits |
| services/gps_service.dart | Permissions, GPS stream and current fix |
| services/journey_map_data_service.dart | Authorized tracking/navigation data and freshness |
| widgets/journey_live_map.dart | Active live journey map |
| widgets/pickup_eta_widget.dart | ETA display/refetch |
| Screens/Driver/driverroutestopover.dart | Selected baseline and ordered planning waypoints |
| Screens/Common/saved_routes_screen.dart | Saved-route reuse into driver/rider planning |

MapStyleService fetches /maps/styles/humrah-light.json?v=4 with a 15s timeout and rewrites:

~~~text
glyphs = {baseUrl}/maps/fonts/{fontstack}/{range}.pbf
sprite = {baseUrl}/maps/sprites/sprite
sources.humrah.tiles = [{baseUrl}/api/tiles/{z}/{x}/{y}.pbf]
~~~

The style source is vector/xyz, caps at zoom14 and preserves OpenMapTiles/OpenStreetMap attribution. The current style uses Noto Sans Regular. Sprite is a basename used to fetch JSON/PNG variants. Labels/icons also need valid glyph/sprite files; tiles alone are insufficient.

OfflineMap passes the modified JSON as styleString, waits for style-loaded, draws routes/markers, highlights the selected route, fits bounds and supports taps/GPS centering. It uses mounted/generation guards and a 30s style-loading watchdog. The camera permits zoom3–18 while the tile source caps at14; do not claim zoom18 tiles exist.

GeoJSON/OSRM coordinates are longitude first; Flutter LatLng is latitude first. RouteOption.fromJson reads coordinate[0] as longitude, coordinate[1] as latitude, then constructs LatLng(latitude,longitude). Convert exactly once. Backend distance is metres and duration seconds; divide by1000/60 only for km/minute display. Preserve original values for server commitments.

Planning uses real selected/search/GPS coordinates and the protected route service. Driver stopovers preserve baselineRouteIndex and ordering. Saved-route Use Route feeds the same planning validation; it does not alter published rides or accepted bookings.

## GPS, navigation, optional waypoints and ETA

GpsService checks GPS enabled, denied/deniedForever and allowed permissions. Its high-accuracy stream uses a5m distance filter; current-position fallback has an8s limit, including stationary fixes. Existing journey screens manage foreground lifecycle, session identity and stale responses.

JourneyLiveMap checks freshness every second, normally refetches tracking every5s and allows driver navigation refresh around10s with available current location. JourneyMapDataService reads navigation then processes when hasFreshDriverLocation is true. REST polling works alongside SignalR resource invalidation. Do not mount the legacy driver_navigation_widget concurrently and duplicate processing.

Backend logic is under Services/Common/RideTracking (navigation, remaining stops, ETA and tracking), plus Services/RideManagement/RideLifecycle/RideLifecycleService.cs. Reuse existing route-progress logic; do not invent a new navigation algorithm.

Driver stopovers shape routes; they are not physical stopping commitments. No Complete Driver Stop button is required in the active journey. Reliable GPS progress or a later mandatory passenger action can retire relevant optional points. Retirement is not evidence of a physical visit. Do not emit misleading DriverStopCompleted events.

Mandatory passenger actions follow RouteKm and stable StopoverId ordering, permitting interleaved drop-offs/pickups. Retired/passed waypoints must not cause backtracking or artificial dwell/ETA waiting. Journey completion follows terminal passenger bookings, including zero-passenger journeys. Preserve accepted fares, original route commitments, seat allocation, locks, transactions, authorization and concurrency.

## Continuing locally

1. Verify existing data/config paths; do not regenerate/download maps.
2. Inspect/reuse the existing OSRM service/container and correct dataset before starting anything new.
3. For data-changing tests use D:/fyp_Humrah/tests/Api/Start-TestApi.ps1 and its existing restricted configuration. It requires HUMRAH_TEST_CONNECTION and an explicit IsolationVerified assertion; it manages an isolated signing setup and refuses occupied5285. Verify isolation first; never assert it blindly or print secrets. Verify-Setup.ps1 checks guarded listener/unauthorized rejection.
4. Main development profile usb-http uses loopback5275 with AllowLocalHttp=true. It is not the isolated mutation-test target. Preserve the development/testing loopback HTTPS exception; do not disable HTTPS globally.
5. Attach Android and confirm the device before mapping the API port. The backend calls OSRM5000; the phone does not need direct OSRM forwarding.
6. Select the same API target in Flutter with HUMRAH_API_URL.

Illustrative commands after the existing guarded Testing API is ready:

~~~powershell
adb devices -l
adb reverse --list
adb reverse tcp:5285 tcp:5285
flutter run --dart-define=HUMRAH_API_URL=http://127.0.0.1:5285
~~~

For authorized normal main development use5275 consistently. Do not reverse one port and build for the other. ADB is under C:/Users/UC/AppData/Local/Android/sdk/platform-tools; Flutter is under C:/Users/UC/Downloads/Compressed/flutter/bin if absent from PATH.

Android debug network_security_config denies general cleartext and permits127.0.0.1. Release/LAN deployment is separate. Browser access also depends on correct origin/CORS and secure-context/session requirements; the Android Testing procedure does not prove cross-origin Web works.

Read-only examples:

~~~powershell
Test-Path D:\HumRah.Infrastructure\data\tiles\pakistan.mbtiles
Test-Path D:\HumRah.Infrastructure\data\locations\locations.db
Invoke-WebRequest -Uri 'http://127.0.0.1:5000/route/v1/driving/73.0479,33.6844;73.0689,33.6995?overview=false'
Invoke-WebRequest -Uri 'http://127.0.0.1:5285/maps/styles/humrah-light.json'
~~~

Protected probes should use existing isolated helpers without exposing tokens. Pick an actually present tile for PBF retrieval; a404 outside the dataset is not API failure.

## Troubleshooting and remaining limitations

| Symptom | Inspect |
| --- | --- |
| Blank map | API/base URL, style status, humrah source and style-loaded error |
| Missing text/icons | Local fontstack/range glyphs and sprite JSON/PNG variants |
| Missing/wrong tiles | XYZ→TMS once, bounds/zoom14, gzip header and tiles view |
| Search401 | JWT/session; search is authenticated |
| Reverse404 | No named location within5km; retain coordinates |
| Route503/504 | OSRM5000, BaseUrl, dataset/service and timeout |
| Route400 with stops | Five-stop cap, baseline, corridor/extra-distance rules |
| Wrong polyline | lon/lat versus LatLng ordering |
| PC works, phone fails | Device, reverse port, build-time base URL and debug network policy |
| Redirect307 | Effective usb-http/Testing loopback settings; preserve HTTPS protections |
| Web fails offline | Plugin cold-start JS/CSS dependency on unpkg |
| Backtracking | Existing progress/retirement, stale generation and duplicate legacy maps |

MapLibre Web defaults to unpkg JS/CSS even though tile/style/font/sprite data are local. Cold-cache Web needs Internet or a future explicitly authorized local-bundling task. Do not claim complete offline Web support.

The prior same-day audit verified local SQLite data, SQL metadata, OSRM HTTP200 and an Android debug compilation. APIs5275/5285 were unreachable and no Android device was attached then; full phone rendering/GPS/navigation were not verified. These are dated observations. No builds/tests/services were rerun for this documentation task. widget_test.dart has changed since the earlier audit; do not present its old47-pass/one-failure result as a fresh result.

Remaining runtime checks: cold-start native rendering without Internet but with API connectivity; labels/icons; search/reverse; route alternatives and stops; saved-route reuse; GPS permission/loss/resume; passing waypoints without a button; no backtracking/dwell; interleaved passengers, cancellation/no-show, zero passengers and repeat completion; fare preservation; Web cold-cache and session coordination.

## Paste-ready new-chat context

Continue existing HumRah FYP: Flutter D:/fyp; backend D:/fyp_Humrah/fyp_Humrah; infrastructure D:/HumRah.Infrastructure. Database First SQL Server main fyp_Humrah and isolated fyp_Humrah_Test. Read API_CONTRACT.md and DATABASE_DESIGN.md:138 controller operations,34 application tables. No migrations, schema changes or weakened protections without an explicit task.

Offline maps already use local Planetiler/OpenMapTiles PBF MBTiles, SQLite FTS5 search and OSRM5000. ASP.NET serves tiles/style/glyphs/sprites; MapLibre OfflineMap renders them. Phone calls the API5275 or guarded Testing5285 via HUMRAH_API_URL and verified connection. Do not rebuild/download datasets. Web engine cold-load still depends on unpkg.

Reuse MapStyleService, OfflineMap, LocationService, RoutingService, RouteResult, GpsService, JourneyLiveMap and JourneyMapDataService plus backend tile/search/routing/navigation/remaining-stop/ETA services. Preserve coordinate/TMS conversions, route-progress freshness, truthful waypoint retirement, geographic passenger order, accepted fares/routes/seats and all security/concurrency protections. No mandatory Complete Driver Stop button.

Use simple C#/Dart, StatefulWidget/setState, async/await, Navigator/MaterialPageRoute and meaningful Roman Urdu comments. Preserve existing UI/architecture and backend authority. Latest source work is saved routes/locations and reuse, following notifications/inbox/read receipts/ratings. These exist; do not recreate them. Start with isolated saved-route acceptance once API/device setup is verified.
