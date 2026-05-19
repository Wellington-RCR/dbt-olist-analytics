with order_items as (
    select * from {{ ref('stg_order_items') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

final as (
    select
        oi.order_id,
        oi.order_item_id,
        oi.seller_id,

        -- dados do produto
        oi.product_id,
        p.product_category,
        p.weight_g,

        -- valores do item
        oi.price,
        oi.freight_value,
        oi.item_total,

        -- data limite de envio
        oi.shipping_limit_at

    from order_items oi
    left join products p on oi.product_id = p.product_id
)

select * from final