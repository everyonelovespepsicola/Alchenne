param(
    [ValidateSet("", "1", "2", "3", "patch", "minor", "major")]
    [string]$VersionBump = "",
    [string]$WebBaseHref = "/",
    [switch]$SkipTests,
    [switch]$SkipAndroid,
    [switch]$SkipWeb,
    [switch]$InstallToDevice
)

$ErrorActionPreference = "Stop"

$ROOT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Definition
$APP_DIR = Join-Path $ROOT_DIR "alchemy"
$PUBSPEC_PATH = Join-Path $APP_DIR "pubspec.yaml"
$LOCAL_PROPS_PATH = Join-Path $APP_DIR "android\local.properties"
$DIST_DIR = Join-Path $ROOT_DIR "dist"
$RELEASES_DIR = Join-Path $ROOT_DIR "releases"

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "      ALCHENNE - ANDROID & WEB PUBLISHER          " -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""

# 0. Parse (and optionally bump) version from pubspec.yaml
$pubspecContent = Get-Content -Path $PUBSPEC_PATH -Raw
if ($pubspecContent -notmatch '(?m)^version:\s*(\d+)\.(\d+)\.(\d+)\+(\d+)\s*$') {
    throw "Could not parse 'version: X.Y.Z+B' in $PUBSPEC_PATH"
}
$verMajor = [int]$Matches[1]
$verMinor = [int]$Matches[2]
$verPatch = [int]$Matches[3]
$verBuild = [int]$Matches[4]

switch ($VersionBump.ToLowerInvariant()) {
    { $_ -in @("1", "patch") } {
        $verPatch += 1
        $verBuild += 1
    }
    { $_ -in @("2", "minor") } {
        $verMinor += 1
        $verPatch = 0
        $verBuild += 1
    }
    { $_ -in @("3", "major") } {
        $verMajor += 1
        $verMinor = 0
        $verPatch = 0
        $verBuild += 1
    }
}

$APP_VERSION = "$verMajor.$verMinor.$verPatch"
$APP_BUILD = $verBuild
$VERSION_STR = "$APP_VERSION+$APP_BUILD"

if (-not [string]::IsNullOrWhiteSpace($VersionBump)) {
    $updatedPubspec = [regex]::Replace(
        $pubspecContent,
        '(?m)^version:\s*\d+\.\d+\.\d+\+\d+\s*$',
        "version: $VERSION_STR"
    )
    Set-Content -Path $PUBSPEC_PATH -Value $updatedPubspec -NoNewline
    Write-Host "[0/6] Bumped version to $VERSION_STR" -ForegroundColor Green
} else {
    Write-Host "[0/6] Using version $VERSION_STR" -ForegroundColor Green
}

# 1. Resolve Flutter SDK
$FLUTTER_BIN = (Get-Command "flutter" -ErrorAction SilentlyContinue).Source
if (-not $FLUTTER_BIN -and (Test-Path "C:\src\flutter\bin\flutter.bat")) {
    $FLUTTER_BIN = "C:\src\flutter\bin\flutter.bat"
    $env:PATH = "C:\src\flutter\bin;" + $env:PATH
}
if (-not $FLUTTER_BIN) {
    throw "Flutter SDK not found. Install Flutter or add C:\src\flutter\bin to PATH."
}
$FLUTTER_SDK_DIR = Split-Path -Parent (Split-Path -Parent $FLUTTER_BIN)
Write-Host "[1/6] Flutter SDK: $FLUTTER_BIN" -ForegroundColor Green

# 2. Resolve Java / JDK (Java 17+ required by AGP 9)
if (-not $SkipAndroid) {
    $jdkCandidates = @(
        $env:JAVA_HOME,
        "C:\Program Files\Android\Android Studio\jbr",
        (Get-ChildItem "C:\Program Files\Eclipse Adoptium\jdk-17*" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName),
        (Get-ChildItem "C:\Program Files\Eclipse Adoptium\jdk-25*" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName)
    ) | Where-Object { $_ -and (Test-Path (Join-Path $_ "bin\java.exe")) }

    if ($jdkCandidates.Count -gt 0) {
        $env:JAVA_HOME = $jdkCandidates[0]
        $env:PATH = (Join-Path $env:JAVA_HOME "bin") + ";" + $env:PATH
    }
    if (-not $env:JAVA_HOME -or -not (Test-Path (Join-Path $env:JAVA_HOME "bin\java.exe"))) {
        $javaCmd = Get-Command "java" -ErrorAction SilentlyContinue
        if ($javaCmd) {
            $env:JAVA_HOME = Split-Path -Parent (Split-Path -Parent $javaCmd.Source)
        } else {
            throw "Java JDK 17+ not found. Please install JDK 17+ or Android Studio."
        }
    }
    Write-Host "[2/6] Java Home: $env:JAVA_HOME" -ForegroundColor Green

    # 3. Resolve Android SDK & update android/local.properties
    $ANDROID_SDK_ROOT = $env:ANDROID_HOME
    if (-not $ANDROID_SDK_ROOT -or -not (Test-Path $ANDROID_SDK_ROOT)) {
        $ANDROID_SDK_ROOT = "$env:LOCALAPPDATA\Android\Sdk"
    }
    if (-not (Test-Path $ANDROID_SDK_ROOT)) {
        throw "Android SDK not found at $ANDROID_SDK_ROOT. Set ANDROID_HOME."
    }
    $env:ANDROID_HOME = $ANDROID_SDK_ROOT
    $env:ANDROID_SDK_ROOT = $ANDROID_SDK_ROOT

    & $FLUTTER_BIN config --android-sdk "$ANDROID_SDK_ROOT" | Out-Null

    $sdkEscaped = $ANDROID_SDK_ROOT.Replace("\", "\\")
    $flutterEscaped = $FLUTTER_SDK_DIR.Replace("\", "\\")
    @"
sdk.dir=$sdkEscaped
flutter.sdk=$flutterEscaped
flutter.buildMode=release
flutter.versionName=$APP_VERSION
flutter.versionCode=$APP_BUILD
"@ | Set-Content -Path $LOCAL_PROPS_PATH -Encoding UTF8

    Write-Host "[3/6] Android SDK: $ANDROID_SDK_ROOT" -ForegroundColor Green
} else {
    Write-Host "[2-3/6] Skipping Android SDK setup (-SkipAndroid)." -ForegroundColor DarkGray
}

New-Item -ItemType Directory -Path $DIST_DIR -Force | Out-Null

# 4. Dependencies, Tests, Android & Web Builds
Push-Location $APP_DIR
try {
    Write-Host "[4/6] Resolving Dart packages..." -ForegroundColor Yellow
    & $FLUTTER_BIN pub get
    if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed with exit code $LASTEXITCODE" }

    if (-not $SkipTests) {
        Write-Host "[5/6] Running Flutter tests..." -ForegroundColor Yellow
        & $FLUTTER_BIN test
        if ($LASTEXITCODE -ne 0) { throw "flutter test failed with exit code $LASTEXITCODE" }
    } else {
        Write-Host "[5/6] Skipping tests (-SkipTests)." -ForegroundColor DarkGray
    }

    Write-Host "[6/6] Building Release Artifacts..." -ForegroundColor Yellow
    if (-not $SkipAndroid) {
        & $FLUTTER_BIN build apk --release
        if ($LASTEXITCODE -ne 0) { throw "flutter build apk --release failed with exit code $LASTEXITCODE" }

        & $FLUTTER_BIN build apk --release --split-per-abi
        if ($LASTEXITCODE -ne 0) { throw "flutter build apk --release --split-per-abi failed with exit code $LASTEXITCODE" }
    }

    if (-not $SkipWeb) {
        & $FLUTTER_BIN build web --release --base-href $WebBaseHref
        if ($LASTEXITCODE -ne 0) { throw "flutter build web failed with exit code $LASTEXITCODE" }
    }
} finally {
    Pop-Location
}

$UNIVERSAL_DIST = Join-Path $DIST_DIR "Alchenne-$APP_VERSION.apk"
if (-not $SkipAndroid) {
    New-Item -ItemType Directory -Path $RELEASES_DIR -Force | Out-Null
    $APK_OUTPUT_DIR = Join-Path $APP_DIR "build\app\outputs\flutter-apk"
    $UNIVERSAL_BUILT = Join-Path $APK_OUTPUT_DIR "app-release.apk"

    if (-not (Test-Path $UNIVERSAL_BUILT)) {
        throw "Expected release APK not found at $UNIVERSAL_BUILT"
    }
    Copy-Item -Path $UNIVERSAL_BUILT -Destination $UNIVERSAL_DIST -Force

    $abiMap = @{
        "app-arm64-v8a-release.apk"   = "alchenne_app-arm64-v8a-release.apk"
        "app-armeabi-v7a-release.apk" = "alchenne_app-armeabi-v7a-release.apk"
        "app-x86_64-release.apk"      = "alchenne_app-x86_64-release.apk"
    }
    foreach ($srcName in $abiMap.Keys) {
        $srcPath = Join-Path $APK_OUTPUT_DIR $srcName
        if (Test-Path $srcPath) {
            Copy-Item -Path $srcPath -Destination (Join-Path $RELEASES_DIR $abiMap[$srcName]) -Force
        }
    }
}

$WEB_DIST = Join-Path $DIST_DIR "Alchenne-web"
$WEB_ZIP = Join-Path $DIST_DIR "Alchenne-$APP_VERSION-web.zip"
if (-not $SkipWeb) {
    $BUILT_WEB_DIR = Join-Path $APP_DIR "build\web"
    if (Test-Path $WEB_DIST) { Remove-Item -Path $WEB_DIST -Recurse -Force }
    New-Item -ItemType Directory -Path $WEB_DIST -Force | Out-Null
    Copy-Item -Path "$BUILT_WEB_DIR\*" -Destination $WEB_DIST -Recurse -Force

    $LAUNCH_PS1 = @'
param(
    [int]$Port = 8080,
    [switch]$NoBrowser
)

$ErrorActionPreference = "Stop"
$WebRoot = [System.IO.Path]::GetFullPath($PSScriptRoot)
$Url = "http://localhost:$Port/"

Write-Host "Serving Alchenne Web at $Url (Ctrl+C to stop)..." -ForegroundColor Cyan

if (-not $NoBrowser) {
    Start-Job -ScriptBlock {
        param($TargetUrl)
        Start-Sleep -Milliseconds 700
        Start-Process $TargetUrl
    } -ArgumentList $Url | Out-Null
}

$pyCmd = Get-Command "python" -ErrorAction SilentlyContinue
if (-not $pyCmd) { $pyCmd = Get-Command "py" -ErrorAction SilentlyContinue }
if ($pyCmd) {
    Push-Location $WebRoot
    try {
        if ($pyCmd.Name -eq "py") {
            & $pyCmd.Source -3 -m http.server $Port --bind 127.0.0.1
        } else {
            & $pyCmd.Source -m http.server $Port --bind 127.0.0.1
        }
    } finally {
        Pop-Location
    }
} else {
    throw "Python is required to run the local web server."
}
'@
    Set-Content -Path (Join-Path $WEB_DIST "launch.ps1") -Value $LAUNCH_PS1 -Encoding UTF8

    if (Test-Path $WEB_ZIP) { Remove-Item -Path $WEB_ZIP -Force }
    Compress-Archive -Path "$WEB_DIST\*" -DestinationPath $WEB_ZIP -Force
}

Write-Host ""
Write-Host "==================================================" -ForegroundColor Green
Write-Host "  [+] BUILD & PUBLISH COMPLETE!" -ForegroundColor Green
if (-not $SkipAndroid) {
    Write-Host "      Universal APK: $UNIVERSAL_DIST" -ForegroundColor Yellow
    Write-Host "      Split APKs:    $RELEASES_DIR" -ForegroundColor Yellow
}
if (-not $SkipWeb) {
    Write-Host "      Web HTML App:  $WEB_DIST\index.html (base-href: $WebBaseHref)" -ForegroundColor Yellow
    Write-Host "      Web Zip:       $WEB_ZIP" -ForegroundColor Yellow
}
Write-Host "==================================================" -ForegroundColor Green

if (-not $SkipAndroid -and $InstallToDevice) {
    $adbCmd = (Get-Command "adb" -ErrorAction SilentlyContinue).Source
    if (-not $adbCmd -and (Test-Path "$ANDROID_SDK_ROOT\platform-tools\adb.exe")) {
        $adbCmd = "$ANDROID_SDK_ROOT\platform-tools\adb.exe"
    }
    if ($adbCmd) {
        $connected = & $adbCmd devices | Select-String -Pattern "\sdevice$"
        if ($connected) {
            Write-Host "    [+] Installing $UNIVERSAL_DIST to connected device..." -ForegroundColor Cyan
            & $adbCmd install -r $UNIVERSAL_DIST
            if ($LASTEXITCODE -ne 0) { throw "adb install failed with exit code $LASTEXITCODE" }
            Write-Host "    [+] Installed successfully!" -ForegroundColor Green
        } else {
            Write-Host "    [!] -InstallToDevice specified, but no ADB device is connected." -ForegroundColor Yellow
        }
    }
}
