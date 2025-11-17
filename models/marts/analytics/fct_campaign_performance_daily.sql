{{ config(
    materialized='table',
        description="
        GOLD LAYER - Campaign Performance Facts (Events): 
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
    abs(to_bigint(hash(concat('fact_camp_', cast(icpf.performance_id as varchar))))) as camp_performance_key,

    -- Dimension Foreign Keys
    abs(to_bigint(hash(concat('date_', cast(icpf.date_id as varchar))))) as date_key,
    abs(to_bigint(hash(concat('campaign_', cast(icpf.campaign_id  as varchar))))) as campaign_key,
    abs(to_bigint(hash(concat('account_', cast(icd.account_id as varchar))))) as account_key,
    abs(to_bigint(hash(concat('platform_', cast(iad.platform_id as varchar))))) as platform_key,

    -- Metrics
    icpf.spend,
    icpf.impressions,
    icpf.reach,
    icpf.clicks,
    icpf.conversions,
    icpf.landing_page_views,
    icpf.video_views,
    icpf.engagements,
    icpf.follows,
    icpf.comments,
    icpf.likes,
    icpf.shares,
    icpf.profile_visits,
    icpf.posts,
    icpf.page_engagements,
    icpf.post_engagements,
    icpf.leads,
    icpf.video_views_p_25,
    icpf.video_views_p_50,
    icpf.video_views_p_75,
    icpf.video_views_p_100,
    icpf.video_watched_2_s,
    icpf.video_watched_6_s
from            {{ ref('int_campaign_performance_fact') }} icpf
    left join   {{ ref('int_campaign_dim') }} icd
        on          icpf.campaign_id = icd.campaign_id
    left join   {{ ref('int_account_dim') }} iad
        on          icd.account_id = iad.account_id