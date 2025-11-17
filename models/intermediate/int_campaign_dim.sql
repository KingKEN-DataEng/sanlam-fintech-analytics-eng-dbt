{{ 
    config(
    materialized='table',
    unique_key='campaign_id',
    description="
        SILVER LAYER - Campaign Dimension: 
            * Materialized as table for data persistence and query performance  
            * Data integration across models in STAGING environment according to business logic 
            * 3NF normalized model for data integrity with granularity resolution - introduction of integer surrogate keys where necessary 
            * unique_key to ensure data is updated in a consistent, maintainable manner          
        "
    ) 
}}

with 
    tiktok as (
    select
        abs(to_bigint(hash(concat('tiktok_', cast(campaign_id as varchar))))) as campaign_id,
        campaign_name,
        campaign_status,
        campaign_type,
        abs(to_bigint(hash(concat('tiktok_', cast(advertiser_id as varchar))))) as account_id,
        brand,
        business_unit,
        product,
        sub_campaign,
        phase,
        camp_ref
    from  {{ ref('stg_tiktok_campaign_metadata') }}
    ),

    meta as (
    select
        abs(to_bigint(hash(concat('meta_', cast(campaign_id as varchar))))) as campaign_id,
        campaign_name,
        campaign_status,
        campaign_type,
        abs(to_bigint(hash(concat('meta_', cast(advertiser_id as varchar))))) as account_id,
        brand,
        business_unit,
        product,
        sub_campaign,
        phase,
        camp_ref
    from    {{ ref('stg_meta_campaign_metadata') }}
    ),

    google as (
    select
        abs(to_bigint(hash(concat('google_', cast(campaign_id as varchar))))) as campaign_id,
        campaign_name,
        campaign_status,
        campaign_type,
        abs(to_bigint(hash(concat('google_', cast(advertiser_id as varchar))))) as account_id,
        brand,
        business_unit,
        product,
        sub_campaign,
        phase,
        camp_ref
    from    {{ ref('stg_google_campaign_metadata') }}
    ),

    dv360 as (
    select
        abs(to_bigint(hash(concat('dv360_', cast(campaign_id as varchar))))) as campaign_id,
        campaign_name,
        null as campaign_status,
        null as campaign_type,
        null as account_id,
        null as brand,
        null as business_unit,
        null as product,
        null as sub_campaign,
        null as phase,
        camp_ref
    from    {{ ref('stg_dv360_creative_performance') }}
    where   campaign_id is not null
    ),

    sa360 as (
    select
        abs(to_bigint(hash(concat('sa360_', cast(campaign_id as varchar))))) as campaign_id,
        campaign_name,
        campaign_status,
        null as campaign_type,
        abs(to_bigint(hash(concat('sa360_', cast(advertiser_id as varchar))))) as account_id,
        brand,
        business_unit,
        product,
        sub_campaign,
        phase,
        camp_ref
    from    {{ ref('stg_sa360_campaign_metadata') }}
    ),

    all_campaigns as (
        select * from tiktok union all
        select * from meta union all
        select * from google union all
        select * from dv360 union all
        select * from sa360
    )

select
    distinct 
        campaign_id,
        campaign_name,
        campaign_status,
        campaign_type,
        account_id,
        brand,
        business_unit,
        product,
        sub_campaign,
        phase,
        camp_ref
from    all_campaigns