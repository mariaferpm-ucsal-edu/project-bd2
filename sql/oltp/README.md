# Base pequena de exemplo para o OLTP

Este pacote cria as tabelas que faltavam no schema `oltp` e insere dados
inteiramente fictícios para testar o ETL, as consultas OLAP e o Apriori.
O modelo segue os nomes de tabelas, colunas e relacionamentos das entidades
Java da `dev`, incluindo a herança JOINED de Pessoa, Cliente e Funcionario.

## O que será inserido

| Dados | Quantidade |
|---|---:|
| Clientes | 20 |
| Funcionários | 6 |
| Lojas | 3 |
| Produtos | 20 |
| Categorias | 5 |
| Laboratórios/fabricantes | 5 |
| Vendas concluídas | 60 |
| Itens de venda | 90 |
| Notas fiscais de teste | 60 |

Há 26 pessoas ao todo: 20 clientes e 6 funcionários. As vendas abrangem
01/01/2024 a 31/12/2025; 30 compras têm um produto e 30 têm dois.
Lojas em Salvador, Feira de Santana e Aracaju permitem testar filtros por
cidade e estado. Há compras nos dois anos e categorias usadas pelos SQLs OLAP.

## Como executar no pgAdmin

1. Extraia o ZIP dentro da pasta local `project-bd2`, preservando as subpastas.
   O único arquivo já existente que este pacote altera é
   `sql/etl/04_carga_dw.sql`; os demais ficam em `sql/oltp/`.
2. No pgAdmin, selecione o banco **vendas** e abra o Query Tool.
3. Abra e execute **todo** o arquivo `sql/oltp/01_criar_tabelas.sql`.
4. Abra e execute **todo** o arquivo `sql/oltp/02_carregar_dados_exemplo.sql`.
5. Execute `sql/oltp/03_validar_base.sql` para conferir os registros.
6. Com os modelos estrela e floco já criados, execute os scripts abaixo,
   um por vez e nesta ordem:

   - `sql/etl/01_ddl_staging.sql`
   - `sql/etl/02_extracao.sql`
   - `sql/etl/03_transformacao.sql`
   - `sql/etl/04_carga_dw.sql` (a versão incluída neste pacote)

7. Execute `sql/oltp/04_conferir_carga_dw.sql`. As três linhas devem mostrar
   **90 itens e 60 vendas**, com quantidades e totais monetários iguais.
8. Execute novamente os seus scripts `mineracao/preparar_dados.py` e
   `mineracao/executar_apriori.py`. O notebook também poderá usar esses dados.

Os scripts DDL dos modelos estrela e floco já foram executados no seu banco.
Não é necessário executá-los novamente: eles contêm `DROP TABLE` e recriam
as tabelas do DW. Se estiver montando outro banco vazio, esses dois DDLs
precisam ser executados antes do ETL.

## Comportamento dos scripts

- O DDL do OLTP não contém DROP/TRUNCATE. `IF NOT EXISTS` evita recriar
  tabelas, mas não atualiza nem valida estruturas antigas diferentes.
- A carga exige que as dez tabelas OLTP estejam vazias. Se houver dados,
  interrompe a operação sem apagar, misturar ou duplicar registros.
  Uma segunda execução dessa carga será recusada por esse motivo.
- A carga roda em um único bloco atômico. Não selecione trechos isolados.
- As sequências são ajustadas para novos INSERTs receberem IDs livres.
- Todas as vendas de exemplo são CONCLUIDA. O ETL existente não filtra
  status; esta alteração não muda essa regra do projeto.
- O ajuste no ETL preenche `dw_floco.dim_tempo` antes dos fatos. Sem ele,
  a primeira carga do floco pode terminar sem erro, mas com zero vendas.

## Limites desta demonstração

Esta base pequena atende aos testes iniciais. Ela não atende aos volumes
mínimos do roteiro completo (200 clientes, 100 produtos, 5 lojas e 2.000
vendas), que precisarão ser alcançados na versão final.

Nomes e documentos são marcadores fictícios, sem validade fiscal. As notas
fiscais são apenas registros de teste. A carga é feita por SQL; ela não
substitui uma demonstração de persistência via Java/JPA.

Os pares shampoo/condicionador, escova/creme dental e fralda/lenços foram
programados no gerador para exercitar o Apriori. Resultados obtidos nesta
base devem ser apresentados como simulação, e não como descoberta sobre
compras reais. A base pequena também pode gerar associações por coincidência.

## Versionamento

Os arquivos foram preparados sobre a `dev` no commit
`a0d58ebdf564ea9f3361e109316d89e11eaea780`. Para seguir o fluxo da equipe,
crie uma branch a partir da `dev` atualizada antes de extrair os arquivos,
por exemplo `feature/base-oltp-exemplo`. Depois de executar e conferir,
revise o diff, faça o commit e abra um PR para `dev`.
Nenhuma alteração foi enviada ao GitHub por este pacote.
