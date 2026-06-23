# ==========================================
# WSA Ghost App Detector
# ==========================================

Write-Host "Connecting to WSA..." -ForegroundColor Cyan
# Capture both standard output and error streams
$connectionResult = adb connect 127.0.0.1:58526 2>&1

# Check if the connection was successful by checking the exit code and output
if ($LASTEXITCODE -ne 0 -or $connectionResult -match "cannot connect|failed to connect") {
    Write-Host "Failed to connect to WSA. Please ensure WSA is running and Developer Mode is enabled." -ForegroundColor Red
    Write-Host "ADB Response: $connectionResult" -ForegroundColor Red
    Read-Host -Prompt "`nPress Enter to close this window"
    exit # Stop the script
}

Write-Host "Gathering active Android packages via ADB..." -ForegroundColor Cyan
# Capture both standard output and error streams
$adbPackages = adb shell pm list packages 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to list packages. Is the ADB connection stable?" -ForegroundColor Red
    Write-Host "ADB Response: $adbPackages" -ForegroundColor Red
    Read-Host -Prompt "`nPress Enter to close this window"
    exit # Stop the script
}

$activePackages = @()
foreach ($line in $adbPackages) {
    # Isolate just the package name from the ADB output
    if ($line -match "package:(.+)") {
        $activePackages += $matches[1].Trim()
    }
}

Write-Host "Scanning Windows Registry for WSA entries..." -ForegroundColor Cyan
# Standard Windows registry paths for installed programs
$registryPaths = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
)

$ghostsFound = 0

foreach ($path in $registryPaths) {
    Get-ChildItem $path -ErrorAction SilentlyContinue | ForEach-Object {
        $uninstallString = (Get-ItemProperty $_.PSPath -Name "UninstallString" -ErrorAction SilentlyContinue).UninstallString
        $displayName = (Get-ItemProperty $_.PSPath -Name "DisplayName" -ErrorAction SilentlyContinue).DisplayName
        
        # Check if the registry key belongs to WSA by looking for the uninstaller string
        if ($uninstallString -match "WsaClient\.exe.*/uninstall\s+(.+)") {
            
            # Extract the Android package name from the UninstallString
            $registryPackageName = $matches[1].Trim()
            
            # The Cross-Reference: Is it missing from the Android subsystem?
            if ($activePackages -notcontains $registryPackageName) {
                Write-Host "`n👻 GHOST APP DETECTED: $displayName" -ForegroundColor Red
                Write-Host "   - Package Name: $registryPackageName"
                Write-Host "   - Registry Path: $($_.PSPath)"
                $ghostsFound++
            }
        }
    }
}

if ($ghostsFound -eq 0) {
    Write-Host "`nScan Complete. No ghost apps found. Your system is clean!" -ForegroundColor Green
} else {
    Write-Host "`nScan Complete. Found $ghostsFound ghost app(s)." -ForegroundColor Yellow
}
Read-Host -Prompt "`nPress Enter to close this window"