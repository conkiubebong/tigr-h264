# Runs the tests of tigr_h264 from a clean checkout.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai PATH]
# gen_enc_vectors.tg is a generator, not a test.
param([string]$Daomai = 'daomai')
$root = Split-Path $PSScriptRoot -Parent
$out = Join-Path ([IO.Path]::GetTempPath()) ('tigr_h264-tests-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $out | Out-Null
$failed = 0

$exe = Join-Path $out 'test_bits.exe'
& $Daomai build (Join-Path $PSScriptRoot 'test_bits.tg') --path $root --path (Join-Path $PSScriptRoot 'support') --release -o $exe
if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED test_bits (build)'; $failed++ }
else {
    & $exe
    if ($LASTEXITCODE -ne 0) { Write-Host "FAILED test_bits (exit $LASTEXITCODE)"; $failed++ }
}

Remove-Item -Recurse -Force $out
if ($failed -gt 0) { Write-Host "FAILED: $failed test file(s)"; exit 1 }
Write-Host 'ALL TEST FILES PASSED'
exit 0
