{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - TikTok Campaign Metadata: 
            * Materialized as table for data persistence and query performance             
        "
    ) 
}}

with 
    tiktok_campaign_data_staging as (
        select
            {{ build_standardized_model_from_source_table(source('tiktok_ads', 'campaign_history')) }} as standardized_data
        from {{ source('tiktok_ads', 'campaign_history') }} 
        where _fivetran_active = true
    ),

        tiktok_campaign_data as (
            select
                standardized_data,
                {{ extract_campaign_metadata(standardized_data.campaign_name, source('tiktok_ads', 'campaign_history')) }} as campaign_metadata
            from tiktok_campaign_data_staging 
        )

select  standardized_data.*,
        campaign_metadata.*
from    tiktok_campaign_data

