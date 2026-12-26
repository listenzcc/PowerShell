# File: Microsoft.PowerShell_profile.ps1
# Author: Chuncheng Zhang
# Date: 2025-09-28
# Description: Powershell profile.

Write-Host "Loading Powershell profile... (Microsoft.PowerShell_profile.ps1)" -ForegroundColor cyan

# ----------------------------------------
# ---- Defines ----
function Measure-CodeExecution {
    param(
        [scriptblock]$CodeBlock
    )
    
    $result = Measure-Command -Expression $CodeBlock
    $cost = [int]$result.TotalMilliseconds
    $end = " | "

    if ($cost -lt 100) {
        Write-Host -ForegroundColor green $cost -NoNewLine
    }
    elseif ($cost -lt 500) {
        Write-Host -ForegroundColor yellow $cost -NoNewLine
    }
    else {
        Write-Host -ForegroundColor red $cost -NoNewLine
    }
    Write-Host $end -NoNewline
}

# Format byte size into human readable string
function Format-Size {
    param([long]$Bytes)

    if ($Bytes -ge 1GB) { return "{0:N2} GB" -f ($Bytes / 1GB) }
    if ($Bytes -ge 1MB) { return "{0:N2} MB" -f ($Bytes / 1MB) }
    if ($Bytes -ge 1KB) { return "{0:N2} KB" -f ($Bytes / 1KB) }
    return "{0} B" -f $Bytes
}

# Quickly get the stat for the dir
function Get-DirStat {
    <#
    .SYNOPSIS
        统计目录内文件数量和大小。

    .DESCRIPTION
        默认递归统计指定目录下的文件数量和总大小。

    .PARAMETER Path
        要统计的目录路径。

    .PARAMETER NoRecurse
        只统计当前层，不递归子目录。

    .PARAMETER Filter
        只统计匹配的文件，默认 '*'。

    .EXAMPLE
        Get-DirStat C:\projects

    .EXAMPLE
        Get-DirStat C:\projects -NoRecurse -Filter *.log
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Path,

        # 默认递归；加 -NoRecurse 只统计当前层
        [switch]$NoRecurse,

        # 只统计匹配的文件（可选）
        [string]$Filter = '*'
    )

    $doRecurse = -not $NoRecurse

    $items = Get-ChildItem -Path $Path -File -Filter $Filter -Recurse:$doRecurse -ErrorAction SilentlyContinue

    $count = ($items | Measure-Object).Count
    $bytes = ($items | Measure-Object -Property Length -Sum).Sum
    if ($null -eq $bytes) { $bytes = 0 }

    [PSCustomObject]@{
        Path      = (Resolve-Path $Path).Path
        Recurse   = $doRecurse
        FileCount = $count
        Bytes     = $bytes
        # SizeKB    = [math]::Round($bytes / 1KB, 2)
        # SizeMB    = [math]::Round($bytes / 1MB, 2)
        # SizeGB    = [math]::Round($bytes / 1GB, 2)
        Size      = Format-Size $bytes
    }
}

# Repeat execute command for $Count times.
# It will stop when succeeds.
function Repeat-Execute-Command {
    param(
        [string]$Command,
        [int]$Count
    )

    for ($i = 0; $i -lt $Count; $i++) {
        $a = Invoke-Expression $Command

        if ($LASTEXITCODE -eq 0) {
            Write-Host $Command" succeeds."
            # Return if the command succeeds, exit the loop
            return
        } else {
            Write-Host $Command" fails, lastexitcode: "$LASTEXITCODE
        }
        # Sleep 1.0 seconds
        Start-Sleep -Seconds 1.0
        Write-Host "Executed $($i + 1) times." -ForegroundColor cyan
    }
}

# Start compile shell using msys64 / crt64
function Start-Compile {
 & "C:\msys64\msys2_shell.cmd" -defterm -here -no-start -ucrt64 -shell zsh   
}

# Make UV using tuna source
function UV-Use-Source {

    $uvConfigDir = "$env:APPDATA\uv"

    New-Item -ItemType Directory -Force -Path $uvConfigDir

    $configContent = @"
[[index]]
url = "https://pypi.tuna.tsinghua.edu.cn/simple"
default = true
"@

    Set-Content -Path "$uvConfigDir\uv.toml" -Value $configContent

    Write-Host $configContent

}


# ----------------------------------------
# ---- Startups ----

Measure-CodeExecution { Import-Module DirColors }
Measure-CodeExecution { Import-Module cd-extras }
Measure-CodeExecution { Invoke-Expression (&starship init powershell) }


# ----------------------------------------
# ---- Python usage ----

# 保存原 prompt
$global:__originalPrompt = $function:prompt

function global:prompt {
    $venvActivate = Join-Path $PWD '.venv\Scripts\Activate.ps1'
    if (-not (Test-Path $venvActivate)) {
        $venvActivate = Join-Path $PWD '.venv/bin/Activate.ps1'
    }

    if (Test-Path $venvActivate) {
        # 只有当前没激活或激活的不是这个 venv 时才激活
        $expected = (Resolve-Path (Join-Path $PWD '.venv')).Path
        if ($env:VIRTUAL_ENV -ne $expected) {
            & $venvActivate
        }
    }
    elseif ($env:VIRTUAL_ENV) {
        # 离开 venv 目录时自动退出
        deactivate 2>$null
    }

    # 调用原 prompt
    & $global:__originalPrompt
}


# ----------------------------------------
# ---- Customize Setup ----

Set-Alias ll ls

# Light readline option
Set-PSReadLineOption -Colors @{ InlinePrediction = "#ff594e" }

# Tab in menu, like linux
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete

# Finish.