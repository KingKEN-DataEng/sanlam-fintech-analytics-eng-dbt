{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - Meta Advertiser Metadata: 
            * Materialized as table for data persistence and query performance             
        "
    ) 
}}

with 
    meta_advertiser_data as (
        select
            {{ build_standardized_model_from_source_table(source('meta_ads', 'account_history')) }} as standardized_data
        from {{ source('meta_ads', 'account_history') }} 
    )

select  standardized_data.*,
        abs(hash('meta')) as platform_id
from    meta_advertiser_data