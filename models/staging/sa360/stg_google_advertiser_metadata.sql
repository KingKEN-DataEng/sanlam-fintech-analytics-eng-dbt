{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - sa360 Advertiser Metadata: 
            * Materialized as table for data persistence and query performance             
        "
    ) 
}}

with 
    sa360_advertiser_data as (
        select
            {{ build_standardized_model_from_source_table(source('sa360_brand_msn', 'customer')) }} as standardized_data
        from {{ source('sa360_brand_msn', 'customer') }} 
    )

select  
    standardized_data.*,
    abs(hash('sa360')) as platform_id
from    sa360_advertiser_data