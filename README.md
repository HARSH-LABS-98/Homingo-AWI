# AWI — Agentic Workforce Intelligence

A cloud-based AI workforce for business operations. First industry: automotive manufacturing & suppliers.

Five AI employees run proactive monitoring, investigations, case coordination, approvals and operational reporting.
Native Flutter apps (Android phone, tablet, desktop) stay in sync with the cloud; employees keep working when apps are closed.

## Status

Frontend implementation phase. All screens run on clearly labelled sample data behind a clean repository interface
(`lib/data/awi_repository.dart`). No mock data pretends to be live; backend contracts land in phase 2.

## Run

```bash
flutter pub get
flutter run -d <device>   # Android phone, tablet or desktop
flutter analyze
flutter test
```

## Architecture

- `lib/core` — theme tokens, motion system, routing, responsive shell
- `lib/data` — models, repository interface + sample implementation, Riverpod providers
- `lib/widgets` — shared glass surfaces, chips, tiles, skeletons
- `lib/features` — dashboard, employees, cases, alerts, reports, settings

## Rules honoured from the product handoff

- Every visible control performs a real action with loading/success/error feedback and persisted (in-phase) state.
- Consequential actions require approval by default.
- No financial transactions, no ERP replacement in MVP.
