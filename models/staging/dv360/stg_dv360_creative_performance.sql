{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - dv360 Creative Daily Performance: 
            * Materialized as table for data persistence and query performance  
            * Cleans and standardizes raw dv360 creative performance data
            * Adds derived metrics and basic quality checks            
        "
    ) 
}}

with 
    dv360_data_staging as (
        select
            {{ build_standardized_model_from_source_table(source('dv360', 'standard_all')) }} as standardized_data
        from {{ source('dv360', 'standard_all') }}
    ),

        dv360_data as (
            select
                standardized_data,
                {{ extract_campaign_metadata(standardized_data.campaign_name, source('dv360', 'standard_all')) }} as campaign_metadata
            from dv360_data_staging
        )

select  
    standardized_data.*,
    standardized_data.post_click_conversions + standardized_data.post_view_conversions as conversions,
    campaign_metadata.campaign_parts,
    campaign_metadata.camp_ref,
    abs(to_bigint(hash('dv360'))) as platform_id
from    dv360_data


