{{ 
    config(
    materialized='table',
    unique_key='campaign_id',
    description="
        SILVER LAYER - Campaign Performance Fact: 
            * Materialized as table for data persistence and query performance  
            * Data integration and aggregation across models in STAGING environment according to business logic 
            * 3NF normalized model for data integrity with granularity resolution - introduction of integer surrogate keys where necessary 
            * unique_key to ensure data is updated in a consistent, maintainable manner        
        "
    ) 
}}

with
    google as (
        select
            abs(to_bigint(hash(concat('google_', cast(sgcp.campaign_id as varchar))))) as campaign_id,
            to_char(to_date(sgcp.date), 'YYYYMMDD') as date_id,
            sum(sgcp.spend) as spend,
            sum(sgcp.impressions) as impressions,
            0 as reach,
            sum(sgcp.clicks) as clicks,
            sum(sgcp.conversions) as conversions,
            0 as landing_page_views,
            coalesce(sum(sgsvp.video_views), 0) as video_views,
            coalesce(sum(coalesce(sgcp.interactions, sgsvp.engagements)), 0) as engagements
            0 as follows,
            0 as comments,
            0 as likes,
            0 as shares,
            0 as profile_visits,
            0 as posts,
            0 as page_engagements,
            0 as post_engagements,
            0 as leads,
            coalesce(sum(sgcp.video_views_p_25), 0) as video_views_p_25,
            coalesce(sum(sgcp.video_views_p_50), 0) as video_views_p_50,
            coalesce(sum(sgcp.video_views_p_75), 0) as video_views_p_75,
            coalesce(sum(sgcp.video_views_p_100), 0) as video_views_p_100,
            0 as video_watched_2_s,
            0 as video_watched_6_s
        from            {{ ref('stg_google_campaign_performance') }} sgcp
            left join   {{ ref('stg_google_std_video_performance') }} sgsvp
                on          sgcp.campaign_id = sgsvp.campaign_id 
                and         sgcp.date = sgsvp.date
        group by        campaign_id, 
                        date_id
    ),

    all_platforms as (
        select
            * 
        from    google
    )

    final as (
        select
            abs(to_bigint(hash(concat(cast(campaign_id as varchar), '|', date_id)))) as performance_id,
            campaign_id,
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
                    campaign_id,
                    date_id
    )

select 
    * 
from    final    