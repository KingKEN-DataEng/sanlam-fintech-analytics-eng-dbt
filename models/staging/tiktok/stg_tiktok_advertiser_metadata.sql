{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - TikTok Advertiser Metadata: 
            * Materialized as table for data persistence and query performance             
        "
    ) 
}}

with 
    tiktok_advertiser_data as (
        select
            {{ build_standardized_model_from_source_table(source('tiktok_ads', 'advertiser')) }} as standardized_data

        from {{ source('tiktok_ads', 'advertiser') }} 
    )

select  standardized_data.*,
        abs(hash('tiktok')) as platform_id
from    tiktok_advertiser_data