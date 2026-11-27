$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Overlay = Join-Path $Root 'home\overlay'
$expectedBinaries = @(
  'ports/kennel/kennel',
  'ports/kennel/kennel-read',
  'ports/kennel/kennel-term',
  'ports/kennel/kennel-calc',
  'ports/kennel/kennel-edit',
  'ports/kennel/kennel-music',
  'ports/kennel/kennel-run'
)
$missing = @($expectedBinaries | Where-Object { -not (Test-Path (Join-Path $Overlay $_)) })
$launcher = Join-Path $Overlay '.local\launcher.sh'
$platform = Join-Path $Overlay 'ports\kennel\platforms\goodluckos.ini'
$entry = Join-Path $Overlay '.local\share\applications\kennel.puppy'
$license = Join-Path $Overlay 'ports\kennel\LICENSE'
$defconfig = Join-Path $Root 'rootfs\configs\goodluck_defconfig'
$elfScript = Join-Path $PSScriptRoot 'inspect-kennel-elf.py'
$elfOutput = @(& python $elfScript (Join-Path $Overlay 'ports\kennel') 2>&1)
$elfOk = ($LASTEXITCODE -eq 0) -and (@($elfOutput | Where-Object { $_ -match ': ELF32 ARM ' }).Count -eq 6)
$config = Get-Content $defconfig -Raw
$runtimeOk = $config.Contains('BR2_PACKAGE_SDL3=y') -and $config.Contains('BR2_PACKAGE_SDL3_TTF=y') -and $config.Contains('BR2_PACKAGE_ALSA_UTILS=y')
$zip = Join-Path $PSScriptRoot 'kennel-glos-v1.2.0.zip'
$expectedHash = '682BDC383984F334D5841071CCA98CF303E6950206E47A913FDB6DC6E3775BE7'
$hashOk = (Test-Path $zip) -and ((Get-FileHash $zip -Algorithm SHA256).Hash -eq $expectedHash)
$checks = @(
  [pscustomobject]@{ Check='Kennel payload files'; Status=if($missing.Count -eq 0){'PASS'}else{'FAIL'}; Detail=if($missing.Count -eq 0){'all seven files present'}else{$missing -join ', '} },
  [pscustomobject]@{ Check='ARMHF binaries'; Status=if($elfOk){'PASS'}else{'FAIL'}; Detail=($elfOutput -join '; ') },
  [pscustomobject]@{ Check='Kennel-first launcher and Puppy fallback'; Status=if((Test-Path $launcher) -and (Select-String -Path $launcher -Pattern 'ports/kennel/kennel' -Quiet) -and (Select-String -Path $launcher -Pattern '/usr/bin/puppy' -Quiet)){'PASS'}else{'FAIL'}; Detail='Kennel starts first; Puppy remains recovery path' },
  [pscustomobject]@{ Check='goodluckOS platform profile'; Status=if(Test-Path $platform){'PASS'}else{'FAIL'}; Detail=$platform },
  [pscustomobject]@{ Check='Kennel menu entry'; Status=if(Test-Path $entry){'PASS'}else{'FAIL'}; Detail=$entry },
  [pscustomobject]@{ Check='Kennel MIT license'; Status=if(Test-Path $license){'PASS'}else{'FAIL'}; Detail=$license },
  [pscustomobject]@{ Check='SDL3 / SDL3_ttf / ALSA config'; Status=if($runtimeOk){'PASS'}else{'WARNING'}; Detail='Buildroot defconfig selects SDL3, SDL3_ttf and ALSA utilities' },
  [pscustomobject]@{ Check='Pinned upstream archive SHA-256'; Status=if($hashOk){'PASS'}else{'FAIL'}; Detail=if($hashOk){$expectedHash}else{'hash mismatch or archive missing'} }
)
$checks | Format-Table -AutoSize -Wrap
if(@($checks | Where-Object Status -in @('FAIL','WARNING')).Count -gt 0){exit 2}
