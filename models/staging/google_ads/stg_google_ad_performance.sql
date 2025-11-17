{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - Google Ads Ad Daily Performance: 
            * Materialized as table for data persistence and query performance  
            * Cleans and standardizes raw Google Ads ad performance data
            * Adds derived metrics and basic quality checks            
        "
    ) 
}}

with 
    google_ad_data_staging as (
        select
            {{ build_standardized_model_from_source_table(source('google_ads', 'ad_stats')) }} as standardized_data
        from {{ source('google_ads', 'ad_stats') }}
    ),

        google_ad_data as (
            select
                {{ build_standardized_model_from_source_table(source('google_ads', 'ad_stats')) }} as standardized_data
            from google_ad_data_staging
        )

select      
    standardized_data.date,
    standardized_data.campaign_id,
    standardized_data.ad_group_id,
    standardized_data.ad_id,
    sum(standardized_data.conversions) as conversions,
    sum(standardized_data.interactions) as interactions,
    sum(standardized_data.clicks) as clicks,
    sum(standardized_data.impressions) as impressions,
    sum(standardized_data.video_views) as video_views,
    sum(standardized_data.cost_micros/1000000) as spend
from        google_ad_data
group by    standardized_data.date,
            standardized_data.campaign_id,
            standardized_data.ad_group_id,
            standardized_data.ad_id

