@set SCRIPTPATH=%~dp0..
set PYTHONUTF8=1
mkdir ANIGHT_A-JP
mkdir ANIGHT_B-JP
mkdir ANIGHT_C-JP
mkdir ANIGHT_D-JP
mkdir ANIGHT_E-JP
mkdir ANIGHT_F-JP
@for %%f in (ANIGHT_A\*.DSR) do python "%SCRIPTPATH%\ScenarioDecompile.py" "%%f" "ANIGHT_A-JP\%%~nf.ASM" || pause
@for %%f in (ANIGHT_B\*.DSR) do python "%SCRIPTPATH%\ScenarioDecompile.py" "%%f" "ANIGHT_B-JP\%%~nf.ASM" || pause
@for %%f in (ANIGHT_C\*.DSR) do python "%SCRIPTPATH%\ScenarioDecompile.py" "%%f" "ANIGHT_C-JP\%%~nf.ASM" || pause
@for %%f in (ANIGHT_D\*.DSR) do python "%SCRIPTPATH%\ScenarioDecompile.py" "%%f" "ANIGHT_D-JP\%%~nf.ASM" || pause
@for %%f in (ANIGHT_E\*.DSR) do python "%SCRIPTPATH%\ScenarioDecompile.py" "%%f" "ANIGHT_E-JP\%%~nf.ASM" || pause
@for %%f in (ANIGHT_F\*.DSR) do python "%SCRIPTPATH%\ScenarioDecompile.py" "%%f" "ANIGHT_F-JP\%%~nf.ASM" || pause
timeout 2
