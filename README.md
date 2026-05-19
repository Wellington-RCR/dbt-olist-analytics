# dbt Sales Analytics — Portfólio Analytics Engineering

Projeto de portfólio demonstrando boas práticas de Analytics Engineering com dbt Core, modelagem medallion (bronze → silver → gold) e dados públicos de e-commerce brasileiro (Olist).

## Contexto de negócio

Modelagem do pipeline de dados de uma empresa de e-commerce brasileira. O objetivo é transformar dados brutos de pedidos, clientes e produtos em modelos analíticos confiáveis para suporte a decisões de vendas, logística e experiência do cliente.

**Perguntas de negócio que esse projeto responde:**
- Qual o GMV (receita bruta) por mês e por estado?
- Qual a taxa de entrega no prazo por estado?
- Qual o ticket médio por método de pagamento?
- Como evoluiu o volume de pedidos ao longo do tempo?

## Arquitetura

## Stack

- **dbt Core 1.11** — transformação e modelagem
- **DuckDB** — warehouse local (zero infraestrutura)
- **Git + GitHub** — versionamento
- **DBeaver** — inspeção e validação dos dados

## Modelos

### Silver — Staging
| Modelo | Fonte | Transformações |
|---|---|---|
| stg_orders | raw_orders | cast timestamps, normaliza status, calcula entrega no prazo |
| stg_customers | raw_customers | CEP como varchar, padroniza cidade/estado |
| stg_order_items | raw_order_items | cast decimais, calcula item_total |
| stg_order_payments | raw_order_payments | cast decimais, normaliza payment_type |
| stg_products | raw_products | substitui underscore por espaço na categoria |

### Silver — Intermediate (ephemeral)
| Modelo | Descrição |
|---|---|
| int_orders_with_payments | pedidos + pagamentos agregados por order_id |
| int_orders_with_items | itens + produtos com categoria |

### Gold
| Modelo | Tipo | Grain | Descrição |
|---|---|---|---|
| fct_orders | Fato | 1 linha por pedido | pedido completo com cliente, pagamento e métricas |
| rpt_sales_by_month | Report | mês + estado | GMV, volume, ticket médio e SLA de entrega |

## Testes implementados

- `not_null` em todas as chaves primárias
- `unique` em order_id
- `accepted_values` para order_status

## Como rodar localmente

```bash
# 1. Clone o repositório
git clone https://github.com/Wellington-RCR/dbt-olist-analytics
cd dbt-olist-analytics

# 2. Crie o ambiente virtual
python -m venv venv
venv\Scripts\activate

# 3. Instale o dbt
pip install dbt-duckdb

# 4. Configure o profiles.yml em ~/.dbt/profiles.yml
# (ver profiles.yml.example na raiz do projeto)

# 5. Carregue os dados e rode os modelos
dbt seed
dbt run
dbt test
```

## Decisões técnicas

**DuckDB:** permite rodar o projeto localmente sem infraestrutura cloud. Os modelos SQL são compatíveis com Snowflake, BigQuery e Redshift com mínima adaptação.

**Ephemeral na camada intermediate:** evita criar objetos desnecessários no banco. O código é injetado diretamente nos modelos gold em tempo de compilação.

**Seeds para ingestão:** os CSVs do Olist ficam versionados no repositório, tornando o projeto 100% reproduzível por qualquer pessoa que clonar.
