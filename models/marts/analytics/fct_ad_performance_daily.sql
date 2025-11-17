{{ config(
    materialized='table',
        description="
        GOLD LAYER - Ad Performance Facts (Events): 
            * Materialized as table for data persistence and query performance  
            * Data integration across models in INTERMEDIATE environment according to business logic 
            * Surrogate key introduced - Not necessary but good practice  
            * Comprehensive performance facts with proper source coupling and dimension relationships (Foreign Keys)
            * Denormalized model and optimized for analytics and BI tools
            * Semantic definitions maintained from SILVER layer      
        "       
    ) 
}}

select 
    abs(to_bigint(hash(concat('fact_ad_', cast(iacpf.performance_id as varchar))))) as ad_performance_key,

    -- Dimension Foreign Keys
    abs(to_bigint(hash(concat('date_', cast(iacpf.date_id as varchar))))) as date_key,
    abs(to_bigint(hash(concat('ad_', cast(iacpf.ad_creative_id as varchar))))) as ad_key,
    abs(to_bigint(hash(concat('campaign_', cast(icd.campaign_id  as varchar))))) as campaign_key,
    abs(to_bigint(hash(concat('account_', cast(icd.account_id as varchar))))) as account_key,
    abs(to_bigint(hash(concat('platform_', cast(iad.platform_id as varchar))))) as platform_key,

    -- Metrics
    iacpf.spend,
    iacpf.impressions,
    iacpf.reach,
    iacpf.clicks,
    iacpf.conversions,
    iacpf.landing_page_views,
    iacpf.video_views,
    iacpf.engagements,
    iacpf.follows,
    iacpf.comments,
    iacpf.likes,
    iacpf.shares,
    iacpf.profile_visits,
    iacpf.posts,
    iacpf.page_engagements,
    iacpf.post_engagements,
    iacpf.leads,
    iacpf.video_views_p_25,
    iacpf.video_views_p_50,
    iacpf.video_views_p_75,
    iacpf.video_views_p_100,
    iacpf.video_watched_2_s,
    iacpf.video_watched_6_s
from            {{ ref('int_ad_creative_performance_fact') }} iacpf
    left join   {{ ref('int_ad_creative_dim') }} iacd
        on          iacpf.ad_creative_id = iacd.ad_creative_id
    left join   {{ ref('int_campaign_dim') }} icd
        on          iacd.campaign_id = icd.campaign_id
    left join   {{ ref('int_account_dim') }} iad
        on          icd.account_id = iad.account_id