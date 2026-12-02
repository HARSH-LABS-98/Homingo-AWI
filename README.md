# AWI — Agentic Workforce Intelligence

A Flutter multiplatform operations-console foundation for automotive manufacturing and supplier operations.

## Current release scope

This repository is a clean frontend foundation. It includes an overview dashboard, operational cases, five AI employee role definitions, alerts, demo reports, and workspace settings. Case approval and resolution actions update local in-memory demo state. No backend, authentication, live monitoring, ERP integration, or real AI agents are connected yet. Demo data is labelled in the interface.

## Requirements

- Flutter stable (CI installs the current stable release)
- Dart SDK compatible with the Flutter stable release

## Run locally

```bash
flutter create --platforms=android,linux,windows,macos --project-name awi .
flutter pub get
flutter analyze
flutter test
flutter run
```

## CI builds

GitHub Actions creates each platform's Flutter runner files on its native hosted runner, then analyzes, tests and builds that target. Linux installs GTK 3 build dependencies before compilation. Android produces a release APK. Desktop artifacts are uploaded separately.

## API contract rule for backend phase

Before backend implementation, define and review the OpenAPI contract, request/response schemas, nullable fields, authentication and error formats. Generate or validate client models from that contract. Do not invent endpoint names independently in Flutter and FastAPI.
