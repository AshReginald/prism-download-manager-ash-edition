[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()]
    [string]$Destination
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
if (![System.Runtime.InteropServices.RuntimeInformation]::IsOSPlatform([System.Runtime.InteropServices.OSPlatform]::Windows) -or
    [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture -ne 'X64') {
    throw 'Prism Ash Edition requires Windows 10 or 11 on an x64 PC.'
}
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

function Save-ReleaseFile([string]$Uri, [string]$Path) {
    # Windows PowerShell 5.1 treats brackets in Invoke-WebRequest's OutFile as wildcards.
    $stream = (Invoke-WebRequest -UseBasicParsing -Uri $Uri).RawContentStream
    try {
        $file = [System.IO.File]::Create($Path)
        try {
            $stream.Position = 0
            $stream.CopyTo($file)
        }
        finally { $file.Dispose() }
    }
    finally { $stream.Dispose() }
}

function Test-WebView2 {
    $client = 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
    foreach ($hive in [Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryHive]::CurrentUser) {
        # Use the 32-bit registry view regardless of which PowerShell process is running.
        $root = [Microsoft.Win32.RegistryKey]::OpenBaseKey($hive, [Microsoft.Win32.RegistryView]::Registry32)
        try {
            $key = $root.OpenSubKey($client)
            if ($key) {
                try {
                    $version = [version]'0.0.0.0'
                    if ([version]::TryParse($key.GetValue('pv'), [ref]$version) -and $version -gt [version]'0.0.0.0') {
                        return $true
                    }
                }
                finally { $key.Dispose() }
            }
        }
        finally { $root.Dispose() }
    }
    return $false
}

$repo = 'AshReginald/prism-download-manager-ash-edition'
$releases = "https://github.com/$repo/releases"
$packageName = 'Prism-Ash-Edition-windows-x64-portable.zip'
if (!$PSBoundParameters.ContainsKey('Destination')) {
    # Windows PowerShell 5.1 sets PSScriptRoot after binding parameters.
    $Destination = Join-Path $PSScriptRoot 'Prism Ash Edition'
}
$destinationPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
if (Test-Path -LiteralPath $destinationPath) {
    throw "The folder already exists: $destinationPath. Use -Destination with a new folder so your files are preserved."
}
$parent = Split-Path -Parent $destinationPath
$work = Join-Path $parent ('.prism-ash-install-' + [guid]::NewGuid().ToString('N'))

$step = 'creating a temporary directory'
try {
    [System.IO.Directory]::CreateDirectory($work) | Out-Null
    $step = 'reading the release checksum'
    $zipUrl = "$releases/latest/download/$packageName"
    Write-Host 'Reading the Prism Ash Edition release checksum...'
    $checksumFile = Join-Path $work "$packageName.sha256"
    try {
        Save-ReleaseFile -Uri "$zipUrl.sha256" -Path $checksumFile
        $checksum = (Get-Content -LiteralPath $checksumFile -Raw).Trim()
    }
    catch {
        if ([int]$_.Exception.Response.StatusCode -ne 404) { throw }
        # Older releases published their checksum only as GitHub API asset metadata.
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -UserAgent 'Prism-Ash-Installer'
        $asset = $release.assets | Where-Object name -eq $packageName | Select-Object -First 1
        if (!$asset -or $asset.digest -notmatch '^sha256:([a-f0-9]{64})$') {
            throw 'This release has no valid SHA-256 checksum for the portable ZIP.'
        }
        $checksum = $asset.digest.Substring(7)
        $tag = [uri]::EscapeDataString($release.tag_name)
        $zipUrl = "$releases/download/$tag/$packageName"
    }
    if ($checksum -notmatch '\A[a-f0-9]{64}\z') {
        throw 'This release has no valid SHA-256 checksum for the portable ZIP.'
    }

    $step = 'downloading and verifying the portable ZIP'
    Write-Host 'Downloading the Prism Ash Edition portable ZIP...'
    $zip = Join-Path $work $packageName
    Save-ReleaseFile -Uri $zipUrl -Path $zip
    if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $checksum) {
        throw 'The downloaded package failed SHA-256 verification.'
    }

    $step = 'extracting the portable ZIP'
    $stage = Join-Path $work 'app'
    Expand-Archive -LiteralPath $zip -DestinationPath $stage
    foreach ($file in 'prism.exe', 'prism-native-host.exe', 'portable.txt', 'start_prism_ash.cmd') {
        if (!(Test-Path -LiteralPath (Join-Path $stage $file) -PathType Leaf)) {
            throw "The release package is missing $file."
        }
    }

    if (!(Test-WebView2)) {
        $step = 'installing Microsoft Edge WebView2 Runtime'
        Write-Host 'Installing Microsoft Edge WebView2 Runtime...'
        $bootstrapper = Join-Path $work 'MicrosoftEdgeWebview2Setup.exe'
        Save-ReleaseFile -Uri 'https://go.microsoft.com/fwlink/p/?LinkId=2124703' -Path $bootstrapper
        $signature = Get-AuthenticodeSignature -LiteralPath $bootstrapper
        if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'CN=Microsoft Corporation(?:,|$)') {
            throw 'The WebView2 installer could not be verified as a signed Microsoft executable.'
        }
        $setup = Start-Process -FilePath $bootstrapper -ArgumentList '/silent', '/install' -WindowStyle Hidden -Wait -PassThru
        if (!(Test-WebView2)) {
            throw "WebView2 is still missing after setup (exit code $($setup.ExitCode))."
        }
    }

    $step = "saving Prism to $destinationPath"
    if (Test-Path -LiteralPath $destinationPath) {
        throw "Destination was created during setup: $destinationPath"
    }
    [System.IO.Directory]::Move($stage, $destinationPath)
    Write-Host "Installed Prism Ash Edition to $destinationPath"
    Write-Host "Start Prism with $(Join-Path $destinationPath 'start_prism_ash.cmd')"
}
catch {
    throw "Prism setup failed while ${step}. $($_.Exception.Message) Get the Windows setup or portable ZIP at $releases/latest."
}
finally {
    # This uniquely named directory was created directly under the resolved destination parent.
    $resolvedWork = (Resolve-Path -LiteralPath $work -ErrorAction SilentlyContinue).ProviderPath
    if ($resolvedWork -and $resolvedWork -eq $work -and (Split-Path -Parent $resolvedWork) -eq $parent) {
        Remove-Item -LiteralPath $resolvedWork -Recurse -Force -ErrorAction Continue
    }
}
