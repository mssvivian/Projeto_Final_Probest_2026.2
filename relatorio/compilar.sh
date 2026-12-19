#!/usr/bin/env bash
# Compila o relatório no Linux e abre o PDF.
#
# Gera um único PDF com as Partes 1 e 2 (relatorio/build/main.pdf).
#
# Uso (dentro da pasta relatorio):
#   ./compilar.sh
# (se der "permissão negada": chmod +x compilar.sh)

set -euo pipefail

instalar_latex() {
    echo "LaTeX não encontrado (ou incompleto). Instalando; vai pedir a senha do sudo..."
    if command -v apt-get >/dev/null; then
        sudo apt-get update
        sudo apt-get install -y latexmk biber texlive-latex-recommended texlive-latex-extra \
            texlive-fonts-recommended texlive-lang-portuguese texlive-science texlive-bibtex-extra
    elif command -v dnf >/dev/null; then
        sudo dnf install -y latexmk biber texlive-scheme-medium texlive-babel-portuges \
            texlive-csvsimple texlive-siunitx texlive-biblatex texlive-cleveref
    elif command -v pacman >/dev/null; then
        sudo pacman -S --needed --noconfirm texlive-basic texlive-latex texlive-latexrecommended \
            texlive-latexextra texlive-fontsrecommended texlive-langportuguese texlive-science \
            texlive-bibtexextra texlive-binextra biber
    else
        echo "Gerenciador de pacotes não reconhecido. Instale TeX Live, latexmk e biber manualmente." >&2
        exit 1
    fi
}

if ! command -v latexmk >/dev/null || ! command -v biber >/dev/null \
   || ! kpsewhich csvsimple.sty >/dev/null 2>&1 || ! kpsewhich siunitx.sty >/dev/null 2>&1; then
    instalar_latex
fi

cd "$(dirname "$0")"
echo "Compilando o relatório..."
if ! latexmk -interaction=nonstopmode; then
    echo "Erro na compilação. Veja $(pwd)/build/main.log" >&2
    exit 1
fi

PDF="$(pwd)/build/main.pdf"
echo "PDF gerado: $PDF"
if command -v xdg-open >/dev/null; then
    xdg-open "$PDF" >/dev/null 2>&1 &
fi
