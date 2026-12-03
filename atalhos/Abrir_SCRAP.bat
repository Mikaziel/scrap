@echo off
setlocal DisableDelayedExpansion
pushd "%~dp0.." || goto pasta_invalida

if not exist "main.py" goto projeto_invalido
if not exist "requirement.txt" goto projeto_invalido

set "SCRAP_PYTHON=.venv\Scripts\python.exe"
if not exist "%SCRAP_PYTHON%" (
    echo Preparando o ambiente do SCRAP...
    where py.exe >nul 2>&1
    if not errorlevel 1 py -3 -m venv .venv
    if errorlevel 1 python -m venv .venv
    if errorlevel 1 goto python_invalido
)

"%SCRAP_PYTHON%" -c "import sys, tkinter; sys.exit(sys.version_info < (3, 11))"
if errorlevel 1 goto python_invalido

"%SCRAP_PYTHON%" -c "from importlib.util import find_spec; raise SystemExit(not all(find_spec(m) for m in ('customtkinter', 'PIL', 'docx', 'fpdf', 'pdf2docx', 'pypdf')))"
if errorlevel 1 (
    echo Instalando as dependencias do SCRAP. Esta etapa precisa de internet.
    "%SCRAP_PYTHON%" -m pip install -r requirement.txt
    if errorlevel 1 goto dependencias_invalidas
)

"%SCRAP_PYTHON%" main.py
if errorlevel 1 goto execucao_falhou
popd
exit /b 0

:projeto_invalido
echo Deixe este arquivo na pasta atalhos do repositorio SCRAP. 1>&2
goto falha

:python_invalido
echo O SCRAP precisa de Python 3.11 ou superior com Tkinter. 1>&2
goto falha

:dependencias_invalidas
echo Nao consegui instalar as dependencias. Veja a mensagem acima. 1>&2
goto falha

:execucao_falhou
echo O SCRAP encontrou um erro. Veja a mensagem acima. 1>&2

:falha
popd
pause
exit /b 1

:pasta_invalida
echo Nao consegui abrir a pasta do SCRAP. 1>&2
pause
exit /b 1
