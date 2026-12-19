param(
    [Parameter(Mandatory = $true)]
    [string]$CredentialsFilePath
)

$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$projectRoot = Join-Path $repositoryRoot 'jornadas\catraca\flutter'
$localPropertiesPath = Join-Path $projectRoot 'android\local.properties'
$keystorePath = Join-Path $env:LOCALAPPDATA 'Treeal\signing\treeal-release.jks'
$credentialPath = if ([IO.Path]::IsPathRooted($CredentialsFilePath)) {
    $CredentialsFilePath
} else {
    Join-Path $repositoryRoot $CredentialsFilePath
}

if (-not (Test-Path -LiteralPath $localPropertiesPath)) {
    throw "Run flutter pub get first to configure the project: $projectRoot"
}

$flutterVersionLine = Get-Content -LiteralPath $localPropertiesPath | Where-Object { $_ -match '^flutter\.sdk=' } | Select-Object -First 1
if (-not $flutterVersionLine) {
    throw "flutter.sdk is not configured in $localPropertiesPath"
}

$flutterSdkPath = $flutterVersionLine -replace '^flutter\.sdk=', ''
$flutterCommand = Join-Path $flutterSdkPath 'bin\flutter.bat'

if (-not (Test-Path -LiteralPath $credentialPath)) {
    throw "Credentials file not found: $credentialPath"
}

if (-not (Test-Path -LiteralPath $keystorePath)) {
    throw "Treeal keystore not found: $keystorePath"
}

if (-not (Test-Path -LiteralPath $flutterCommand)) {
    throw "Flutter not found: $flutterCommand"
}

$credentialFields = (Get-Content -LiteralPath $credentialPath -Raw | ConvertFrom-Json).PSObject.Properties.Name
$requiredCredentialFields = @('TREEAL_API_KEY', 'TREEAL_API_SECRET')
$missingFields = $requiredCredentialFields | Where-Object { $_ -notin $credentialFields }
if ($missingFields) {
    throw "O JSON precisa conter os campos: $($missingFields -join ', ')"
}

$androidStudioJdk = Join-Path $env:ProgramFiles 'Android\Android Studio\jbr'
if (-not $env:JAVA_HOME -and (Test-Path -LiteralPath (Join-Path $androidStudioJdk 'bin\java.exe'))) {
    $env:JAVA_HOME = $androidStudioJdk
}

$securePassword = Read-Host 'Senha da keystore Treeal' -AsSecureString
$passwordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)

try {
    $releasePassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPointer)
    $env:TREEAL_RELEASE_STORE_FILE = $keystorePath
    $env:TREEAL_RELEASE_STORE_PASSWORD = $releasePassword
    $env:TREEAL_RELEASE_KEY_ALIAS = 'treeal-release'
    $env:TREEAL_RELEASE_KEY_PASSWORD = $releasePassword

    Push-Location $projectRoot
    try {
        & $flutterCommand build apk --release -t lib/main_dev.dart "--dart-define-from-file=$credentialPath"
        if ($LASTEXITCODE -ne 0) {
            throw "Flutter build failed with exit code $LASTEXITCODE"
        }
    }
    finally {
        Pop-Location
    }
}
finally {
    $env:TREEAL_RELEASE_STORE_FILE = $null
    $env:TREEAL_RELEASE_STORE_PASSWORD = $null
    $env:TREEAL_RELEASE_KEY_ALIAS = $null
    $env:TREEAL_RELEASE_KEY_PASSWORD = $null
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPointer)
    $releasePassword = $null
}
