# Gentle Shell on macOS

Status: pending cross-platform validation.

## Objectives

- Maintain compatible Gentle Shell environments.
- Preserve existing macOS dotfiles.
- Use authorized Git repositories for source code.
- Keep authentication independent on each computer.
- Evaluate Engram synchronization with synthetic data first.

## Initial verification

Run from the macOS terminal:

    sw_vers
    uname -m
    git --version
    node --version
    npm --version
    gentle-shell --version
    engram --version
    engram ps

Do not upgrade or replace existing installations before reviewing
the installed versions and compatibility.

## Security

Never transfer corporate memories, credentials or project data
without explicit authorization.

Do not copy active SQLite databases between computers.

See ../docs/cross-platform-workflow.md for the proposed workflow.
