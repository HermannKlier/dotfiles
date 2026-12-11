# Windows, Ubuntu WSL and macOS workflow

Status: Windows-WSL validated; macOS integration pending.

## Architecture

- Windows native CLI and Ubuntu Desktop coexist.
- Windows and Ubuntu use separate Engram databases.
- Local bidirectional memory synchronization is validated.
- macOS maintains its own independent environment.
- GitHub dotfiles contains configuration and recovery documentation.

## Source code

Use authorized Git repositories to transfer source code.

Before changing computers:

    git status --short --branch

Review pending changes and follow the authorized repository
commit and push workflow.

On the receiving computer:

    git fetch

Review branch status before merging or pulling changes.

## Engram memories

Windows-WSL synchronization uses local project-specific chunks.

Cross-device synchronization is not yet validated.

Before enabling it:

1. Confirm authorization and permitted storage locations.
2. Verify Engram versions and compatibility.
3. Create authorized backups.
4. Use an independent synthetic project.
5. Validate bidirectional memory transfer.
6. Verify that repeated synchronization creates no duplicates.

Do not publish memory chunks in the public dotfiles repository.

## Authentication

Authenticate independently on each computer.

Do not share auth.json, OAuth tokens, provider credentials,
session files or private environment variables.

## Remote Desktop connectivity

Remote Gentle Shell connectivity is a separate option.

Network access, authentication, encryption and corporate
authorization must be evaluated before enabling remote access.

No remote service exposure is configured by this repository.

## Recovery status

- Windows-WSL Desktop lifecycle: validated.
- Engram local synchronization: validated.
- Recovery installer Preview: validated.
- Recovery installer Apply: not tested.
- macOS cross-device integration: pending.
