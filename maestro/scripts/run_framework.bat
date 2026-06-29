@echo off
setlocal EnableDelayedExpansion
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"') do set RUN_DATE=%%i

cd /d "%~dp0\.."
set "MAESTRO_HOME=C:\maestro\bin"
set "PATH=%PATH%;%MAESTRO_HOME%"

set "ADB_PATH=%LOCALAPPDATA%\Android\Sdk\platform-tools"
set "PATH=%PATH%;%ADB_PATH%"

where maestro >nul 2>&1
if errorlevel 1 (
 echo ERROR: Maestro CLI not found
 pause
 exit /b 1
)

where adb >nul 2>&1
if errorlevel 1 (
 echo ERROR: ADB not found
 pause
 exit /b 1
)

set REPORT_ROOT=%CD%\reports\%RUN_DATE%


REM =====================================================
REM MAESTRO AUTOMATION FRAMEWORK
REM =====================================================

if not exist reports mkdir reports

if not exist "%REPORT_ROOT%" mkdir "%REPORT_ROOT%"

if not exist "%REPORT_ROOT%\html" mkdir "%REPORT_ROOT%\html"
if not exist "%REPORT_ROOT%\allure-results" mkdir "%REPORT_ROOT%\allure-results"
if not exist "%REPORT_ROOT%\allure-report" mkdir "%REPORT_ROOT%\allure-report"
if not exist "%REPORT_ROOT%\screenshots" mkdir "%REPORT_ROOT%\screenshots"
if not exist "%REPORT_ROOT%\videos" mkdir "%REPORT_ROOT%\videos"
if not exist "%REPORT_ROOT%\logs" mkdir "%REPORT_ROOT%\logs"



:MAINMENU


echo ==========================================
echo      MAESTRO AUTOMATION FRAMEWORK
echo ==========================================
echo.

echo Select Environment
echo.
echo 1. Preview
echo 2. Production
echo 3. Exit
echo.

set ENVIRONMENT=
set ANDROID_APP_ID=
set IOS_APP_ID=

set /p ENV=Enter Choice:

if "%ENV%"=="1" (
    set ENVIRONMENT=Preview
    set ANDROID_APP_ID=com.spacebox.preview
    set IOS_APP_ID=com.spacebox.preview
)

if "%ENV%"=="2" (
    set ENVIRONMENT=Production
    set ANDROID_APP_ID=com.spacebox.production
    set IOS_APP_ID=com.spacebox.production
)

if "%ENV%"=="3" exit

if not defined ENVIRONMENT (
    echo.
    echo Invalid Selection
    pause
    goto MAINMENU
)

:EXECUTIONMENU


echo ==========================================
echo Environment : %ENVIRONMENT%
echo ==========================================
echo.
echo 1. Registration Suite
echo 2. Individual Test
echo 3. All Individual Tests (continue on failure)
echo 4. Change Environment
echo 5. Exit
echo.

set /p EXECUTION=Enter Choice:

if "%EXECUTION%"=="1" goto ANDROID_SUITE
if "%EXECUTION%"=="2" goto ANDROID_FLOW
if "%EXECUTION%"=="3" goto ANDROID_INDIVIDUAL_ALL
if "%EXECUTION%"=="4" goto MAINMENU
if "%EXECUTION%"=="5" exit

echo.
echo Invalid Selection
pause
goto EXECUTIONMENU

REM =====================================================
REM REPORT MENU
REM =====================================================

:REPORT_MENU

echo.
echo Select Report Type
echo.
echo 1. Normal
echo 2. HTML
echo 3. Allure
echo.

set REPORT=
set REPORT_TYPE=

set /p REPORT=Enter Choice:

if "%REPORT%"=="1" set REPORT_TYPE=Normal
if "%REPORT%"=="2" set REPORT_TYPE=HTML
if "%REPORT%"=="3" set REPORT_TYPE=Allure

if not defined REPORT_TYPE (
    echo Invalid Selection
    pause
    goto EXECUTIONMENU
)

exit /b

REM =====================================================
REM ANDROID SUITE
REM =====================================================
:ANDROID_SUITE

call :REPORT_MENU

echo.
echo ==========================================
echo Execution Summary
echo ==========================================
echo Environment : %ENVIRONMENT%
echo Platform    : Android
echo Execution   : Android Suite
echo Report      : %REPORT_TYPE%
echo ==========================================
echo.

if "%REPORT%"=="1" (

    echo Started : %date% %time%
    echo.

    echo ==========================================
    echo Running : mainRegistration.yaml (registration regression)
    echo ==========================================

    call maestro test flows\mainRegistration.yaml -e APP_ID=%ANDROID_APP_ID%

    set TEST_RESULT=!ERRORLEVEL!

    if !TEST_RESULT! neq 0 (

        echo.
        echo mainRegistration.yaml FAILED
        echo Capturing Screenshot...
        echo.

        call :GENERATE_TIMESTAMP
        adb exec-out screencap -p > "%REPORT_ROOT%\screenshots\mainRegistration_!TIMESTAMP!.png"

    ) else (

        echo.
        echo mainRegistration.yaml PASSED
        echo.

    )

    echo.
    echo Execution Completed
    echo.
)

if "%REPORT%"=="2" (

    echo Started : %date% %time%
    echo.

    call :GENERATE_TIMESTAMP

    echo ==========================================
    echo Running : mainRegistration.yaml (registration regression)
    echo ==========================================

    call maestro test flows\mainRegistration.yaml -e APP_ID=%ANDROID_APP_ID% --format HTML-DETAILED --output "%REPORT_ROOT%\html\registrationRegression_!TIMESTAMP!.html"

    set TEST_RESULT=!ERRORLEVEL!

    if !TEST_RESULT! neq 0 (

        echo.
        echo mainRegistration.yaml FAILED
        adb exec-out screencap -p > "%REPORT_ROOT%\screenshots\mainRegistration_!TIMESTAMP!.png"

    ) else (

        echo.
        echo mainRegistration.yaml PASSED
        echo.

    )

    echo.
    echo HTML Report :
    echo %REPORT_ROOT%\html\registrationRegression_!TIMESTAMP!.html
    echo.
)
if "%REPORT%"=="3" (

    echo Cleaning Previous Allure Results...

    if exist "%REPORT_ROOT%\allure-results\*.xml" (
        del /q "%REPORT_ROOT%\allure-results\*.xml"
    )

    echo Started : %date% %time%
    echo.

    call :GENERATE_TIMESTAMP

    echo ==========================================
    echo Running : mainRegistration.yaml (registration regression)
    echo ==========================================

    call maestro test flows\mainRegistration.yaml -e APP_ID=%ANDROID_APP_ID% --format JUNIT --output "%REPORT_ROOT%\allure-results\registrationRegression_!TIMESTAMP!.xml"

    set TEST_RESULT=!ERRORLEVEL!

    echo TEST_RESULT=!TEST_RESULT!

    allure generate "%REPORT_ROOT%\allure-results" --clean -o "%REPORT_ROOT%\allure-report"

    allure open "%REPORT_ROOT%\allure-report"
)

echo.
echo Finished : %date% %time%
echo.
pause
goto EXECUTIONMENU

REM =====================================================
REM IOS SUITE
REM =====================================================

:IOS_SUITE

call :REPORT_MENU

echo.
echo ==========================================
echo Execution Summary
echo ==========================================
echo Environment : %ENVIRONMENT%
echo Platform    : iOS
echo Execution   : iOS Suite
echo Report      : %REPORT_TYPE%
echo ==========================================
echo.

if "%REPORT%"=="1" (
    echo Started : %date% %time%
    maestro test flows\ios\mainIos.yaml -e APP_ID=%IOS_APP_ID%
)

if "%REPORT%"=="2" (

    echo Started : %date% %time%

    call :GENERATE_TIMESTAMP

    maestro test flows\ios\mainIos.yaml -e APP_ID=%IOS_APP_ID% --format HTML-DETAILED --output "%REPORT_ROOT%\html\ios-suite_%TIMESTAMP%.html"

    start "" "%REPORT_ROOT%\html\ios-suite_%TIMESTAMP%.html"
)

if "%REPORT%"=="3" (
    echo Started : %date% %time%

    maestro test flows\ios\mainIos.yaml -e APP_ID=%IOS_APP_ID% --format JUNIT --output reports\allure-results\ios-suite.xml

    allure generate reports\allure-results --clean -o reports\allure-report

    allure open reports\allure-report
)

echo.
echo Finished : %date% %time%
echo.
pause
goto EXECUTIONMENU

REM =====================================================
REM COMPLETE FRAMEWORK
REM =====================================================

:COMPLETE_FRAMEWORK

call :REPORT_MENU

echo.
echo ==========================================
echo Running Complete Framework
echo ==========================================
echo Environment : %ENVIRONMENT%
echo Started     : %date% %time%
echo.

if "%REPORT%"=="1" (
    maestro test flows\mainRegistration.yaml -e APP_ID=%ANDROID_APP_ID%
    maestro test flows\ios\mainIos.yaml -e APP_ID=%IOS_APP_ID%
)

if "%REPORT%"=="2" (
    maestro test flows\mainRegistration.yaml -e APP_ID=%ANDROID_APP_ID% --format HTML-DETAILED --output reports\android-suite.html

    maestro test flows\ios\mainIos.yaml -e APP_ID=%IOS_APP_ID% --format HTML-DETAILED --output reports\ios-suite.html

    start "" %REPORT_ROOT%\html\android-suite_%TIMESTAMP%.html
    start "" reports\ios-suite.html
)

if "%REPORT%"=="3" (
    maestro test flows\mainRegistration.yaml -e APP_ID=%ANDROID_APP_ID% --format JUNIT --output reports\allure-results\android-suite_%TIMESTAMP%.xml

    maestro test flows\ios\mainIos.yaml -e APP_ID=%IOS_APP_ID% --format JUNIT --output reports\allure-results\ios-suite_%TIMESTAMP%.xml

    allure generate reports\allure-results --clean -o reports\allure-report

    allure open reports\allure-report
)

echo.
echo Finished : %date% %time%
echo.
pause
goto EXECUTIONMENU

REM =====================================================
REM ANDROID ALL INDIVIDUAL (CONTINUE ON FAILURE)
REM =====================================================

:ANDROID_INDIVIDUAL_ALL

call :REPORT_MENU

echo.
echo ==========================================
echo Execution Summary
echo ==========================================
echo Environment : %ENVIRONMENT%
echo Platform    : Android
echo Execution   : All Individual Flows (continue on failure)
echo Report      : %REPORT_TYPE%
echo ==========================================
echo.

set /a TOTAL=0
set /a PASSED=0
set /a FAILED=0

echo Started : %date% %time%
echo.

for %%F in (flows\tests\registration\*.yaml) do (

        set /a TOTAL+=1

        echo ==========================================
        echo Running : %%~nxF
        echo ==========================================

        set VIDEO_NAME=%%~nF

        call :GENERATE_TIMESTAMP

        if "%REPORT%"=="1" (

            call :START_RECORDING

            call maestro test flows\runIndividualRegistrationTest.yaml -e APP_ID=%ANDROID_APP_ID% -e TEST_FLOW=tests/registration/%%~nxF

            set TEST_RESULT=!ERRORLEVEL!

            call :STOP_RECORDING

        )

        if "%REPORT%"=="2" (

            call :START_RECORDING

            call maestro test flows\runIndividualRegistrationTest.yaml -e APP_ID=%ANDROID_APP_ID% -e TEST_FLOW=tests/registration/%%~nxF --format HTML-DETAILED --output "%REPORT_ROOT%\html\%%~nF_!TIMESTAMP!.html"

            set TEST_RESULT=!ERRORLEVEL!

            call :STOP_RECORDING

        )

        if "%REPORT%"=="3" (

            call maestro test flows\runIndividualRegistrationTest.yaml -e APP_ID=%ANDROID_APP_ID% -e TEST_FLOW=tests/registration/%%~nxF --format JUNIT --output "%REPORT_ROOT%\allure-results\%%~nF_!TIMESTAMP!.xml"

            set TEST_RESULT=!ERRORLEVEL!

        )

        if !TEST_RESULT! neq 0 (

            set /a FAILED+=1

            echo.
            echo %%~nxF FAILED
            echo Capturing Screenshot...
            echo.

            adb exec-out screencap -p > "%REPORT_ROOT%\screenshots\%%~nF_!TIMESTAMP!.png"

            echo Screenshot Saved:
            echo %REPORT_ROOT%\screenshots\%%~nF_!TIMESTAMP!.png
            echo.

        ) else (

            set /a PASSED+=1

            echo.
            echo %%~nxF PASSED
            echo.

        )

)

if "%REPORT%"=="3" (

    echo.
    echo Generating Allure Report...
    echo.

    allure generate "%REPORT_ROOT%\allure-results" --clean -o "%REPORT_ROOT%\allure-report"

    allure open "%REPORT_ROOT%\allure-report"
)

echo.
echo ==========================================
echo Summary : Total !TOTAL!  Passed !PASSED!  Failed !FAILED!
echo ==========================================
echo.
echo Finished : %date% %time%
echo.
pause
goto EXECUTIONMENU

REM =====================================================
REM INDIVIDUAL ANDROID FLOW
REM =====================================================

:ANDROID_FLOW

echo.
echo ==========================================
echo Available Android Flows
echo ==========================================
echo.

set COUNT=0

for %%F in (flows\tests\registration\*.yaml) do (

        set /a COUNT+=1

        set FLOW!COUNT!=%%~nxF

        echo !COUNT!. %%~nxF
)

echo.
set /p FLOWCHOICE=Enter Choice:

set FLOW=

for /L %%i in (1,1,%COUNT%) do (

    if "%FLOWCHOICE%"=="%%i" (
        call set FLOW=%%FLOW%%i%%
    )
)

if not defined FLOW (

    echo.
    echo Invalid Selection
    pause
    goto ANDROID_FLOW
)

call :REPORT_MENU

echo.
echo ==========================================
echo Running Android Flow : %FLOW%
echo ==========================================
echo.
echo Started : %date% %time%
echo.

if "%REPORT%"=="1" (

    set VIDEO_NAME=%FLOW:.yaml=%

    call :GENERATE_TIMESTAMP

    call :START_RECORDING

    maestro test flows\runIndividualRegistrationTest.yaml -e APP_ID=%ANDROID_APP_ID% -e TEST_FLOW=tests/registration/%FLOW%

    set TEST_RESULT=%ERRORLEVEL%

    call :STOP_RECORDING

    if !TEST_RESULT! neq 0 (

        echo.
        echo Flow Failed
        echo Capturing Screenshot...
        echo.

        adb exec-out screencap -p > "%REPORT_ROOT%\screenshots\%FLOW:.yaml=%_%TIMESTAMP%.png"

        echo Screenshot Saved:
        echo %REPORT_ROOT%\screenshots\%FLOW:.yaml=%_%TIMESTAMP%.png

    )

)

if "%REPORT%"=="2" (

    set "VIDEO_NAME=%FLOW:.yaml=%"

    call :GENERATE_TIMESTAMP

    call :START_RECORDING

    call maestro test flows\runIndividualRegistrationTest.yaml -e APP_ID=%ANDROID_APP_ID% -e TEST_FLOW=tests/registration/%FLOW% --format HTML-DETAILED --output "%REPORT_ROOT%\html\%FLOW:.yaml=%_!TIMESTAMP!.html"

    set "TEST_RESULT=!ERRORLEVEL!"

    call :STOP_RECORDING

    if !TEST_RESULT! NEQ 0 (

        echo.
        echo Flow Failed
        echo Capturing Screenshot...
        echo.

        adb exec-out screencap -p > "%REPORT_ROOT%\screenshots\%FLOW:.yaml=%_!TIMESTAMP!.png"

        if exist "%REPORT_ROOT%\screenshots\%FLOW:.yaml=%_!TIMESTAMP!.png" (
            echo Screenshot Saved:
            echo %REPORT_ROOT%\screenshots\%FLOW:.yaml=%_!TIMESTAMP!.png
        ) else (
            echo Screenshot NOT Saved
        )

        echo.

    ) else (

        echo.
        echo Flow Passed
        echo.

    )

    echo.
    echo HTML Report Generated Successfully
    echo Report Location:
    echo %REPORT_ROOT%\html
    echo.

)


if "%REPORT%"=="3" (

    echo Cleaning Previous Allure Results...

    if exist "%REPORT_ROOT%\allure-results\*.xml" (
        del /q "%REPORT_ROOT%\allure-results\*.xml"
    )

    set VIDEO_NAME=%FLOW:.yaml=%

    call :GENERATE_TIMESTAMP

    REM :START_RECORDING

    maestro test flows\runIndividualRegistrationTest.yaml -e APP_ID=%ANDROID_APP_ID% -e TEST_FLOW=tests/registration/%FLOW% --format JUNIT --output "%REPORT_ROOT%\allure-results\%FLOW:.yaml=%_!TIMESTAMP!.xml"

    echo ERRORLEVEL=%ERRORLEVEL%
    pause

    REM :STOP_RECORDING

    if not "%ERRORLEVEL%"=="0" (

        echo.
        echo Flow Failed
        echo Capturing Screenshot...
        echo.

        adb exec-out screencap -p > "%REPORT_ROOT%\screenshots\%FLOW:.yaml=%_!TIMESTAMP!.png"

        echo Screenshot Saved:
        echo %REPORT_ROOT%\screenshots\%FLOW:.yaml=%_!TIMESTAMP!.png
        echo.

    ) else (

        echo.
        echo Flow Passed
        echo.

    )

    echo.
    echo Generating Allure Report...
    echo.

    echo REPORT_ROOT=%REPORT_ROOT%
    dir "%REPORT_ROOT%\allure-results"
    pause

    allure generate "%REPORT_ROOT%\allure-results" --clean -o "%REPORT_ROOT%\allure-report"

    allure open "%REPORT_ROOT%\allure-report"

)
    
echo.
echo Finished : %date% %time%
echo.
pause
goto EXECUTIONMENU
REM =====================================================
REM INDIVIDUAL IOS FLOW
REM =====================================================

:IOS_FLOW


echo ==========================================
echo Available iOS Flows
echo ==========================================
echo.

dir /b flows\ios\*.yaml

echo.
set /p FLOW=Enter Flow Name:

if not exist "flows\ios\%FLOW%" (
    echo.
    echo Flow not found.
    pause
    goto IOS_FLOW
)

call :REPORT_MENU

echo.
echo Running iOS Flow : %FLOW%
echo Started : %date% %time%
echo.

if "%REPORT%"=="1" (
    maestro test flows\ios\%FLOW% -e APP_ID=%IOS_APP_ID%
)

if "%REPORT%"=="2" (
    maestro test flows\ios\%FLOW% -e APP_ID=%IOS_APP_ID% --format HTML-DETAILED --output reports\%FLOW%.html

    start "" reports\%FLOW%.html
)

if "%REPORT%"=="3" (
    maestro test flows\ios\%FLOW% -e APP_ID=%IOS_APP_ID% --format JUNIT --output reports\allure-results\%FLOW%.xml

    allure generate reports\allure-results --clean -o reports\allure-report

    allure open reports\allure-report
)

echo.
echo Finished : %date% %time%
echo.
pause
goto EXECUTIONMENU

:GENERATE_TIMESTAMP

for /f "delims=" %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do (
    set "TIMESTAMP=%%i"
)

exit /b

:START_RECORDING

adb shell rm -f /sdcard/maestro_recording.mp4 >nul 2>&1

start "" /min cmd /c adb shell screenrecord /sdcard/maestro_recording.mp4

timeout /t 2 >nul

exit /b


:STOP_RECORDING

adb shell pkill -l INT screenrecord >nul 2>&1

timeout /t 3 >nul

adb pull /sdcard/maestro_recording.mp4 "%REPORT_ROOT%\videos\%VIDEO_NAME%_%TIMESTAMP%.mp4"

adb shell rm /sdcard/maestro_recording.mp4 >nul 2>&1

echo.
echo Video Saved:
echo %REPORT_ROOT%\videos\%VIDEO_NAME%_%TIMESTAMP%.mp4
echo.

exit /b
