{{ 
    config(
    materialized='table',
    description="
        GOLD LAYER - Campaign Dimension: 
            * Materialized as table for data persistence and query performance  
            * Data integration across models in INTERMEDIATE environment according to business logic
            * unique_key to ensure data is updated in a consistent, maintainable manner   
            * SCD Type 2 for tracking changes: 
                - is_active (flag to show which accounts are currently active) 
                - start_date (date of when an account become active) 
                - end_date ('2999-12-31' arbitrarily chosen for accounts that are still active, 
                    else date of when an account stopped being active)   
        "
    ) 
}}

select 
    abs(to_bigint(hash(concat('campaign_', cast(campaign_id as varchar))))) as campaign_key,
    campaign_id,
    campaign_name,
    campaign_status,
    campaign_type,
    brand,
    business_unit,
    product,
    sub_campaign,
    phase,
    camp_ref,
    is_active,
    start_date,
    end_date
from    {{ ref('int_campaign_dim') }}