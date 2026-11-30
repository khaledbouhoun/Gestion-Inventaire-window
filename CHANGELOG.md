# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project aims
to follow [Semantic Versioning](https://semver.org/).

No release has been tagged yet; `pubspec.yaml` and the installer both declare
version `1.0.0`. Entries below are reconstructed from the Git history.

## [Unreleased]

### Added
- Project documentation: README, ARCHITECTURE, CONTRIBUTING, SECURITY and this changelog.
- GitHub Actions CI (analyze, unit tests, Windows release compile) and issue / PR templates.
- Unit tests for models (quantity parsing, JSON mapping, expression evaluation, pass reconciliation).
- Inno Setup script (`installer/installer.iss`) for building the Windows installer.
- `.editorconfig`.

### Changed
- Removed unused dependencies: `crypto`, `mobile_scanner`, `animated_custom_dropdown`, `dotted_border`, `cupertino_icons`.
- Moved module implementation notes to `docs/dev-notes/`.

### Removed
- Default Flutter counter test, which did not match this app and always failed.
- Empty `PERFORMANCE_OPTIMIZATION.md`.

### Security
- User passwords are no longer printed to the console when a user is updated.

## 2026-11-29

### Added
- Settings page (`SettingsController`, `SettingsPage`) for per-table Excel export options and default import columns.
- Centralised Excel export with row selection and a floating export action on every table.
- CSV import: header preview and column mapping (code, designation, quantity).

### Changed
- Identical concurrent GET requests now share one network call.
- Refined colour palette, typography and component styling.

## 2026-11-28

### Changed
- Redesigned the Windows desktop UI (sidebar navigation, page headers, data tables, KPI cards).
- Product quantity (`prd_qte`) displayed separately from counted quantities.
- Simplified `AppColumn` constructors.

## 2026-11-26

### Added
- Product quantity field (`prd_qte`).

### Changed
- Reworked the Inventaire and État Inventaire pages for structure and performance.

### Fixed
- API key is now sent on every HTTP method (`X-API-KEY`) and is injected at build time from `config/env.json` instead of source code.
- Removed dead endpoints; fixed user deletion handling; cleaned the `User` model.
- File-name extraction for uploads on Windows paths.

## 2025-12-11

### Added
- Initial version: inventory, inventory status (pass comparison), products and import, QR labels, locations, counting passes and users.
