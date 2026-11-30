# Før Google Play

Fjern oppdateringen inne i appen. Play tillater ikke at apper installerer seg selv:

- `REQUEST_INSTALL_PACKAGES` og `UpdateFileProvider` i `android/app/src/main/AndroidManifest.xml`
- kanalen `ball_brain/update` i `MainActivity.kt` og `res/xml/update_paths.xml`
- `UpdateGate`, «Se etter oppdatering» og `lib/services/apk_installer.dart`
