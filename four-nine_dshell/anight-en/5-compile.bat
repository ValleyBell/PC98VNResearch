@set SCRIPTPATH=%~dp0..
set PYTHONUTF8=1
@for %%f in (ANIGHT_A-EN\*.ASM) do python "%SCRIPTPATH%\ScenarioCompile.py" "%%f" "ANIGHT_A\%%~nf.DSR" || pause
@for %%f in (ANIGHT_B-EN\*.ASM) do python "%SCRIPTPATH%\ScenarioCompile.py" "%%f" "ANIGHT_B\%%~nf.DSR" || pause
@for %%f in (ANIGHT_C-EN\*.ASM) do python "%SCRIPTPATH%\ScenarioCompile.py" "%%f" "ANIGHT_C\%%~nf.DSR" || pause
@for %%f in (ANIGHT_D-EN\*.ASM) do python "%SCRIPTPATH%\ScenarioCompile.py" "%%f" "ANIGHT_D\%%~nf.DSR" || pause
@for %%f in (ANIGHT_E-EN\*.ASM) do python "%SCRIPTPATH%\ScenarioCompile.py" "%%f" "ANIGHT_E\%%~nf.DSR" || pause
@for %%f in (ANIGHT_F-EN\*.ASM) do python "%SCRIPTPATH%\ScenarioCompile.py" "%%f" "ANIGHT_F\%%~nf.DSR" || pause
timeout 2
