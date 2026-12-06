-- Executar somente APOS os quatro scripts sql/etl/.
SELECT 'OLTP' AS origem, count(*) AS itens, count(DISTINCT venda_id) AS vendas,
    sum(quantidade) AS quantidade, sum(quantidade * preco_unitario) AS valor_bruto,
    sum(desconto_valor) AS desconto,
    sum(quantidade * preco_unitario - desconto_valor) AS valor_liquido
FROM oltp.item_venda
UNION ALL
SELECT 'Estrela', count(*), count(DISTINCT venda_id_origem), sum(quantidade),
    sum(valor_bruto), sum(desconto_valor), sum(valor_liquido)
FROM dw.fato_venda
UNION ALL
SELECT 'Floco de neve', count(*), count(DISTINCT venda_id_origem), sum(quantidade),
    sum(valor_bruto), sum(desconto_valor), sum(valor_liquido)
FROM dw_floco.fato_venda;

SELECT 'Estrela' AS modelo, count(*) AS datas FROM dw.dim_tempo
UNION ALL SELECT 'Floco de neve', count(*) FROM dw_floco.dim_tempo;
