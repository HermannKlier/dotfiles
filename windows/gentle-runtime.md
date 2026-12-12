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
| Gentle Shell | 5.2.1 | 5.3.0 |
| Pi | 1.8.0 | 1.9.1 |
| Engram | 3.6.0 | 3.7.2 |
| Node.js | 24.23.0 | 24.23.0 |
| Gentle AI | Restricted | 5.3.0 |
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

## Controlled runtime upgrades

Maintenance commands:

- gentle-update: check available releases.
- gentle-upgrade: preview an upgrade.
- gentle-upgrade -Preview: validate upgrade prerequisites.
- gentle-upgrade -Apply -Version VERSION: install a candidate.
- gentle-upgrade -Activate -Version VERSION: activate a candidate.
- gentle-upgrade -Rollback: restore previous runtime paths.

Candidate installations are kept in separate versioned
directories. Existing installations are preserved.

Private agent configuration is archived before installation
with restricted permissions and SHA-256 verification.

The upgrade from 5.2.1 to 5.3.0 was successfully staged
and activated in Ubuntu.

Windows native remains unchanged.

Rollback restores runtime paths and versions only.
Full configuration recovery and rollback execution
have not yet been validated.

Engram, Desktop and Node.js are not upgraded by this helper.

## Desktop graphics and application testing

Use the default Wayland configuration for Gentle Desktop.

XWayland was tested successfully with the integrated browser,
but was reverted due to unacceptable desktop performance.

Application execution and visual testing can be performed
from Windows using its native browser.

Gentle Desktop remains the primary development environment.

Maintain independent Python virtual environments.
Avoid simultaneous application instances sharing mutable data.

Do not modify firewall rules or establish network tunnels
without organizational authorization.

## Project registration

Directories without a Git repository are skipped instead
of blocking Desktop startup.

The non-Git registration test passed.
Full Desktop startup from a non-Git directory still
requires interactive verification.

## Python development environments

Use independent virtual environments for Windows and WSL.

The uv user-level approach was validated with Python 3.12.3
in WSL, without elevated privileges.

Keep Linux virtual environments outside shared repositories.

Preserve platform-specific dependencies and validate
application compatibility before migration.

Avoid simultaneous application instances when they share
mutable databases.

Application-specific dependency pins and technical data
belong in their respective private repositories.
