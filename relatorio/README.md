# Relatório (LaTeX)

Um único documento (`main.tex` → um PDF) com as duas partes do projeto:
a Parte 1 (EDA, MLE, Bayes) e a Parte 2 (teste da razão de verossimilhança),
cada uma com a estrutura pedida no enunciado.

```
relatorio/
├── main.tex               documento único: \part{Parte 1} + \part{Parte 2}
├── latexmkrc
├── comum/
│   ├── preambulo.tex      pacotes, macros (\todo, \E, \Var, \clA, \clB...)
│   ├── metadados.tex      autores, disciplina, link do código
│   └── referencias.bib    bibliografia (biblatex + biber)
├── parte1/secoes/         01_introducao ... 06_ia_codigo
└── parte2/secoes/         01_teste_hipotese ... 03_ia_codigo
```

## Compilar

Jeito mais fácil: rodar o script, que instala o LaTeX se faltar, compila e abre o PDF.

```
# Windows (PowerShell, dentro de relatorio/)
powershell -ExecutionPolicy Bypass -File .\compilar.ps1

# Linux (dentro de relatorio/)
bash compilar.sh
```

Manualmente:

Requer uma distribuição TeX (MiKTeX ou TeX Live) com `latexmk` e `biber`.

```
cd relatorio
latexmk          # gera build/main.pdf
latexmk -c       # limpa os auxiliares
```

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
  compilado ou crie uma tag (`git tag entrega`).
