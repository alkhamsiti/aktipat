@echo off
setlocal enabledelayedexpansion
title Aktivasi Windows

set "KMS_HOST=KMS=s1.keyms.id"

net session >nul 2>&1
if %errorLevel% GTR 0 (
    echo.
    echo ulangi coy, Run CMD as administrator...
    echo.
    goto halt
)

set "EDITION_ID="
set "BUILD_NUM="

for /f "tokens=2*" %%A in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v EditionID 2^>nul') do set "EDITION_ID=%%B"
for /f "tokens=2*" %%A in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CurrentBuildNumber 2^>nul') do set "BUILD_NUM=%%B"

if not defined EDITION_ID (
    echo Gagal membaca EditionID Windows.
    pause
    exit /b 1
)

:: Deteksi keluarga OS (7, 8 / 8.1, atau 10 / 11 berdasarkan build)
set "OS_FAMILY=10_11"
ver | findstr /C:"6.1." >nul && set "OS_FAMILY=7"
ver | findstr /C:"6.2." >nul && set "OS_FAMILY=8"
ver | findstr /C:"6.3." >nul && set "OS_FAMILY=81"

if "%OS_FAMILY%"=="10_11" (
    if defined BUILD_NUM (
        if %BUILD_NUM% LSS 10240 set "OS_FAMILY=81"
    )
)

echo Terdeteksi OS: %OS_FAMILY% ^| EditionID: %EDITION_ID% ^| Build: %BUILD_NUM%
set "KEY="

:: --- WINDOWS 10 / 11 ---
if "%OS_FAMILY%"=="10_11" (
    if /i "%EDITION_ID%"=="EnterpriseG" set "KEY=YYVX9-NTFWV-6MDM3-9PT4T-4M68B"
    if /i "%EDITION_ID%"=="EnterpriseGN" set "KEY=44RPN-FTY23-9VTTB-MP9BX-T84FV"
    if /i "%EDITION_ID%"=="EnterpriseS" set "KEY=M7XTQ-FN8P6-TTKYV-9D4CC-J462D"
    if /i "%EDITION_ID%"=="ProWorkstation" set "KEY=NRG8B-VKK3Q-CXVCJ-9G2XF-6Q84J"
    if /i "%EDITION_ID%"=="ProWorkstationN" set "KEY=9FNHH-K3HBT-3W4TD-6383H-6XYWF"
    if /i "%EDITION_ID%"=="ProEducation" set "KEY=6TP4R-GNPTD-KYYHQ-7B7DP-J447Y"
    if /i "%EDITION_ID%"=="ProEducationN" set "KEY=YVWGF-BXNMC-HTQYQ-CPQ99-66QFC"
    if /i "%EDITION_ID%"=="ProfessionalN" set "KEY=MH37W-N47XK-V7XM9-C7227-GCQG9"
    if /i "%EDITION_ID%"=="Professional" set "KEY=W269N-WFGWX-YVC9B-4J6C9-T83GX"
    if /i "%EDITION_ID%"=="Education" set "KEY=NW6C2-QMPVW-D7KKK-3GKT6-VCFB2"
    if /i "%EDITION_ID%"=="EducationN" set "KEY=2WH4N-8QGBV-H22JP-CT43Q-MDWWJ"
    if /i "%EDITION_ID%"=="EnterpriseN" set "KEY=DPH2V-TTNVB-4X9Q3-TJR4H-KHJW4"
    if /i "%EDITION_ID%"=="Enterprise" set "KEY=NPPR9-FWDCX-D2C8J-H872K-2YT43"
)

:: --- WINDOWS 8.1 ---
if "%OS_FAMILY%"=="81" (
    if /i "%EDITION_ID%"=="ProfessionalN" set "KEY=HMCNV-VVBFX-7HMBH-CTY9B-B4FXY"
    if /i "%EDITION_ID%"=="Professional" set "KEY=GCRJD-8NW9H-F2CDX-CCM8D-9D6T9"
    if /i "%EDITION_ID%"=="EnterpriseN" set "KEY=TT4HM-HN7YT-62K67-RGRQJ-JFFXW"
    if /i "%EDITION_ID%"=="Enterprise" set "KEY=MHF9N-XY6XB-WVXMC-BTDCT-MKKG7"
)

:: --- WINDOWS 8 ---
if "%OS_FAMILY%"=="8" (
    if /i "%EDITION_ID%"=="ProfessionalN" set "KEY=XCVCF-2NXM9-723PB-MHCB7-2RYQQ"
    if /i "%EDITION_ID%"=="Professional" set "KEY=NG4HW-VH26C-733KW-K6F98-J8CK4"
    if /i "%EDITION_ID%"=="EnterpriseN" set "KEY=JMNMF-RHW7P-DMY6X-RF3DR-X2BQT"
    if /i "%EDITION_ID%"=="Enterprise" set "KEY=32JNW-9KQ84-P47T8-D8GGY-CWCK7"
)

:: --- WINDOWS 7 ---
if "%OS_FAMILY%"=="7" (
    if /i "%EDITION_ID%"=="ProfessionalN" set "KEY=MRPKT-YTG23-K7D7T-X2JMM-QY7MG"
    if /i "%EDITION_ID%"=="ProfessionalE" set "KEY=W82YF-2Q76Y-63HXB-FGJG9-GF7QX"
    if /i "%EDITION_ID%"=="Professional" set "KEY=FJ82H-XT6CR-J8D7P-XQJJ2-GPDD4"
    if /i "%EDITION_ID%"=="EnterpriseN" set "KEY=YDRBP-3D83W-TY26F-D46B2-XCKRJ"
    if /i "%EDITION_ID%"=="EnterpriseE" set "KEY=C29WB-22CC8-VJ326-GHFJW-H9DH4"
    if /i "%EDITION_ID%"=="Enterprise" set "KEY=33PXH-7Y6KF-2VJC9-XBBR8-HVTHH"
)

if not defined KEY (
    echo EditionID [%EDITION_ID%] pada OS [%OS_FAMILY%] tidak ada di daftar.
    pause
    exit /b 1
)

echo Memasang key: %KEY%
cscript //nologo "%windir%\system32\slmgr.vbs" /ipk %KEY%
if %errorLevel% NEQ 0 (
    echo Gagal memasang product key.
    pause
    exit /b 1
)

echo Mengatur KMS: %KMS_HOST%
cscript //nologo "%windir%\system32\slmgr.vbs" /skms %KMS_HOST%
if %errorLevel% NEQ 0 (
    echo Gagal mengatur KMS host.
    pause
    exit /b 1
)

echo Menjalankan aktivasi...
cscript //nologo "%windir%\system32\slmgr.vbs" /ato

echo.
cscript //nologo "%windir%\system32\slmgr.vbs" /dli
pause
