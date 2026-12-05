@set SCRIPTPATH=%~dp0..
python "%SCRIPTPATH%\dlb_packer.py" -x "..\ANIGHT_A.DLB" "ANIGHT_A"
python "%SCRIPTPATH%\dlb_packer.py" -x "..\ANIGHT_B.DLB" "ANIGHT_B"
rem python "%SCRIPTPATH%\dlb_packer.py" -x "..\ANIGHT_C.DLB" "ANIGHT_C"
python "%SCRIPTPATH%\dlb_packer.py" -x "..\ANIGHT_D.DLB" "ANIGHT_D"
rem python "%SCRIPTPATH%\dlb_packer.py" -x "..\ANIGHT_E.DLB" "ANIGHT_E"
rem python "%SCRIPTPATH%\dlb_packer.py" -x "..\ANIGHT_F.DLB" "ANIGHT_F"
timeout 2
