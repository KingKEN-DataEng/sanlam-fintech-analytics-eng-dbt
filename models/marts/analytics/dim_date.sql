{{ 
    config(
    materialized='table',
    description="
        GOLD LAYER - Date Dimension: 
            * Materialized as table for data persistence and query performance  
            * Data integration across models in INTERMEDIATE environment according to business logic
            * unique_key to ensure data is updated in a consistent, maintainable manner   
            * Conformed Dimension - consistent and reusable, linking multiple Fact model entities  
        "
    ) 
}}

select
    abs(to_bigint(hash(concat('date_', cast(date_id as varchar))))) as date_key,
    date_id,
    date_day,
    year_month,
    week_number,
    month_number,
    year_number,
    year_week
from    {{ ref('int_date_dim') }}