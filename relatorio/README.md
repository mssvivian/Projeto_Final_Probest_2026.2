# Relatório (LaTeX)

Dois documentos, um por parte do projeto, com preâmbulo comum:

```
relatorio/
├── comum/
│   ├── preambulo.tex      pacotes, macros (\todo, \E, \Var, \clA, \clB...)
│   ├── metadados.tex      autores, disciplina, link do código
│   └── referencias.bib    bibliografia (biblatex + biber)
├── parte1/
│   ├── main.tex           EDA, MLE, Bayes
│   ├── latexmkrc
│   └── secoes/01_...06_*.tex
└── parte2/
    ├── main.tex           teste da razão de verossimilhança
    ├── latexmkrc
    └── secoes/01_...03_*.tex
```

## Compilar

Jeito mais fácil: rodar o script, que instala o LaTeX se faltar, compila e abre o PDF.

```
# Windows (PowerShell, dentro de relatorio/)
powershell -ExecutionPolicy Bypass -File .\compilar.ps1          # Parte 1
powershell -ExecutionPolicy Bypass -File .\compilar.ps1 parte2   # Parte 2

# Linux (dentro de relatorio/)
bash compilar.sh          # Parte 1
bash compilar.sh parte2   # Parte 2
```

Manualmente:

Requer uma distribuição TeX (MiKTeX ou TeX Live) com `latexmk` e `biber`.

```
cd relatorio/parte1
latexmk          # gera build/main.pdf
latexmk -c       # limpa os auxiliares
```

O mesmo vale para `relatorio/parte2`.

## Convenções

- **Figuras e tabelas não são copiadas para cá.** O `\graphicspath` aponta para
  `resultados/figuras/`, então basta `\includegraphics{mle_ajuste_client13.png}`.
  Se um notebook regerar a figura, o relatório pega a versão nova.
  Tabelas CSV simples: `\csvautobooktabular{\tabelas/mle_parametros.csv}`.
- **Um arquivo por seção** em `secoes/`, para diffs pequenos e menos conflitos
  quando duas pessoas escrevem ao mesmo tempo.
- **Uma frase por linha** no `.tex` ajuda o `git diff` a mostrar só o que mudou.
- `\todo{...}` marca pendências em vermelho. Para a versão final, troque
  `\finalfalse` por `\finaltrue` em `comum/preambulo.tex`.
- Números com vírgula decimal: `\num{593.93}` → 593,93.
- O PDF gerado (`build/`) não é versionado. Para a entrega, anexe o PDF
  compilado ou crie uma tag (`git tag entrega-parte1`).
