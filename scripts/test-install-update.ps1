$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$tokens = $null
$errors = $null
$ast = [Management.Automation.Language.Parser]::ParseFile((Join-Path $root 'install_prism_ash.ps1'), [ref]$tokens, [ref]$errors)
if ($errors.Count) { throw ($errors | Out-String) }
$fn = $ast.Find({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Install-PrismFiles' }, $true)
. ([scriptblock]::Create($fn.Extent.Text))
$testRoot = Join-Path ([IO.Path]::GetTempPath()) ('prism-update-test-' + [guid]::NewGuid().ToString('N'))
[IO.Directory]::CreateDirectory($testRoot) | Out-Null
try {
    foreach ($scenario in 'success', 'rollback', 'unexpected-entry') {
        $case = Join-Path $testRoot $scenario
        $stage = Join-Path $case 'stage'
        $target = Join-Path $case 'existing'
        $work = Join-Path $case 'work'
        foreach ($dir in $stage, $target, $work, (Join-Path $target 'data')) { [IO.Directory]::CreateDirectory($dir) | Out-Null }
        [IO.File]::WriteAllText((Join-Path $stage 'prism.exe'), 'new app')
        [IO.File]::WriteAllText((Join-Path $target 'prism.exe'), 'old app')
        [IO.File]::WriteAllText((Join-Path $target 'data\history.txt'), 'user history')
        [IO.File]::WriteAllText((Join-Path $target 'my-download.txt'), 'user download')
        $lock = $null
        if ($scenario -eq 'rollback') {
            # Fail after the first entry was replaced, exercising real rollback.
            [IO.File]::WriteAllText((Join-Path $stage 'start_prism_ash.cmd'), 'new launcher')
            [IO.File]::WriteAllText((Join-Path $target 'start_prism_ash.cmd'), 'old launcher')
            $lock = [IO.File]::Open((Join-Path $target 'start_prism_ash.cmd'), 'Open', 'Read', 'None')
        }
        if ($scenario -eq 'unexpected-entry') {
            [IO.File]::WriteAllText((Join-Path $stage 'data'), 'must not replace data')
        }
        $failed = $false
        try { Install-PrismFiles -Stage $stage -Target $target -Work $work }
        catch { $failed = $true }
        finally { if ($lock) { $lock.Dispose() } }
        if ($failed -ne ($scenario -ne 'success')) { throw "Wrong result for $scenario" }
        $expected = if ($scenario -eq 'success') { 'new app' } else { 'old app' }
        if ([IO.File]::ReadAllText((Join-Path $target 'prism.exe')) -ne $expected) { throw "App contents wrong for $scenario" }
        if ([IO.File]::ReadAllText((Join-Path $target 'data\history.txt')) -ne 'user history') { throw 'History changed' }
        if ([IO.File]::ReadAllText((Join-Path $target 'my-download.txt')) -ne 'user download') { throw 'Download changed' }
        Write-Host "PASS: $scenario preserves history and downloads"
    }
}
finally {
    $resolved = (Resolve-Path -LiteralPath $testRoot).ProviderPath
    if ($resolved -ne $testRoot -or (Split-Path -Parent $resolved) -ne [IO.Path]::GetTempPath().TrimEnd('\')) { throw 'Invalid cleanup path' }
    Remove-Item -LiteralPath $resolved -Recurse -Force
}
