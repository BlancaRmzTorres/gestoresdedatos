@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || goto :fail
echo === BDPCD ATUS 2025 ===
if not exist "app.py" goto :missing
if not exist "requirements.txt" goto :missing
if not exist "verificar_conexion.py" goto :missing

REM Reutilizar un entorno valido, incluso si Python no esta en PATH.
if exist ".venv\Scripts\python.exe" goto :check_env
if exist ".venv\pyvenv.cfg" goto :broken_env

echo Buscando Python compatible ^(3.11, 3.12 o 3.13 de 64 bits^)...
call :find_python
if defined PYTHON_EXE goto :create_env

echo.
echo No se encontro una instalacion compatible de Python.
echo Se puede instalar Python 3.13 para el usuario actual con WinGet.
echo La descarga requiere Internet y respeta las politicas de Windows.
choice /C SN /N /M "Autorizar descarga e instalacion de Python [S/N]? "
if errorlevel 2 goto :cancel
if not errorlevel 1 goto :cancel

where winget.exe >nul 2>&1
if errorlevel 1 goto :manual
winget --version >nul 2>&1
if errorlevel 1 goto :manual
echo Descargando e instalando Python mediante WinGet...
winget install --id Python.Python.3.13 --exact --source winget --scope user --silent --accept-source-agreements --accept-package-agreements
set "WINGET_RESULT=%errorlevel%"
REM Volver a buscar en rutas absolutas: el PATH de esta consola puede no actualizarse.
call :find_python
if defined PYTHON_EXE goto :create_env
echo WinGet termino con codigo %WINGET_RESULT%.
goto :manual

:create_env
echo Python encontrado:
"%PYTHON_EXE%" --version
echo Creando entorno virtual...
"%PYTHON_EXE%" -m venv .venv
if errorlevel 1 goto :fail

:check_env
if not exist ".venv\Scripts\python.exe" goto :broken_env
".venv\Scripts\python.exe" -I -c "import sys, struct, pip; sys.exit(0 if sys.version_info[:2] in ((3,11),(3,12),(3,13)) and struct.calcsize('P') == 8 else 1)" >nul 2>&1
if errorlevel 1 goto :broken_env
echo Entorno virtual disponible:
".venv\Scripts\python.exe" --version
echo Instalando o verificando dependencias...
".venv\Scripts\python.exe" -m pip install -r requirements.txt
if errorlevel 1 goto :fail
echo Verificando conexion e iniciando dashboard...
".venv\Scripts\python.exe" verificar_conexion.py --iniciar
if errorlevel 1 goto :fail
exit /b 0

:missing
echo ERROR: extrae todos los archivos del ZIP en la misma carpeta.
goto :fail

:broken_env
echo ERROR: el entorno .venv existente esta incompleto o no es compatible.
echo Renombra la carpeta .venv como .venv_anterior y vuelve a ejecutar este archivo.
echo No se eliminara ningun archivo automaticamente.
goto :fail

:manual
echo.
echo No se pudo completar o detectar la instalacion automatica.
echo Si WinGet acaba de instalar Python, cierra esta ventana y abre el iniciador otra vez.
echo Si sigue sin funcionar, instala Python 3.13 de 64 bits desde:
echo https://www.python.org/downloads/windows/
echo Habilita el acceso a Python desde la terminal y ejecuta de nuevo este archivo.
echo Si un administrador restringe las instalaciones, solicita su ayuda.
goto :fail

:cancel
echo Instalacion cancelada. No se iniciara el dashboard.
pause
exit /b 1

:fail
echo No se pudo completar el inicio. Revisa el mensaje anterior.
pause
exit /b 1

:find_python
set "PYTHON_EXE="
REM Rutas habituales de Python.org, incluidas las instalaciones nuevas sin PATH actualizado.
for %%V in (311 312 313) do (
    call :try_python "%LOCALAPPDATA%\Programs\Python\Python%%V\python.exe"
    call :try_python "%ProgramFiles%\Python%%V\python.exe"
    call :try_python "%SystemDrive%\Python%%V\python.exe"
)
if defined PYTHON_EXE exit /b 0
REM Python en PATH: excluir los alias vacios de Microsoft Store.
for /f "delims=" %%P in ('where python.exe 2^>nul ^| findstr /I /V /L /C:"\WindowsApps\python.exe"') do call :try_python "%%P"
if defined PYTHON_EXE exit /b 0
REM Python de Microsoft Store: usar alias solo si el paquete esta instalado.
for %%V in (3.11 3.12 3.13) do call :try_store %%V
if defined PYTHON_EXE exit /b 0
REM Consultar los interpretes registrados por el launcher, sin pedirle instalar otro.
where py.exe >nul 2>&1
if errorlevel 1 exit /b 0
for %%V in (3.11 3.12 3.13) do call :try_launcher %%V
exit /b 0

:try_store
if defined PYTHON_EXE exit /b 0
for /f "delims=" %%F in ('powershell.exe -NoLogo -NoProfile -NonInteractive -Command "(Get-AppxPackage -Name PythonSoftwareFoundation.Python.%~1 -ErrorAction SilentlyContinue).PackageFamilyName" 2^>nul') do (
    call :try_python "%LOCALAPPDATA%\Microsoft\WindowsApps\%%F\python.exe"
    call :try_python "%LOCALAPPDATA%\Microsoft\WindowsApps\python%~1.exe"
    call :try_python "%LOCALAPPDATA%\Microsoft\WindowsApps\python.exe"
)
exit /b 0

:try_launcher
if defined PYTHON_EXE exit /b 0
py -0p 2>nul | findstr /L /C:"%~1" >nul
if errorlevel 1 exit /b 0
REM Obtener la ruta real para iniciar el entorno sin depender del launcher.
for /f "delims=" %%P in ('py -%~1 -I -c "import sys; print(sys.executable)" 2^>nul') do call :try_python "%%P"
exit /b 0

:try_python
if defined PYTHON_EXE exit /b 0
if not exist "%~1" exit /b 0
"%~1" -I -c "import sys, struct, venv, ensurepip; sys.exit(0 if sys.version_info[:2] in ((3,11),(3,12),(3,13)) and struct.calcsize('P') == 8 else 1)" >nul 2>&1
if errorlevel 1 exit /b 0
set "PYTHON_EXE=%~1"
exit /b 0
