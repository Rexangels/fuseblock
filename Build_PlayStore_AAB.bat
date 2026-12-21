@echo off
setlocal
set PROJ=C:\Users\danie\.gemini\antigravity\scratch\fuseblock
set KS=%PROJ%\keys\fuseblock_release.keystore
set JAVA_HOME=C:\Users\danie\Downloads\jdk-17\jdk-17.0.21.1+2
set ANDROID_HOME=C:\Users\danie\AppData\Local\Android\Sdk
set PATH=%JAVA_HOME%\bin;%PATH%

if not exist "%KS%" (
    echo Release keystore not found yet!
    echo Please run Create_Release_Keystore.bat first, then run this script again.
    pause
    exit /b 1
)

echo ====================================================================
echo  FuseBlock - Build Signed Google Play App Bundle (.aab)
echo ====================================================================
set /p KSPASS=Enter your fuseblock_release.keystore password: 
set GODOT_ANDROID_KEYSTORE_RELEASE_PATH=%KS%
set GODOT_ANDROID_KEYSTORE_RELEASE_USER=fuseblock
set GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=%KSPASS%

echo.
echo Building builds\FuseBlock-release.aab ...
"C:\Users\danie\Downloads\Godot_v4.7\Godot_v4.7-stable_win64_console.exe" --headless --path "%PROJ%" --export-release "Android Play Store AAB" "%PROJ%\builds\FuseBlock-release.aab"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo SUCCESS! Upload builds\FuseBlock-release.aab to Google Play Console!
) else (
    echo.
    echo Build failed with code %ERRORLEVEL%. Check password or output above.
)
pause
