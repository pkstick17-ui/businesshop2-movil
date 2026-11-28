@echo off
rem ============================================================
rem  Abre el proyecto BusinessSHOP en Android Studio (Windows).
rem  Doble clic a este archivo.
rem ============================================================
cd /d "%~dp0"

where flutter >nul 2>nul
if errorlevel 1 goto sinflutter
echo Preparando el proyecto con Flutter...
call flutter create --platforms=android --project-name businesshop --org com.example .
call flutter pub get
goto buscarstudio

:sinflutter
echo [Aviso] No encontre el comando flutter en el PATH.
echo Android Studio te pedira configurar la ruta de Flutter al abrir.

:buscarstudio
set "STUDIO="
if exist "%ProgramFiles%\Android\Android Studio\bin\studio64.exe" set "STUDIO=%ProgramFiles%\Android\Android Studio\bin\studio64.exe"
if not defined STUDIO if exist "%LOCALAPPDATA%\Programs\Android Studio\bin\studio64.exe" set "STUDIO=%LOCALAPPDATA%\Programs\Android Studio\bin\studio64.exe"
if not defined STUDIO for /f "delims=" %%i in ('where studio64 2^>nul') do set "STUDIO=%%i"
if not defined STUDIO goto nostudio

echo Abriendo Android Studio...
start "" "%STUDIO%" "%CD%"
exit /b 0

:nostudio
echo.
echo No encontre Android Studio.
echo Abrelo tu mismo y usa File - Open - y elige esta carpeta:
echo "%CD%"
pause
exit /b 1
