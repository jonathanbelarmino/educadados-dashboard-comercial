# Medidas DAX

Todas as medidas ficam na tabela vazia `_Medidas`. Nomes de tabela conforme o modelo do Power BI (`Vendas`, `Itens_venda`, `Filiais`, `Vendedores`, `Profissionais`, `Grupos_servico`, `Servicos`, `Metas_valor`, `Metas_quantidade`).

## 1. Base

```dax
Valor Líquido     = SUM(Vendas[valor_liquido])
Nº Vendas         = COUNTROWS(Vendas)
Valor Bruto Itens = SUM(Itens_venda[valor_total])
Qtd Itens         = SUM(Itens_venda[quantidade])
```

## 2. Realizado conforme o corte do visual

Grupo e serviço usam os itens (o desconto não é rateado por item). Os demais cortes usam as vendas.

```dax
_Corte Itens =
ISINSCOPE(Grupos_servico[grupo_servico]) || ISINSCOPE(Servicos[servico])

Valor      = IF([_Corte Itens], [Valor Bruto Itens], [Valor Líquido])
Quantidade = IF([_Corte Itens], [Qtd Itens], [Nº Vendas])
```

## 3. Metas por nível

As metas existem em quatro níveis (Produto, Serviço, Vendedor, Profissional). **Os níveis não se somam entre si.** Cada corte lê o seu nível.

```dax
Meta Valor Filial =
CALCULATE(
    SUM(Metas_valor[meta_valor]),
    Metas_valor[nivel] = "Produto",
    REMOVEFILTERS(Vendedores), REMOVEFILTERS(Profissionais),
    REMOVEFILTERS(Servicos),   REMOVEFILTERS(Grupos_servico)
)

Meta Valor Grupo =
CALCULATE(SUM(Metas_valor[meta_valor]), Metas_valor[nivel] = "Produto")

-- relacionamento Metas_valor[codigo_servico] -> Servicos é INATIVO; TREATAS faz a ligação
Meta Valor Serviço =
CALCULATE(
    SUM(Metas_valor[meta_valor]),
    Metas_valor[nivel] = "Serviço",
    REMOVEFILTERS(Grupos_servico),
    TREATAS(VALUES(Servicos[codigo_servico]), Metas_valor[codigo_servico])
)

Meta Valor Vendedor =
CALCULATE(SUM(Metas_valor[meta_valor]), Metas_valor[nivel] = "Vendedor")

Meta Valor Profissional =
CALCULATE(SUM(Metas_valor[meta_valor]), Metas_valor[nivel] = "Profissional")
```

As medidas de quantidade são análogas, sobre `Metas_quantidade[meta_quantidade]`. A diferença é que a **meta de quantidade da filial vem do nível Vendedor**:

```dax
Meta Qtd Filial =
CALCULATE(
    SUM(Metas_quantidade[meta_quantidade]),
    Metas_quantidade[nivel] = "Vendedor",
    REMOVEFILTERS(Vendedores), REMOVEFILTERS(Profissionais),
    REMOVEFILTERS(Servicos),   REMOVEFILTERS(Grupos_servico)
)
```

## 4. Meta que escolhe o nível sozinha

`ISINSCOPE` descobre qual coluna está nas linhas do visual e o `SWITCH` escolhe a meta correspondente. Para rede e cidade, soma-se a meta de cada filial.

```dax
Meta Valor =
VAR _m =
    SWITCH(
        TRUE(),
        ISINSCOPE(Servicos[servico]),                [Meta Valor Serviço],
        ISINSCOPE(Grupos_servico[grupo_servico]),    [Meta Valor Grupo],
        ISINSCOPE(Vendedores[vendedor_exibicao]),    [Meta Valor Vendedor],
        ISINSCOPE(Profissionais[nome]),              [Meta Valor Profissional],
        SUMX(VALUES(Filiais[codigo_filial]),         [Meta Valor Filial])
    )
RETURN IF(_m = 0, BLANK(), _m)
```

`Meta Quantidade` segue a mesma estrutura, com `Meta Qtd Serviço`, `Meta Qtd Grupo`, `Meta Qtd Vendedor`, `Meta Qtd Profissional` e `Meta Qtd Filial`.

## 5. Atingimento e "sem meta"

Quando não existe meta, o relatório mostra **"sem meta"**, nunca 0%.

```dax
% Ating Valor = DIVIDE(COALESCE([Valor], 0), [Meta Valor])
% Ating Qtd   = DIVIDE(COALESCE([Quantidade], 0), [Meta Quantidade])

% Ating Valor (texto) =
IF(
    ISBLANK([Meta Valor]),
    IF(ISBLANK([Valor]), BLANK(), "sem meta"),
    FORMAT([% Ating Valor], "0.0%", "pt-BR")
)
```

O `IF(ISBLANK...)` externo evita que a matriz liste todos os vendedores e profissionais, já que uma medida de texto nunca é vazia.

## 6. Status, cor e rótulo

```dax
Status Valor =
SWITCH(
    TRUE(),
    ISBLANK([Meta Valor]) && ISBLANK([Valor]), BLANK(),
    ISBLANK([Meta Valor]), "Sem meta",
    COALESCE([Valor], 0) >= [Meta Valor], "Acima da meta",
    "Abaixo da meta"
)

Cor Valor =
SWITCH([Status Valor],
    "Acima da meta",  "#0B5C7A",   -- azul petróleo
    "Abaixo da meta", "#E8820C",   -- laranja
    "#4B5563")                     -- cinza (sem meta)

Rótulo Combinado =
IF(
    ISBLANK([Valor]), BLANK(),
    "R$ " & FORMAT([Valor], "#,0", "pt-BR") & " | Qtd " & FORMAT([Quantidade], "#,0", "pt-BR")
)
```

`Status Qtd` e `Cor Qtd` são análogas, usando `Meta Quantidade` e `Quantidade`.

## 7. Cartões em texto

O visual de cartão novo abrevia números grandes (Mi/Mil) e não deixa desligar. Para mostrar o valor completo, os cartões usam medidas de texto:

```dax
Cartão Valor Líquido = "R$ " & FORMAT([Valor Líquido], "#,0.00", "pt-BR")
Cartão Nº Vendas     = FORMAT([Nº Vendas], "#,0", "pt-BR")
```
