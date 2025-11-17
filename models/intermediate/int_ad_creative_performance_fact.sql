{{ 
    config(
    materialized='table',
    unique_key='ad_creative_id',
    description="
        SILVER LAYER - Ad / Creative Performance Fact: 
            * Materialized as table for data persistence and query performance  
            * Data integration and aggregation across models in STAGING environment according to business logic 
            * 3NF normalized model for data integrity with granularity resolution - introduction of integer surrogate keys where necessary
            * unique_key to ensure data is updated in a consistent, maintainable manner         
        "
    ) 
}}

with
    tiktok as (
        select
            abs(to_bigint(hash(concat('tiktok_', cast(ad_id as varchar))))) as ad_creative_id,
            to_char(to_date(stat_time_day), 'YYYYMMDD') as date_id,
            sum(spend) as spend,
            sum(impressions) as impressions,
            sum(reach) as reach,
            sum(clicks) as clicks,
            sum(conversion) as conversions,
            sum(total_landing_page_view) as landing_page_views,
            sum(video_play_actions) as video_views,
            sum(engagements) as engagements
            sum(follows) as follows,
            sum(comments) as comments,
            sum(likes) as likes,
            sum(shares) as shares,
            sum(profile_visits) as profile_visits,
            0 as posts,
            0 as page_engagements,
            0 as post_engagements,
            0 as leads,
            sum(video_views_p_25) as video_views_p_25,
            sum(video_views_p_50) as video_views_p_50,
            sum(video_views_p_75) as video_views_p_75,
            sum(video_views_p_100) as video_views_p_100,
            sum(video_watched_2_s) as video_watched_2_s,
            sum(video_watched_6_s) as video_watched_6_s
        from        {{ ref('stg_tiktok_ad_performance') }}
        group by    ad_creative_id, 
                    date_id
    ),

    meta as (
        select
            abs(to_bigint(hash(concat('meta_', cast(smap.ad_id as varchar))))) as ad_creative_id,
            to_char(to_date(smap.date), 'YYYYMMDD') as date_id,
            sum(smap.spend) as spend,
            sum(smap.impressions) as impressions,
            sum(smap.reach) as reach,
            coalesce(sum(smaap.clicks), 0) as clicks,
            coalesce(sum(smaap.conversions), 0) as conversions,
            coalesce(sum(smaap.landing_page_views), 0) as landing_page_views,
            coalesce(sum(smaap.video_views), 0) as video_views,
            coalesce(sum(smaap.engagements), 0) as engagements
            coalesce(sum(smaap.follows), 0) as follows,
            coalesce(sum(smaap.comments), 0) as comments,
            coalesce(sum(smaap.likes), 0) as likes,
            coalesce(sum(smaap.shares), 0) as shares,
            0 as profile_visits,
            coalesce(sum(smaap.posts), 0) as posts,
            coalesce(sum(smaap.page_engagements), 0) as page_engagements,
            coalesce(sum(smaap.post_engagements), 0) as post_engagements,
            coalesce(sum(smaap.leads), 0) as leads,
            0 as video_views_p_25,
            0 as video_views_p_50,
            0 as video_views_p_75,
            0 as video_views_p_100,
            0 as video_watched_2_s,
            0 as video_watched_6_s
        from            {{ ref('stg_meta_ad_performance') }} smap
            left join   {{ ref('stg_meta_ad_action_performance') }} smaap
                on          smap.ad_id = smaap.ad_id 
                and         smap.date = smaap.date
        group by        ad_creative_id, 
                        date_id
    ),

    google as (
        select
            abs(to_bigint(hash(concat('google_', cast(sgap.ad_id as varchar))))) as ad_creative_id,
            to_char(to_date(sgap.date), 'YYYYMMDD') as date_id,
            sum(sgap.spend) as spend,
            sum(sgap.impressions) as impressions,
            0 as reach,
            sum(sgap.clicks) as clicks,
            sum(sgap.conversions) as conversions,
            0 as landing_page_views,
            coalesce(sum(coalesce(sgap.video_views, sgsvp.video_views)), 0) as video_views,
            coalesce(sum(coalesce(sgap.interactions, sgsvp.engagements)), 0) as engagements
            0 as follows,
            0 as comments,
            0 as likes,
            0 as shares,
            0 as profile_visits,
            0 as posts,
            0 as page_engagements,
            0 as post_engagements,
            0 as leads,
            coalesce(sum(sgsvp.video_views_p_25), 0) as video_views_p_25,
            coalesce(sum(sgsvp.video_views_p_50), 0) as video_views_p_50,
            coalesce(sum(sgsvp.video_views_p_75), 0) as video_views_p_75,
            coalesce(sum(sgsvp.video_views_p_100), 0) as video_views_p_100,
            0 as video_watched_2_s,
            0 as video_watched_6_s
        from            {{ ref('stg_google_ad_performance') }} sgap
            left join   {{ ref('stg_google_std_video_performance') }} sgsvp
                on          sgap.campaign_id = sgsvp.campaign_id 
                and         sgap.date = sgsvp.date
        group by        ad_creative_id, 
                        date_id
    ),

    dv360 as (
        select
            abs(to_bigint(hash(concat('dv360_', cast(creative_id as varchar))))) as ad_creative_id,
            to_char(to_date(date), 'YYYYMMDD') as date_id,
            sum(revenue_adv_currency) as spend,
            sum(impressions) as impressions,
            0 as reach,
            sum(clicks) as clicks,
            sum(conversions) as conversions,
            0 as landing_page_views,
            sum(starts_video) as video_views,
            0 as engagements
            0 as follows,
            0 as comments,
            0 as likes,
            0 as shares,
            0 as profile_visits,
            0 as posts,
            0 as page_engagements,
            0 as post_engagements,
            0 as leads,
            sum(video_views_p_25) as video_views_p_25,
            sum(video_views_p_50) as video_views_p_50,
            sum(video_views_p_75) as video_views_p_75,
            sum(video_views_p_100) as video_views_p_100,
            0 as video_watched_2_s,
            0 as video_watched_6_s
        from        {{ ref('stg_dv360_creative_performance') }}
        group by    ad_creative_id, 
                    date_id
    ),

    sa360 as (
        select
            abs(to_bigint(hash(concat('sa360_', cast(ad_id as varchar))))) as ad_creative_id,
            to_char(to_date(date), 'YYYYMMDD') as date_id,
            sum(spend) as spend,
            sum(impressions) as impressions,
            0 as reach,
            sum(clicks) as clicks,
            sum(conversions) as conversions,
            sum(landing_page_views) as landing_page_views,
            0 as video_views,
            0 as engagements,
            0 as follows,
            0 as comments,
            0 as likes,
            0 as shares,
            0 as profile_visits,
            0 as posts,
            0 as page_engagements,
            0 as post_engagements,
            0 as leads,
            0 as video_views_p_25,
            0 as video_views_p_50,
            0 as video_views_p_75,
            0 as video_views_p_100,
            0 as video_watched_2_s,
            0 as video_watched_6_s
        from        {{ ref('stg_sa360_ad_performance') }}
        group by    ad_creative_id, 
                    date_id
    ),

    all_platforms as (
        select * from tiktok
        union all
        select * from meta
        union all
        select * from google
        union all
        select * from dv360
        union all
        select * from sa360
    ),

    final as (
        select
            abs(to_bigint(hash(concat(cast(ad_creative_id as varchar), '|', date_id)))) as performance_id,
            ad_creative_id,
            date_id,
            sum(spend) as spend,
            sum(impressions) as impressions,
            sum(reach) as reach,
            sum(clicks) as clicks,
            sum(conversions) as conversions,
            sum(landing_page_views) as landing_page_views,
            sum(video_views) as video_views,
            sum(engagements) as engagements,
            sum(follows) as follows,
            sum(comments) as comments,
            sum(likes) as likes,
            sum(shares) as shares,
            sum(profile_visits) as profile_visits,
            sum(posts) as posts,
            sum(page_engagements) as page_engagements,
            sum(post_engagements) as post_engagements,
            sum(leads) as leads,
            sum(video_views_p_25) as video_views_p_25,
            sum(video_views_p_50) as video_views_p_50,
            sum(video_views_p_75) as video_views_p_75,
            sum(video_views_p_100) as video_views_p_100,
            sum(video_watched_2_s) as video_watched_2_s,
            sum(video_watched_6_s) as video_watched_6_s
        from        all_platforms
        group by    performance_id,
                    ad_creative_id,
                    date_id
    )

select 
    * 
from    final