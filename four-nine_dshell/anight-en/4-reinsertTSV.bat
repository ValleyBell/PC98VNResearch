@set SCRIPTPATH=%~dp0..
set PYTHONUTF8=1
set QUOTE_MODE=1

rem python "%SCRIPTPATH%\..\mime\tsvLineBreak.py" -a -c 2 -n 7 -q %QUOTE_MODE% -l 1 -p "PR-b.tsv" "PR-b.nl.tsv"
python "%SCRIPTPATH%\..\mime\tsvLineBreak.py" -a -c 2 -n 7 -q %QUOTE_MODE% -l 1 "PR-b.tsv" "PR-b.nl.tsv" || pause
python "%SCRIPTPATH%\..\mime\tsvLineBreak.py" -a -c 2 -n 7 -q %QUOTE_MODE% -l 1 "menu-d.tsv" "menu-d.nl.tsv" || pause
python "%SCRIPTPATH%\..\mime\tsvLineBreak.py" -a -c 2 -n 7 -q %QUOTE_MODE% -l 1 "demo-b.tsv" "demo-b.nl.tsv" || pause

python "%SCRIPTPATH%\ScenarioTsvReinsert.py" -c 7 -q %QUOTE_MODE% -i "ANIGHT_A-JP" -o "ANIGHT_A-EN" -t "PR-a.tsv" || pause
python "%SCRIPTPATH%\ScenarioTsvReinsert.py" -c 7 -q %QUOTE_MODE% -i "ANIGHT_B-JP" -o "ANIGHT_B-EN" -t "PR-b.nl.tsv" || pause
python "%SCRIPTPATH%\ScenarioTsvReinsert.py" -c 7 -q %QUOTE_MODE% -i "ANIGHT_A-JP" -o "ANIGHT_A-EN" -t "menu-a.tsv" || pause
python "%SCRIPTPATH%\ScenarioTsvReinsert.py" -c 7 -q %QUOTE_MODE% -i "ANIGHT_D-JP" -o "ANIGHT_D-EN" -t "menu-d.nl.tsv" || pause
python "%SCRIPTPATH%\ScenarioTsvReinsert.py" -c 7 -q %QUOTE_MODE% -i "ANIGHT_B-JP" -o "ANIGHT_B-EN" -t "demo-b.nl.tsv" || pause
timeout 2
