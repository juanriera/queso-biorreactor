@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call quarto render documento-typst-imprenta.qmd --profile typst-imprenta
if errorlevel 1 goto fallo
if not exist "imprenta" mkdir "imprenta"
move /y "_pdf_tmp\queso-biorreactor-imprenta.pdf" "imprenta\" >nul
if errorlevel 1 goto ocupado
rmdir /s /q "_pdf_tmp"

rem Busca Ghostscript: el de TeX Live (rungs) o una instalacion propia
set "GS="
call rungs --version >nul 2>&1
if not errorlevel 1 set "GS=rungs"
if defined GS goto convertir
call gswin64c --version >nul 2>&1
if not errorlevel 1 set "GS=gswin64c"
if defined GS goto convertir
for /d %%D in ("%ProgramFiles%\gs\gs*") do if exist "%%D\bin\gswin64c.exe" set "GS=%%D\bin\gswin64c.exe"
if not defined GS goto singhost

:convertir
echo Ghostscript: %GS%
call "%GS%" -dPDFX -dNOTRANSPARENCY -dPreserveAnnots=false -dShowAnnots=false -dAutoRotatePages=/None -dBATCH -dNOPAUSE -dNOSAFER -q -sDEVICE=pdfwrite -sColorConversionStrategy=CMYK -sProcessColorModel=DeviceCMYK -dCompatibilityLevel=1.3 -dAutoFilterColorImages=false -dColorImageFilter=/FlateEncode -dAutoFilterGrayImages=false -dGrayImageFilter=/FlateEncode -dDownsampleColorImages=false -dDownsampleGrayImages=false -sOutputFile=imprenta/queso-biorreactor-imprenta-X3.pdf estilos/pdfx-3.ps imprenta/queso-biorreactor-imprenta.pdf
if errorlevel 1 goto fallo
echo.
echo Listo: imprenta\queso-biorreactor-imprenta-X3.pdf
goto fin

:singhost
echo.
echo PDF generado en la carpeta imprenta, sin convertir a PDF/X-3: no se encuentra Ghostscript.
goto fin

:ocupado
echo.
echo No se ha podido guardar el PDF. Si lo tiene abierto, cierrelo y repita.
goto fin

:fallo
echo.
echo Se ha producido un error.

:fin
pause
