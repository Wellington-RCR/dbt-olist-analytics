with orders as (
    select * from {{ ref('stg_orders') }}
),

payments as (
    select * from {{ ref('stg_order_payments') }}
),

-- Agregamos pagamentos por pedido antes do join
-- porque um pedido pode ter múltiplos pagamentos
-- (ex: cartão + vale presente no mesmo pedido)
payments_aggregated as (
    select
        order_id,
        sum(payment_value)        as total_paid,
        count(payment_sequential) as payment_count,
        -- lista os tipos de pagamento usados no pedido
        string_agg(payment_type, ' + ') as payment_methods,
        max(payment_installments) as max_installments
    from payments
    group by order_id
),

final as (
    select
        o.order_id,
        o.customer_id,
        o.order_status,
        o.purchased_at,
        o.delivered_at,
        o.estimated_delivery_at,
        o.delivered_on_time,
        o.days_to_deliver,

        -- dados de pagamento
        p.total_paid,
        p.payment_count,
        p.payment_methods,
        p.max_installments

    from orders o
    left join payments_aggregated p on o.order_id = p.order_id
)

select * from final
