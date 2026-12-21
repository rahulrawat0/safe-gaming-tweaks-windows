<#
.SYNOPSIS
    Safe, reversible Windows gaming tweaks. No registry "magic", no debloat,
    no service killing. Har change backup hota hai, ek command se wapas.

.DESCRIPTION
    Sirf ye well-known, documented Windows settings change hoti hain:
      1. Game Mode ON            (Settings > Gaming > Game Mode)
      2. Background recording OFF (Game Bar capture - FPS khata hai)
      3. Power plan: High Performance (purana plan backup mein save)
      4. Optional (-IncludeMouseFix): mouse acceleration OFF (aim ke liye)

    Admin rights nahi chahiye. Koi file delete nahi hoti, koi service
    disable nahi hoti. Apply se pehle purani values
    safe-gaming-tweaks-backup.json mein save hoti hain.

.EXAMPLE
    .\Invoke-SafeGamingTweaks.ps1 -DryRun
    Sirf dikhata hai kya hoga, kuch change nahi karta. Pehle ye chalao.

.EXAMPLE
    .\Invoke-SafeGamingTweaks.ps1 -Apply
    Tweaks lagata hai (backup ke saath).

.EXAMPLE
    .\Invoke-SafeGamingTweaks.ps1 -Apply -IncludeMouseFix
    Mouse acceleration bhi band karta hai.

.EXAMPLE
    .\Invoke-SafeGamingTweaks.ps1 -Restore
    Backup se sab purani settings wapas.

.EXAMPLE
    .\Invoke-SafeGamingTweaks.ps1 -Status
    Abhi ki settings dikhata hai.
#>
[CmdletBinding()]
param(
    [switch]$Apply,
    [switch]$Restore,
    [switch]$Status,
    [switch]$DryRun,
    [switch]$IncludeMouseFix
)

$ErrorActionPreference = 'Stop'
$BackupPath = Join-Path $PSScriptRoot 'safe-gaming-tweaks-backup.json'
$HighPerfGuid = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'  # Windows ka built-in High Performance plan

# Registry tweaks: Path, Name, Value, Type, Description
$Tweaks = @(
    @{ Path = 'HKCU:\Software\Microsoft\GameBar'; Name = 'AutoGameModeEnabled'; Value = 1; Type = 'DWord'; Desc = 'Game Mode ON' },
    @{ Path = 'HKCU:\Software\Microsoft\GameBar'; Name = 'AllowAutoGameMode';   Value = 1; Type = 'DWord'; Desc = 'Game Mode allow' },
    @{ Path = 'HKCU:\System\GameConfigStore';     Name = 'GameDVR_Enabled';     Value = 0; Type = 'DWord'; Desc = 'Background recording OFF (GameDVR)' },
    @{ Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name = 'AppCaptureEnabled'; Value = 0; Type = 'DWord'; Desc = 'Background capture OFF' }
)
if ($IncludeMouseFix) {
    $Tweaks += @(
        @{ Path = 'HKCU:\Control Panel\Mouse'; Name = 'MouseSpeed';      Value = '0'; Type = 'String'; Desc = 'Mouse acceleration OFF (MouseSpeed)' },
        @{ Path = 'HKCU:\Control Panel\Mouse'; Name = 'MouseThreshold1'; Value = '0'; Type = 'String'; Desc = 'Mouse acceleration OFF (Threshold1)' },
        @{ Path = 'HKCU:\Control Panel\Mouse'; Name = 'MouseThreshold2'; Value = '0'; Type = 'String'; Desc = 'Mouse acceleration OFF (Threshold2)' }
    )
}

function Test-OnWindows {
    # Windows PowerShell 5.1 mein $IsWindows nahi hota, lekin PSEdition 'Desktop' hota hai.
    return ($PSVersionTable.PSEdition -eq 'Desktop') -or ($IsWindows -eq $true)
}

function Get-RegValue($Path, $Name) {
    if (-not (Test-Path $Path)) { return $null }
    $item = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
    if ($null -eq $item) { return $null }
    return $item.$Name
}

function Get-ActivePowerPlanGuid {
    $output = & powercfg /getactivescheme
    if ($output -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})') {
        return $Matches[1].ToLower()
    }
    return $null
}

function Show-Plan {
    Write-Host 'Ye changes honge (sab reversible hain):' -ForegroundColor Cyan
    foreach ($t in $Tweaks) {
        Write-Host ("  - {0}: {1}\{2} = {3}" -f $t.Desc, $t.Path, $t.Name, $t.Value)
    }
    Write-Host '  - Power plan: High Performance (purana plan backup mein save hoga)'
    Write-Host ''
    Write-Host 'Kuch delete nahi hoga. Koi service band nahi hogi. Admin nahi chahiye.'
}

if ($DryRun) {
    Show-Plan
    Write-Host ''
    Write-Host 'DryRun: kuch change NAHI kiya gaya. Lagane ke liye -Apply chalao.' -ForegroundColor Yellow
    exit 0
}

if (-not ($Apply -or $Restore -or $Status)) {
    Show-Plan
    Write-Host ''
    Write-Host 'Pehle -DryRun se dekho, phir -Apply lagao, -Restore se wapas karo.' -ForegroundColor Yellow
    exit 0
}

if (-not (Test-OnWindows)) {
    Write-Host 'Error: Ye script sirf Windows 10/11 ke liye hai. Is system par kuch change nahi kiya gaya.' -ForegroundColor Red
    exit 1
}

if ($Status) {
    Write-Host 'Abhi ki settings:' -ForegroundColor Cyan
    foreach ($t in $Tweaks) {
        $current = Get-RegValue $t.Path $t.Name
        if ($null -eq $current) { $current = '(set nahi hai / Windows default)' }
        Write-Host ("  {0}: {1} (target: {2})" -f $t.Desc, $current, $t.Value)
    }
    Write-Host ("  Active power plan GUID: {0}" -f (Get-ActivePowerPlanGuid))
    exit 0
}

if ($Apply) {
    if (Test-Path $BackupPath) {
        Write-Host 'Backup pehle se hai - purana backup hi rakha jayega taaki asli purani settings wapas mil sakein.' -ForegroundColor Yellow
    } else {
        $backup = @{ Registry = @(); PowerPlanGuid = (Get-ActivePowerPlanGuid) }
        foreach ($t in $Tweaks) {
            $backup.Registry += @{ Path = $t.Path; Name = $t.Name; OldValue = (Get-RegValue $t.Path $t.Name); Type = $t.Type }
        }
        $backup | ConvertTo-Json -Depth 4 | Set-Content -Path $BackupPath -Encoding UTF8
        Write-Host "Backup save ho gaya: $BackupPath" -ForegroundColor Green
    }

    foreach ($t in $Tweaks) {
        if (-not (Test-Path $t.Path)) { New-Item -Path $t.Path -Force | Out-Null }
        New-ItemProperty -Path $t.Path -Name $t.Name -Value $t.Value -PropertyType $t.Type -Force | Out-Null
        Write-Host ("  Lag gaya: {0}" -f $t.Desc)
    }

    & powercfg /setactive $HighPerfGuid
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'Warning: Power plan change nahi hua (laptop par kabhi-kabhi plan locked hota hai). Baaki tweaks lag gaye.' -ForegroundColor Yellow
    } else {
        Write-Host '  Lag gaya: Power plan High Performance'
    }

    Write-Host ''
    Write-Host 'Ho gaya. Game restart karke FPS check karo. Pasand na aaye to: .\Invoke-SafeGamingTweaks.ps1 -Restore' -ForegroundColor Green
    exit 0
}

if ($Restore) {
    if (-not (Test-Path $BackupPath)) {
        Write-Host 'Error: Backup file nahi mili, restore nahi ho sakta. (Apply pehle chalaya tha?)' -ForegroundColor Red
        exit 1
    }
    $backup = Get-Content -Path $BackupPath -Raw | ConvertFrom-Json
    foreach ($entry in $backup.Registry) {
        if ($null -eq $entry.OldValue) {
            Remove-ItemProperty -Path $entry.Path -Name $entry.Name -ErrorAction SilentlyContinue
            Write-Host ("  Wapas (default): {0}\{1}" -f $entry.Path, $entry.Name)
        } else {
            New-ItemProperty -Path $entry.Path -Name $entry.Name -Value $entry.OldValue -PropertyType $entry.Type -Force | Out-Null
            Write-Host ("  Wapas: {0}\{1} = {2}" -f $entry.Path, $entry.Name, $entry.OldValue)
        }
    }
    if ($backup.PowerPlanGuid) {
        & powercfg /setactive $backup.PowerPlanGuid
        Write-Host '  Wapas: purana power plan'
    }
    Write-Host ''
    Write-Host 'Sab purani settings wapas aa gayi.' -ForegroundColor Green
    exit 0
}
