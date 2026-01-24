@echo off
setlocal enabledelayedexpansion

REM SQLite Database Sync Script for Flutter
set "PACKAGE_NAME=com.example.fitness_diary"
set "DB_NAME=fitness_diary.db"
set "LOCAL_PATH=local_%DB_NAME%"

echo === Flutter SQLite Sync Tool ===
echo Package: %PACKAGE_NAME%
echo DB Name: %DB_NAME%
echo Local: %LOCAL_PATH%
echo =================================

REM Check ADB
echo Checking ADB...
adb version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: ADB is not found. Please install ADB and add to PATH.
    pause
    exit /b 1
)
echo ADB: OK

REM Check Device
echo Checking Device...
adb devices | findstr /r "device$" >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: No device connected. Please connect a device or emulator.
    pause
    exit /b 1
)
echo Device: OK

REM Force remove existing file if it exists
echo Removing existing file if exists...
if exist "%LOCAL_PATH%" (
    del /f /q "%LOCAL_PATH%" >nul 2>&1
    if %errorlevel% equ 0 (
        echo Removed existing file: %LOCAL_PATH%
    ) else (
        echo WARNING: Failed to remove existing file.
    )
)

REM Step 1: Use adb exec-out to transfer binary file
echo Transferring database...
adb exec-out "run-as %PACKAGE_NAME% cat databases/%DB_NAME%" > "%LOCAL_PATH%" 2>nul

if %errorlevel% neq 0 (
    echo ERROR: Failed to transfer database.
    echo Troubleshooting:
    echo 1. Make sure the app is running
    echo 2. Check device connection
    echo 3. Restart ADB: adb kill-server && adb start-server
    pause
    exit /b 1
)

REM Check file size
for %%A in ("%LOCAL_PATH%") do set "FILE_SIZE=%%~zA"

if %FILE_SIZE% leq 0 (
    echo ERROR: Transfer failed - Empty file created.
    pause
    exit /b 1
)

echo SUCCESS: Database transferred!
echo File: %LOCAL_PATH%
echo Size: %FILE_SIZE% bytes

REM Provide instructions
echo.
echo Instructions:
echo 1. Open DB Browser for SQLite
echo 2. Click 'Open Database'
echo 3. Select: %LOCAL_PATH%
echo 4. Edit your data (delete accounts, etc.)
echo 5. Save changes

echo.
echo Do you want to push local changes back to device? (y/n): 
set /p choice=""
if /i "%choice%" == "y" (
    echo.
    echo Pushing local changes back to device...
    
    REM Force stop the app to release database lock
    adb shell am force-stop %PACKAGE_NAME% >nul 2>&1
    
    REM Push the modified database file back to device
    adb push "%LOCAL_PATH%" /data/data/%PACKAGE_NAME%/databases/%DB_NAME% 2>nul
    
    if %errorlevel% equ 0 (
        echo SUCCESS: Database pushed back to device!
        echo You can now restart the app to see changes.
    ) else (
        echo ERROR: Failed to push database back to device.
        echo Make sure you have proper permissions.
    )
) else (
    echo No changes pushed to device.
)

echo.
echo Press any key to exit...
pause >nul
