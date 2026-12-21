param([switch]$SeparateKeyPassword)

$ErrorActionPreference = 'Stop'

$projectRoot = $PSScriptRoot
$repositoryRoot = Split-Path -Parent $projectRoot
$keystorePath = Join-Path $env:LOCALAPPDATA 'Treeal\signing\treeal-release.jks'
$wrapperPath = Join-Path $projectRoot 'gradlew.bat'
$outputPath = Join-Path $projectRoot 'app\build\outputs\apk\release\app-release.apk'

if (-not (Test-Path -LiteralPath $keystorePath)) {
    throw "Keystore Treeal não encontrada: $keystorePath"
}

if (-not (Test-Path -LiteralPath $wrapperPath)) {
    throw "Gradle Wrapper não encontrado: $wrapperPath"
}

$androidStudioJdk = Join-Path $env:ProgramFiles 'Android\Android Studio\jbr'
if (-not $env:JAVA_HOME -and (Test-Path -LiteralPath (Join-Path $androidStudioJdk 'bin\java.exe'))) {
    $env:JAVA_HOME = $androidStudioJdk
}

$storeSecure = Read-Host 'Senha da keystore Treeal' -AsSecureString
$keySecure = if ($SeparateKeyPassword) { Read-Host 'Senha da chave treeal-release' -AsSecureString } else { $storeSecure }
$storePointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($storeSecure)
$keyPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($keySecure)

try {
    $env:TREEAL_RELEASE_STORE_FILE = $keystorePath
    $env:TREEAL_RELEASE_STORE_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($storePointer)
    $env:TREEAL_RELEASE_KEY_ALIAS = 'treeal-release'
    $env:TREEAL_RELEASE_KEY_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($keyPointer)

    Push-Location $projectRoot
    try {
        & $wrapperPath assembleRelease
        if ($LASTEXITCODE -ne 0) {
            throw "O build do Updater falhou com código $LASTEXITCODE"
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
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($storePointer)
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($keyPointer)
}

if (-not (Test-Path -LiteralPath $outputPath)) {
    throw "APK não encontrado após o build: $outputPath"
}

$apk = Get-Item -LiteralPath $outputPath
$sha256 = (Get-FileHash -LiteralPath $outputPath -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Host "APK: $($apk.FullName)"
Write-Host "Tamanho: $($apk.Length) bytes"
Write-Host "SHA-256: $sha256"
Write-Host 'A publicação do APK e a atualização de updater/catalog.json ainda são etapas manuais.'
