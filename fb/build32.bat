@echo off
rem =====================================================================
rem  build32.bat - compile XeGE examples with fbc32 (32-bit)   [ASCII only]
rem  SDK layout (relative to this file):
rem     inc\egefb.bi      binding header
rem     lib\32\*.a        libgraphics.a + libwinpthread.a
rem     examples\*.bas    samples
rem     bin\32\*.exe      output
rem  Usage:
rem     build32.bat                  build all examples
rem     build32.bat 01_hello.bas     build one
rem  FreeBASIC resolution order:
rem     1) env FBEGE_FBC_DIR   2) fbc32 on PATH   3) where /r D:\ProgramData
rem =====================================================================
setlocal enabledelayedexpansion
set "SDK=%~dp0"
set "FBC="

if defined FBEGE_FBC_DIR if exist "%FBEGE_FBC_DIR%\fbc32.exe" set "FBC=%FBEGE_FBC_DIR%\fbc32.exe"
if not defined FBC for /f "delims=" %%I in ('where fbc32.exe 2^>nul') do if not defined FBC set "FBC=%%I"
if not defined FBC for /f "delims=" %%I in ('where /r "D:\ProgramData" fbc32.exe 2^>nul') do if not defined FBC set "FBC=%%I"
if not defined FBC goto :nofbc

set "OUT=%SDK%bin\32"
if not exist "%OUT%" mkdir "%OUT%"
set "LIBS=-l graphics -l stdc++ -l winpthread -l gdiplus -l gdi32 -l imm32 -l ole32 -l oleaut32 -l uuid -l winmm -l msimg32 -l user32 -l kernel32"

if "%~1"=="" goto :all
call :build "%SDK%examples\%~nx1"
goto :done

:all
for %%f in ("%SDK%examples\*.bas") do call :build "%%f"

:done
echo All done. Output in %OUT%
endlocal
exit /b 0

:nofbc
echo [ERROR] fbc32.exe not found.
echo         set FBEGE_FBC_DIR to your FreeBASIC winlibs-gcc-9.3.0 dir,
echo         or put fbc32.exe on PATH.
exit /b 1

:build
set "SRC=%~f1"
set "NAME=%~n1"
if not exist "%SRC%" (echo [SKIP] not found: %SRC% & exit /b 0)
echo == building %NAME% ...
"%FBC%" -i "%SDK%inc" -p "%SDK%lib\32" "%SRC%" -x "%OUT%\%NAME%.exe" %LIBS%
if errorlevel 1 (echo [FAIL] %NAME% & exit /b 1)
echo [OK] %OUT%\%NAME%.exe
exit /b 0
