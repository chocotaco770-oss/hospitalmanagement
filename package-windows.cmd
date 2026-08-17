@echo off
REM ============================================================
REM  Build the distributable Windows app for
REM  HOSPITAL MANAGEMENT SYSTEM USING JAVA
REM
REM  Output:
REM    target\dist\HospitalManagementSystem\HospitalManagementSystem.exe  (double-clickable)
REM    target\dist\HospitalManagementSystem.zip
REM
REM  Requirements:
REM    - JDK 21        (JAVA_HOME, or the portable JDK in tools\jdk-21.0.12+8)
REM    - Maven 3.9+    (on PATH, or the portable Maven in tools\apache-maven-3.9.9)
REM    - JavaFX 21.0.4 jmods (JAVA_FX_JMODS, or tools\javafx-jmods-21.0.4)
REM ============================================================
setlocal

REM ---- JDK ----------------------------------------------------
if not defined JAVA_HOME (
    if exist "%~dp0tools\jdk-21.0.12+8" set "JAVA_HOME=%~dp0tools\jdk-21.0.12+8"
)
if not defined JAVA_HOME (
    echo ERROR: JDK 21 not found. Install JDK 21 and set JAVA_HOME, or use the portable JDK in tools\.
    exit /b 1
)

REM ---- JavaFX jmods -------------------------------------------
if not defined JAVA_FX_JMODS (
    if exist "%~dp0tools\javafx-jmods-21.0.4" set "JAVA_FX_JMODS=%~dp0tools\javafx-jmods-21.0.4"
)
if not defined JAVA_FX_JMODS (
    echo ERROR: JavaFX 21.0.4 jmods not found. Set JAVA_FX_JMODS or place the jmods in tools\javafx-jmods-21.0.4.
    exit /b 1
)

REM ---- Maven --------------------------------------------------
set "MVN=mvn"
if exist "%~dp0tools\apache-maven-3.9.9\bin\mvn.cmd" set "MVN=%~dp0tools\apache-maven-3.9.9\bin\mvn.cmd"

echo [1/4] Building the application jar...
call "%MVN%" -q package -DskipTests
if errorlevel 1 exit /b 1

echo [2/4] Staging runtime jars...
if not exist target\dist-input mkdir target\dist-input
copy /y target\hospital-management-system-1.0.0.jar target\dist-input\ >nul
copy /y "%USERPROFILE%\.m2\repository\org\xerial\sqlite-jdbc\3.46.1.3\sqlite-jdbc-3.46.1.3.jar" target\dist-input\ >nul

echo [3/4] Building the app image with jpackage...
if exist target\dist rmdir /s /q target\dist
"%JAVA_HOME%\bin\jpackage.exe" ^
    --type app-image ^
    --name "HospitalManagementSystem" ^
    --app-version "1.0.0" ^
    --vendor "Hospital Management System" ^
    --description "HOSPITAL MANAGEMENT SYSTEM USING JAVA — JavaFX + SQLite desktop application" ^
    --copyright "(c) 2026 — OOP Sessional project" ^
    --icon "src\main\resources\icons\app.ico" ^
    --input "target\dist-input" ^
    --main-jar "hospital-management-system-1.0.0.jar" ^
    --main-class "com.hospitalmanagement.Main" ^
    --module-path "%JAVA_FX_JMODS%" ^
    --add-modules "javafx.controls,javafx.fxml,java.sql,java.logging" ^
    --dest "target\dist"
if errorlevel 1 exit /b 1

echo [4/4] Zipping the app folder...
powershell -NoProfile -Command "Compress-Archive -Path 'target\dist\HospitalManagementSystem' -DestinationPath 'target\dist\HospitalManagementSystem.zip' -Force"

echo.
echo Done!
echo   App:  target\dist\HospitalManagementSystem\HospitalManagementSystem.exe
echo   Zip:  target\dist\HospitalManagementSystem.zip
echo.
echo The first launch creates data\hospital.db automatically (demo credentials are seeded).
endlocal
