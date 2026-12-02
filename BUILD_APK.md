# Building the AWI APK

The repo contains the Flutter Dart code only. The native platform folders (android/, etc.)
are machine-generated and must be created once on your machine:

```bash
# 1. inside the Homingo-AWI folder
flutter create . --platforms=android --org in.homingo --project-name awi

# 2. dependencies
flutter pub get

# 3. static analysis (must be clean before building)
flutter analyze

# 4. release APK
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

If `flutter analyze` reports an error, fix it before building. Do not commit the
generated build/ or android/ folders' build artifacts.
