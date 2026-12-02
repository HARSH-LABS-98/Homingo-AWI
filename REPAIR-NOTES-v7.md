# AWI Build Repair v7

Changes based on GitHub Actions logs from 2026-12-02:
- Android: Flutter's `flutter create` generated `test/widget_test.dart`, which imported a nonexistent `material_ui` package and referenced `MyApp`/`Icons`. The workflow now removes that generated starter test and analyzes/runs only the maintained app smoke test.
- Linux: installs GTK 3 and standard Flutter Linux build dependencies before compiling.
- Windows and macOS workflow jobs are retained unchanged from v6.

This repairs the two exact failures in the supplied logs. GitHub Actions must run to verify the complete builds.
