{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - Meta Ad Daily Performance: 
            * Materialized as table for data persistence and query performance  
            * Cleans and standardizes raw Meta ad performance data
            * Adds derived metrics and basic quality checks            
        "
    ) 
}}

with 
    meta_ad_data as (
        select
            {{ build_standardized_model_from_source_table(source('meta_ads', 'basic_ad')) }} as standardized_data
        from {{ source('meta_ads', 'basic_ad') }}
    )

select  standardized_data.*
from    meta_ad_data

