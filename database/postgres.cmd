@echo off
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Postgres.ps1" %*
exit /b %errorlevel%
