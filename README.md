# Dashboard Comercial — Rede Aurora Odontologia (Power BI)

Projeto do Bootcamp **EducaDados**, idealizado pelo professor Felipy Morais.
Relatório em Power BI com **2 telas** para a diretoria comercial acompanhar **valor líquido** e **quantidade vendida** contra as **metas**, em 7 cortes: rede, filial, cidade, vendedor, profissional, grupo de serviço e serviço.

![Tela 1 – Visão geral](imagens/tela1-visao-geral.png)
![Tela 2 – Detalhamento](imagens/tela2-detalhamento.png)

## O problema

A diretoria precisava ver, em poucos segundos, se a rede estava batendo as metas, e conseguir descer até o nível do vendedor, do profissional e do serviço. Os dados vieram em **11 planilhas** (vendas, itens, cadastros e duas tabelas de metas).

## Resultado (setembro/2026)

| Indicador | Realizado | Meta | Atingimento |
|---|---|---|---|
| Valor líquido | R$ 9.760.630,53 | R$ 9.597.137,26 | **101,7%** |
| Nº de vendas | 1.745 | 1.777 | **98,2%** |

A rede bateu a meta de valor mesmo ficando um pouco abaixo da meta de quantidade.

## O que o relatório tem

**Tela 1 – Visão geral**
- 6 cartões: valor líquido, nº de vendas, metas e % de atingimento
- Barras por filial e top 10 cidades, com rótulo combinado `R$ valor | Qtd vendas`
- Colunas por grupo de serviço com linha de meta
- Evolução mensal do valor contra a meta

**Tela 2 – Detalhamento**
- Matriz de vendedores e matriz de profissionais, com valor, meta, % e quantidade
- Tabela de serviços, com "sem meta" onde não há meta cadastrada

**Em ambas:** segmentações de ano e mês sincronizadas, navegação entre as telas, e cores com significado: **azul** acima da meta, **laranja** abaixo da meta e **cinza** sem meta.

## Decisões técnicas

**Modelo em estrela, sem caminhos ambíguos.** 11 tabelas, relacionamentos muitos-para-um com filtro em uma direção. As colunas `codigo_filial` de vendedores e profissionais ficam só como atributo, para não criar dois caminhos até a filial. Diagrama em [`docs/modelo.dbml`](docs/modelo.dbml) (cole em [dbdiagram.io](https://dbdiagram.io/d)).

![Modelo de dados](imagens/modelo-de-dados.png)

**Metas em quatro níveis que não se somam.** Existem metas de Produto, Serviço, Vendedor e Profissional. Cada corte do relatório lê o nível correto: a meta de valor da filial é a soma do nível Produto, e a de quantidade vem do nível Vendedor. Rede e cidade somam as metas das filiais.

**Uma medida só para vários cortes.** `ISINSCOPE` + `SWITCH` fazem a medida `Meta Valor` escolher sozinha o nível conforme o visual. Para o nível Serviço, o relacionamento fica inativo e a ligação é feita com `TREATAS`.

**"Sem meta" em vez de 0%.** Sem meta cadastrada, o relatório diz isso, em vez de mostrar um fracasso que não aconteceu.

**"Quantidade" muda de significado conforme o corte.** Nas visões de rede, filial, cidade, vendedor e profissional é o número de vendas. Nas de grupo e serviço são os itens vendidos (com o valor bruto dos itens).

**Conferência dos números.** Os valores do relatório foram validados contra um cálculo independente feito em Python (pandas) sobre as planilhas.

Todas as fórmulas estão comentadas em [`dax/medidas.md`](dax/medidas.md).

## Estrutura do repositório

```
├── README.md
├── imagens/            # prints das telas e do modelo de dados
├── docs/modelo.dbml    # modelo relacional (dbdiagram.io)
├── dax/medidas.md      # medidas DAX comentadas
├── power-query/consultas.m   # importação e tipagem das 11 planilhas
└── Fase1_Comercial.pbix      # relatório (ver nota abaixo)
```

## Como reproduzir

1. Abra o Power BI Desktop e crie as consultas de [`power-query/consultas.m`](power-query/consultas.m) (uma consulta por bloco). Troque o caminho da consulta `Arquivos` pela pasta onde estão as planilhas.
2. Crie os relacionamentos conforme [`docs/modelo.dbml`](docs/modelo.dbml), com `Metas_*[codigo_servico] → Servicos` **inativo**.
3. Crie a tabela `_Medidas` e as medidas de [`dax/medidas.md`](dax/medidas.md).

## Ferramentas

Power BI Desktop · Power Query (M) · DAX · modelagem dimensional

## Aprendizados

- O modelo vem antes do gráfico: com a modelagem certa, o visual fica simples e os números batem.
- Nem todo número pode ser somado: metas de níveis diferentes pedem medidas que respeitem o contexto.
- Pequenos detalhes de leitura (legendas, "sem meta", cores com significado) fazem o dashboard servir a quem decide.

## Créditos

Bootcamp **EducaDados** — professor **Felipy Morais**.
Base de dados fornecida pelo bootcamp (não incluída neste repositório).

---
**Autor:** Jonathan Belarmino de Oliveira · [LinkedIn](https://www.linkedin.com/in/jonathan-belarmino-939740360/)
