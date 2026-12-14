# Builds GMFileManager.dll and the demo with Igor, then runs its autotest (GMFM_AUTOTEST=1). Must run in the desktop
# session (see fm_task.ps1). With -DialogTest the real dialogs open too, and fm_dialog_helper.ps1 presses their keys.
# Usage: fm_run.ps1 -Root <repo folder> -Work <scratch folder> [-DialogTest]
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Work = 'C:\gmx\gmfilemanager\work', [switch]$DialogTest)
$ErrorActionPreference = 'Continue'
$proj = "$Root\source\GMFileManager_gml\GMFileManager.yyp"
$out = "$Work\out"
New-Item -ItemType Directory -Force $Work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force
$rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
$rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
$igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $rt 'windows\x64\Runner.exe'
$uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
"runtime: $rt"
& "$PSScriptRoot\fm_build.ps1" -Root $Root
if (-not (Test-Path "$Root\source\GMFileManager_gml\extensions\GMFileManager\GMFileManager.dll")) { 'DLL BUILD FAILED'; exit 1 }
# a stale Igor cache runs old GML: always start clean
Remove-Item -Recurse -Force "$Work\cache", "$Work\temp", "$Work\game.zip" -ErrorAction SilentlyContinue
$bin = "$Work\bin"
Remove-Item -Recurse -Force $bin -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $bin | Out-Null
Push-Location $Work
& $igor -j=8 "--project=$proj" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$Work\cache" "--temp=$Work\temp" "--of=$bin\game.win" "--tf=$Work\game.zip" -r=VM -- windows PackageZip *> "$out\igor.log"
Pop-Location
if (-not (Test-Path "$Work\game.zip")) {
    'COMPILE FAILED'
    Select-String -Path "$out\igor.log" -Pattern 'error|Error' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40
    Get-Content "$out\igor.log" -Tail 25
    exit 1
}
'build ok'
Expand-Archive "$Work\game.zip" -DestinationPath $bin -Force
Get-ChildItem $bin -Filter *.dll | ForEach-Object { "  bin: $($_.Name) $($_.Length)" }
$save = Join-Path $env:LOCALAPPDATA 'GMFileManager'
Get-ChildItem $save -Filter 'gmfm_autotest_*' -ErrorAction SilentlyContinue | Remove-Item -Force
$env:GMFM_AUTOTEST = '1'
$helper = $null
if ($DialogTest) {
    $env:GMFM_DIALOG_TEST = '1'
    $helper = Start-Process -FilePath powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\fm_dialog_helper.ps1`" -Log `"$out\dialog_helper.log`"" -WindowStyle Hidden -PassThru
} else { $env:GMFM_DIALOG_TEST = '0' }
$p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner.log`"" -WorkingDirectory $bin -PassThru
if (-not $p.WaitForExit(240000)) { $p.Kill(); 'TIMEOUT' }
if ($helper) { Stop-Process -Id $helper.Id -Force -ErrorAction SilentlyContinue; if (Test-Path "$out\dialog_helper.log") { Get-Content "$out\dialog_helper.log" } }
"exit code: $($p.ExitCode)"
Get-ChildItem $save -Filter 'gmfm_autotest_*' -ErrorAction SilentlyContinue | Copy-Item -Destination $out
if (Test-Path "$out\gmfm_autotest_log.txt") { Get-Content "$out\gmfm_autotest_log.txt" } else { 'NO gmfm_autotest_log.txt' }
Select-String -Path "$out\runner.log" -Pattern 'ERROR|exception|Exception|not found|failed to load' | ForEach-Object { $_.Line } | Select-Object -First 30
