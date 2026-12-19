# Checklist — Projeto COE241/COS868 (2026.2)

**Par escolhido:** client13 × client06 · **dados completos** (todos os servidores)
**Modelos:** throughput → Gamma · RTT → Normal · perda → Binomial (nₜ = 1000)

---

## Já feito
- [x] Limpeza: 7 testes com código `-1` → só os valores inválidos viram NaN (`01_eda`)
- [x] Conversão de unidades (Mbps, ms, perda em fração)
- [x] Estatísticas descritivas por cliente e por servidor, quantis 0,05–0,99 (`01_eda`)
- [x] Boxplots de todos os clientes/servidores, histogramas exploratórios (`01_eda`)
- [x] Mapa de calor cliente × servidor, série diária, critérios de escolha (`02_escolha_grupos`)
- [x] Escolha do par e dos modelos

## 0. Pendências de organização
- [x] `comum.py`: carregamento e limpeza compartilhados (`from comum import carregar, VARS, PAR`) — usar em todos os notebooks
- [x] Conclusão do `02_escolha_grupos` atualizada para client13 × client06 (critérios: estabilidade no tempo, forma do RTT e contraste entre os grupos; sem olhar o resultado do LRT)
- [x] Link do repositório em `relatorio/comum/metadados.tex`
- [x] Criar `requirements.txt` (testado num ambiente limpo com Python 3.11)
- [x] Origem dos dados documentada: `ndt_tests_corrigido.csv` fornecido pela professora (o enunciado o chama de `ndt_tests_tratado.csv`)
- [x] `01_eda` e `02_escolha_grupos` passaram a usar `comum.py`
- [x] Publicar o repositório no GitHub: https://github.com/mssvivian/Projeto_Final_Probest_2026.2 (conferir se está público antes da entrega)
- [x] `README.md` na raiz: instalação, ordem de execução (01 → 07), reprodutibilidade
- [x] `07_verificacao.ipynb`: MLE em dados simulados, posterior conjugada × grade, calibração dos ICs, tamanho/poder do LRT, permutação com dados reais → `resultados/tabelas/verif_*.csv`
- [x] Reprodutibilidade testada: ambiente novo + `requirements.txt`, notebooks rodados do zero → tabelas idênticas
- [ ] Commit + push de tudo (notebooks, relatório, README, 07) e conferir se o repositório está público
- [x] Formato do relatório: LaTeX, **um único PDF** (`relatorio/main.tex` com `\part` para a Parte 1 e a Parte 2; seções em `relatorio/parte1/secoes/` e `relatorio/parte2/secoes/`)

---

## PARTE 1

### 3.1 EDA (`03_eda_par.ipynb`) — feito, revisar textos
- [x] Texto: comentar diferenças entre clientes e entre servidores (usa as tabelas do `01_eda`; servidores em 3 blocos: 01–03 perto, 04–06 longe, server07 misto)
- [x] Texto: justificar os quantis (cauda inferior p/ throughput, cauda superior p/ RTT e perda; p99 ainda tem 5–6 testes)
- [x] Estatísticas do par com quantis 0,01–0,99, CV e assimetria → `eda_par_estatisticas.csv`
- [x] Para client13 e client06, as 5 variáveis:
  - [x] histogramas → `eda_par_histogramas.png` (+ client06 empilhado por servidor: `eda_par_hist_client06_por_servidor.png`)
  - [x] boxplots → `eda_par_boxplots.png`
  - [x] scatter plot: throughput × RTT (download e upload) e perda × RTT, cor = grupo de servidor → `eda_par_scatter.png` + `eda_par_correlacao_spearman.csv`
- [x] Comentar as distribuições (bimodalidade do client06 por causa dos servidores distantes; client13 homogêneo; teto do plano)
- [x] Tabela de modelos candidatos: forma observada · candidatos testados (AIC) · modelo adotado · justificativa · limitação esperada → `eda_par_aic_candidatos.csv`
  - AIC: throughput → Weibull (13) / Normal (06); RTT → Lognormal nos dois (Normal é a pior); perda → Beta-Binomial. Modelos adotados mantidos pela conjugação e pelo LRT fechado

### 3.2 MLE (`04_mle.ipynb`) — feito, revisar textos
- [x] Escrever os estimadores (Normal, Gamma com Newton–Raphson, Binomial)
- [x] Valores numéricos: 10 ajustes → `resultados/tabelas/mle_parametros.csv`
- [x] Histograma + densidade/massa ajustada → `resultados/figuras/mle_ajuste_client{13,06}.png`
- [x] QQ plots (mesmas figuras)
- [x] Interpretar cada ajuste 
- [x] *Bônus:* log(RTT) como Normal; mistura de 2 Normais no RTT do client06 (validada pelo servidor de cada teste)
- [x] Grupo distante do client06 = servidores 04–06 (24,3%) + testes do server07 com RTT alto (10,5%)
- [x] Nesses testes do server07 só o download vai longe (upload perto) → cada direção é separada pelo próprio RTT
- [x] Ajuste por grupo (perto/longe) no client06: melhora no grupo perto, piora no longe → `mle_ajuste_por_grupo_client06.csv`

### 3.3 Inferência Bayesiana (`05_bayes.ipynb`) — feito, revisar textos
- [x] Divisão treino/teste 70/30 **cronológica**, por cliente (justificada)
- [x] σ² e k da likelihood = MLE da seção 3.2 (conforme o enunciado; vazamento comentado no notebook)
- [x] Perda em contagem Xₜ = round(fração × 1000); nₜ e n_tot declarados
- [x] Priors fracamente informativas e justificadas: N(50, 100²) · Gamma(3, 1500/k) (k/E[β] = 500 Mbps; throughput médio a priori: IC95 208–2425, mediana 561, média 750; não depende de k) · Beta(1, 1)
- [x] Parâmetros da posterior → `resultados/tabelas/bayes_posterior.csv`
- [x] Preditiva posterior: fórmulas, E e Var (conferidas com o scipy)
- [x] Preditiva × teste: média, variância, cobertura do IC 95% → `bayes_preditiva_vs_teste.csv` + figura
- [x] E[θ | dados] × θ̂_MLE da 3.2 (+ MLE do treino para separar efeito da prior) → `bayes_mle_vs_posterior.csv`
- [x] *Bônus:* prior forte e errada; sensibilidade à prior do throughput (a₀); sensibilidade a nₜ; simulação da Beta-prime; posterior × média do teste (com ruído do teste); razão de variância sem vazamento

### Relatório — Parte 1 (`relatorio/parte1/secoes/`)
- [x] 1. Introdução (objetivo, análises, hipóteses iniciais)
- [x] 2. Descrição do dataset (variáveis, unidades, período 01–30/08/2025, pré-processamento, os 7 valores inválidos)
- [x] 3. EDA (quantis, servidores, clientes, escolha do par, estatísticas, gráficos, modelos candidatos)
- [x] 4. Modelagem e inferência
  - [x] 4.1 MLE (estimadores, valores, diagnóstico, hipóteses, bônus, conclusões)
  - [x] 4.2 Inferência bayesiana (treino/teste, priors, posteriores, preditiva × teste, MLE × Bayes, bônus)
- [x] 5. Discussão e conclusão (MLE × Bayes, previsão × teste, limitações)
- [x] 6. Uso de IA + link do código
- [x] Preencher o DRE da Vivian em `relatorio/comum/metadados.tex`

---

## PARTE 2 — Teste de hipótese

- [x] Justificar a escolha do par com referência à EDA
- [x] Definir como estimar k e σ²: MLE do parâmetro comum sob H₁ (σ² dentro dos grupos; k com uma taxa por cliente) → `06_lrt.ipynb`

### 6.1 LRT — throughput (Gamma)
- [x] Verossimilhança sob H₀
- [x] Verossimilhança sob H₁
- [x] Demonstrar: −2 log Λ = 2k [n_A log(Ȳ/Ȳ_A) + n_B log(Ȳ/Ȳ_B)]
- [x] Calcular Ȳ_A, Ȳ_B, Ȳ, k̂, W_obs; comparar com χ²₁;₀,₉₅ = 3,841; decidir
- [x] Discutir a sensibilidade a k (cálculo prévio: k̂ conjunto = 4,05 → W = 0,98, não rejeita; rejeitaria com k ≥ 15,9; com o k̂ do client13 = 349, rejeição enorme)
- [x] *Bônus:* repetir para upload

### 6.2 LRT — RTT (Normal)
- [x] Verossimilhança sob H₀
- [x] Verossimilhança sob H₁
- [x] Demonstrar: W = (1/σ²) · n_A n_B/(n_A + n_B) · (Ȳ_A − Ȳ_B)²
- [x] Calcular Ȳ_A, Ȳ_B, n_A, n_B, σ̂², W_obs; comparar com 3,841; decidir
- [x] *Bônus:* repetir para RTT de upload

### Discussão da Parte 2
- [x] Download não rejeita H₀ (médias ~594 × ~611) apesar de distribuições muito diferentes → o teste só compara médias e assume o mesmo k
- [x] Hipóteses violadas: mesma forma/variância nos dois grupos, independência, bimodalidade do client06
- [x] Efeito do tamanho da amostra (n ≈ 500–650) no poder do teste
- [x] *Bônus:* par de controle client02 × client03: download e RTT não rejeitam; upload rejeita (W = 6,3, diferença de 7%)

### Relatório — Parte 2 (`relatorio/parte2/secoes/`)
- [x] 1. Teste de hipótese (respostas aos itens)
- [x] 2. Discussão e conclusão (interpretação, limitações)
- [x] 3. Uso de IA + link do código

## Antes da entrega
- [ ] Conferir se o repositório no GitHub está público
- [ ] Revisão final do PDF (`relatorio/build/main.pdf`) pelo grupo; trocar `\finalfalse` por `\finaltrue` em `relatorio/comum/preambulo.tex`
