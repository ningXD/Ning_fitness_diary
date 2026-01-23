#!/usr/bin/env pwsh

# SQLite Database Sync Script for Flutter
$PACKAGE_NAME = "com.example.fitness_diary"
$DB_NAME = "fitness_diary.db"
$LOCAL_PATH = "./local_$DB_NAME"

Write-Host "=== Flutter SQLite Sync Tool ==="
Write-Host "Package: $PACKAGE_NAME"
Write-Host "DB Name: $DB_NAME"
Write-Host "Local: $LOCAL_PATH"
Write-Host "=" * 40

# Check ADB
try {
    adb version | Out-Null
    Write-Host "ADB: OK"
} catch {
    Write-Host "ADB: NOT FOUND"
    exit 1
}

# Check Device
try {
    $devices = adb devices | Where-Object { $_ -match "device$" }
    if (-not $devices) {
        Write-Host "Device: NOT CONNECTED"
        exit 1
    }
    Write-Host "Device: OK"
} catch {
    Write-Host "Device: ERROR"
    exit 1
}

Write-Host "\nOptions:"
Write-Host "1. Sync once"
Write-Host "2. Sync every 5 seconds"
Write-Host "3. Exit"

$choice = Read-Host "Enter choice (1-3)"

function Sync-Database {
    Write-Host "Syncing..." -NoNewline
    
    # Use run-as to copy the database file to a readable location
    adb shell "run-as $PACKAGE_NAME cat databases/$DB_NAME > /sdcard/tmp_$DB_NAME" 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Host " FAILED (Step 1)"
        return
    }
    
    # Copy from sdcard to local
    adb pull "/sdcard/tmp_$DB_NAME" "$LOCAL_PATH" 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Host " FAILED (Step 2)"
        return
    }
    
    # Clean up temporary file
    adb shell "rm /sdcard/tmp_$DB_NAME" 2>$null
    
    Write-Host " OK"
    Write-Host "Database saved to: $LOCAL_PATH"
}

if ($choice -eq "1") {
    Sync-Database
} elseif ($choice -eq "2") {
    Write-Host "Starting auto-sync every 5 seconds..."
    Write-Host "Press Ctrl+C to stop"
    try {
        while ($true) {
            Sync-Database
            Start-Sleep -Seconds 5
        }
    } catch [System.Management.Automation.KeyboardInterrupt] {
        Write-Host "\nAuto-sync stopped"
    }
} elseif ($choice -eq "3") {
    Write-Host "Exiting..."
    exit 0
} else {
    Write-Host "Invalid choice"
    exit 1
}
