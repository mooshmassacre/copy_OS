@echo off
setlocal EnableExtensions DisableDelayedExpansion
title COPY_OS
rem SPDX-License-Identifier: MIT
rem Copyright (c) 2026 @moosmassacre ^<mooshmassacre@mail.com^>
rem
rem Opens copy_OS.py. If this computer does not have the latest Python, installs
rem it from python.org for the current user first. PATH is not changed.

rem Installed when no Python exists and the latest version cannot be obtained.
set "FALLBACK=3.15.3"
set "CURL=%SystemRoot%\System32\curl.exe"

rem pushd supports local folders, spaces, and UNC network paths.
pushd "%~dp0" >nul 2>&1
if errorlevel 1 goto folder_error

if not exist "copy_OS.py" goto script_missing
set "PYTHONUTF8=1"
set "PYTHONIOENCODING=utf-8"
chcp 65001 >nul 2>&1

echo Checking Python...
call :get_latest
if not defined LATEST goto latest_unknown
call :find_python %LATEST%
if defined PYCMD goto run

echo The latest Python, %LATEST%, is not installed on this computer.
call :install_python %LATEST%
call :find_python %LATEST%
if defined PYCMD goto run
echo Python %LATEST% could not be installed.
goto use_existing

:latest_unknown
echo Could not check for the latest Python. Is this computer online?

:use_existing
call :find_python 3.9.0
if not defined PYCMD goto use_fallback
echo Continuing with the Python already on this computer.
goto run

:use_fallback
if "%LATEST%"=="%FALLBACK%" goto python_missing
call :install_python %FALLBACK%
call :find_python 3.9.0
if defined PYCMD goto run

:python_missing
echo.
echo COPY_OS needs Python, and it could not be installed automatically.
echo 1. Check your internet connection and double-click this file again.
echo 2. If it still fails, install Python yourself from:
echo    https://www.python.org/downloads/windows/
echo    Then double-click this file again.
goto failed

:run
%PYCMD% "copy_OS.py"
set "COPY_OS_EXIT=%ERRORLEVEL%"
popd
if "%COPY_OS_EXIT%"=="0" exit /b 0
echo.
echo COPY_OS exited with code %COPY_OS_EXIT%.
pause
exit /b %COPY_OS_EXIT%

:script_missing
echo Could not find copy_OS.py in this folder:
echo "%~dp0"
echo.
echo 1. Right-click copy_OS.zip and choose Extract All.
echo 2. Move start_copy_OS_WINDOWS.bat into the extracted folder, next to copy_OS.py.
echo 3. Double-click start_copy_OS_WINDOWS.bat again.
:failed
popd
pause
exit /b 1

:folder_error
echo Could not open the folder containing this launcher.
echo Check that the drive or network location is available.
pause
exit /b 1

rem ---------------------------------------------------------------------------
rem Sets LATEST, such as 3.15.3. python.org redirects its "latest" address to a
rem page named after the version without dots, such as python-3153.
:get_latest
set "LATEST="
set "REL="
if not exist "%CURL%" exit /b 0
for /f "delims=" %%U in ('%CURL% -s -m 10 -o NUL -w "%%{redirect_url}" https://www.python.org/downloads/latest/python3/') do set "REL=%%U"
if not defined REL exit /b 0
set "REL=%REL:*/python-=%"
set "REL=%REL:/=%"
if "%REL:~3%"=="" exit /b 0
if not "%REL:~0,1%"=="3" exit /b 0
for /f "delims=0123456789" %%A in ("%REL%") do exit /b 0
set "LATEST=%REL:~0,1%.%REL:~1,2%.%REL:~3%"
exit /b 0

rem ---------------------------------------------------------------------------
rem Sets PYCMD to a working Python of at least the given version.
:find_python
set "PYCMD="
set "WANTED=%~1"
set "WANTED=%WANTED:.=,%"
call :try_python py -3
call :try_python python
call :try_python python3
for /d %%D in ("%LocalAppData%\Programs\Python\Python3*") do call :try_python "%%D\python.exe"
for /d %%D in ("%ProgramFiles%\Python3*") do call :try_python "%%D\python.exe"
exit /b 0

:try_python
if defined PYCMD exit /b 0
%* -c "import sys; sys.exit(0 if sys.version_info[:3] >= (%WANTED%) else 1)" >nul 2>&1 && set "PYCMD=%*"
exit /b 0

rem ---------------------------------------------------------------------------
rem Downloads the official installer, checks its signature and runs it.
:install_python
set "ARCH=%PROCESSOR_ARCHITECTURE%"
if defined PROCESSOR_ARCHITEW6432 set "ARCH=%PROCESSOR_ARCHITEW6432%"
set "SUFFIX="
if /i "%ARCH%"=="AMD64" set "SUFFIX=-amd64"
if /i "%ARCH%"=="ARM64" set "SUFFIX=-arm64"
set "PY_SETUP=%TEMP%\copy_OS_python_%RANDOM%%RANDOM%.exe"

if not exist "%CURL%" exit /b 1
echo.
echo Downloading Python %~1 from python.org, about 35 MB...
"%CURL%" -f -L --retry 2 --connect-timeout 15 --progress-bar -o "%PY_SETUP%" "https://www.python.org/ftp/python/%~1/python-%~1%SUFFIX%.exe"
if errorlevel 1 goto install_done

powershell -NoProfile -Command "$s = Get-AuthenticodeSignature -LiteralPath $env:PY_SETUP; if ($s.Status -eq 'Valid' -and $s.SignerCertificate.Subject -like '*O=Python Software Foundation*') { exit 0 } else { exit 1 }"
if errorlevel 1 (
    echo The download is not a valid Python installer and was not opened.
    goto install_done
)

echo Installing Python %~1. This can take a few minutes. Please wait...
start "" /wait "%PY_SETUP%" /passive InstallAllUsers=0 PrependPath=0 AssociateFiles=0 Include_launcher=0 Include_test=0

:install_done
if exist "%PY_SETUP%" del "%PY_SETUP%" >nul 2>&1
echo.
exit /b 0
