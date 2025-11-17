{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - sa360 Campaign Metadata: 
            * Materialized as table for data persistence and query performance             
        "
    ) 
}}

with 
    sa360_campaign_data_staging as (
        select
            {{ build_standardized_model_from_source_table(source('sa360_brand_msn', 'campaign_prebuilt')) }} as standardized_data
        from {{ source('sa360_brand_msn', 'campaign_prebuilt') }} 
    ),

        sa360_campaign_data as (
            select
                standardized_data,
                {{ extract_campaign_metadata(standardized_data.campaign_name, source('sa360_brand_msn', 'campaign_prebuilt')) }} as campaign_metadata
            from meta_campaign_data_staging 
        )

select  
    standardized_data.*,
    campaign_metadata.*
from    sa360_campaign_data

