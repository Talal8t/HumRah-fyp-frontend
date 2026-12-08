# HumRah IIS Phase 1 — administrator inspection

Date: 8 December 2026, Asia/Karachi. Inspection only. No IIS, firewall, certificate, service, application or database configuration was changed.

## Result

PARTIAL: IIS prerequisites exist, but the available process has a medium-integrity Windows token. Administrators membership is marked deny-only. An execution-tool escalation did not supply a UAC-elevated administrator token. appcmd site/pool inspection failed with insufficient permission reading redirection.config. DISM feature inspection requires elevation. These are Windows permission failures, not evidence that the features or sites are absent.

## Actual findings

| Item | Observed value / status |
|---|---|
| Computer / inspection account | Talals-Laptop / TALALS-LAPTOP\UC |
| IIS services | W3SVC Running/Automatic; WAS Running/Manual |
| IIS management executable | C:\Windows\System32\inetsrv\appcmd.exe exists |
| Runtime target | Backend net10.0 |
| Installed compatible runtime | Microsoft.NETCore.App and Microsoft.AspNetCore.App 10.0.15 (other versions also installed) |
| Hosting Bundle | Microsoft .NET 10.0.15 Windows Server Hosting registered |
| Native module | ASP.NET Core Module V2 registered as installed software; C:\Program Files\IIS\Asp.Net Core Module\V2\aspnetcorev2.dll exists |
| Module in IIS globalModules | BLOCKED: cannot read IIS configuration |
| Website names, IDs, state, bindings, physical paths | BLOCKED: cannot read IIS configuration |
| Pool names / actual pool identity | BLOCKED: cannot read IIS configuration |
| Pool runtime, pipeline, bitness, Load User Profile | BLOCKED |
| Pool idle timeout / recycle schedule / initialization | BLOCKED |
| WebSocket and Application Initialization optional features | BLOCKED: elevation required |
| HTTP | Listener [::]:80, PID 4 (HTTP.sys); this alone does not identify a website |
| HTTPS candidates | No 443 or 8443 listener observed; no IPv4 wildcard HTTP.sys certificate binding at 0.0.0.0:443 or :8443 |
| Other certificate reservations | Existing HTTP.sys reservations include 44300–44399; leave these untouched |
| Certificate in LocalMachine\My | CN=localhost; DNS localhost; private key present; expiry 15 July 2031. No certificate contents/private keys exported |
| LocalMachine\WebHosting store | Empty |
| CurrentUser\My store | Three development/user certificates: localhost with local Docker/development DNS names, plus two GUID-named certificates. None lists the proposed LAN IP; private keys were not exported |
| API development listener | 127.0.0.1:5275, PID 23172, fyp_Humrah, started 7 December 2026 15:41:50 local |
| OSRM listener | 127.0.0.1:5000, PID 28308, com.docker.backend |
| Testing listener | No 5285 listener in this snapshot; Testing startup procedure remains untouched |
| Firewall profiles | Domain/Private/Public enabled; queried defaults NotConfigured (not proof of effective allow) |
| Existing IIS firewall rules | TCP80 and TCP443 inbound Allow, enabled, Profile Any, RemoteAddress Any |
| Exact-port allow rule for 8443 | Not found in the checked enabled inbound exact-port filters |
| Relevant program-specific allows | No enabled inbound allow program filter matching dotnet/fyp_Humrah/osrm/docker/sqlservr was returned. Port ranges/Any rules were not exhaustively audited |

The existing folder D:\HumRahPublished and existing SQL principal IIS APPPOOL\HumRahAPI indicate previous HumRah deployment preparation. They do NOT establish an actual website/pool mapping. HumRahAPI is the intended pool candidate pending administrator confirmation; do not invent or overwrite an existing site name.

## Exact manual administrator inspection

Open **Windows PowerShell as Administrator** on this laptop and execute the following read-only commands. They deliberately do not print pool passwords, web.config environment secrets or complete applicationHost.config.

~~~powershell
Import-Module WebAdministration
Get-Service W3SVC,WAS | Select-Object Name,Status,StartType
Get-Website | Select-Object Name,ID,State,PhysicalPath,ApplicationPool
Get-ChildItem IIS:\Sites | ForEach-Object {
    $site = $_
    Get-WebBinding -Name $site.Name | Select-Object @{n='Site';e={$site.Name}},protocol,bindingInformation,sslFlags,certificateStoreName,certificateHash
    Get-WebApplication -Site $site.Name | Select-Object @{n='Site';e={$site.Name}},Path,PhysicalPath,ApplicationPool
}
Get-ChildItem IIS:\AppPools | ForEach-Object {
    [pscustomobject]@{
        Name=$_.Name
        State=$_.State
        ManagedRuntimeVersion=$_.managedRuntimeVersion
        PipelineMode=$_.managedPipelineMode
        Enable32Bit=$_.enable32BitAppOnWin64
        IdentityType=$_.processModel.identityType
        IdentityUserName=$_.processModel.userName
        LoadUserProfile=$_.processModel.loadUserProfile
        IdleTimeout=$_.processModel.idleTimeout
        StartMode=$_.startMode
        RecycleInterval=$_.recycling.periodicRestart.time
        RecycleRequests=$_.recycling.periodicRestart.requests
        RecycleMemoryKB=$_.recycling.periodicRestart.memory
        RecyclePrivateMemoryKB=$_.recycling.periodicRestart.privateMemory
        RecycleSchedule=($_.recycling.periodicRestart.schedule.Collection | ForEach-Object {$_.value}) -join ','
        DisallowOverlappingRotation=$_.recycling.disallowOverlappingRotation
    }
} | Format-List
Get-WebGlobalModule | Where-Object Name -Match 'AspNetCore|WebSocket|ApplicationInitialization' | Select-Object Name,Image
'IIS-WebSockets','IIS-ApplicationInit' | ForEach-Object {
    Get-WindowsOptionalFeature -Online -FeatureName $_ | Select-Object FeatureName,State
}
Get-ChildItem Cert:\LocalMachine\My | Select-Object Subject,DnsNameList,NotAfter,HasPrivateKey
Get-NetTCPConnection -State Listen | Where-Object LocalPort -In 80,443,8443,5000,5275,5285 | Select-Object LocalAddress,LocalPort,OwningProcess
Get-NetFirewallRule -PolicyStore ActiveStore -Name 'IIS-WebServerRole-HTTP-In-TCP','IIS-WebServerRole-HTTPS-In-TCP' | ForEach-Object {
    $r=$_; $a=$r | Get-NetFirewallAddressFilter
    [pscustomobject]@{Name=$r.Name;Enabled=$r.Enabled;Profile=$r.Profile;Action=$r.Action;RemoteAddress=$a.RemoteAddress -join ','}
}
~~~

After the HumRah site name is known, inspect its preload and IIS authentication settings (replace the literal placeholder):

~~~powershell
$siteName = '<actual HumRah site name from output>'
Get-Item ('IIS:\Sites\'+$siteName) | Select-Object Name,ApplicationPool,PhysicalPath,applicationDefaults
Get-WebConfigurationProperty -PSPath ('IIS:\Sites\'+$siteName) -Filter 'system.webServer/security/authentication/anonymousAuthentication' -Name enabled
Get-WebConfigurationProperty -PSPath ('IIS:\Sites\'+$siteName) -Filter 'system.webServer/security/authentication/windowsAuthentication' -Name enabled
~~~

Do not use appcmd list apppool /text:* or dump IIS environmentVariables: those may expose credentials. IIS Anonymous Authentication is transport access; ASP.NET Core JWT authorization must remain active.

## Intended configuration after review

A dedicated root-level API site; proposed pool HumRahAPI only if the administrator output confirms it is appropriate. Proposed new physical directory D:\HumRahDeployments\releases\phase2-20261208, not the old publish folder. 64-bit in-process hosting, No Managed Code, Integrated pipeline, ApplicationPoolIdentity. Load User Profile must be reviewed for the selected database approach, not assumed to fix owner-specific LocalDB startup. Prefer one worker process (no web garden) for the existing in-memory SignalR/session resources. Enable WebSockets; consider Application Initialization/preload and AlwaysRunning with idle timeout 0 for the demo notification worker. Verify reconnect after intentional recycling; do not blindly disable all recycling.

The runtime environment/feature-gate decision in report 03 must be resolved before this pool starts the current application. No deployment readiness claim is made.

Reference: [Microsoft IIS hosting](https://learn.microsoft.com/en-us/aspnet/core/host-and-deploy/iis/?view=aspnetcore-10.0), [IIS advanced configuration](https://learn.microsoft.com/en-us/aspnet/core/host-and-deploy/iis/advanced?view=aspnetcore-11.0).
