{{ 
    config(
    materialized='table',
    unique_key='account_id',
    description="
        SILVER LAYER - Account (Adversiter) Dimension: 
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
        abs(to_bigint(hash(concat('tiktok_', cast(advertiser_id as varchar))))) as account_id,
        account_name,
        abs(to_bigint(hash('tiktok'))) as platform_id
    from    {{ ref('stg_tiktok_advertiser_metadata') }}
    ),

    meta as (
    select
        abs(to_bigint(hash(concat('meta_', cast(advertiser_id as varchar))))) as account_id,
        account_name,
        abs(to_bigint(hash('meta'))) as platform_id
    from    {{ ref('stg_meta_advertiser_metadata') }}
    ),

    google as (
    select
        abs(to_bigint(hash(concat('google_', cast(advertiser_id as varchar))))) as account_id,
        account_name,
        abs(to_bigint(hash('google'))) as platform_id
    from    {{ ref('stg_google_advertiser_metadata') }}
    ),

    dv360 as (
    select
        abs(to_bigint(hash(concat('dv360_', cast(advertiser_id as varchar))))) as account_id,
        account_name,
        abs(to_bigint(hash('dv360'))) as platform_id
    from    {{ ref('stg_dv360_creative_performance') }}
    where   advertiser_id is not null
    ),

    sa360 as (
    select
        abs(to_bigint(hash(concat('sa360_', cast(advertiser_id as varchar))))) as account_id,
        account_name,
        abs(to_bigint(hash('sa360'))) as platform_id
    from    {{ ref('stg_sa360_advertiser_metadata') }}
    ),

    all_accounts as (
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
        account_id,
        account_name,
        platform_id
from    all_accounts