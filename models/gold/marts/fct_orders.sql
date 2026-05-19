with orders as (
    select * from {{ ref('int_orders_with_payments') }}
),

customers as (
    select
        customer_id,
        customer_unique_id,
        customer_city,
        customer_state
    from {{ ref('stg_customers') }}
),

final as (
    select
        -- chaves
        o.order_id,
        o.customer_id,
        c.customer_unique_id,

        -- localização do cliente
        c.customer_city,
        c.customer_state,

        -- status e datas
        o.order_status,
        o.purchased_at,
        o.delivered_at,
        o.estimated_delivery_at,

        -- métricas de entrega
        o.delivered_on_time,
        o.days_to_deliver,

        -- métricas financeiras
        o.total_paid,
        o.payment_methods,
        o.max_installments,

        -- campos de data para facilitar análise temporal no BI
        date_trunc('month', o.purchased_at) as purchase_month,
        extract(year  from o.purchased_at)  as purchase_year,
        extract(month from o.purchased_at)  as purchase_month_num

    from orders o
    left join customers c on o.customer_id = c.customer_id
)

select * from final