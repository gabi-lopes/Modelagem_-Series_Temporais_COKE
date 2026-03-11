#########################################################################
# Projeto Econométrico - Modelagem de Série Temporal (Preço da Ação COKE)
# Autor: Gabriela Lopes
# Descrição: Este script realiza a análise e modelagem da volatilidade 
# da ação COKE (Coca-Cola Consolidated) utilizando modelos GARCH.
#########################################################################

# Instalação dos pacotes necessários (executar apenas uma vez)
install.packages("quantmod")   # Obtenção e manipulação de dados financeiros
install.packages("jsonlite")   # Manipulação de dados em formato JSON
install.packages("forecast")   # Ferramentas para análise de séries temporais
install.packages("FinTS")      # Testes estatísticos específicos para finanças
install.packages("rugarch")    # Modelagem GARCH univariada

# Carregamento das bibliotecas
library(quantmod)
library(jsonlite)
library(forecast)
library(FinTS)
library(rugarch)

#########################################################################
# Coleta e visualização dos dados
#########################################################################

# Importa os dados da ação COKE (Coca-Cola Consolidated) entre 31/12/2018 e 01/01/2020
getSymbols("COKE", from="2018-12-31", to="2020-01-01") 

# Exibe o gráfico de velas (candlestick chart) da série de preços
candleChart(COKE, multi.col=TRUE, theme="white")

# Verifica as dimensões do objeto COKE (número de observações e variáveis)
dim(COKE)

#########################################################################
# Transformação da série: cálculo dos retornos diários logarítmicos
#########################################################################

# Calcula os retornos diários logarítmicos da ação
r.COKE <- dailyReturn(COKE, type="log")			

# Plota a série temporal dos retornos
plot.ts(r.COKE)

# Exibe a série dos retornos com gráficos auxiliares (ACF, PACF)
tsdisplay(r.COKE)

# Exibe a série dos retornos ao quadrado (para observar heterocedasticidade)
tsdisplay(r.COKE^2)

#########################################################################
# Testes para Autocorrelação Serial e para Heterocedasticidade
#########################################################################

# Teste de Ljung-Box para autocorrelação até o lag 12
# H0: não existe autocorrelação até o lag indicado
# Se o p-valor < 0.05, rejeita-se H0 (existe autocorrelação)
Box.test(r.COKE, 12, type="Ljung-Box")

# Teste de Ljung-Box aplicado aos quadrados dos retornos
# Serve para identificar dependência na variância (indício de heterocedasticidade)
Box.test(r.COKE^2, 12, type="Ljung-Box")

# Teste ARCH (Engle, 1982)
# H0: não há efeito ARCH (variância constante)
# Se o p-valor < 0.05, rejeita-se H0, indicando presença de heterocedasticidade condicional
ArchTest(r.COKE, lags=8, demean = TRUE)

#########################################################################
# Especificação e estimação de modelos ARMA(p,q)-GARCH(m,s)
#########################################################################

# Modelo GARCH(1,0) com média ARMA(0,0)
# sGARCH indica o modelo GARCH "simples" (padrão)
garch.spec <- ugarchspec(
  variance.model = list(model = "sGARCH", garchOrder = c(1,0)), 
  mean.model = list(armaOrder = c(0, 0), include.mean = TRUE)
)

# Ajusta o modelo aos retornos da série
garch.fit <- ugarchfit(garch.spec, data=r.COKE)
garch.fit

# Plota diagnósticos do modelo ajustado (resíduos, volatilidade condicional, etc.)
plot(garch.fit, which="all")

#########################################################################
# Modelo GARCH(1,1)
#########################################################################

garch.spec <- ugarchspec(
  variance.model = list(model = "sGARCH", garchOrder = c(1,1)), 
  mean.model = list(armaOrder = c(0, 0), include.mean = TRUE)
)
garch.fit <- ugarchfit(garch.spec, data=r.COKE)
garch.fit
plot(garch.fit, which="all")

#########################################################################
# Modelo GARCH(2,0)
#########################################################################

garch.spec <- ugarchspec(
  variance.model = list(model = "sGARCH", garchOrder = c(2,0)), 
  mean.model = list(armaOrder = c(0, 0), include.mean = TRUE)
)
garch.fit <- ugarchfit(garch.spec, data=r.COKE)
garch.fit
plot(garch.fit, which="all")

#########################################################################
# Modelo GARCH(2,1)
#########################################################################

garch.spec <- ugarchspec(
  variance.model = list(model = "sGARCH", garchOrder = c(2,1)), 
  mean.model = list(armaOrder = c(0, 0), include.mean = TRUE)
)
garch.fit <- ugarchfit(garch.spec, data=r.COKE)
garch.fit

# Exibe os gráficos de diagnóstico do modelo GARCH(2,1)
plot(garch.fit, which="all")


##############################################
# Salvar arquivos
##############################################

pdf("relatorio_garch_coke.pdf", width = 8, height = 6)

# Aqui entram todos os gráficos que você quiser salvar:
plot.ts(r.COKE, main = "Retornos Logarítmicos - Ação COKE")
tsdisplay(r.COKE)
tsdisplay(r.COKE^2)
plot(garch.fit, which="all")

dev.off()

# Criar pasta
if(!dir.exists("figures")) dir.create("figures")

# Série de preços
png("figures/serie_preco_coke.png", width = 800, height = 600)
candleChart(COKE, multi.col = TRUE, theme = "white")
dev.off()

# Retornos logarítmicos
png("figures/retornos_log.png", width = 800, height = 600)
plot.ts(r.COKE, main = "Retornos Logarítmicos da Ação COKE")
dev.off()

# FAC e FACP dos retornos
png("figures/fac_retornos.png", width = 800, height = 600)
tsdisplay(r.COKE, main = "FAC e FACP dos Retornos")
dev.off()

# FAC e FACP dos retornos ao quadrado
png("figures/fac_retornos_quadrado.png", width = 800, height = 600)
tsdisplay(r.COKE^2, main = "FAC e FACP dos Retornos ao Quadrado")
dev.off()

# Diagnóstico do modelo GARCH
png("figures/arch2_diagnostico.png", width = 800, height = 600)
plot(garch.fit, which = "all")
dev.off()