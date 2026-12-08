@echo off
REM Install specified agent skill
REM Usage: instskill.bat <skill_name> <install_path> [--backup]
REM Specification: ..\docs\agentskills\instskill-spec.md

set "SKILL_NAME=%~1"
set "INSTALL_PATH=%~2"
set "BACKUP_OPTION=%~3"
set "BACKUP_MODE=0"

if /I "%BACKUP_OPTION%"=="--backup" (
    set "BACKUP_MODE=1"
) else if defined BACKUP_OPTION (
    echo Error: Invalid option '%BACKUP_OPTION%'.
    echo Usage: install.bat ^<skill_name^> ^<install path^> [--backup]
    exit /b 1
)

if not "%~4"=="" (
    echo Error: Too many arguments.
    echo Usage: install.bat ^<skill_name^> ^<install path^> [--backup]
    exit /b 1
)

if not defined SKILL_NAME (
    echo Error: Skill name not provided.
    echo Usage: install.bat ^<skill_name^> ^<install_path^> [--backup]
    exit /b 1
)

if not defined INSTALL_PATH (
    echo Error: Install path not provided.
    echo Usage: install.bat ^<skill_name^> ^<install_path^> [--backup]
    exit /b 1
)

if not exist "%INSTALL_PATH%" (
    echo Error: Install path '%INSTALL_PATH%' does not exist.
    exit /b 1
)

set "AGENT_SKILL_ROOT="
if exist "%INSTALL_PATH%\.agents" (
    set "AGENT_SKILL_ROOT=%INSTALL_PATH%\.agents\skills"
) else if exist "%INSTALL_PATH%\.github" (
    set "AGENT_SKILL_ROOT=%INSTALL_PATH%\.github\skills"
) else if exist "%INSTALL_PATH%\.claude" (
    set "AGENT_SKILL_ROOT=%INSTALL_PATH%\.claude\skills"
)


if not defined AGENT_SKILL_ROOT (
    echo Error: Neither '.agents' nor '.github' not '.claude' folder found in '%INSTALL_PATH%'.
    exit /b 1
)

set "SOURCE_SKILL_PATH=%~dp0%SKILL_NAME%"
set "DEST_SKILL_PATH=%AGENT_SKILL_ROOT%\%SKILL_NAME%"
set "BACKUP_SKILL_NAME=%SKILL_NAME%.bak"

echo Installing skill '%SKILL_NAME%' to '%AGENT_SKILL_ROOT%'...

REM Prepare matching skills in every possible destination folder
for %%R in (".agents" ".github" ".claude") do (
    call :prepare_skill "%INSTALL_PATH%\%%~R\skills\%SKILL_NAME%"
    if errorlevel 1 exit /b 1
)

REM Copy the skill folder to the install path
echo Copying skill folder...
xcopy "%SOURCE_SKILL_PATH%" "%DEST_SKILL_PATH%\" /E /I /Q /Y

if %errorlevel% equ 0 (
    echo Skill '%SKILL_NAME%' installed successfully.
) else (
    echo An error occurred during installation.
)
exit /b %errorlevel%

:prepare_skill
set "SKILL_DIR=%~1"
if exist "%SKILL_DIR%" (
    if "%BACKUP_MODE%"=="1" (
        if exist "%SKILL_DIR%.bak" (
            echo Removing existing backup: %SKILL_DIR%.bak
            rmdir /s /q "%SKILL_DIR%.bak"
            if exist "%SKILL_DIR%.bak" (
                echo Error: Could not remove existing backup '%SKILL_DIR%.bak'.
                exit /b 1
            )
        )
        echo Backing up existing skill folder to %SKILL_DIR%.bak
        ren "%SKILL_DIR%" "%BACKUP_SKILL_NAME%"
        if errorlevel 1 (
            echo Error: Could not back up skill folder '%SKILL_DIR%'.
            exit /b 1
        )
    ) else (
        echo Removing existing skill folder: %SKILL_DIR%
        rmdir /s /q "%SKILL_DIR%"
        if exist "%SKILL_DIR%" (
            echo Error: Could not remove existing skill folder '%SKILL_DIR%'.
            exit /b 1
        )
    )
)
exit /b 0

