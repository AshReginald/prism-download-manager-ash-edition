[CmdletBinding()]
param(
    [string]$Destination = (Join-Path $PSScriptRoot 'Prism Ash Edition')
)

$ErrorActionPreference = 'Stop'
if ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture -ne 'X64') {
    throw 'This installer requires x64 Windows.'
}
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$repo = 'AshReginald/prism-download-manager-ash-edition'
$destinationPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
if (Test-Path -LiteralPath $destinationPath) {
    throw "Destination already exists. Choose a new folder to preserve your files: $destinationPath"
}
$parent = Split-Path -Parent $destinationPath
New-Item -ItemType Directory -Path $parent -Force | Out-Null
$work = Join-Path $parent ('.prism-ash-install-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null

try {
    Write-Host 'Finding the latest Prism Ash Edition release...'
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -UserAgent 'Prism-Ash-Installer'
    $packageName = 'Prism-Ash-Edition-windows-x64-portable.zip'
    $asset = $release.assets | Where-Object name -eq $packageName | Select-Object -First 1
    if (!$asset -or $asset.digest -notmatch '^sha256:[a-f0-9]{64}$') {
        throw 'The latest release is missing the Windows x64 package or its SHA-256 digest.'
    }
    $zip = Join-Path $work $packageName
    Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/$repo/releases/download/$($release.tag_name)/$packageName" -OutFile $zip
    if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $asset.digest.Substring(7)) {
        throw 'The downloaded package failed SHA-256 verification.'
    }

    $stage = Join-Path $work 'app'
    Expand-Archive -LiteralPath $zip -DestinationPath $stage
    foreach ($file in 'prism.exe', 'prism-native-host.exe', 'portable.txt', 'start_prism_ash.cmd') {
        if (!(Test-Path -LiteralPath (Join-Path $stage $file) -PathType Leaf)) {
            throw "The release package is missing $file."
        }
    }

    $webviewId = '{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
    $webviewKeys = @(
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\$webviewId",
        "HKCU:\SOFTWARE\Microsoft\EdgeUpdate\Clients\$webviewId"
    )
    $webviewVersions = foreach ($key in $webviewKeys) {
        (Get-ItemProperty -LiteralPath $key -Name pv -ErrorAction SilentlyContinue).pv
    }
    if (!($webviewVersions | Where-Object { $_ -and $_ -ne '0.0.0.0' })) {
        Write-Host 'Installing Microsoft Edge WebView2 Runtime...'
        $bootstrapper = Join-Path $work 'MicrosoftEdgeWebview2Setup.exe'
        Invoke-WebRequest -UseBasicParsing -Uri 'https://go.microsoft.com/fwlink/p/?LinkId=2124703' -OutFile $bootstrapper
        $signature = Get-AuthenticodeSignature -LiteralPath $bootstrapper
        if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'CN=Microsoft Corporation(?:,|$)') {
            throw 'The WebView2 installer could not be verified as a signed Microsoft executable.'
        }
        $setup = Start-Process -FilePath $bootstrapper -ArgumentList '/silent', '/install' -WindowStyle Hidden -Wait -PassThru
        if ($setup.ExitCode -ne 0) { throw "WebView2 setup exited with code $($setup.ExitCode)." }
    }

    if (Test-Path -LiteralPath $destinationPath) {
        throw "Destination was created during setup: $destinationPath"
    }
    [System.IO.Directory]::Move($stage, $destinationPath)
    Write-Host "Installed $($release.tag_name) to $destinationPath"
    Write-Host "Start Prism with $(Join-Path $destinationPath 'start_prism_ash.cmd')"
}
finally {
    # This uniquely named directory was created directly under the resolved destination parent.
    $resolvedWork = (Resolve-Path -LiteralPath $work -ErrorAction SilentlyContinue).ProviderPath
    if ($resolvedWork -and $resolvedWork -eq $work -and (Split-Path -Parent $resolvedWork) -eq $parent) {
        Remove-Item -LiteralPath $resolvedWork -Recurse -Force
    }
}
