@echo off
echo Building FuseBlock Android Debug APK...
set JAVA_HOME=C:\Users\danie\Downloads\jdk-17\jdk-17.0.21.1+2
set PATH=%JAVA_HOME%\bin;%PATH%
"C:\Users\danie\Downloads\Godot_v4.7\Godot_v4.7-stable_win64_console.exe" --headless --path "C:\Users\danie\.gemini\antigravity\scratch\fuseblock" --export-debug "Android Debug APK" "C:\Users\danie\.gemini\antigravity\scratch\fuseblock\builds\FuseBlock-debug.apk"
if %ERRORLEVEL% EQU 0 (
    echo.
    echo SUCCESS! APK saved to builds\FuseBlock-debug.apk
) else (
    echo.
    echo Export failed with error %ERRORLEVEL%.
)
pause
