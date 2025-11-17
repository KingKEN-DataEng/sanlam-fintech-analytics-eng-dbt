{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - Google Advertiser Metadata: 
            * Materialized as table for data persistence and query performance             
        "
    ) 
}}

with 
    google_advertiser_data as (
        select
            {{ build_standardized_model_from_source_table(source('google_ads', 'account_history')) }} as standardized_data
        from {{ source('google_ads', 'account_history') }} 
        where _fivetran_active = true
    )

select  
    standardized_data.*,
    abs(hash('google')) as platform_id
from    google_advertiser_data