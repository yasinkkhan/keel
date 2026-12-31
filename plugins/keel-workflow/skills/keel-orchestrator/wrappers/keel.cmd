@echo off
rem Starts keel's state tool with the first Python on the path that is new enough: keel <verb> ...
rem cmd reads the arguments first: it cuts one at a line break, and outside double quotes it acts on %, ^ and &.
rem keel_state\forward.ps1 and the shell launcher pass each one whole.
setlocal DisableDelayedExpansion
rem Without this, cmd would run a python3 lying in the folder it is started from.
set "NoDefaultCurrentDirectoryInExePath=1"
set "KEEL_TEST=import sys; sys.exit(sys.version_info < (3, 9))"

rem Python's compiled files go to the user's own cache: the plugin's folder is not to be written to.
set "KEEL_FLAGS=-I -S -B"
if defined LOCALAPPDATA set KEEL_FLAGS=-I -S -X "pycache_prefix=%LOCALAPPDATA%\keel\pycache"

rem A name on the path proves nothing: Windows puts a python3 there that only opens its store.
call python3 -I -S -c "%KEEL_TEST%" <nul >nul 2>nul
if not errorlevel 1 if not %errorlevel% lss 0 goto python3
call python -I -S -c "%KEEL_TEST%" <nul >nul 2>nul
if not errorlevel 1 if not %errorlevel% lss 0 goto python
call py -3 -I -S -c "%KEEL_TEST%" <nul >nul 2>nul
if not errorlevel 1 if not %errorlevel% lss 0 goto py
>&2 echo KEEL-STATE: keel's state tool needs Python 3.9 or newer, and none was found on the path. Install it and run this again.
exit /b 90

rem The exit code is passed on by name: a bare end of file would give 0 for every refusal.
:python3
python3 %KEEL_FLAGS% "%~dp0keel_state\main.py" %*
exit /b %errorlevel%
:python
python %KEEL_FLAGS% "%~dp0keel_state\main.py" %*
exit /b %errorlevel%
:py
py -3 %KEEL_FLAGS% "%~dp0keel_state\main.py" %*
exit /b %errorlevel%
