# AWI — Agentic Workforce Intelligence

A cloud-based AI workforce for business operations. First industry: automotive manufacturing and suppliers.

## Current phase: frontend verification

The Flutter screens currently use clearly labelled sample data through `lib/data/awi_repository.dart`. This is a frontend prototype, not a connected AI workforce. Backend services, persistent storage, authentication, live monitoring and real employee execution are not implemented yet.

## Local development

Install Flutter stable, then run:

```bash
flutter create --platforms=android,windows,linux,macos --org com.homingo.awi .
flutter pub get
flutter analyze
flutter test
flutter run
```

The platform-generation command creates native host projects that are not included in this source archive. It preserves the existing Dart application source.

## GitHub Actions builds

The workflow in `.github/workflows/build.yml` generates the required platform host project on the matching GitHub runner, validates the app, and builds Android release APK, Linux x64, Windows x64 and macOS packages.

Download packages from the **Artifacts** section of a successful GitHub Actions run. CI artifacts expire after 14 days. Signing, notarisation and permanent GitHub Releases are later packaging tasks.

## Source layout

- `lib/core` — theme, motion, routing and app shell
- `lib/data` — domain models, repository and sample data
- `lib/widgets` — shared UI components
- `lib/features` — dashboard, employees, cases, alerts, reports and settings

## Important boundary

The app does not currently connect to a backend. Sample actions and sample records must not be treated as real business operations. Consequential execution will require server-side authorization, human approval and audit records when the backend is implemented.
