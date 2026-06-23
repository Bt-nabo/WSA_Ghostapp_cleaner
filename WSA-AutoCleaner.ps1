# ==========================================
# WSA Unified Auto-Ghost Detector & Cleaner
# ==========================================

Clear-Host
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

# Array to store found ghost apps automatically
$ghostApps = @()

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
                # Store the ghost app properties dynamically instead of just displaying them
                $ghostApps += [PSCustomObject]@{
                    AppName     = $displayName
                    PackageName = $registryPackageName
                    RegPath     = $_.PSPath
                }
            }
        }
    }
}

# ==========================================
# AUTOMATED CLEANING SECTION
# ==========================================
if ($ghostApps.Count -eq 0) {
    Write-Host "`n[+] Scan Complete. No ghost apps found. Your system is perfectly clean!" -ForegroundColor Green
} else {
    Write-Host "`n[*] Found $($ghostApps.Count) ghost app(s). Starting automatic cleanup...`n" -ForegroundColor Yellow
    
    foreach ($ghost in $ghostApps) {
        Write-Host "[-] Wiping: $($ghost.AppName) ($($ghost.PackageName))" -ForegroundColor Magenta
        
        # 1. Android File System Purge
        Write-Host "   -> Removing Android database remnants..."
        adb shell pm uninstall -k --user 0 $($ghost.PackageName) 2>&1 | Out-Null
        
        # 2. Windows Start Menu Cleanup
        Write-Host "   -> Removing Start Menu shortcuts..."
        $userStartMenu = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\$($ghost.AppName).lnk"
        $systemStartMenu = "$env:ALLUSERSPROFILE\Microsoft\Windows\Start Menu\Programs\$($ghost.AppName).lnk"
        if (Test-Path $userStartMenu) { Remove-Item $userStartMenu -Force }
        if (Test-Path $systemStartMenu) { Remove-Item $systemStartMenu -Force }
        
        # 3. Windows Registry Deletion
        Write-Host "   -> Deleting Registry configuration key..."
        Remove-Item $($ghost.RegPath) -Recurse -Force
    }
    
    # 4. Flush the WSA Database memory cache
    Write-Host "`n[*] Resetting Windows Interface Memory..." -ForegroundColor Cyan
    Stop-Process -Name "WsaClient" -Force -ErrorAction SilentlyContinue
    
    Write-Host "`n[SUCCESS] All ghost entries completely purged from your system!" -ForegroundColor Green
}

Read-Host -Prompt "`nPress Enter to close this window"