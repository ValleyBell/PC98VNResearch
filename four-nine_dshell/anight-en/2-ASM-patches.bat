@set PATH=%PATH%;C:\Program Files\Git\usr\bin
@set PYTHONUTF8=1
@set BASEDIR=%CD%

cd %BASEDIR%\ANIGHT_A-JP
patch -p1 --binary -i "../patch-info.diff" || pause

cd %BASEDIR%\ANIGHT_B-JP
REM apply bugfix patch for incorrect choice replies
patch -p1 --binary -i "../pr00-fix.diff" || pause

REM increase wait time from 2s to 3s during demo scenes to make text easier to read
sed -e "s/KEYPRST	r871, 120/KEYPRST	r871, 180/" -b -i *_D.ASM || pause
timeout 2
pause
