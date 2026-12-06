# Validação da base pequena

Executada em 05/12/2026, em PostgreSQL 16.2 para Linux, modo standalone,
com banco temporário isolado. O banco PostgreSQL 19 do usuário não foi
alterado ou acessado. A compatibilidade foi conferida nas anotações das
entidades; a aplicação Java/Hibernate não foi executada neste teste.

## Resultado da integração

| Origem | Itens | Vendas | Unidades | Bruto | Desconto | Líquido |
|---|---:|---:|---:|---:|---:|---:|
| OLTP | 90 | 60 | 180 | 1.638,00 | 21,38 | 1.616,62 |
| Estrela | 90 | 60 | 180 | 1.638,00 | 21,38 | 1.616,62 |
| Floco de neve | 90 | 60 | 180 | 1.638,00 | 21,38 | 1.616,62 |

- DDL executado duas vezes com sucesso.
- Segunda execução da carga de exemplo bloqueada, sem duplicação de dados.
- Quantidade zero, desconto maior que o bruto e cliente inexistente recusados.
- Próximos IDs de pessoa e produto conferidos, sem colisão com a carga.
- ETL executado novamente, preservando contagens e totais.
- As 10 consultas OLAP existentes executadas, todas com resultados.
- Preparação da mineração: 60 compras, 20 produtos, 30 compras unitárias.
- Apriori e exportação pela CLI existentes executados com sucesso.

## Correção necessária no ETL

O `04_carga_dw.sql` original foi executado neste banco de teste: o estrela
recebeu seus fatos, enquanto o floco ficou com zero fatos. Após incluir
a carga de `dw_floco.dim_tempo`, ambos ficaram com 90 fatos. A alteração
incluída no pacote se limita a preencher essa dimensão antes dos fatos.

## Apriori na simulação

Parâmetros existentes: suporte mínimo de 2%, confiança mínima de 60%,
lift maior que 1 e conjuntos de até dois produtos. Foram selecionadas
4 regras, incluindo os três pares programados no gerador.

| Regra simulada | Compras com o par | Suporte | Confiança | Lift |
|---|---:|---:|---:|---:|
| Creme dental → escova dental | 6 | 10% | 100% | 5,00 |
| Lenços umedecidos → fralda | 6 | 10% | 100% | 5,00 |
| Condicionador → shampoo | 12 | 20% | 100% | 3,33 |
| Shampoo → condicionador | 12 | 20% | 66,67% | 3,33 |

Esses pares são resultados esperados da geração programada, úteis para
validar o funcionamento do algoritmo. Não são evidências sobre consumidores
reais. As conclusões finais do trabalho devem explicitar a natureza dos dados.
