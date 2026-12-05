@set SCRIPTPATH=%~dp0..
@set PATH=%SCRIPTPATH%\..\mime;%PATH%
@set DISKFILE=..\Angel Night_mod.hdi

@rem repack DLB archives
python "%SCRIPTPATH%\dlb_packer.py" -c "ANIGHT_A.DLB" "ANIGHT_A\_fileList.txt"
python "%SCRIPTPATH%\dlb_packer.py" -c "ANIGHT_B.DLB" "ANIGHT_B\_fileList.txt"
python "%SCRIPTPATH%\dlb_packer.py" -c "ANIGHT_C.DLB" "ANIGHT_C\_fileList.txt"
python "%SCRIPTPATH%\dlb_packer.py" -c "ANIGHT_D.DLB" "ANIGHT_D\_fileList.txt"
python "%SCRIPTPATH%\dlb_packer.py" -c "ANIGHT_E.DLB" "ANIGHT_E\_fileList.txt"
python "%SCRIPTPATH%\dlb_packer.py" -c "ANIGHT_F.DLB" "ANIGHT_F\_fileList.txt"

@rem insert DLBs into the disk image
@for %%f in (ANIGHT_?.DLB) do ndc U "%DISKFILE%" 0 "A_NIGHT\%%~nxf" "%%f" > NUL
@if errorlevel 1 echo "Error patching HDI file!"
timeout 2
