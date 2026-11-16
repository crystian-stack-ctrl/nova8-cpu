
Write-Host ""
Write-Host "===================================="
Write-Host "       NOVA-8 REGRESSION TEST"
Write-Host "===================================="
Write-Host ""

$rtlFiles = Get-ChildItem ".\rtl\*.v" |
    ForEach-Object { $_.FullName }

$testbenches = Get-ChildItem ".\testbench\*_tb.v"

$results = @()

foreach ($tb in $testbenches) {

    $content = Get-Content $tb.FullName -Raw

    if ($content -notmatch '(?m)^\s*module\s+([A-Za-z_]\w*)') {
        Write-Host "SKIPPED: $($tb.Name) - module not found"
        continue
    }

    $top = $Matches[1]
    $exe = Join-Path $env:TEMP "$($top)_regression"

    Write-Host ""
    Write-Host "Testing: $top"
    Write-Host "------------------------------------"

    $compileOutput = & iverilog -g2001 -Wall -s $top -o $exe @rtlFiles $tb.FullName 2>&1
    $compileExit = $LASTEXITCODE

    if ($compileOutput) {
        $compileOutput | ForEach-Object { Write-Host $_ }
    }

    if ($compileExit -ne 0) {
        Write-Host "COMPILE FAILED"

        $results += [PSCustomObject]@{
            Test = $top
            Result = "COMPILE FAILED"
        }

        continue
    }

    $runOutput = & vvp $exe 2>&1
    $runExit = $LASTEXITCODE
    $outputText = ($runOutput | Out-String)

    Write-Host $outputText

    if ($runExit -ne 0 -or $outputText -match '(?i)\b(FAILED|FAIL)\b') {
        $status = "FAILED"
    }
    elseif ($outputText -match '(?i)\b(PASSED|PASS)\b') {
        $status = "PASSED"
    }
    else {
        $status = "COMPLETED - CHECK OUTPUT"
    }

    Write-Host "RESULT: $status"

    $results += [PSCustomObject]@{
        Test = $top
        Result = $status
    }
}

Write-Host ""
Write-Host "===================================="
Write-Host "       REGRESSION SUMMARY"
Write-Host "===================================="

$results | Format-Table -AutoSize

Write-Host "===================================="
Write-Host "TOTAL TESTS: $($results.Count)"
Write-Host "PASSED: $(($results | Where-Object Result -eq 'PASSED').Count)"
Write-Host "FAILED: $(($results | Where-Object { $_.Result -match 'FAILED' }).Count)"
Write-Host "===================================="
