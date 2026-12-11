# Gentle Shell Desktop - Windows WSL

Validated on 2026-12-11.

## Reference environment

| Component | Version |
|---|---|
| Windows | Windows 11 Enterprise x64 |
| WSL | 3.0.5 |
| Ubuntu | 24.04 LTS |
| Gentle Shell | 5.2.1 |
| Pi Linux | 1.9.1 |
| Gentle Shell Desktop Linux | 0.1.36 |
| Gentle AI Linux | 5.2.0 |
| Node.js | 24.23.0 |
| npm | 11.21.3 |
| Engram Windows | 3.6.0 |
| Engram Linux | 3.7.2 |

## Architecture

- Windows native CLI remains independent.
- Desktop runs through authorized Ubuntu WSL and WSLg.
- Windows and Linux maintain separate Engram databases.
- Memory synchronization uses local project-specific chunks.
- No cloud memory synchronization is configured.
- Authentication remains independent on each platform.

## Security

Use only software and environments authorized by IT.

Do not disable Defender, ASR, firewall or corporate policies.

WSL authorization does not automatically authorize transferring
corporate information to another physical computer.

Never publish credentials, authentication files, memory databases,
memory chunks, local configuration, logs or corporate projects.

## Recovery installer

Prerequisites must already be installed and authorized.

From the repository root:

    powershell.exe -NoProfile -File windows/setup-gentle-shell-wsl.ps1

Preview checks prerequisites and syntax without installing files.
It may start the WSL distribution.

The Apply option installs recovery launchers and backs up existing
launchers before replacement.

    powershell.exe -NoProfile -File windows/setup-gentle-shell-wsl.ps1 -Apply

Apply has not been tested on a clean computer.

The installer does not download or upgrade dependencies.

## Installation destinations

Windows:

    %USERPROFILE%\apps\gentle-shell-wsl

Ubuntu:

    ~/.local/bin

Required Linux layout:

    ~/apps/gentle-shell-5.2.1
    ~/apps/node/node-v24.23.0-linux-x64
    ~/apps/gentle-shell-gpui/gentle-shell-gpui-0.1.36
    ~/.local/bin/engram

Required Windows Engram:

    %USERPROFILE%\apps\engram\engram.exe

## Private configuration

Copy engram-sync.example.json to engram-sync.local.json
beside engram-sync.ps1 and configure authorized local projects.

Each configured project must have its own synchronization directory
and matching .engram/config.json project identifier.

Keep synchronization directories outside public repositories.

The Desktop launcher uses Ubuntu-24.04.
The synchronization configuration must use the same distribution.

Initial support is limited to simple project names and Linux paths
without spaces.

## Synchronization modes

- Fast: bidirectional synchronization and pending import checks.
- Sync: synchronization plus stats and doctor diagnostics.
- Check: status, stats and doctor without explicit transfers.

Example:

    powershell.exe -NoProfile -File engram-sync.ps1 -Mode Check -Project All

## Desktop lifecycle

The Windows launcher performs:

1. Initial Fast synchronization.
2. Start Engram if required.
3. Start Gentle Shell Desktop.
4. Wait for the graphical interface to close.
5. Verify that server sessions are idle.
6. Request normal server shutdown.
7. Check for remaining processes.
8. Execute final Fast synchronization.

If shutdown cannot be verified, final synchronization is cancelled.

The shutdown script allows up to 30 additional seconds for process
verification after the native stop command.

No forced process termination is performed.

Avoid concurrent Desktop launches or simultaneous memory operations.

## Validation results

Tested on the reference computer:

- Desktop startup and shutdown.
- Startup after Windows reboot.
- Bidirectional transfer between Engram 3.6.0 and 3.7.2.
- Synthetic memory transfer in both directions.
- Repeated synchronization without duplicate observations.
- Four synthetic observations present in both databases.
- Zero pending imports.
- Doctor 10/10 on both platforms.
- Portable launcher complete lifecycle with exit code 0.
- Recovery installer Preview completed successfully.

Fast synchronization of two configured projects without new
memories required approximately 6-8 seconds per operation.

## Known limitations

- Clean computer installation has not been tested.
- Installer Apply remains unvalidated.
- Shutdown timeout recovery logic was added after an observed
  timeout, but the timeout branch has not been reproduced.
- Concurrent execution protection requires additional testing.
- The installer checks executable presence, not every binary version.
- Cross-device macOS memory synchronization is not validated.
- Local synchronization is not a disaster recovery backup.
- Prompts are excluded from normal synchronization.
- Existing historical chunks may still contain sensitive content.
- Fixed version paths must be reviewed before future upgrades.

## Recovery after a shutdown timeout

Check the server and remaining processes before synchronizing.
Never assume that closing the GUI stops every agent session.

If tasks remain active, preserve them and investigate.

Do not force shutdown or modify security controls.

Keep authorized backups outside the public dotfiles repository.
