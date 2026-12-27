@echo off
setlocal DisableDelayedExpansion
set "INPUT_ROOT=%~1"
set "DUMP_PATH=%~2"
set "PACKAGE_ROOT=%~3"
if not defined INPUT_ROOT set "INPUT_ROOT=%USERPROFILE%\Downloads\MHST3\natives"
if not defined DUMP_PATH set "DUMP_PATH=%ProgramFiles(x86)%\Steam\steamapps\common\MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION\il2cpp_dump.json"
if not defined PACKAGE_ROOT set "PACKAGE_ROOT=%~dp0MHST3-in-json"
if "%INPUT_ROOT:~-1%"=="\" set "INPUT_ROOT=%INPUT_ROOT%."

python "%~dp0main.py" -i "%INPUT_ROOT%" -p "%DUMP_PATH%" -s "%~dp0rszmhst3.json" -o "%PACKAGE_ROOT%\natives" -x "(^|/)Voxel(/|$)"
if not "%errorlevel%"=="0" exit /b %errorlevel%
move /Y "%PACKAGE_ROOT%\natives\Enums_Internal.json" "%PACKAGE_ROOT%\Enums_Internal.json" || exit /b 1
exit /b 0
