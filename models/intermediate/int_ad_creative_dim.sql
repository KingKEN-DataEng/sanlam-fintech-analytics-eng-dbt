{{ 
    config(
    materialized='table',
    unique_key='ad_creative_id',
    description="
        SILVER LAYER - Ad / Creative Dimension: 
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
        abs(to_bigint(hash(concat('tiktok_', cast(ad_id as varchar))))) as ad_creative_id,
        ad_name,
        null as creative_name,
        abs(to_bigint(hash(concat('tiktok_', cast(campaign_id as varchar))))) as campaign_id,
        adgroup_id,
        null as ad_type,
        null as line_item_id,
        null as line_item
    from    {{ ref('stg_tiktok_ad_performance') }}
    where   ad_id is not null
    ),

    meta as (
    select
        abs(to_bigint(hash(concat('meta_', cast(ad_id as varchar))))) as ad_creative_id,
        ad_name,
        null as creative_name,
        abs(to_bigint(hash(concat('meta_', cast(campaign_id as varchar))))) as campaign_id,
        null as adgroup_id,
        null as ad_type,
        null as line_item_id,
        null as line_item
    from    {{ ref('stg_meta_ad_performance') }}
    where   ad_id is not null
    ),

    google as (
    select
        abs(to_bigint(hash(concat('google_', cast(ad_id as varchar))))) as ad_creative_id,
        ad_name,
        null as creative_name,
        abs(to_bigint(hash(concat('google_', cast(campaign_id as varchar))))) as campaign_id,
        adgroup_id,
        null as ad_type,
        null as line_item_id,
        null as line_item
    from    {{ ref('stg_google_ad_performance') }}
    where   ad_id is not null
    ),

    dv360 as (
    select
        abs(to_bigint(hash(concat('dv360_', cast(creative_id as varchar))))) as ad_creative_id,
        null as ad_name,
        creative_name,
        abs(to_bigint(hash(concat('dv360_', cast(campaign_id as varchar))))) as campaign_id,
        line_item_id,
        ad_type,
        line_item_id,
        line_item
    from    {{ ref('stg_dv360_creative_performance') }}
    where   creative_id is not null
    ),

    sa360 as (
    select
        abs(to_bigint(hash(concat('sa360_', cast(ad_id as varchar))))) as ad_creative_id,
        ad_name,
        null as creative_name,
        abs(to_bigint(hash(concat('sa360_', cast(campaign_id as varchar))))) as campaign_id,
        null as adgroup_id,
        null as ad_type,
        null as line_item_id,
        null as line_item
    from    {{ ref('stg_sa360_ad_performance') }}
    where   ad_id is not null
    ),

    all_ads as (
        select * from tiktok
        union all
        select * from meta
        union all
        select * from google
        union all
        select * from dv360
        union all
        select * from sa360
    )

select 
    distinct
        ad_creative_id,
        ad_name,
        creative_name,
        campaign_id,
        adgroup_id,
        ad_type,
        line_item_id,
        line_item
from    all_ads