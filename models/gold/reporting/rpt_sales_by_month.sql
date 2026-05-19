with fct_orders as (
    select * from {{ ref('fct_orders') }}
),

final as (
    select
        purchase_month,
        purchase_year,
        purchase_month_num,
        customer_state,

        -- volume
        count(order_id)                    as total_orders,

        -- receita
        sum(total_paid)                    as gross_revenue,
        avg(total_paid)                    as avg_order_value,

        -- entrega
        sum(case when delivered_on_time then 1 else 0 end) as orders_on_time,
        round(
            sum(case when delivered_on_time then 1 else 0 end) * 100.0
            / count(order_id), 1
        )                                  as pct_on_time,
        avg(days_to_deliver)               as avg_days_to_deliver

    from fct_orders
    where order_status = 'delivered'
    group by purchase_month, purchase_year, purchase_month_num, customer_state
)

select * from final
order by purchase_year, purchase_month_num