@echo off
setlocal
cd /d "%~dp0"

set "JAVA_EXE="
where java >nul 2>nul && set "JAVA_EXE=java"
if "%JAVA_EXE%"=="" if exist "C:\Users\dhana\.vscode\extensions\redhat.java-1.58.0-win32-x64\jre\25.0.4.1-win32-x86_64\bin\java.exe" (
    set "JAVA_EXE=C:\Users\dhana\.vscode\extensions\redhat.java-1.58.0-win32-x64\jre\25.0.4.1-win32-x86_64\bin\java.exe"
)

if "%JAVA_EXE%"=="" (
    echo Could not find Java runtime. Please install Java 21+ or add it to PATH.
    pause
    exit /b 1
)

echo Starting OneStop Mart Spring Boot server on http://localhost:8080 ...
start "" http://localhost:8080
"%JAVA_EXE%" -jar "%~dp0target\onestop-mart-1.0.0.jar"
pause
