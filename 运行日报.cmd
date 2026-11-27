@echo off
setlocal
set "PYTHONIOENCODING=utf-8"
chcp 65001 >nul
pushd "%~dp0" || exit /b 1
set "mode=%~1"
if defined mode goto validate
powershell.exe -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0日报窗口.ps1"
exit /b %errorlevel%
:validate
if /i "%mode%"=="preview" goto setup
if /i "%mode%"=="send" goto setup
if /i "%mode%"=="all" goto setup
if /i "%mode%"=="check" goto setup
echo 可用参数为 preview、send、all、check。
goto failed
:setup
set "exe=.venv\Scripts\python.exe"
if exist "%exe%" goto deps
where python >nul 2>nul
if errorlevel 1 goto launcher
python -m venv .venv
if errorlevel 1 goto failed
goto deps
:launcher
py -3 -m venv .venv
if errorlevel 1 goto failed
:deps
if not exist ".venv\installed.txt" goto install
fc /b requirements.txt ".venv\installed.txt" >nul
if not errorlevel 1 goto run
:install
"%exe%" -m pip install --disable-pip-version-check -r requirements.txt
if errorlevel 1 goto failed
copy /y requirements.txt ".venv\installed.txt" >nul
:run
if /i "%mode%"=="check" goto check
if /i "%mode%"=="preview" goto preview
if /i "%mode%"=="all" goto all
"%exe%" -u digest.py --limit 1
goto result
:all
"%exe%" -u digest.py
goto result
:preview
"%exe%" -u digest.py --preview --limit 1
if errorlevel 1 goto failed
start "" "site\index.html"
goto result
:check
"%exe%" digest.py --help
:result
if errorlevel 1 goto failed
if "%~1"=="" pause
:quit
popd
exit /b 0
:failed
echo 运行失败，请查看上方错误信息。
if "%~1"=="" pause
popd
exit /b 1
