param(
    [Parameter(Mandatory = $true)]
    [string]$CredentialsFilePath
)

$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$projectRoot = Join-Path $repositoryRoot 'jornadas\sus\flutter'
$localPropertiesPath = Join-Path $projectRoot 'android\local.properties'
$keystorePath = Join-Path $env:LOCALAPPDATA 'Treeal\signing\treeal-release.jks'
$credentialPath = if ([IO.Path]::IsPathRooted($CredentialsFilePath)) {
    $CredentialsFilePath
} else {
    Join-Path $repositoryRoot $CredentialsFilePath
}

if (-not (Test-Path -LiteralPath $credentialPath)) { throw "Credentials file not found: $credentialPath" }
if (-not (Test-Path -LiteralPath $keystorePath)) { throw "Treeal keystore not found: $keystorePath" }

$credentialFields = (Get-Content -LiteralPath $credentialPath -Raw | ConvertFrom-Json).PSObject.Properties.Name
$requiredCredentialFields = @('TREEAL_API_KEY', 'TREEAL_API_SECRET')
$missingFields = $requiredCredentialFields | Where-Object { $_ -notin $credentialFields }
if ($missingFields) { throw "The credentials JSON must contain: $($missingFields -join ', ')" }

$flutterCommand = $null
if (Test-Path -LiteralPath $localPropertiesPath) {
    $flutterVersionLine = Get-Content -LiteralPath $localPropertiesPath | Where-Object { $_ -match '^flutter\.sdk=' } | Select-Object -First 1
    if ($flutterVersionLine) {
        $candidate = Join-Path ($flutterVersionLine -replace '^flutter\.sdk=', '') 'bin\flutter.bat'
        if (Test-Path -LiteralPath $candidate) { $flutterCommand = $candidate }
    }
}
if (-not $flutterCommand) {
    $fvmConfigPath = Join-Path $projectRoot '.fvmrc'
    if (Test-Path -LiteralPath $fvmConfigPath) {
        $flutterVersion = (Get-Content -LiteralPath $fvmConfigPath -Raw | ConvertFrom-Json).flutter
        $fvmRoots = @(
            (Join-Path $env:USERPROFILE "fvm\versions\$flutterVersion"),
            (Join-Path $env:LOCALAPPDATA "fvm\versions\$flutterVersion")
        )
        foreach ($fvmRoot in $fvmRoots) {
            $candidate = Join-Path $fvmRoot 'bin\flutter.bat'
            if (Test-Path -LiteralPath $candidate) {
                $flutterCommand = $candidate
                break
            }
        }
    }
}
if (-not $flutterCommand) {
    $flutterOnPath = Get-Command flutter -ErrorAction SilentlyContinue
    if ($flutterOnPath) { $flutterCommand = $flutterOnPath.Source }
}
if (-not $flutterCommand) { throw "Flutter was not found. Run 'flutter pub get' from $projectRoot or add Flutter to PATH." }

$androidStudioJdk = Join-Path $env:ProgramFiles 'Android\Android Studio\jbr'
if (-not $env:JAVA_HOME -and (Test-Path -LiteralPath (Join-Path $androidStudioJdk 'bin\java.exe'))) {
    $env:JAVA_HOME = $androidStudioJdk
}

$securePassword = Read-Host 'Treeal keystore password' -AsSecureString
$passwordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
try {
    $releasePassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPointer)
    $env:TREEAL_RELEASE_STORE_FILE = $keystorePath
    $env:TREEAL_RELEASE_STORE_PASSWORD = $releasePassword
    $env:TREEAL_RELEASE_KEY_ALIAS = 'treeal-release'
    $env:TREEAL_RELEASE_KEY_PASSWORD = $releasePassword
    Push-Location $projectRoot
    try {
        & $flutterCommand pub get
        if ($LASTEXITCODE -ne 0) { throw "Flutter pub get failed with exit code $LASTEXITCODE" }
        & $flutterCommand build apk --release -t lib/main_dev.dart "--dart-define-from-file=$credentialPath"
        if ($LASTEXITCODE -ne 0) { throw "Flutter build failed with exit code $LASTEXITCODE" }
    } finally { Pop-Location }
} finally {
    $env:TREEAL_RELEASE_STORE_FILE = $null
    $env:TREEAL_RELEASE_STORE_PASSWORD = $null
    $env:TREEAL_RELEASE_KEY_ALIAS = $null
    $env:TREEAL_RELEASE_KEY_PASSWORD = $null
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPointer)
    $releasePassword = $null
}
