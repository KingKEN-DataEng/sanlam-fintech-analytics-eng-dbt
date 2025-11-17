{{ 
    config(
    materialized='table',
    unique_key='date_id',
    description="
        SILVER LAYER - Date Dimension: 
            * Materialized as table for data persistence and query performance  
            * Uses generate_date_spine() macro. Default start and end dates used for demonstration
            * 3NF normalized model for data integrity with granularity resolution - consists of integer surrogate keys in date_id column  
            * unique_key to ensure data is updated in a consistent, maintainable manner          
        "
    ) 
}}

with 
    date_spine as (
        {{ generate_date_spine() }}
    )

select
    date_id,
    date_day,
    year_month,
    week_number,
    month_number,
    year_number,
    year_week
from    date_spine