@set SCRIPTPATH=%~dp0..
@set PYTHONUTF8=1
@set BASEDIR=%CD%
@rem write to new directory to prevent overwriting existing files
@set OUTDIR=%BASEDIR%\_new-tsv
if not exist "%OUTDIR%" then mkdir "%OUTDIR%"

cd %BASEDIR%\ANIGHT_A-JP
python "%SCRIPTPATH%\ScenarioTsvDump.py" -t "%BASEDIR%\textbox-info.yaml" -o "%OUTDIR%\menu-a.tsv" AN_SUB.ASM OPEN.ASM RUN.ASM
python "%SCRIPTPATH%\ScenarioTsvDump.py" -t "%BASEDIR%\textbox-info.yaml" -o "%OUTDIR%\PR-a.tsv" PR.ASM
cd %BASEDIR%\ANIGHT_B-JP
python "%SCRIPTPATH%\ScenarioTsvDump.py" -t "%BASEDIR%\textbox-info.yaml" -o "%OUTDIR%\PR-b.tsv" PR00.ASM PR01.ASM PR02.ASM PR03.ASM PR04.ASM PR05.ASM PR06.ASM PR07.ASM PR08.ASM PR09.ASM PR10.ASM PR11.ASM PR12.ASM
python "%SCRIPTPATH%\ScenarioTsvDump.py" -t "%BASEDIR%\textbox-info.yaml" -o "%OUTDIR%\demo-b.tsv" AMIA_D.ASM CARURU_D.ASM CRIS_D.ASM CYNSIA_D.ASM FILLY_D.ASM FLORA_D.ASM LINCE_D.ASM NOELE_D.ASM SERINA_D.ASM TERESE_D.ASM
cd %BASEDIR%\ANIGHT_D-JP
python "%SCRIPTPATH%\ScenarioTsvDump.py" -t "%BASEDIR%\textbox-info.yaml" -o "%OUTDIR%\menu-d.tsv" WAKUWAKU.ASM
@pause
