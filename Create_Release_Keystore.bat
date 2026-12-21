@echo off
echo ====================================================================
echo  FuseBlock - Create Google Play Release Keystore (KEEP THIS SAFE!)
echo ====================================================================
echo Choose a strong password and BACK UP keys\fuseblock_release.keystore
echo to Google Drive or another safe place. Losing it prevents updates!
echo.
"C:\Users\danie\Downloads\jdk-17\jdk-17.0.21.1+2\bin\keytool.exe" -genkey -v -keystore "C:\Users\danie\.gemini\antigravity\scratch\fuseblock\keys\fuseblock_release.keystore" -alias fuseblock -keyalg RSA -keysize 2048 -validity 10000
echo.
pause
