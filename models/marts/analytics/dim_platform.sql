{{ 
    config(
    materialized='table',
    description="
        GOLD LAYER - Account Dimension: 
            * Materialized as table for data persistence and query performance  
            * Data integration across models in INTERMEDIATE environment according to business logic
            * unique_key to ensure data is updated in a consistent, maintainable manner   
            * Conformed Dimension - consistent and reusable, linking multiple Fact model entities  
        "
    ) 
}}

select
    abs(to_bigint(hash(concat('platform_', cast(platform_id as varchar))))) as platform_key, 
    platform_id,
    platform_name
from    {{ ref('int_platform_dim') }}