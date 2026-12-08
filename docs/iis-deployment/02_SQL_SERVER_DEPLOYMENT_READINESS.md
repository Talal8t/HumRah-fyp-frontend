# HumRah IIS Phase 1 — SQL deployment readiness

Date: 8 December 2026, Asia/Karachi. SELECT-only SQL metadata inspection; no DDL, DML, migrations, transfers, detach/attach, restore, login changes or role changes were executed.

## Actual instance and databases

- LocalDB instance: MSSQLLocalDB, version 17.0.4025.3, Express Edition (64-bit).
- Owner: TALALS-LAPTOP\UC. State: Running. Shared alias: HumRahShared.
- SqlLocalDB reports last start 5 December 2026 16:17:20 local. The pipe includes a generated LOCALDB# instance segment and is not a stable deployment connection string.
- Source connection uses (localdb)\MSSQLLocalDB, database fyp_Humrah, Trusted_Connection=True.
- Existing published Production override uses (localdb)\.\HumRahShared, database fyp_Humrah, Trusted_Connection=True.
- SERVERPROPERTY('IsIntegratedSecurityOnly') returned 0. The inspected connections nevertheless use Windows authentication. Do not infer that a network SQL endpoint should be exposed from this property.
- No MSSQL*, SQLAgent* or SQLBrowser Windows service, and no service-instance SQL registry mapping, was returned by the checks. Installed SQL version directories do not prove a service-based Express instance exists. No service-based instance was identified.

| Database | State | Owner | Data / log files |
|---|---|---|---|
| fyp_Humrah | ONLINE, MULTI_USER | TALALS-LAPTOP\UC | C:\Users\UC\fyp_Humrah.mdf / C:\Users\UC\fyp_Humrah_log.ldf |
| fyp_Humrah_Test | ONLINE, MULTI_USER | TALALS-LAPTOP\UC | C:\Users\UC\fyp_Humrah_Test.mdf / C:\Users\UC\fyp_Humrah_Test_log.ldf |

Other catalog names observed: CampusConnect_ManualTesting, fyp_Humrah_BookingIntegration, HumRah, HumRah_MainUpgrade_Rehearsal_20261128, IdentityPracticeDb, master, model, msdb, tempdb. These were catalog metadata only; unrelated database contents were not inspected.

## Existing IIS access preparation

Confirmed server principal IIS APPPOOL\HumRahAPI is an enabled WINDOWS_LOGIN. In fyp_Humrah it maps to a WINDOWS_USER with CONNECT plus db_datareader and db_datawriter membership. No explicit server role membership was returned for this login. No new privileges are required merely because these queries were performed.

The shared alias accepted SELECT DB_NAME(), ORIGINAL_LOGIN() under TALALS-LAPTOP\UC and returned fyp_Humrah. This proves alias connectivity for the inspection account only. It does not prove connectivity from the actual IIS worker identity, whose pool configuration is currently blocked from inspection. Database role membership also does not prove LocalDB pipe access, identity mapping, or startup after reboot.

The existing humrah_test_user SQL login was observed, but its credentials were not read or printed. Keep it restricted to the isolated Testing procedure; do not reuse it for the IIS main application.

## Options and recommendation

| Option | Immediate work | Reliability / limitations | Assessment |
|---|---|---|---|
| Retain shared LocalDB | Confirm actual HumRah pool identity; preserve shared alias; verify existing mappings and SELECT access from that identity | Owner-specific process/startup, profile and named-pipe access; shared instance can only be started/stopped by its owner. Cold reboot/owner logoff remain unverified | Lowest-change FYP demonstration option; reasonable only after identity and startup tests pass |
| SQL Server Express Windows service | Install/configure a service instance, plan protected backup/transfer and rollback separately, map a least-privilege application identity | Predictable service startup independent of interactive UC session | Recommended if the goal is reliable daily/reboot operation; larger initial step requiring separate approval and a database-transfer plan |

For this local FYP, first verify the already-prepared shared LocalDB route; do not migrate automatically. If it requires broad privileges, running the pool as an administrator, or a fragile interactive startup workaround, choose the service-based Express plan instead. Do not grant SQL sysadmin, run IIS as UC, or grant the pool direct MDF/LDF permissions as a shortcut. SQL Server, not the application pool, manages these files.

## Exact read-only verification commands

Run as the current owner for metadata, not as evidence of IIS identity access:

~~~powershell
SqlLocalDB info
SqlLocalDB info MSSQLLocalDB
sqlcmd -S '(localdb)\.\HumRahShared' -E -d fyp_Humrah -l 10 -t 15 -Q "SET NOCOUNT ON; SELECT DB_NAME() AS DatabaseName, ORIGINAL_LOGIN() AS LoginName;"
Get-Service | Where-Object Name -Match '^(MSSQL|SQLAgent|SQLBrowser)' | Select-Object Name,Status,StartType
~~~

~~~sql
SELECT name, state_desc, SUSER_SNAME(owner_sid) AS OwnerName
FROM sys.databases;
SELECT DB_NAME(database_id) AS DatabaseName, name, type_desc, physical_name
FROM sys.master_files
WHERE DB_NAME(database_id) IN ('fyp_Humrah','fyp_Humrah_Test');
SELECT memberp.name AS MemberName, rolep.name AS RoleName
FROM sys.database_role_members m
JOIN sys.database_principals rolep ON rolep.principal_id=m.role_principal_id
JOIN sys.database_principals memberp ON memberp.principal_id=m.member_principal_id
WHERE memberp.name = N'IIS APPPOOL\HumRahAPI';
~~~

A successful SELECT under the running pool identity is still NOT TESTED. It must be performed through an approved administrator diagnostic process, without adding a public SQL-debug endpoint, modifying records, impersonating a broader identity, or loosening database permissions. Application login/write flows must subsequently use isolated data in an explicitly approved verification phase.

Reference: [LocalDB sharing and owner control](https://learn.microsoft.com/en-us/sql/tools/sqllocaldb-utility?view=sql-server-ver16).
