{{ config(
    materialized='table',
    description="
        SILVER LAYER - TikTok Ad Daily Performance: 
            * Materialized as table for data persistence and query performance  
            * Cleans and standardizes raw TikTok ad performance data
            * Adds derived metrics and basic quality checks            
        "
    ) 
}}

with 
    tiktok_ad_data as (
        select
            {{ build_standardized_model_from_source_table(source('tiktok_ads', 'ad_report_daily')) }} as standardized_data
        from {{ source('tiktok_ads', 'ad_report_daily') }}
    )

select  standardized_data.*,
        standardized_data.follows + standardized_data.comments + standardized_data.likes + 
        standardized_data.profile_visits + standardized_data.shares + standardized_data.clicks as engagements
from    tiktok_ad_data

