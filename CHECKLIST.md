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
- [ ] Atualizar a conclusão do `02_escolha_grupos` (ainda cita client13 × client12 / client01) e incluir a avaliação final: ajuste (KS), estabilidade e LRT de todos os grupos
- [x] Criar `requirements.txt` (testado num ambiente limpo com Python 3.11)
- [x] Origem dos dados documentada: `ndt_tests_corrigido.csv` fornecido pela professora (o enunciado o chama de `ndt_tests_tratado.csv`)
- [ ] `01_eda` e `02_escolha_grupos` ainda não usam `comum.py`
- [ ] Publicar o repositório no GitHub (o relatório pede o link do código)
- [ ] Definir formato do relatório (LaTeX/Overleaf, Word, Google Docs…)

---

## PARTE 1

### 3.1 EDA (`03_modelagem` ou `03_eda_par`)
- [ ] Texto: comentar diferenças entre clientes e entre servidores (usar tabelas do `01_eda`)
- [ ] Texto: justificar os quantis (cauda inferior p/ throughput, cauda superior p/ RTT e perda)
- [ ] Para client13 e client06, as 5 variáveis:
  - [ ] histogramas
  - [ ] boxplots
  - [ ] scatter plot (sugestão: throughput download × RTT download — mostra os grupos perto/longe)
- [ ] Comentar as distribuições (bimodalidade do client06 por causa dos servidores distantes; client13 homogêneo; teto do plano)
- [ ] Tabela de modelos candidatos: forma observada · candidatos testados (AIC) · modelo adotado · justificativa · limitação esperada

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

### Relatório Parte 1
- [ ] 1. Introdução (objetivo, análises, hipóteses iniciais)
- [ ] 2. Descrição do dataset (variáveis, unidades, período 01–30/08/2025, pré-processamento, os 7 valores inválidos)
- [ ] 3. EDA (estatísticas + quantis, gráficos, justificativa da escolha do par e dos modelos)
- [ ] 4. Modelagem e inferência (MLE + diagnóstico; Bayes: prior, posterior, preditiva)
- [ ] 5. Discussão e conclusão (MLE × Bayes, previsão × teste, limitações)
- [ ] 6. Uso de IA + link do código

---

## PARTE 2 — Teste de hipótese

- [ ] Justificar a escolha do par com referência à EDA
- [ ] Definir como estimar k e σ² (sugestão: MLE com os dados dos dois clientes juntos) e justificar

### 6.1 LRT — throughput (Gamma)
- [ ] Verossimilhança sob H₀
- [ ] Verossimilhança sob H₁
- [ ] Demonstrar: −2 log Λ = 2k [n_A log(Ȳ/Ȳ_A) + n_B log(Ȳ/Ȳ_B)]
- [ ] Calcular Ȳ_A, Ȳ_B, Ȳ, k̂, W_obs; comparar com χ²₁;₀,₉₅ = 3,841; decidir
- [ ] Discutir a sensibilidade a k (cálculo prévio: k̂ conjunto = 4,05 → W = 0,98, não rejeita; rejeitaria com k ≥ 15,9; com o k̂ do client13 = 349, rejeição enorme)
- [ ] *Bônus:* repetir para upload

### 6.2 LRT — RTT (Normal)
- [ ] Verossimilhança sob H₀
- [ ] Verossimilhança sob H₁
- [ ] Demonstrar: W = (1/σ²) · n_A n_B/(n_A + n_B) · (Ȳ_A − Ȳ_B)²
- [ ] Calcular Ȳ_A, Ȳ_B, n_A, n_B, σ̂², W_obs; comparar com 3,841; decidir
- [ ] *Bônus:* repetir para RTT de upload

### Discussão da Parte 2
- [ ] Download não rejeita H₀ (médias ~594 × ~611) apesar de distribuições muito diferentes → o teste só compara médias e assume o mesmo k
- [ ] Hipóteses violadas: mesma forma/variância nos dois grupos, independência, bimodalidade do client06
- [ ] Efeito do tamanho da amostra (n ≈ 500–650) no poder do teste
- [ ] *Bônus:* par de controle client02 × client03 (não rejeita) mostra que o teste não rejeita sempre

### Relatório Parte 2
- [ ] 1. Teste de hipótese (respostas aos itens)
- [ ] 2. Discussão e conclusão (interpretação, limitações)
- [ ] 3. Uso de IA + link do código
