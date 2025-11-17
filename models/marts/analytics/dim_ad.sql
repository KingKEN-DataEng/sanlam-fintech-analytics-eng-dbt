{{ 
    config(
    materialized='table',
    description="
        GOLD LAYER - Ad Dimension: 
            * Materialized as table for data persistence and query performance  
            * Data integration across models in INTERMEDIATE environment according to business logic
            * unique_key to ensure data is updated in a consistent, maintainable manner   
            * SCD Type 1 - static by design and updated when necessary
        "
    ) 
}}

select 
    abs(to_bigint(hash(concat('ad_', cast(ad_creative_id as varchar))))) as ad_key,
    ad_creative_id,
    ad_name,
    creative_name,
    adgroup_id,
    ad_type,
    line_item_id,
    line_item
from    {{ ref('int_ad_dim') }}