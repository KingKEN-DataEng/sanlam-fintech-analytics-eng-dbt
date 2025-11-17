{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - sa360 Ad Daily Performance: 
            * Materialized as table for data persistence and query performance  
            * Cleans and standardizes raw sa360 ad performance data
            * Adds derived metrics and basic quality checks            
        "
    ) 
}}

with 
    sa360_ad_data as (
        select
            {{ build_standardized_model_from_source_table(source('sa360_brand_msn', 'ad_device_report')) }} as standardized_data
        from {{ source('sa360_brand_msn', 'ad_device_report') }}
    )

select      
    standardized_data.date,
    standardized_data.ad_id,
    standardized_data.campaign_id,
    standardized_data.conversions,
    standardized_data.clicks,
    standardized_data.impressions,
    standardized_data.landing_page_views,
    standardized_data.cost_micros/1000000 as spend
from    sa360_ad_data


