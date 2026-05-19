with source as (
    select * from {{ source('olist', 'raw_products') }}
),

renamed as (
    select
        product_id,
        replace(product_category_name, '_', ' ') as product_category,
        product_weight_g                         as weight_g,
        product_length_cm                        as length_cm,
        product_height_cm                        as height_cm,
        product_width_cm                         as width_cm,
        product_name_lenght                      as name_length,
        product_description_lenght               as description_length,
        product_photos_qty                       as photos_qty
    from source
    where product_id is not null
)

select * from renamed
