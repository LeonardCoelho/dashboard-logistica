# 📦 Dashboard de Eficiência de Transportes

> Versão com **dados sintéticos** de um painel que desenvolvi e que foi usado nas apresentações de performance para a **gerência e os gestores da operação de transportes**.

![Power BI](https://img.shields.io/badge/Power%20BI-dashboard-F2C811?logo=powerbi&logoColor=black)
![PowerShell](https://img.shields.io/badge/PowerShell-dados%20sint%C3%A9ticos-5391FE?logo=powershell&logoColor=white)
![Dados](https://img.shields.io/badge/dados-100%25%20fict%C3%ADcios-lightgrey)

![Prévia dos indicadores calculados sobre a base sintética](images/previa_dashboard.png)

*Prévia dos principais indicadores, calculados sobre a base sintética de `data/`. O arquivo do Power BI (`.pbix`) está sendo refeito sobre essa base e volta em breve.*

---

## 🎯 Perguntas que o painel responde

- 🕒 **Pontualidade:** as transportadoras chegam no horário agendado para carregamento?
- 🚛 **Volume por perfil de veículo:** quais tipos de veículo mais carregam?
- 🏭 **Volume por CD e por transportadora:** onde está concentrada a operação (Pareto 80/20)?
- 💰 **Custo de frete por transportadora:** quem mais pesa no custo e como isso evolui no tempo?

---

## 🧱 Estrutura do Projeto

```
dashboard-logistica/
├── data/
│   └── base de dados.xlsx          # Base sintética (11 mil ordens de coleta)
├── images/
│   └── previa_dashboard.png        # Prévia dos indicadores
├── scripts/
│   └── gerar_base_sintetica.ps1    # Gera a base (semente fixa, sempre igual)
└── README.md
```

---

## 📊 Destaques do Dashboard

- **Pareto 80/20 de volume e de frete por transportadora**
- **Pontualidade na chegada ao CD** (no prazo × atrasado)
- **Distribuição de carregamentos por perfil de veículo**
- **Volume por CD de origem**
- **Tendência mensal de carregamentos**
- **Mapa interativo com os principais destinos**

---

## 🧪 Como os Dados Sintéticos Foram Gerados

Todos os dados são fictícios e foram gerados pelo script `scripts/gerar_base_sintetica.ps1` (PowerShell, sem dependências), com:

- Distribuições proporcionais realistas (ex.: concentração tipo Pareto entre 20 transportadoras fictícias)
- CDs de origem e destinos genéricos (capitais e cidades médias), sem relação com nenhuma operação real
- Campos típicos de operação logística:
  - Transportadora
  - Tipo de veículo
  - Cidade / Estado
  - Data do carregamento
  - Quantidade de caixas
  - Valor de frete
  - Indicador de pontualidade
- Volume simulado: ~17,6 milhões de caixas
- Frete agregado simulado: ~R$ 51,5 milhões

---

## 🛠️ Tecnologias Utilizadas

- **Power BI**
- **PowerShell (para gerar os dados sintéticos)**

---

## ▶️ Como Reproduzir

1. (Opcional) Gere a base de novo: `powershell -ExecutionPolicy Bypass -File scripts\gerar_base_sintetica.ps1`.
2. Abra o Power BI Desktop e importe `data/base de dados.xlsx`.
3. Monte os visuais descritos acima (Pareto, pontualidade, perfil de veículo, tendência mensal e mapa).

---

## 🚀 Possíveis Extensões

- Previsão de demanda com Prophet ou ARIMA
- Dashboard de performance de transportadoras com ranking por KPI
- Criação de API fake servindo dados logísticos
- Versão web do dashboard usando Streamlit

---

## 📚 Lições Aprendidas

- Boa parte da operação logística pode ser resumida em poucos KPIs estratégicos.
- Visualizações simples (Pareto, linha, barra e gauge) contam histórias poderosas.
- A criação de dados sintéticos é essencial para portfólios profissionais na área.
- Power BI + Python formam um combo forte para projetos de supply chain.

---

## ✉️ Contato

[LinkedIn — Leonardo Souza Coelho](https://www.linkedin.com/in/leoscoelho/)

Projetos de dados, logística, automação e IA.
