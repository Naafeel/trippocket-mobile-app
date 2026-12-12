# TripPocket Release Notes — `v1.0.0+1`

## Release Details

- **Application Name:** TripPocket
- **Package / Application ID:** `com.naafeel.trippocket`
- **Version:** `1.0.0+1` (`versionName: 1.0.0`, `versionCode: 1`)
- **Target Platform:** Android (Universal Release APK)
- **APK Filename:** `TripPocket-v1.0.0-release.apk`
- **APK Size:** `54,748,881` bytes (`52.2 MB`)
- **SHA-256 Checksum:** `0AE2BCB6625D305EF1247B1CAA27426F2F0F4E375011371CA310AD528D8957DF`

## Release Configuration & Signing

- Explicit `android.permission.INTERNET` declared in `android/app/src/main/AndroidManifest.xml`.
- Signed with a dedicated RSA 2048-bit release keystore (`apksigner verify` passed using APK Signature Scheme v2).
- Signing credentials (`android/key.properties`, `*.jks`) and APK binaries are excluded from version control via `.gitignore`.

## Known Limitations

- Cloud Firestore uses server-side last-write-wins conflict resolution for concurrent offline edits.
- Pending deletions are tracked in memory via `pendingMutations` during the active session.
