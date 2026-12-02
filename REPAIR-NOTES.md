AWI full repository replacement v6

Based on the previously supplied AWI source and GitHub Actions logs dated 2026-12-01.
Changes:
- cases_screen.dart: explicitly converts the checked nullable case lookup into a non-null WorkCase before building UI and approval callbacks.
- build.yml: keeps Android, Linux, Windows, and macOS jobs; macOS package path uses awi.app.
- The duplicate dart.yml workflow is not included; only the main build.yml workflow remains.

Apply by overlaying this complete folder onto the existing repository, preserving .git.
