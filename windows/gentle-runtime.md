# Gentle Shell - WSL Primary Architecture

## Architecture

Ubuntu WSL is the primary development environment.
Native Windows is retained as a fallback.

Ubuntu CLI and Desktop share the same Engram database.
Windows maintains a separate local database synchronized
through project-scoped local chunks.

## Validated baseline - 2026-12-11

| Component | Windows | Ubuntu |
|---|---|---|
| Gentle Shell | 5.2.1 | 5.2.1 |
| Pi | 1.8.0 | 1.9.1 |
| Engram | 3.6.0 | 3.7.2 |
| Node.js | 24.23.0 | 24.23.0 |
| Gentle AI | Restricted | 5.2.0 |
| Desktop | Restricted | 0.1.36 |

## Commands

- gentle-shell: primary Ubuntu CLI.
- gentle-desktop: Ubuntu Desktop.
- gentle-shell-win: native Windows fallback.
- gentle-status: runtime inventory and Desktop status.
- gentle-stop: controlled shutdown and full synchronization.
- gentle-update: read-only release checks.

## Configuration

Copy the example configurations to private local files:

- gentle-runtime.example.json -> gentle-runtime.local.json
- engram-sync.example.json -> engram-sync.local.json

Review executable paths and authorized projects before use.

Private configuration must not be committed.

The Linux runtime helper reads the runtime JSON location from
~/.config/gentle-runtime/config-path.

This private pointer must contain the absolute WSL path
to the runtime JSON.

## Synchronization

Synchronization is local to the authorized workstation.
Prompts are excluded from synchronization exports.

CLI synchronizes the current registered project.
Desktop synchronizes all registered projects.

Normal startup and shutdown synchronization were validated
in both directions using synthetic test observations.

New Git projects require explicit registration approval.

## Update policy

Ubuntu is maintained as the primary environment.

Windows is retained at a known working baseline, subject
to mandatory security updates and organizational policies.

Update checks do not install software.

Validate compatibility and preserve a rollback path before
changing any component.

## Recovery

Run setup-gentle-runtime.ps1 for dependency and syntax checks.

This script is PREVIEW ONLY. It does not install or restore
launchers and does not create the private runtime pointer.

The previous setup-gentle-shell-wsl.ps1 belongs to the
earlier architecture. Do not apply it over this configuration.

A local SHA-256 backup was verified for 17 runtime files.
Full restoration has not yet been tested.

## Known limitations

- Use one managed CLI or Desktop session at a time.
- Project identity is not fully protected against name collisions.
- Automatic registration currently requires a supported Git root.
- Desktop projects selected after startup are not auto-registered.
- Abrupt termination may require manual synchronization.
- Commands with arguments bypass automatic CLI synchronization.
- Portable Desktop launcher has passed syntax checks only.
- Portable recovery installation is not implemented.
- Some runtime settings are not yet enforced by every launcher.
- Native Windows security restrictions remain unchanged.
- Cross-machine memory transfer requires separate authorization.
- macOS integration remains pending.

## Privacy

Never publish credentials, authentication files, databases,
memory chunks, private configurations or corporate data.

GitHub stores generic scripts and documentation only.

Do not use this configuration to circumvent organizational
security policies.
