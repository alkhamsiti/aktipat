@echo off
title Aktivasi Microsoft Office 2021
cls
(net session >nul 2>&1)
if %errorLevel% GTR 0 (
    echo.
    echo ulangi coy, Run CMD as administrator...
    echo.
    goto halt
)

echo =====================================================================================
echo #Project: Aktivasi Microsoft Office 2021
echo =====================================================================================
echo.
echo #Supported products:
echo - Microsoft Office Standard 2021
echo - Microsoft Office Professional Plus 2021
echo.
echo.
echo Memulai proses aktivasi, silahkan tunggu...
echo.

(if exist "%ProgramFiles%\Microsoft Office\Office16\ospp.vbs" cd /d "%ProgramFiles%\Microsoft Office\Office16")
(if exist "%ProgramFiles(x86)%\Microsoft Office\Office16\ospp.vbs" cd /d "%ProgramFiles(x86)%\Microsoft Office\Office16")

tasklist /FI "IMAGENAME eq WINWORD.EXE" 2>NUL | find /I /N "WINWORD.EXE">NUL && taskkill /F /IM WINWORD.EXE >nul
tasklist /FI "IMAGENAME eq EXCEL.EXE" 2>NUL | find /I /N "EXCEL.EXE">NUL && taskkill /F /IM EXCEL.EXE >nul
tasklist /FI "IMAGENAME eq POWERPNT.EXE" 2>NUL | find /I /N "POWERPNT.EXE">NUL && taskkill /F /IM POWERPNT.EXE >nul

(REG DELETE "HKEY_CURRENT_USER\Software\Microsoft\Office\16.0\Common\Licensing" /f >nul 2>NUL)
(cscript //nologo ospp.vbs /setprt:1688 >nul || goto wshdisabled)
(for /f %%x in ('dir /b ..\root\Licenses16\ProPlus2021VL_KMS*.xrm-ms') do cscript ospp.vbs /inslic:"..\root\Licenses16\%%x" >nul)

cscript //nologo ospp.vbs /unpkey:WFG99 >nul
cscript //nologo ospp.vbs /unpkey:6MWKP >nul
cscript //nologo ospp.vbs /unpkey:6F7TH >nul

:ucpkey
cscript //nologo ospp.vbs /dstatus | find /i "Last 5 characters of installed product key" > temp.txt || goto skunpkey
set /P bpkey= < temp.txt
set pkeyt=%bpkey:~-5%
echo.
cscript //nologo ospp.vbs /unpkey:%pkeyt% >nul
goto ucpkey

:skunpkey
echo.
echo =====================================================================================
echo Mengaktivasi Office 2021 anda, silahkan tunggu...
echo =====================================================================================
cscript //nologo slmgr.vbs /ckms >nul
cscript //nologo ospp.vbs /setprt:1688 >nul
set i=1
cscript //nologo ospp.vbs /inpkey:FXYTK-NJJ8C-GB6DW-3DYQT-6F7TH >nul || goto notsupported

:skms
if %i% GTR 5 (goto busy) else if %i% LEQ 5 (set KMS=s8.mshost.pro)
cscript //nologo ospp.vbs /sethst:%KMS% >nul

:ato
echo.
echo =====================================================================================
cscript //nologo ospp.vbs /act >nul
timeout /t 5 >nul
echo.
cscript //nologo ospp.vbs /act | find /i "successful" && (
    echo.
    echo =====================================================================================
    echo.
    echo.
    if errorlevel 2 exit
) || (
    echo Tunggu bentar, rada susah kayanya... 
    echo. 
    echo. 
    set /a i+=1 
    timeout /t 10 >nul 
    goto skms
)

:notsupported
echo =====================================================================================
echo.
echo gagal coy, kaga support kayanya.
echo.
goto halt

:wshdisabled
echo =====================================================================================
echo.
echo aktivasi gagal coy karena Windows Script Host access is disabled.
echo.
echo searching aja cara enable windows script host, trs ulang lagi aktivasinya.
echo.
goto halt

:busy
echo =====================================================================================
echo.
echo.
echo aktivasi gagal coy, internet nya kaga aktif atau kaga stabil.
echo.
echo sambungkan ke internet dulu,trs ulangi lagi cara ini.
echo.
goto halt

:halt
cd %~dp0
del %0 >nul
pause >nul
