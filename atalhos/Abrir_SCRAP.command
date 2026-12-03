#!/bin/zsh

falhar() {
    print -u2 -- "$1"
    if [[ -t 0 ]]; then
        read -r '?Pressione Enter para fechar...'
    fi
    exit 1
}

cd -- "${0:A:h:h}" || falhar 'Não consegui abrir a pasta do SCRAP.'
[[ -f main.py && -f requirement.txt ]] ||
    falhar 'Deixe este arquivo na pasta atalhos do repositório SCRAP.'

python_scrap="${SCRAP_PYTHON:-.venv/bin/python}"

if [[ -z "${SCRAP_PYTHON:-}" && ! -x "$python_scrap" ]]; then
    export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
    print -- 'Preparando o ambiente do SCRAP...'
    python3 -m venv .venv ||
        falhar 'Não consegui preparar o ambiente. Instale o Python 3.11 ou superior.'
fi

[[ -x "$python_scrap" ]] || falhar 'Não encontrei o Python configurado para o SCRAP.'
"$python_scrap" -c 'import sys, tkinter; sys.exit(sys.version_info < (3, 11))' ||
    falhar 'O SCRAP precisa de Python 3.11 ou superior com Tkinter.'

if ! "$python_scrap" -c 'from importlib.util import find_spec; raise SystemExit(not all(find_spec(m) for m in ("customtkinter", "PIL", "docx", "fpdf", "pdf2docx", "pypdf")))'; then
    print -- 'Instalando as dependências do SCRAP. Esta etapa precisa de internet.'
    "$python_scrap" -m pip install -r requirement.txt ||
        falhar 'Não consegui instalar as dependências. Veja a mensagem acima.'
fi

"$python_scrap" main.py || falhar 'O SCRAP encontrou um erro. Veja a mensagem acima.'
