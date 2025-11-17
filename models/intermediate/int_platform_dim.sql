{{ 
    config(
    materialized='table',
    unique_key='platform_id',
    description="
        SILVER LAYER - Platform Dimension: 
            * Materialized as table for data persistence and query performance  
            * Data integration across models in STAGING environment according to business logic 
            * 3NF normalized model for data integrity with granularity resolution - introduction of integer surrogate keys where necessary  
            * unique_key to ensure data is updated in a consistent, maintainable manner       
        "
    ) 
}}

with 
    all_platforms as (
        select 'tiktok' as platform_name union all
        select 'meta'   as platform_name union all
        select 'google' as platform_name union all
        select 'dv360'  as platform_name union all
        select 'sa360'  as platform_name union all
        select 'ga4'    as platform_name
    )

select
    abs(to_bigint(hash(platform_name))) as platform_id,
    platform_name
from    all_platforms
