@echo off
setlocal

rem Purpose: Writes Git commit messages and diffs for a folder to one output file.
rem Usage: %~nx0 <folder_path> <output_file>
rem folder_path is relative to the repository root; output_file is relative to the current directory.

if "%~1"=="" (
    echo Usage: %~nx0 ^<folder_path^> ^<output_file^> 1>&2
    exit /b 2
)
if "%~2"=="" (
    echo Usage: %~nx0 ^<folder_path^> ^<output_file^> 1>&2
    exit /b 2
)

echo Git commit messages and diffs for folder: %~1 > "%~2"
echo. >> "%~2"

git -C "%~1" log --format=fuller --patch -- . >> "%~2"
if errorlevel 1 (
    echo Failed to read git history for "%~1". 1>&2
    exit /b 1
)
