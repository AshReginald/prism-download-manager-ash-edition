[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()]
    [string]$Destination
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
trap {
    $detail = $_.Exception.Message
    $message = "Không thể hoàn tất cài Prism.\n\n$detail\n\nHãy chụp lại cửa sổ này để gửi người hỗ trợ."
    Write-Host $message -ForegroundColor Red
    if (!$PSBoundParameters.ContainsKey('Destination')) {
        try {
            Add-Type -AssemblyName System.Windows.Forms
            [System.Windows.Forms.MessageBox]::Show($message, 'Prism Ash Edition - Lỗi cài đặt', 'OK', 'Error') | Out-Null
        } catch {}
        Read-Host 'Nhấn Enter để đóng cửa sổ' | Out-Null
    }
    exit 1
}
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
$interactive = !$PSBoundParameters.ContainsKey('Destination')
$work = $null

$step = 'choosing an installation folder'
try {
    if ($interactive) {
        Add-Type -AssemblyName System.Windows.Forms
        $picker = New-Object System.Windows.Forms.FolderBrowserDialog
        try {
            $picker.Description = 'Chọn nơi đặt thư mục Prism Ash Edition.'
            $picker.SelectedPath = [Environment]::GetFolderPath('MyDocuments')
            if ($picker.PSObject.Properties['UseDescriptionForTitle']) {
                $picker.UseDescriptionForTitle = $true
            }
            if ($picker.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
            $Destination = Join-Path $picker.SelectedPath 'Prism Ash Edition'
        }
        finally { $picker.Dispose() }
    }

    $destinationPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
    if (Test-Path -LiteralPath $destinationPath) {
        throw "The folder already exists: $destinationPath. Choose a different location to preserve your files."
    }
    $parent = Split-Path -Parent $destinationPath
    $work = Join-Path $parent ('.prism-ash-install-' + [guid]::NewGuid().ToString('N'))
    $step = 'creating a temporary directory'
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
}
catch {
    $message = "Prism setup failed while ${step}. $($_.Exception.Message)"
    throw $message
}
finally {
    if ($work) {
        # This uniquely named directory was created directly under the resolved destination parent.
        $resolvedWork = (Resolve-Path -LiteralPath $work -ErrorAction SilentlyContinue).ProviderPath
        if ($resolvedWork -and $resolvedWork -eq $work -and (Split-Path -Parent $resolvedWork) -eq $parent) {
            Remove-Item -LiteralPath $resolvedWork -Recurse -Force -ErrorAction Continue
        }
    }
}

try {
    $data = Join-Path $destinationPath 'data'
    $temp = Join-Path $data 'temp'
    [System.IO.Directory]::CreateDirectory($temp) | Out-Null

    $launch = [System.Diagnostics.ProcessStartInfo]::new()
    $launch.FileName = Join-Path $destinationPath 'prism.exe'
    $launch.WorkingDirectory = $destinationPath
    $launch.UseShellExecute = $false
    # Match start_prism_ash.cmd without changing PowerShell's environment.
    $launch.EnvironmentVariables['PRISM_DATA_DIR'] = $data
    $launch.EnvironmentVariables['WEBVIEW2_USER_DATA_FOLDER'] = Join-Path $data 'webview'
    $launch.EnvironmentVariables['TEMP'] = $temp
    $launch.EnvironmentVariables['TMP'] = $temp
    [System.Diagnostics.Process]::Start($launch).Dispose()
}
catch {
    $message = "Prism was installed to $destinationPath. To open it, double-click start_prism_ash.cmd. $($_.Exception.Message)"
    throw $message
}
