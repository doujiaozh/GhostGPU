@echo off
python "%~dp0scripts\regress.py" %*
exit /b %ERRORLEVEL%
