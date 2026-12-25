# PowerShell configuration

A personal PowerShell 7 profile and supporting modules, scripts, and configuration for Windows.

## Features

- A startup profile that reports module and prompt initialization time.
- Directory statistics through `Get-DirStat`, including recursive file counts and human-readable sizes.
- Command retry support through `Repeat-Execute-Command`.
- Shortcuts for launching the MSYS2 UCRT64 environment and configuring the Tsinghua University mirror for `uv`.
- An `ll` alias for `ls`.
- Automatic activation of a project-local `.venv` when entering a directory that contains one.
- Integration with [DirColors](https://github.com/DHowett/DirColors), [cd-extras](https://github.com/nickcox/cd-extras), and [Starship](https://starship.rs/).

## Repository layout

| Path                               | Purpose                                                                      |
| ---------------------------------- | ---------------------------------------------------------------------------- |
| `Microsoft.PowerShell_profile.ps1` | PowerShell 7 profile.                                                        |
| `profile.ps1`                      | Windows PowerShell profile and legacy Python virtual-environment PATH setup. |
| `Modules/`                         | Locally stored PowerShell modules.                                           |
| `Scripts/`                         | Locally stored PowerShell scripts and script metadata.                       |

## Installation

PowerShell loads profiles from locations stored in `$PROFILE` (PowerShell 7) and `$PROFILE.CurrentUserAllHosts`/related variables.

For a PowerShell 7 setup, clone the repository into the default configuration directory (if that directory does not already exist):

```powershell
Set-Location (Join-Path $HOME 'Documents')
git clone https://github.com/listenzcc/PowerShell.git
Set-Location .\PowerShell
```

To use this repository without replacing an existing configuration directory, create a link to the profile file instead:

```powershell
New-Item -ItemType SymbolicLink -Path $PROFILE -Target (Join-Path $PWD 'Microsoft.PowerShell_profile.ps1') -Force
```

Run PowerShell with the same account and adjust the target if `$PROFILE` points somewhere other than `C:\Users\<name>\Documents\PowerShell\Microsoft.PowerShell_profile.ps1`.

## Requirements

- Windows
- PowerShell 7 (for `Microsoft.PowerShell_profile.ps1`)
- Git, if cloning the repository

The profile imports these modules and initializes Starship:

- `DirColors`
- `cd-extras`
- `starship`

Install or make them available according to their respective projects. The modules under this repository's `Modules/` directory may be available automatically when the repository is in PowerShell's module search path.

Optional integrations assume the following tools or paths:

- MSYS2 UCRT64 at `C:\msys64`
- `uv`
- A project-local `.venv`

To check which profile your shell uses, run:

```powershell
$PROFILE
Test-Path $PROFILE
```

## Included functions

### `Get-DirStat`

Recursively counts files and calculates their combined size.

```powershell
Get-DirStat C:\projects
Get-DirStat C:\projects -NoRecurse -Filter *.log
```

### `Repeat-Execute-Command`

Repeats an expression until it succeeds or the specified count is reached.

```powershell
Repeat-Execute-Command -Command 'git status' -Count 3
```

### `Start-Compile`

Launches the MSYS2 UCRT64 shell through `C:\msys64\msys2_shell.cmd`.

### `UV-Use-Source`

Creates `$env:APPDATA\uv\uv.toml` configured to use the Tsinghua University PyPI mirror.

## Python virtual environments

When the current directory contains `.venv\Scripts\Activate.ps1`, the profile attempts to activate it; the Unix-style `.venv/bin/Activate.ps1` path is also checked. Leaving the virtual-environment directory causes `deactivate` to run if an environment is active.

The repository's `profile.ps1` also prepends `.\.venv\Scripts` to `PATH`, relative to the current working directory.

## Customization

Edit `Microsoft.PowerShell_profile.ps1` to change startup behavior, aliases, functions, or integrations. Keep optional tools guarded or installed locally if a machine should remain usable without those dependencies.

## License

No license file is currently included. All rights are reserved unless a license is added.
