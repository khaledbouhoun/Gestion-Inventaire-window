# Release notes — Windows back-office (December 2026)

Branch `claude/zealous-mendel-y1wava`. Requires the backend from the same
branch. Full system notes: backend repository, `RELEASE_NOTES.md`.

## Changes

- Administrator sign-in with a personal token (role `admin` required on the
  server).
- Quantities that cannot be computed are shown as unknown, never as 0.
- When the server refuses to delete a product, emplacement or round that is
  still used (`409 in_use`), a French message explains why.
- API response bodies are no longer printed to the console; passwords are
  never logged.
- Deletions of inventory lines go through the API and become tombstones,
  so phones receive them (never delete lines directly in SQL).

## Verification (2026-12-07)

- `flutter analyze`: no errors or warnings (hints only).
- `flutter test`: 12 passed (Linux and the Windows PC).
- `flutter build windows --release`: must be run on the Windows PC
  (`docs/LOCAL_BUILD_GUIDE.md`); not built in the Linux test environment.

## Note

`pubspec.yaml` and `installer/installer.iss` still say version `1.0.0`.
Consider raising both (e.g. `1.1.0+2` / `1.1.0`) before building the
installer so the new build can be told apart from the old one.
