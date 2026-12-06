SELECT 'clientes' AS tabela, count(*) AS registros FROM oltp.cliente
UNION ALL SELECT 'funcionarios', count(*) FROM oltp.funcionario
UNION ALL SELECT 'lojas', count(*) FROM oltp.loja
UNION ALL SELECT 'produtos', count(*) FROM oltp.produto
UNION ALL SELECT 'vendas', count(*) FROM oltp.venda
UNION ALL SELECT 'itens_vendidos', count(*) FROM oltp.item_venda
UNION ALL SELECT 'notas_fiscais', count(*) FROM oltp.nota_fiscal;

SELECT min(data_hora)::DATE AS primeira_venda,
    max(data_hora)::DATE AS ultima_venda,
    count(DISTINCT extract(YEAR FROM data_hora)) AS anos,
    count(DISTINCT cliente_id) AS clientes_com_compras,
    count(DISTINCT loja_id) AS lojas_com_vendas
FROM oltp.venda;

SELECT status, count(*) AS vendas FROM oltp.venda GROUP BY status;

SELECT count(*) AS compras, count(*) FILTER (WHERE produtos = 1) AS compras_unitarias,
    count(*) FILTER (WHERE produtos > 1) AS compras_com_varios_produtos
FROM (SELECT venda_id, count(DISTINCT produto_id) AS produtos
      FROM oltp.item_venda GROUP BY venda_id) AS cestas;

SELECT sum(quantidade * preco_unitario) AS valor_bruto,
    sum(desconto_valor) AS desconto,
    sum(quantidade * preco_unitario - desconto_valor) AS valor_liquido
FROM oltp.item_venda;

SELECT count(*) AS inconsistencias_de_loja
FROM oltp.venda v JOIN oltp.funcionario f ON f.id = v.funcionario_id
WHERE v.loja_id <> f.loja_id;
