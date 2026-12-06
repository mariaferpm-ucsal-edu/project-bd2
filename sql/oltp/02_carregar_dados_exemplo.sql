-- Somente executar depois de 01_criar_tabelas.sql, em OLTP vazio.
DO $carga$
DECLARE
    tabela TEXT;
BEGIN
    LOCK TABLE oltp.categoria, oltp.laboratorio, oltp.loja, oltp.pessoa,
        oltp.cliente, oltp.funcionario, oltp.produto, oltp.venda,
        oltp.item_venda, oltp.nota_fiscal IN SHARE ROW EXCLUSIVE MODE;

    IF EXISTS (SELECT 1 FROM oltp.pessoa)
       OR EXISTS (SELECT 1 FROM oltp.cliente)
       OR EXISTS (SELECT 1 FROM oltp.funcionario)
       OR EXISTS (SELECT 1 FROM oltp.categoria)
       OR EXISTS (SELECT 1 FROM oltp.laboratorio)
       OR EXISTS (SELECT 1 FROM oltp.loja)
       OR EXISTS (SELECT 1 FROM oltp.produto)
       OR EXISTS (SELECT 1 FROM oltp.venda)
       OR EXISTS (SELECT 1 FROM oltp.item_venda)
       OR EXISTS (SELECT 1 FROM oltp.nota_fiscal) THEN
        RAISE EXCEPTION 'Carga interrompida: o OLTP ja possui dados. Nenhum registro foi inserido. Nao apague dados para repetir esta carga.';
    END IF;

    INSERT INTO oltp.categoria(id, nome) VALUES
        (1, 'Higiene'), (2, 'Cuidados infantis'), (3, 'Cosmeticos'),
        (4, 'Medicamentos'), (5, 'Acessorios');
    INSERT INTO oltp.laboratorio(id, nome)
    SELECT i, 'Fabricante Ficticio ' || i FROM generate_series(1, 5) AS g(i);

    INSERT INTO oltp.loja(id, nome, cnpj, logradouro, numero, cep, cidade, uf)
    SELECT i, 'Farmacia Exemplo - ' || cidade, lpad(i::TEXT, 14, '0'),
        'Rua Demonstrativa', i::TEXT, '00000000', cidade, uf
    FROM (VALUES
        (1, 'Salvador', 'BA'), (2, 'Feira de Santana', 'BA'),
        (3, 'Aracaju', 'SE')
    ) AS l(i, cidade, uf);

    INSERT INTO oltp.pessoa(id, nome, cpf, logradouro, numero, cep, cidade, uf, atualizado_em)
    SELECT i, 'Cliente Exemplo ' || lpad(i::TEXT, 3, '0'), lpad(i::TEXT, 11, '0'),
        'Rua Demonstrativa', i::TEXT, '00000000', l.cidade, l.uf,
        TIMESTAMP '2023-12-01 09:00:00'
    FROM generate_series(1, 20) AS g(i)
    JOIN oltp.loja l ON l.id = 1 + (i - 1) % 3;
    INSERT INTO oltp.cliente(id, cadastrado_em)
    SELECT i, TIMESTAMP '2023-12-01 09:00:00' FROM generate_series(1, 20) AS g(i);

    INSERT INTO oltp.pessoa(id, nome, cpf, logradouro, numero, cep, cidade, uf, atualizado_em)
    SELECT i, 'Funcionario Exemplo ' || (i - 20), lpad(i::TEXT, 11, '0'),
        'Rua Demonstrativa', i::TEXT, '00000000', l.cidade, l.uf,
        TIMESTAMP '2023-12-01 09:00:00'
    FROM generate_series(21, 26) AS g(i)
    JOIN oltp.loja l ON l.id = 1 + (i - 21) % 3;
    INSERT INTO oltp.funcionario(id, matricula, loja_id)
    SELECT i, 'EXEMPLO-' || (i - 20), 1 + (i - 21) % 3
    FROM generate_series(21, 26) AS g(i);

    INSERT INTO oltp.produto(id, nome, apresentacao, preco_atual, categoria_id, laboratorio_id)
    SELECT i,
        CASE i
            WHEN 1 THEN 'Shampoo Exemplo' WHEN 2 THEN 'Condicionador Exemplo'
            WHEN 3 THEN 'Escova dental Exemplo' WHEN 4 THEN 'Creme dental Exemplo'
            WHEN 5 THEN 'Fralda Exemplo' WHEN 6 THEN 'Lencos umedecidos Exemplo'
            ELSE 'Produto demonstrativo ' || lpad(i::TEXT, 3, '0')
        END,
        'Unidade de demonstracao', (5 + i * 0.75)::NUMERIC(12,2),
        CASE WHEN i <= 4 THEN 1 WHEN i <= 6 THEN 2
            ELSE 1 + (i - 1) % 5 END,
        1 + (i - 1) % 5
    FROM generate_series(1, 20) AS g(i);

    INSERT INTO oltp.venda(id, cliente_id, funcionario_id, loja_id, data_hora, status, atualizado_em)
    SELECT i, 1 + ((i - 1) * 7) % 20, 21 + (i - 1) % 6, 1 + (i - 1) % 3,
        momento, 'CONCLUIDA', momento
    FROM generate_series(1, 60) AS g(i)
    CROSS JOIN LATERAL (
        SELECT TIMESTAMP '2024-01-01 08:00:00'
            + ((i - 1) * 730 / 59) * INTERVAL '1 day'
            + ((i - 1) % 12) * INTERVAL '1 hour' AS momento
    ) AS d;
    WITH linhas AS (
        SELECT id AS venda_id, 1 AS linha,
            CASE WHEN id % 10 IN (0, 1, 2) THEN 1
                 WHEN id % 10 IN (3, 4) THEN 3
                 WHEN id % 10 IN (5, 6) THEN 5
                 ELSE 7 + ((id / 10) * 3 + id % 10 - 7) % 14 END AS produto_id
        FROM oltp.venda
        UNION ALL
        SELECT id, 2,
            CASE WHEN id % 10 IN (0, 1) THEN 2
                 WHEN id % 10 = 3 THEN 4
                 WHEN id % 10 = 5 THEN 6
                 ELSE 7 + ((id / 10) * 3 + 6) % 14 END
        FROM oltp.venda WHERE id % 10 IN (0, 1, 3, 5, 8)
    )
    INSERT INTO oltp.item_venda(id, venda_id, produto_id, numero_linha,
        quantidade, preco_unitario, desconto_valor)
    SELECT row_number() OVER (ORDER BY v.venda_id, v.linha), v.venda_id,
        p.id, v.linha, 1 + (v.venda_id + v.linha) % 3, p.preco_atual,
        round(p.preco_atual * (1 + (v.venda_id + v.linha) % 3)
            * CASE WHEN v.venda_id % 7 = 0 THEN 0.10 ELSE 0 END, 2)
    FROM linhas v JOIN oltp.produto p ON p.id = v.produto_id;

    INSERT INTO oltp.nota_fiscal(id, venda_id, numero, serie, emitida_em)
    SELECT id, id, lpad(id::TEXT, 10, '0'), 'TESTE', data_hora + INTERVAL '5 minutes'
    FROM oltp.venda;

    FOREACH tabela IN ARRAY ARRAY[
        'categoria', 'laboratorio', 'loja', 'pessoa', 'produto',
        'venda', 'item_venda', 'nota_fiscal'
    ] LOOP
        EXECUTE format('SELECT setval(pg_get_serial_sequence(%L, ''id''), max(id), true) FROM oltp.%I',
            'oltp.' || tabela, tabela);
    END LOOP;
    RAISE NOTICE 'Base ficticia carregada: 20 clientes, 20 produtos, 3 lojas, 60 vendas e 90 itens.';
END;
$carga$;
