[CmdletBinding()]
param(
    [ValidateRange(1, 200)]
    [int]$RecommendedFreeGB = 25
)

$ErrorActionPreference = 'Continue'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Results = [System.Collections.Generic.List[object]]::new()

function Add-Check([string]$Name, [string]$Status, [string]$Detail) {
    $Results.Add([pscustomobject]@{
        Check = $Name
        Status = $Status
        Detail = $Detail
    }) | Out-Null
}

# Source tree checks: these are safe, read-only checks.
$required = @(
    'kernel/build.sh',
    'rootfs/start.sh',
    'home/build.sh',
    'image/build.sh'
)
foreach ($relative in $required) {
    $ok = Test-Path (Join-Path $RepoRoot $relative)
    Add-Check "Source: $relative" $(if ($ok) { 'PASS' } else { 'FAIL' }) $(if ($ok) { 'found' } else { 'missing' })
}

$variants = @(
    'kernel/dts/ga36mb-a23-panel1.dts',
    'kernel/dts/ga36mb-a23-panel2.dts',
    'kernel/dts/ga36mb-a33-panel1.dts',
    'kernel/dts/ga36mb-a33-panel2.dts'
)
$missingVariants = @($variants | Where-Object { -not (Test-Path (Join-Path $RepoRoot $_)) })
Add-Check 'GA36 device-tree matrix' $(if ($missingVariants.Count -eq 0) { 'PASS' } else { 'FAIL' }) $(if ($missingVariants.Count -eq 0) { 'A23/A33 × panel 1/2 present' } else { 'missing: ' + ($missingVariants -join ', ') })

# A Linux container runtime is required by the upstream build scripts.
$runtime = $null
foreach ($candidate in @('docker', 'podman')) {
    $cmd = Get-Command $candidate -ErrorAction SilentlyContinue
    if ($cmd) { $runtime = $candidate; break }
}
Add-Check 'Docker/Podman' $(if ($runtime) { 'PASS' } else { 'BLOCKED' }) $(if ($runtime) { "$runtime found" } else { 'install and configure Docker or Podman on a Linux build host' })

# Check free space on the drive hosting this checkout.
$driveRoot = [System.IO.Path]::GetPathRoot($RepoRoot)
$driveName = $driveRoot.TrimEnd('\').TrimEnd(':')
$drive = Get-PSDrive -Name $driveName -ErrorAction SilentlyContinue
if ($drive) {
    $freeGB = [math]::Round($drive.Free / 1GB, 2)
    Add-Check "Free space on $driveRoot" $(if ($freeGB -ge $RecommendedFreeGB) { 'PASS' } else { 'WARNING' }) "$freeGB GB free; recommended planning threshold: $RecommendedFreeGB GB"
} else {
    Add-Check 'Build drive free space' 'UNKNOWN' 'could not determine free space'
}

# The vendor boot region is intentionally not synthesized by this script.
$bootDump = Join-Path $RepoRoot 'image/sdcard.img'
Add-Check 'Vendor boot-region input' $(if (Test-Path $bootDump) { 'PRESENT' } else { 'NOT PRESENT' }) $(if (Test-Path $bootDump) { 'input file exists; verify it matches the exact board before use' } else { 'no flashable image can be assembled without the correct original boot-region data' })

$Results | Format-Table -AutoSize -Wrap
if (@($Results | Where-Object { $_.Status -in @('FAIL', 'BLOCKED') }).Count -gt 0) {
    exit 2
}
