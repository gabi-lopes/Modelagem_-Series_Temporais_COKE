# 📈 Modelagem de Séries Temporais e Volatilidade - Ação COKE (Coca-Cola Consolidated)

Este projeto foi desenvolvido como parte da disciplina **Econometria III** da **Universidade Federal do ABC (UFABC)**.  
O objetivo foi aplicar técnicas de **análise e modelagem de séries temporais financeiras**, desde a verificação de estacionariedade até a modelagem da volatilidade condicional via modelos da família **GARCH**.

---

## 🎯 Objetivo

O estudo teve como propósito analisar a **dinâmica dos preços e retornos diários** da ação da **Coca-Cola Consolidated (COKE)**, avaliando:

- A presença de **raiz unitária** e necessidade de diferenciação da série.  
- A estrutura da **média condicional**, via modelos ARIMA.  
- A presença de **heterocedasticidade condicional** e modelagem da variância com **GARCH, EGARCH, TARCH e APARCH**.  
- A existência (ou não) de **efeito alavancagem** — choques negativos com impacto diferenciado sobre a volatilidade.

---

## 📊 Dados Utilizados

| Item | Descrição |
|------|------------|
| **Ativo** | COKE – Coca-Cola Consolidated, Inc. |
| **Fonte** | Yahoo Finance (via `quantmod`) |
| **Período** | 01/06/2018 a 31/12/2019 |
| **Número de observações** | 398 |
| **Frequência** | Diária |

---

## ⚙️ Metodologia

### 1. Análise de Estacionariedade

- A série de preços foi testada quanto à presença de raiz unitária usando o **teste ADF (Dickey-Fuller Aumentado)** via `ur.df()`.  
- Foram estimadas três especificações: com tendência, apenas constante e sem termos determinísticos.

📌 **Resultado:**  
Não se rejeitou a hipótese nula de raiz unitária — a série **não é estacionária**.  
Após aplicar a **primeira diferença**, a série se tornou estacionária.

---

### 2. Modelagem da Média Condicional (ARIMA)

Foram testados diferentes modelos ARIMA para capturar a dinâmica dos retornos:

| Modelo | Resultado |
|---------|------------|
| ARIMA(1,1,0) | Melhor ajuste; parâmetro significativo; resíduos sem autocorrelação |
| ARIMA(2,1,0) | Segundo termo não significativo |
| ARIMA(1,1,1) | Parâmetros sem significância estatística |

📌 **Conclusão:** O modelo **ARIMA(1,1,0)** foi o mais adequado para representar a média condicional da série.

---

### 3. Análise da Volatilidade (Modelos ARCH e GARCH)

Após calcular os **retornos logarítmicos** (`r.COKE <- dailyReturn(COKE, type = "log")`), foi analisada a presença de heterocedasticidade.

#### 🔹 Testes preliminares:
- **Ljung-Box:** indicou autocorrelação nos retornos ao quadrado.  
- **ARCH Test:** confirmou a existência de heterocedasticidade condicional.

#### 🔹 Modelagem da variância:

| Modelo | Principais Resultados |
|---------|------------------------|
| **ARCH(1)** | α₁ significante, mas resíduos ainda autocorrelacionados |
| **ARCH(2)** | Melhor ajuste segundo AIC/BIC e resíduos bem comportados |
| **GARCH(2,1)** | Parâmetros β não significativos |

📌 **Conclusão parcial:**  
O modelo **ARCH(2)** foi o mais adequado para representar a volatilidade da ação COKE.

---

### 4. Efeitos Assimétricos (Efeito Alavancagem)

Foram testadas versões assimétricas para verificar se choques negativos impactam a volatilidade de forma diferenciada:

| Modelo | Descrição | Resultado |
|---------|------------|------------|
| **EGARCH(2,1)** | Assimetria logarítmica | γ significativo, mas β não significativo |
| **TARCH(2,0)** | Choques positivos/negativos separados | Parâmetros não significativos |
| **APARCH(2,0)** | Assimetria com potência ajustável | Parâmetros sem significância |

📌 **Conclusão final:**  
Não há evidências de **efeito alavancagem** nos retornos da ação COKE durante o período analisado.

---

## 🧠 Principais Conclusões

✅ A série de preços apresenta **raiz unitária** (não estacionária).  
✅ Após a primeira diferença, a série de retornos se torna **estacionária**.  
✅ A volatilidade é **condicionalmente heterocedástica**, justificando o uso de modelos ARCH/GARCH.  
✅ O modelo **ARIMA(1,1,0)** representa a média condicional.  
✅ O modelo **ARCH(2)** representa a variância condicional.  
❌ Nenhum modelo apresentou **efeito alavancagem** estatisticamente relevante.

---

## 📦 Pacotes Utilizados

| Pacote | Finalidade |
|--------|-------------|
| **quantmod** | Coleta de dados financeiros e cálculo de retornos |
| **forecast** | Estimação de modelos ARIMA |
| **FinTS** | Teste ARCH para heterocedasticidade |
| **rugarch** | Modelagem GARCH, EGARCH, TARCH e APARCH |
| **urca** | Teste de raiz unitária (ADF) |

---

## 🖼️ Visualizações e Gráficos

Para fins de reprodutibilidade e documentação visual, recomenda-se incluir os seguintes gráficos na pasta `/figures`:

| Figura | Descrição | Nome sugerido |
|--------|------------|----------------|
| Série de preços | Gráfico original de fechamento | `figures/serie_preco_coke.png` |
| Retornos diários | Série temporal dos retornos logarítmicos | `figures/retornos_log.png` |
| FAC/FACP dos retornos | Verificação de autocorrelação | `figures/fac_retornos.png` |
| FAC/FACP dos retornos ao quadrado | Indício de heterocedasticidade | `figures/fac_retornos_quadrado.png` |
| Diagnóstico ARCH(2) | FAC dos resíduos padronizados | `figures/arch2_diagnostico.png` |
| Forecast ARIMA(1,1,0) | Previsão 6 e 12 passos à frente | `figures/arima_previsao.png` |

Exemplo de visualização no README:

![Série de retornos logarítmicos](figures/retornos_log.png)
> Gráfico da série de retornos diários da ação COKE no período analisado.

---

## 🖥️ Como Executar o Projeto

### 1. Instalar os pacotes necessários

```r
install.packages(c("quantmod", "forecast", "FinTS", "rugarch", "urca"))
