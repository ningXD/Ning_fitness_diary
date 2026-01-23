#!/usr/bin/env pwsh

# Final SQLite Database Sync Script for Flutter
# This script reliably extracts the database from Flutter app

$PACKAGE_NAME = "com.example.fitness_diary"
$DB_NAME = "fitness_diary.db"
$LOCAL_PATH = "./local_$DB_NAME"
$TEMP_PATH = "/data/local/tmp/"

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
    Write-Host "ERROR: ADB is not found. Please install ADB and add to PATH."
    exit 1
}

# Check Device
try {
    $devices = adb devices | Where-Object { $_ -match "device$" }
    if (-not $devices) {
        Write-Host "ERROR: No device connected. Please connect a device or emulator."
        exit 1
    }
    Write-Host "Device: OK"
} catch {
    Write-Host "ERROR: Failed to check device connection."
    exit 1
}

# Force remove existing file if it exists
if (Test-Path $LOCAL_PATH) {
    try {
        Remove-Item -Force $LOCAL_PATH
        Write-Host "Removed existing file: $LOCAL_PATH"
    } catch {
        Write-Host "WARNING: Failed to remove existing file: $_"
    }
}

# Step 1: Use run-as to create a temporary copy with readable permissions
Write-Host "Step 1: Creating temporary copy of database..."
try {
    # Use run-as to copy the database to /data/local/tmp/
    $cmd1 = "run-as $PACKAGE_NAME cp databases/$DB_NAME $TEMP_PATH$DB_NAME"
    adb shell $cmd1 2>$null
    
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to copy database to tmp directory"
    }
    Write-Host "✓ Database copied to tmp directory"
    
    # Step 2: Change permissions to make it readable
    $cmd2 = "chmod 666 $TEMP_PATH$DB_NAME"
    adb shell $cmd2 2>$null
    Write-Host "✓ Changed permissions for tmp file"
    
    # Step 3: Pull the file to local machine
    Write-Host "Step 2: Pulling database to local machine..."
    adb pull "$TEMP_PATH$DB_NAME" "$LOCAL_PATH" 2>$null
    
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to pull database from device"
    }
    Write-Host "✓ Database pulled to local machine"
    
    # Step 4: Clean up temporary file
    $cmd3 = "rm $TEMP_PATH$DB_NAME"
    adb shell $cmd3 2>$null
    Write-Host "✓ Cleaned up temporary file"
    
    # Verify file size and integrity
    $file = Get-Item $LOCAL_PATH
    if ($file.Length -gt 0) {
        Write-Host "\n🎉 Sync successful!"
        Write-Host "File: $LOCAL_PATH"
        Write-Host "Size: ${file.Length} bytes"
        Write-Host "\n📋 Instructions:"
        Write-Host "1. Open DB Browser for SQLite"
        Write-Host "2. Click 'Open Database'"
        Write-Host "3. Select: $LOCAL_PATH"
        Write-Host "4. Go to 'Browse Data' tab"
        Write-Host "5. Select 'accounts' table to view your data"
    } else {
        Write-Host "\n❌ Sync failed: Empty file created"
        Write-Host "Possible reasons:"
        Write-Host "- App is not running"
        Write-Host "- Database has not been created yet"
        Write-Host "- Permission issues on device"
    }
    
} catch {
    Write-Host "\n❌ Sync failed: $_"
    Write-Host "\n🔧 Troubleshooting:"
    Write-Host "1. Make sure the app is running on the device"
    Write-Host "2. Check if the device is properly connected"
    Write-Host "3. Try restarting the adb server: adb kill-server && adb start-server"
    Write-Host "4. Ensure you have proper permissions"
}
