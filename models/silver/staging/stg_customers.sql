with source as (
    select * from {{ source('olist', 'raw_customers') }}
),

renamed as (
    select
        -- Identificadores
        customer_id,
        customer_unique_id,

        -- CEP como texto para preservar zeros à esquerda
        cast(customer_zip_code_prefix as varchar) as customer_zip_code,

        -- Localização padronizada
        lower(trim(customer_city))  as customer_city,
        upper(trim(customer_state)) as customer_state

    from source
    where customer_id is not null
)

select * from renamed
