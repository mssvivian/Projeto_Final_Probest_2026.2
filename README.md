# Projeto Final — COE241/COS868 Probabilidade e Estatística (2026.2)

Análise de testes de velocidade NDT (M-Lab) de agosto de 2025.

- **Parte 1:** análise exploratória, ajuste de modelos por máxima verossimilhança e inferência bayesiana.
- **Parte 2:** teste da razão de verossimilhança.

As duas partes usam o par de clientes **client13 × client06**.

O relatório completo é `relatorio/main.tex`, que gera um único PDF (veja `relatorio/README.md`).

## Estrutura

```
├── ndt_tests_corrigido.csv     dados fornecidos com o enunciado
├── comum.py                    leitura e limpeza dos dados (usado por todos os notebooks)
├── 01_eda.ipynb                limpeza, estatísticas por cliente e por servidor, boxplots
├── 02_escolha_grupos.ipynb     critérios para escolher o par de clientes
├── 03_eda_par.ipynb            EDA do par escolhido e modelos candidatos (AIC)
├── 04_mle.ipynb                máxima verossimilhança: Normal, Gamma (Newton–Raphson), Binomial
├── 05_bayes.ipynb              priors, posteriores, preditiva e comparação com o conjunto de teste
├── 06_lrt.ipynb                Parte 2: teste da razão de verossimilhança
├── 07_verificacao.ipynb        verificação do código com dados simulados (ver abaixo)
├── resultados/
│   ├── tabelas/                CSVs gerados pelos notebooks (usados no relatório)
│   └── figuras/                PNGs gerados pelos notebooks (usados no relatório)
├── relatorio/                  fonte LaTeX do relatório
├── requirements.txt
└── projeto_completo.pdf        enunciado
```

## Como rodar

Requer **Python 3.11 ou mais recente**.

### 1. Criar o ambiente e instalar as dependências

Linux / macOS:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Windows (PowerShell):

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### 2. Executar os notebooks

Abra os notebooks com `jupyter lab` (ou no VS Code) e execute-os **em ordem, de 01 a 07**.
A ordem importa porque alguns notebooks leem tabelas geradas pelos anteriores:

- o `03` lê os resumos gerados pelo `01`;
- o `05` lê `mle_parametros.csv`, gerado pelo `04`;
- o `07` lê tabelas do `04`, do `05` e do `06`.

Para rodar tudo de uma vez pelo terminal, a partir desta pasta:

```bash
jupyter nbconvert --to notebook --execute --inplace 01_eda.ipynb 02_escolha_grupos.ipynb 03_eda_par.ipynb 04_mle.ipynb 05_bayes.ipynb 06_lrt.ipynb 07_verificacao.ipynb
```

O comando funciona igual no Linux, no macOS e no Windows, e executa os notebooks na ordem em que foram listados.
A execução completa leva cerca de 2 minutos e regrava todas as tabelas e figuras de `resultados/`.

### Reprodutibilidade

Os caminhos no código são relativos à pasta do projeto, e toda parte aleatória (simulações, mistura de Normais) usa semente fixa.
Por isso, rodar os notebooks de novo produz exatamente as mesmas tabelas que estão em `resultados/tabelas/`, que são os números citados no relatório.
Testamos isso num ambiente novo, criado só com o `requirements.txt`: as 26 tabelas da análise saíram iguais às versionadas, com diferenças só de arredondamento (abaixo de 10⁻⁹).

## Como sabemos que o código está correto

Além das conferências feitas dentro dos próprios notebooks (o Newton–Raphson da Gamma comparado com o `scipy`, as fórmulas da preditiva comparadas com as distribuições do `scipy` e a fórmula fechada do LRT comparada com o cálculo direto das densidades), o notebook `07_verificacao.ipynb` testa os métodos em situações em que a resposta certa é conhecida.
Ele lê as funções diretamente dos notebooks 04, 05 e 06, sem copiá-las, e por isso qualquer alteração nesses notebooks é testada de novo.

| Verificação | Resultado esperado |
|---|---|
| MLE em dados simulados com parâmetros conhecidos | estimativas centradas no valor verdadeiro, com o desvio padrão previsto pela informação de Fisher |
| Posterior conjugada × posterior calculada numericamente numa grade | iguais, tanto nos dados reais quanto com n = 3 |
| Intervalos de credibilidade e preditivos de 95% em dados simulados da prior | cobrem 95% |
| LRT simulado sob H₀ | rejeita cerca de 5% (W segue a χ²₁) |
| LRT simulado sob H₁ | poder igual ao poder exato |
| LRT com permutação dos dados reais | mesmas decisões que a χ²₁, sem supor modelo |

Cada verificação termina com um `assert`: se algum método estiver errado, o notebook para com erro.
Para conferir que os testes detectam erros de verdade, introduzimos bugs de propósito, um de cada vez: fórmula da posterior sem a prior, preditiva sem a incerteza do parâmetro, LRT sem o fator 2, Newton–Raphson interrompido cedo, entre outros.
O `07` falhou em todos os casos.

## Dados

`ndt_tests_corrigido.csv` contém testes NDT de 13 clientes contra 7 servidores, entre 01/08/2025 e 30/08/2025.
Valores negativos (−1) são códigos de falha do NDT: só a célula inválida vira ausente, e o restante do teste é mantido (`comum.carregar`).
