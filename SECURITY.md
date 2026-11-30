# Security Policy

## Supported versions

Only the latest code on `main` and the most recent installer receive security fixes.

## Reporting a vulnerability

Please **do not** open a public GitHub issue for security problems.

Report privately through
[GitHub Security Advisories](https://github.com/khaledbouhoun/Gestion-Inventaire-window/security/advisories/new)
for this repository. Include:

- a description of the issue and its impact;
- steps to reproduce or a proof of concept;
- the affected version or commit.

You should receive an acknowledgement within a few working days. Please allow
time for a fix to be released before any public disclosure.

## Security model and practices

| Topic | Practice |
| --- | --- |
| **API key** | Injected at build time from `config/env.json` (git-ignored) via `--dart-define-from-file`. Never commit it; `config/env.example.json` contains only a placeholder. |
| **Key in binaries** | The key is compiled into `invontaire_win.exe`, so anyone with the installer can extract it. Distribute installers only to trusted machines and rotate the key on the server if one leaks. |
| **Transport** | The production base URL uses HTTPS. Do not ship builds that point to plain `http://` servers. |
| **Access control** | The desktop app has no per-user login; access to the PC equals administrator access. Protect the workstations accordingly. Authorization must be enforced by the API. |
| **Logging** | Do not print passwords, API keys or full response bodies. Remaining diagnostic `print` calls should be removed or guarded with `kDebugMode`. |
| **Dependencies** | Keep packages updated (`flutter pub outdated`) and review changelogs before upgrading. |
