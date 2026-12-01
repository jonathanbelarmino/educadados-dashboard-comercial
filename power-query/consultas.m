// ============================================================
// FASE 1 COMERCIAL - SCRIPTS DO POWER QUERY
// Como usar: Transformar dados > Nova Fonte > Consulta em Branco >
// Editor Avancado > apague tudo, cole o bloco > Concluido >
// renomeie a consulta (painel Propriedades) com o nome indicado.
// ============================================================


// ---------- CONSULTA 1: Arquivos (troque o caminho pela sua pasta) ----------
// Depois: botao direito na consulta > desmarcar "Habilitar carregamento"
let
    Fonte = Folder.Files("C:\caminho\da\sua\pasta")
in
    Fonte


// ---------- CONSULTA: cidades ----------
let
    Fonte = Excel.Workbook(Arquivos{[Name = "cidades.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "cidades", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"codigo_cidade", Int64.Type}, {"cidade", type text}, {"uf", type text},
        {"estado", type text}, {"regiao", type text}, {"latitude", type number},
        {"longitude", type number}, {"populacao_aprox", Int64.Type}})
in
    Tipos


// ---------- CONSULTA: filiais ----------
let
    Fonte = Excel.Workbook(Arquivos{[Name = "filiais.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "filiais", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"codigo_filial", Int64.Type}, {"nome", type text}, {"nome_abreviado", type text},
        {"codigo_cidade", Int64.Type}, {"regional", type text}, {"cluster", type text},
        {"sabado_dia_util", type text}, {"unidade_ativa", type text},
        {"data_inauguracao", type date}, {"data_encerramento", type date}})
in
    Tipos


// ---------- CONSULTA: vendedores (inclui a coluna vendedor_exibicao) ----------
let
    Fonte = Excel.Workbook(Arquivos{[Name = "vendedores.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "vendedores", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"codigo_vendedor", Int64.Type}, {"nome", type text},
        {"codigo_filial", Int64.Type}, {"ativo", type logical}}),
    Exibicao = Table.AddColumn(Tipos, "vendedor_exibicao",
        each [nome] & " - Filial " & Text.From([codigo_filial]), type text)
in
    Exibicao


// ---------- CONSULTA: profissionais ----------
let
    Fonte = Excel.Workbook(Arquivos{[Name = "profissionais.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "profissionais", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"codigo_profissional", Int64.Type}, {"nome", type text},
        {"especialidade", type text}, {"codigo_filial", Int64.Type}, {"ativo", type logical}})
in
    Tipos


// ---------- CONSULTA: grupos_servico ----------
let
    Fonte = Excel.Workbook(Arquivos{[Name = "grupos_servico.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "grupos_servico", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"codigo_grupo_servico", Int64.Type}, {"grupo_servico", type text}})
in
    Tipos


// ---------- CONSULTA: servicos ----------
let
    Fonte = Excel.Workbook(Arquivos{[Name = "servicos.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "servicos", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"codigo_servico", Int64.Type}, {"servico", type text},
        {"codigo_grupo_servico", Int64.Type}, {"valor_tabela", Currency.Type}})
in
    Tipos


// ---------- CONSULTA: calendario ----------
let
    Fonte = Excel.Workbook(Arquivos{[Name = "calendario.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "calendario", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"data", type date}, {"ano", Int64.Type}, {"mes_numero", Int64.Type},
        {"mes_nome", type text}, {"mes_abreviado", type text}, {"mes_ano", type text},
        {"ano_mes", type text}, {"trimestre", Int64.Type}, {"semana_do_ano", Int64.Type},
        {"dia", Int64.Type}, {"dia_semana_numero", Int64.Type}, {"dia_semana_nome", type text},
        {"fim_de_semana", type logical}, {"feriado_nacional", type logical},
        {"nome_feriado_nacional", type text}, {"dia_util", type logical}})
in
    Tipos


// ---------- CONSULTA: vendas ----------
let
    Fonte = Excel.Workbook(Arquivos{[Name = "vendas.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "vendas", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"codigo_venda", Int64.Type}, {"data", type date}, {"codigo_filial", Int64.Type},
        {"codigo_cliente", Int64.Type}, {"codigo_profissional", Int64.Type},
        {"codigo_vendedor", Int64.Type}, {"codigo_usuario", Int64.Type},
        {"codigo_midia", Int64.Type}, {"valor_bruto", Currency.Type},
        {"valor_desconto", Currency.Type}, {"valor_liquido", Currency.Type},
        {"forma_pagamento", type text}, {"cliente_novo", type text}})
in
    Tipos


// ---------- CONSULTA: itens_venda ----------
let
    Fonte = Excel.Workbook(Arquivos{[Name = "itens_venda.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "itens_venda", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"codigo_item_venda", Int64.Type}, {"codigo_venda", Int64.Type},
        {"codigo_servico", Int64.Type}, {"quantidade", Int64.Type},
        {"valor_unitario", Currency.Type}, {"valor_total", Currency.Type}})
in
    Tipos


// ---------- CONSULTA: metas_valor ----------
// NAO substitua os valores nulos (null) das colunas de chave: eles indicam o nivel da meta.
let
    Fonte = Excel.Workbook(Arquivos{[Name = "metas_valor.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "metas_valor", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"codigo_meta_valor", Int64.Type}, {"codigo_filial", Int64.Type}, {"mes", type date},
        {"nivel", type text}, {"codigo_grupo_servico", Int64.Type}, {"codigo_servico", Int64.Type},
        {"codigo_vendedor", Int64.Type}, {"codigo_profissional", Int64.Type},
        {"meta_valor", Currency.Type}})
in
    Tipos


// ---------- CONSULTA: metas_quantidade ----------
let
    Fonte = Excel.Workbook(Arquivos{[Name = "metas_quantidade.xlsx"]}[Content], true, true),
    Dados = Fonte{[Item = "metas_quantidade", Kind = "Sheet"]}[Data],
    Tipos = Table.TransformColumnTypes(Dados, {
        {"codigo_meta_quantidade", Int64.Type}, {"codigo_filial", Int64.Type}, {"mes", type date},
        {"nivel", type text}, {"codigo_grupo_servico", Int64.Type}, {"codigo_servico", Int64.Type},
        {"codigo_vendedor", Int64.Type}, {"codigo_profissional", Int64.Type},
        {"meta_quantidade", Int64.Type}})
in
    Tipos
