{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - Google Campaign Daily Performance: 
            * Materialized as table for data persistence and query performance  
            * Cleans and standardizes raw Google campaign performance data
            * Adds derived metrics and basic quality checks            
        "
    ) 
}}

with 
    google_campaign_data as (
        select
            {{ build_standardized_model_from_source_table(source('google_ads', 'campaign_stats')) }} as standardized_data
        from {{ source('google_ads', 'campaign_stats') }}
    )

select      standardized_data.date,
            standardized_data.campaign_id,
            sum(standardized_data.conversions) as conversions,
            sum(standardized_data.interactions) as interactions,
            sum(standardized_data.clicks) as clicks,
            sum(standardized_data.impressions) as impressions,
            sum(standardized_data.cost_micros/1000000) as spend
from        google_campaign_data
group by    standardized_data.date,
            standardized_data.campaign_id


