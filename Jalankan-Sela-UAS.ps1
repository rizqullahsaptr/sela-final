param([switch]$LayoutOnly, [switch]$ConfigureGooglePlaces)

$ErrorActionPreference = 'Stop'

$avd = 'Medium_Phone'
$appId = 'com.rizqullahsaptr.sela.uas'
$activity = "$appId/com.rizqullahsaptr.sela.MainActivity"
$progres2 = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Progres_2_Debug.apk'
$direktori = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Direktori_Cepat_Debug.apk'
$detailKatalog = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Detail_Katalog_Debug.apk'
$beranda = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Terakota_Debug.apk'
$headerKontras = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Header_Kontras_Debug.apk'
$terakotaMuda = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Terakota_Muda_Debug.apk'
$statusKatalog = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Status_Katalog_Debug.apk'
$petaProfil = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Peta_Profil_Debug.apk'
$portofolio = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Portofolio_Debug.apk'
$informasiTempat = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Informasi_Tempat_Debug.apk'
$fotoTempat = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Foto_Tempat_Debug.apk'
$katalogIlustrasi = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Katalog_Ilustrasi_Debug.apk'
$progres4 = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Progres_4_Debug.apk'
$progres4KatalogPenuh = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Progres_4_Katalog_Penuh_Debug.apk'
$fotoPribadi = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Foto_Pribadi_Debug.apk'
$fotoGoogle = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Foto_Google_Debug.apk'
$fotoWikimedia = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Foto_Wikimedia_Debug.apk'
$petaKawasan = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Peta_Kawasan_Debug.apk'
$hasilFilter = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Hasil_Filter_Debug.apk'
$auditLokasi = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Audit_Lokasi_Debug.apk'
$demoRating = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Pratinjau_Rating_Debug.apk'
$demoRatingVariasi = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Pratinjau_Rating_Variasi_Debug.apk'
$demoRatingSumber = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Rating_Bersumber_Debug.apk'
$ratingLengkap = Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Rating_Lengkap_Debug.apk'
$apk = if (Test-Path -LiteralPath $ratingLengkap -PathType Leaf) {
    $ratingLengkap
} elseif (Test-Path -LiteralPath $demoRatingSumber -PathType Leaf) {
    $demoRatingSumber
} elseif (Test-Path -LiteralPath $demoRatingVariasi -PathType Leaf) {
    $demoRatingVariasi
} elseif (Test-Path -LiteralPath $demoRating -PathType Leaf) {
    $demoRating
} elseif (Test-Path -LiteralPath $auditLokasi -PathType Leaf) {
    $auditLokasi
} elseif (Test-Path -LiteralPath $hasilFilter -PathType Leaf) {
    $hasilFilter
} elseif (Test-Path -LiteralPath $petaKawasan -PathType Leaf) {
    $petaKawasan
} elseif (Test-Path -LiteralPath $fotoWikimedia -PathType Leaf) {
    $fotoWikimedia
} elseif (Test-Path -LiteralPath $fotoGoogle -PathType Leaf) {
    $fotoGoogle
} elseif (Test-Path -LiteralPath $fotoPribadi -PathType Leaf) {
    $fotoPribadi
} elseif (Test-Path -LiteralPath $progres4KatalogPenuh -PathType Leaf) {
    $progres4KatalogPenuh
} elseif (Test-Path -LiteralPath $progres4 -PathType Leaf) {
    $progres4
} elseif (Test-Path -LiteralPath $katalogIlustrasi -PathType Leaf) {
    $katalogIlustrasi
} elseif (Test-Path -LiteralPath $fotoTempat -PathType Leaf) {
    $fotoTempat
} elseif (Test-Path -LiteralPath $informasiTempat -PathType Leaf) {
    $informasiTempat
} elseif (Test-Path -LiteralPath $portofolio -PathType Leaf) {
    $portofolio
} elseif (Test-Path -LiteralPath $petaProfil -PathType Leaf) {
    $petaProfil
} elseif (Test-Path -LiteralPath $statusKatalog -PathType Leaf) {
    $statusKatalog
} elseif (Test-Path -LiteralPath $terakotaMuda -PathType Leaf) {
    $terakotaMuda
} elseif (Test-Path -LiteralPath $headerKontras -PathType Leaf) {
    $headerKontras
} elseif (Test-Path -LiteralPath $beranda -PathType Leaf) {
    $beranda
} elseif (Test-Path -LiteralPath $detailKatalog -PathType Leaf) {
    $detailKatalog
} elseif (Test-Path -LiteralPath $direktori -PathType Leaf) {
    $direktori
} elseif (Test-Path -LiteralPath $progres2 -PathType Leaf) {
    $progres2
} else {
    Join-Path $PSScriptRoot 'APK_HASIL\Sela_UAS_Progress_Debug.apk'
}
$useProgres4Api = $apk -in @($progres4, $progres4KatalogPenuh, $fotoPribadi, $fotoGoogle, $fotoWikimedia, $petaKawasan, $hasilFilter, $auditLokasi, $demoRating, $demoRatingVariasi, $demoRatingSumber, $ratingLengkap)
$useApi = $useProgres4Api -or $apk -in @($katalogIlustrasi, $fotoTempat, $informasiTempat, $portofolio, $petaProfil, $statusKatalog, $terakotaMuda, $headerKontras, $beranda, $detailKatalog, $direktori, $progres2)
$apiPort = if ($useProgres4Api) { 8733 } else { 8732 }
$apiVersion = if ($useProgres4Api) { 'progres-4' } else { 'progres-2' }
$placesKeyPath = Join-Path $env:LOCALAPPDATA 'Sela\google-places-key.xml'

function Set-SelaPlacesKey {
    $secret = Read-Host 'Tempel API key Places API (New) lalu tekan Enter' -AsSecureString
    if ($secret.Length -eq 0) { throw 'API key belum diisi.' }
    $directory = Split-Path -Parent $placesKeyPath
    New-Item -Path $directory -ItemType Directory -Force | Out-Null
    $secret | Export-Clixml -LiteralPath $placesKeyPath
    Write-Host 'API key disimpan secara terenkripsi untuk akun Windows ini.'
}

function Stop-SelaApiForConfiguration {
    if (-not (Test-SelaApi)) { return }
    $listener = Get-NetTCPConnection -State Listen -LocalPort $apiPort |
        Where-Object { $_.LocalAddress -eq '127.0.0.1' } |
        Select-Object -First 1
    if (-not $listener) { throw 'Proses REST API Sela tidak ditemukan.' }
    $process = Get-CimInstance Win32_Process -Filter "ProcessId=$($listener.OwningProcess)"
    if ($process.Name -ne 'node.exe' -or $process.CommandLine -notmatch 'api[/\\]server\.mjs') {
        throw 'Port REST API dipakai proses lain. Konfigurasi API key sudah disimpan.'
    }
    Stop-Process -Id $listener.OwningProcess -ErrorAction Stop
    Wait-Process -Id $listener.OwningProcess -Timeout 5 -ErrorAction SilentlyContinue
}

function Test-SelaApi {
    try {
        $result = Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 -Uri "http://127.0.0.1:$apiPort/places"
        return $result.Headers['X-Sela-Catalog'] -eq $apiVersion
    } catch {
        return $false
    }
}

function Start-SelaApi {
    if (Test-SelaApi) { return }
    $node = Get-Command node.exe -ErrorAction SilentlyContinue
    if (-not $node) { throw 'Node.js tidak ditemukan. REST API demo belum dijalankan.' }

    Write-Host 'Menjalankan REST API Sela di localhost...'
    $serverArgs = if ($useProgres4Api) { @('api/server.mjs', '--progress4') } else { @('api/server.mjs') }
    $previousKey = $env:GOOGLE_PLACES_API_KEY
    try {
        if (($ConfigureGooglePlaces -or -not $previousKey) -and
            (Test-Path -LiteralPath $placesKeyPath -PathType Leaf)) {
            $secret = Import-Clixml -LiteralPath $placesKeyPath
            $env:GOOGLE_PLACES_API_KEY = [pscredential]::new('sela', $secret).GetNetworkCredential().Password
        }
        $server = Start-Process -FilePath $node.Source -ArgumentList $serverArgs `
            -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -PassThru
    } finally {
        $env:GOOGLE_PLACES_API_KEY = $previousKey
    }
    for ($attempt = 0; $attempt -lt 10; $attempt++) {
        if (Test-SelaApi) { return }
        if ($server.HasExited) { break }
        Start-Sleep -Milliseconds 400
    }
    throw "REST API Sela belum siap di localhost:$apiPort. Cek Node.js, data katalog, atau port yang sedang dipakai."
}

function Set-SelaStartupGeometry {
    $avdHome = $env:ANDROID_AVD_HOME
    if (-not $avdHome) {
        $androidHome = $env:ANDROID_USER_HOME
        if (-not $androidHome) { $androidHome = Join-Path $env:USERPROFILE '.android' }
        $avdHome = Join-Path $androidHome 'avd'
    }
    $ini = Join-Path $avdHome "$avd.avd\emulator-user.ini"
    if (-not (Test-Path -LiteralPath $ini -PathType Leaf)) { return }

    Add-Type -AssemblyName System.Windows.Forms
    $area = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $position = @{
        x = $area.Left + [math]::Max(0, [int](($area.Width - 350) / 2))
        y = $area.Top + 40
        scale = '0.280000'
    }
    $original = [IO.File]::ReadAllText($ini)
    $updated = $original
    foreach ($key in $position.Keys) {
        $pattern = "(?m)^window\.$key\s*=[^\r\n]*"
        if ([regex]::Matches($updated, $pattern).Count -eq 1) {
            $updated = [regex]::Replace($updated, $pattern, "window.$key = $($position[$key])")
        }
    }
    if ($updated -eq $original) { return }

    $backup = "$ini.before-sela-window-layout"
    if (-not (Test-Path -LiteralPath $backup)) {
        Copy-Item -LiteralPath $ini -Destination $backup
    }
    [IO.File]::WriteAllText($ini, $updated, [Text.UTF8Encoding]::new($false))
}

function Center-SelaWindow {
    $window = Get-Process -Name qemu-system-x86_64,emulator -ErrorAction SilentlyContinue |
        Where-Object { $_.MainWindowTitle -like "Android Emulator - ${avd}:*" } |
        Select-Object -First 1
    if (-not $window -or $window.MainWindowHandle -eq 0) { return $false }

    if (-not ('SelaEmulatorWindow' -as [type])) {
        Add-Type -AssemblyName System.Windows.Forms
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class SelaEmulatorWindow {
    [StructLayout(LayoutKind.Sequential)]
    public struct Rect { public int Left, Top, Right, Bottom; }

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr window, out Rect rect);

    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(
        IntPtr window, IntPtr after, int x, int y, int width, int height, uint flags);
}
'@
    }

    $handle = $window.MainWindowHandle
    $rect = New-Object 'SelaEmulatorWindow+Rect'
    if (-not [SelaEmulatorWindow]::GetWindowRect($handle, [ref]$rect)) { return $false }

    $area = [System.Windows.Forms.Screen]::FromHandle($handle).WorkingArea
    $width = $rect.Right - $rect.Left
    $height = $rect.Bottom - $rect.Top
    if ($width -le 0 -or $height -le 0) { return $false }

    $scale = [math]::Min(1, [math]::Min(($area.Width - 24) / $width, ($area.Height - 24) / $height))
    $width = [int]($width * $scale)
    $height = [int]($height * $scale)
    $x = $area.Left + [int](($area.Width - $width) / 2)
    $y = $area.Top + [int](($area.Height - $height) / 2)
    if ($scale -eq 1 -and [math]::Abs($rect.Left - $x) -le 1 -and
        [math]::Abs($rect.Top - $y) -le 1) { return $true }

    $flags = 0x0014 # Keep the window's current stacking order and focus.
    return [SelaEmulatorWindow]::SetWindowPos($handle, [IntPtr]::Zero, $x, $y, $width, $height, $flags)
}

try {
    if ($ConfigureGooglePlaces) {
        Set-SelaPlacesKey
        Stop-SelaApiForConfiguration
    }
    if ($LayoutOnly) {
        if (-not (Center-SelaWindow)) { throw 'Jendela Medium Phone tidak ditemukan.' }
        exit 0
    }

    $sdkPaths = @($env:ANDROID_SDK_ROOT, $env:ANDROID_HOME, 'C:\Android\Sdk')
    if ($env:LOCALAPPDATA) {
        $sdkPaths += Join-Path $env:LOCALAPPDATA 'Android\Sdk'
    }
    $sdk = $sdkPaths | Where-Object {
        $_ -and (Test-Path -LiteralPath (Join-Path $_ 'platform-tools\adb.exe')) -and
        (Test-Path -LiteralPath (Join-Path $_ 'emulator\emulator.exe'))
    } | Select-Object -First 1

    if (-not $sdk) { throw 'Android SDK dan emulator tidak ditemukan.' }
    if (-not (Test-Path -LiteralPath $apk -PathType Leaf)) {
        throw "APK demo tidak ditemukan: $apk"
    }
    if ($useApi) { Start-SelaApi }

    $adb = Join-Path $sdk 'platform-tools\adb.exe'
    $emulator = Join-Path $sdk 'emulator\emulator.exe'

    function Find-SelaEmulator {
        foreach ($line in (& $adb devices)) {
            if ($line -notmatch '^(emulator-\d+)\s+device\s*$') { continue }
            $candidate = $Matches[1]
            $name = (& $adb -s $candidate emu avd name | Select-Object -First 1)
            if ($name -and $name.Trim() -eq $avd) { return $candidate }
        }
    }

    & $adb start-server
    if ($LASTEXITCODE -ne 0) { throw 'ADB gagal dijalankan.' }

    $serial = Find-SelaEmulator
    if (-not $serial) {
        $running = Get-CimInstance Win32_Process -Filter "Name='emulator.exe' OR Name='qemu-system-x86_64.exe'" |
            Where-Object { $_.CommandLine -match '(?:^|\s)(?:-avd\s+"?Medium_Phone"?|@Medium_Phone)(?:\s|$)' }
        if (-not $running) {
            if ($avd -notin (& $emulator -list-avds)) {
                throw 'AVD Medium_Phone tidak ditemukan di Android Studio.'
            }

            Set-SelaStartupGeometry
            Write-Host 'Membuka emulator Medium Phone...'
            $started = Start-Process -FilePath $emulator -WindowStyle Normal -PassThru -ArgumentList @(
                '-avd', $avd, '-gpu', 'host', '-feature', '-Vulkan', '-no-snapshot'
            )
        } else {
            Write-Host 'Medium Phone sudah mulai dinyalakan.'
        }
    } else {
        Write-Host 'Memakai Medium Phone yang sudah terbuka.'
    }

    Write-Host 'Menunggu Android siap...'
    $deadline = (Get-Date).AddMinutes(3)
    do {
        $null = Center-SelaWindow
        $serial = Find-SelaEmulator
        if ($serial) {
            $boot = (& $adb -s $serial shell getprop sys.boot_completed) -join ''
            if ($boot.Trim() -eq '1') { break }
        }
        if ($started -and $started.HasExited -and $started.ExitCode -ne 0) {
            throw "Emulator berhenti saat dibuka (kode $($started.ExitCode))."
        }
        Start-Sleep -Seconds 2
    } while ((Get-Date) -lt $deadline)

    if (-not $serial -or $boot.Trim() -ne '1') {
        throw 'Medium Phone belum siap setelah 3 menit.'
    }

    Write-Host 'Memasang APK demo Sela UAS...'
    & $adb -s $serial install -r $apk
    if ($LASTEXITCODE -ne 0) { throw 'APK demo gagal dipasang.' }

    & $adb -s $serial shell input keyevent KEYCODE_WAKEUP
    & $adb -s $serial shell wm dismiss-keyguard
    $appIsActive = $false
    $appPattern = [regex]::Escape($appId)
    for ($attempt = 0; $attempt -lt 3; $attempt++) {
        # FLAG_ACTIVITY_NEW_TASK | FLAG_ACTIVITY_CLEAR_TASK, without force-stopping scheduled alarms.
        $launch = & $adb -s $serial shell am start -W -f 0x10008000 -n $activity
        if ($LASTEXITCODE -eq 0 -and ($launch -match '^Status:\s+ok\s*$')) {
            $activities = & $adb -s $serial shell dumpsys activity activities
            $appIsActive = [bool]($activities -match "(topResumedActivity|mResumedActivity).*\b$appPattern/")
            if ($appIsActive) { break }
        }
        Start-Sleep -Seconds 2
    }
    $launch | Write-Host
    if (-not $appIsActive) {
        throw 'Sela UAS gagal dibuka di Medium Phone.'
    }
    $null = Center-SelaWindow
    Write-Host 'Sela UAS sudah terbuka.'
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
