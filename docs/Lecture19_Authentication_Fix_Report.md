# HumRah mobile authentication and HTTPS redirection

## A. Root cause

The old Kestrel instance answered the HTTP request with 307 and a redirect to HTTPS port 7150 before the login controller ran. The source already contained a Development and `AllowLocalHttp` check, but the standard launch profiles did not set the flag. The old `fyp_Humrah.exe` (PID 40896) also prevented a rebuild with MSB3027 and MSB3021. The old process's effective flag and environment were not recovered. There was one HTTPS redirection call in the inspected source.

After stopping only the executable at the verified backend path, the new profile started Kestrel in Development at `127.0.0.1:5275`. Only that backend port was listening in the post-restart check.

## B. Files changed

### `D:\fyp_Humrah\fyp_Humrah\Program.cs`

Before, the development flag bypassed redirection for the entire application.

```csharp
if (!(app.Environment.IsDevelopment() &&
      app.Configuration.GetValue<bool>("AllowLocalHttp")))
{
    app.UseHttpsRedirection();
}
```

After, the middleware branches by both the startup flag and the request's remote IP. The predicate also handles IPv4-mapped IPv6 addresses. The development CORS policy runs after routing and before authentication and authorization.

```csharp
var allowLocalHttp = app.Environment.IsDevelopment() &&
    app.Configuration.GetValue<bool>("AllowLocalHttp");
app.UseWhen(context =>
{
    var remoteIp = context.Connection.RemoteIpAddress;
    return !allowLocalHttp || remoteIp is null ||
        !System.Net.IPAddress.IsLoopback(remoteIp.IsIPv4MappedToIPv6
            ? remoteIp.MapToIPv4()
            : remoteIp);
}, branch => branch.UseHttpsRedirection());
```

Roman Urdu: HTTP sirf tab chalega jab Development ho, flag on ho, aur request loopback se aaye. Flutter Web ke liye sirf `http://localhost:8085` ko CORS mein allow kiya hai.

### `D:\fyp_Humrah\fyp_Humrah\Properties\launchSettings.json`

Before, the `http` and `https` profiles only set `ASPNETCORE_ENVIRONMENT`. The new `usb-http` profile sets both environment variables to Development, sets `AllowLocalHttp` to `true`, and binds to `http://127.0.0.1:5275`.

```json
"applicationUrl": "http://127.0.0.1:5275",
"environmentVariables": {
  "ASPNETCORE_ENVIRONMENT": "Development",
  "DOTNET_ENVIRONMENT": "Development",
  "AllowLocalHttp": "true"
}
```

Roman Urdu: Naya profile local USB testing ka flag khud set karta hai. Is profile se API LAN par listen nahi karti.

### `D:\fyp\lib\config\api_config.dart`

Before, the central API client always used the fixed loopback URL. After, it keeps the same USB default and takes a build-time deployment override.

```dart
static const String baseUrl = String.fromEnvironment(
  'HUMRAH_API_URL',
  defaultValue: 'http://127.0.0.1:5275',
);
```

Roman Urdu: IIS ke waqt build mein HTTPS API URL do. API services isi central configuration ko use karti hain.

### `D:\fyp\lib\Screens\Common\loginscreen.dart`

Before, the successful route constructed `DriverHomeScreen()`. After, it constructs `ChooseModeScreen()` after the existing `AuthService.login` has returned success, which occurs after secure token storage. The screen also disposes the three text controllers and closes its HTTP client.

```dart
MaterialPageRoute(builder: (context) => const ChooseModeScreen()),
```

Roman Urdu: Token save ho jaye to user Rider ya Driver mode khud choose karta hai. Login screen band hone par us ke controllers aur HTTP client release hote hain.

### Android debug manifest and network security config

The debug manifest at `D:\fyp\android\app\src\debug\AndroidManifest.xml` had no cleartext exception. It now references `@xml/network_security_config`. The new `D:\fyp\android\app\src\debug\res\xml\network_security_config.xml` sets `cleartextTrafficPermitted="false"` by default and enables it for the exact domain `127.0.0.1`. This resource only ships with debug builds.

Roman Urdu: Android debug build mein HTTP sirf 127.0.0.1 ke liye allow hai. Release build debug manifest use nahi karti.

## C. Commands and purpose

- `git status --short --branch` checked the working branches and existing modifications. `netstat -ano` checked the listener addresses and PIDs.
- `dotnet run --project fyp_Humrah\fyp_Humrah.csproj --launch-profile usb-http` initially failed because PID 40896 locked the executable. `Get-Process -Id 40896` verified its executable path before `Stop-Process -Id 40896`. The same run command then rebuilt and started the backend.
- ADB `devices` and `reverse --list` confirmed one authorized device and `tcp:5275 tcp:5275`.
- `Invoke-WebRequest` probed `/api/auth/me` without a token and with an invalid bearer token, sent empty JSON and a randomized unknown account to `/api/auth/login`, and sent an OPTIONS request for origin `http://localhost:8085`.
- `dart analyze lib/config/api_config.dart lib/services/api_service.dart lib/services/auth_service.dart lib/services/session_service.dart lib/Screens/Common/loginscreen.dart` checked the Flutter auth files.
- `flutter test --no-pub` ran the HumRah widget suite.
- `flutter run --no-pub -d <connected-device> --dart-define=HUMRAH_API_URL=http://127.0.0.1:5275` built, installed and launched the debug app. An ADB shell `toybox nc` probe sent an anonymous HTTP request to `/api/auth/me` through USB reverse.

## D. Verification

| Test | Expected | Actual | Result |
| --- | --- | --- | --- |
| Old HTTP server | Reproduce redirect | HTTP 307 to HTTPS port 7150 | Reproduced |
| New startup | Development and loopback only | `127.0.0.1:5275` in Development | PASS |
| Anonymous `/api/auth/me` | 401 | 401 | PASS |
| Empty login | 400 | 400 | PASS |
| Unknown account login | 401 | 401 | PASS |
| Invalid bearer | 401 | 401 | PASS |
| Chrome preflight | 204 and exact allowed origin | 204, `http://localhost:8085` | PASS |
| USB and ADB reverse | Authorized and forwarded | Device detected, `tcp:5275 tcp:5275` | PASS |
| Android debug launch | APK builds, installs and starts | Flutter attached to the app on the physical phone | PASS |
| Phone-to-API transport | HTTP 401 over USB | Android shell returned `HTTP/1.1 401 Unauthorized` | PASS |
| Flutter targeted analysis | No issues | No issues found | PASS |
| Flutter widget suite | All pass | 3 passed | PASS |
| Successful login, token and authorized profile | 200 and Bearer token, authorized profile | No credentials entered | NOT RUN |
| Production HTTPS runtime | Redirect with HTTPS port configured | Reviewed middleware condition | NOT RUN |

## E. Repeat the local setup

Run the backend in one PowerShell window.

```powershell
Set-Location D:\fyp_Humrah
dotnet run --project .\fyp_Humrah\fyp_Humrah.csproj --launch-profile usb-http
```

Run ADB and Flutter in another window. Where more than one device is attached, specify the target with ADB `-s`.

```powershell
$adb = 'C:\Users\UC\AppData\Local\Android\sdk\platform-tools\adb.exe'
& $adb devices
& $adb reverse tcp:5275 tcp:5275
& $adb reverse --list
Set-Location D:\fyp
& 'C:\Users\UC\Downloads\Compressed\flutter\bin\flutter.bat' run --dart-define=HUMRAH_API_URL=http://127.0.0.1:5275
```

Enter the authorized account credentials in the phone UI. Verify that valid login opens mode selection. One incorrect attempt should display the invalid credentials message.

## F. Security and IIS

The USB profile binds only to loopback and only enables the exception in Development. The production pipeline retains HTTPS redirection. For IIS, configure the trusted HTTPS binding and build Flutter with `--dart-define=HUMRAH_API_URL=https://<iis-host>`. Chrome's development CORS origin is only enabled in Development.

## G. Git status

Both repositories were inspected on `main`. Existing uncommitted files were preserved. No commits or pushes were made.

Backend status shows modified startup and launch settings plus existing untracked paths. Flutter status shows the modified debug manifest and login screen, the new debug XML, API configuration and report, and pre-existing source, test, dependency and generated plugin changes.

## H. Remaining verification

The phone transport check used the Android shell. Login through the Android UI, secure token persistence on the phone, mode navigation after real authentication, and recovery after network loss remain unverified. Positive JWT verification requires authorized local credential entry.
