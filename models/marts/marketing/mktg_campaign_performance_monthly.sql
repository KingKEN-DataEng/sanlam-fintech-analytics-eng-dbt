{{ config(
    materialized='table',
    description="
        REPORTING LAYER - A flattened, analytics-friendly model
            * Materialized as table for data persistence and query performance  
            * Data integration across FACT models in MARTS environment according to business logic 
            * Complete refactor of the original monolithic campaign performance model into a modular structure 
            * Only the int_* models (INTERMEDIATE/SILVER layer) as building blocks
            * Denormalized model and optimized for analytics and BI tools
            * Semantic definitions maintained from GOLD layer      
        "  
    ) 
}}
            
with
    -- Ad/Creative performance
    ad_creative_performance_enriched as (
        select 
            iacp.performance_id,
            iacp.ad_creative_id,
            iacp.date_id,
            iacp.spend,
            iacp.impressions,
            iacp.reach,
            iacp.clicks,
            iacp.conversions,
            iacp.landing_page_views,
            iacp.video_views,
            iacp.engagements,
            iacp.follows,
            iacp.comments,
            iacp.likes,
            iacp.shares,
            iacp.profile_visits,
            iacp.posts,
            iacp.page_engagements,
            iacp.post_engagements,
            iacp.leads,
            iacp.video_views_p_25,
            iacp.video_views_p_50,
            iacp.video_views_p_75,
            iacp.video_views_p_100,
            iacp.video_watched_2_s,
            iacp.video_watched_6_s,

            iacd.ad_name,
            iacd.creative_name,
            iacd.campaign_id,
            iacd.adgroup_id,
            iacd.ad_type,
            iacd.line_item_id,
            iacd.line_item,

            icd.campaign_name,
            icd.campaign_status,
            icd.campaign_type,
            icd.account_id,
            icd.brand,
            icd.business_unit,
            icd.product,
            icd.sub_campaign,
            icd.phase,
            icd.camp_ref,

            iad.account_name,
            iad.platform_id,

            idp.platform_name
        from            int_ad_creative_performance_fact iacp
            left join   int_ad_creative_dim iacd 
                on          iacp.ad_creative_id = iacd.ad_creative_id
            left join   int_campaign_dim icd 
                on          iacd.campaign_id = icd.campaign_id
            left join int_account_dim iad 
                on          icd.account_id = iad.account_id
            left join int_platform_dim idp 
                on          iad.platform_id = idp.platform_id
    ),

    -- Campaigns having ads
    camp_ads as (
        select distinct campaign_id
        from int_ad_creative_performance_fact
    ),

    -- Campaign performance
    campaign_performance_enriched as (
        select
            icp.performance_id,
            icp.campaign_id,
            icp.date_id,
            icp.spend,
            icp.impressions,
            icp.reach,
            icp.clicks,
            icp.conversions,
            icp.landing_page_views,
            icp.video_views,
            icp.engagements,
            icp.follows,
            icp.comments,
            icp.likes,
            icp.shares,
            icp.profile_visits,
            icp.posts,
            icp.page_engagements,
            icp.post_engagements,
            icp.leads,
            icp.video_views_p_25,
            icp.video_views_p_50,
            icp.video_views_p_75,
            icp.video_views_p_100,
            icp.video_watched_2_s,
            icp.video_watched_6_s,

            icd.campaign_name,
            icd.campaign_status,
            icd.campaign_type,
            icd.account_id,
            icd.brand,
            icd.business_unit,
            icd.product,
            icd.sub_campaign,
            icd.phase,
            icd.camp_ref,

            iad.account_name,
            iad.platform_id,

            idp.platform_name
        from            int_campaign_performance_fact icp
            left join   int_campaign_dim icd 
                on          icp.campaign_id = icd.campaign_id
            left join   int_account_dim iad 
                on icd.account_id = iad.account_id
            left join int_platform_dim idp on iad.platform_id = idp.platform_id
        where icp.campaign_id not in (select campaign_id from camp_ads)
    ),

    -- GA4 Web traffic
    ga4_web_analytics_summary as (
        select 
            igrwaf.date_id,
            igrwaf.utm_camp_ref,
            sum(igrwaf.page_views) as page_views,
            sum(igrwaf.engaged_page_views) as engaged_page_views,
            sum(igrwaf.users) as users,
            sum(igrwaf.mins_engaged) as mins_engaged,
            sum(igrwaf.call_me_back) as call_me_back,
            sum(igrwaf.email_lead) as email_lead,
            sum(igrwaf.coach_cellphone_submit) as coach_cellphone_submit,
            sum(igrwaf.coach_email) as coach_email,
            sum(igrwaf.coach_otp) as coach_otp,
            sum(igrwaf.tfsa_online_application) as tfsa_online_application,
            sum(igrwaf.ra_online_application) as ra_online_application
        from        int_ga4_web_analytics_fact igrwaf
        group by    1, 2
    ),

    -- Union of Ad/Creative and Campaign performances
    all_platform_stats as (
        select * from ad_creative_performance_enriched
        union all
        select * from campaign_performance_enriched
    ),

    -- Final aggregated monthly campaign performance
    campaign_performance_monthly as (
        select
            idp2.year_month,
            idp2.week_number,
            aps.campaign_id,
            aps.platform_name as channel,
            aps.campaign_name,
            aps.campaign_status,
            aps.campaign_type,
            aps.account_id,
            aps.brand,
            aps.business_unit,
            aps.product,
            aps.sub_campaign,
            aps.phase,
            aps.camp_ref,
            aps.account_name,
            datediff('day', min(aps.date_id) over (partition by aps.campaign_id), current_date()) as campaign_age,
            sum(aps.spend) as spend,
            sum(aps.impressions) as impressions,
            sum(aps.reach) as reach,
            case when sum(aps.reach) > 0 then sum(aps.impressions) / sum(aps.reach) end as frequency,
            sum(aps.follows) as follows,
            sum(aps.comments) as comments,
            sum(aps.likes) as likes,
            sum(aps.profile_visits) as profile_visits,
            sum(aps.shares) as shares,
            sum(aps.posts) as posts,
            sum(aps.page_engagements) as page_engagements,
            sum(aps.post_engagements) as post_engagements,
            sum(aps.engagements) as engagements,
            sum(aps.video_views_p_25) as video_views_p_25,
            sum(aps.video_views_p_50) as video_views_p_50,
            sum(aps.video_views_p_75) as video_views_p_75,
            sum(aps.video_views_p_100) as video_views_p_100,
            sum(aps.video_watched_2_s) as video_watched_2_s,
            sum(aps.video_watched_6_s) as video_watched_6_s,
            sum(aps.video_views) as video_views,
            sum(aps.clicks) as clicks,
            sum(aps.landing_page_views) as landing_page_views,
            sum(aps.conversions) as conversions,
            sum(coalesce(ga.page_views, 0)) as page_views,
            sum(coalesce(ga.engaged_page_views, 0)) as engaged_page_views,
            sum(coalesce(ga.users, 0)) as users,
            sum(coalesce(ga.mins_engaged, 0)) as mins_engaged,
            sum(coalesce(ga.call_me_back, 0)) as call_me_back,
            sum(coalesce(ga.email_lead, 0)) as email_lead,
            sum(coalesce(ga.coach_cellphone_submit, 0)) as coach_cellphone_submit,
            sum(coalesce(ga.coach_email, 0)) as coach_email,
            sum(coalesce(ga.coach_otp, 0)) as coach_otp,
            sum(coalesce(ga.tfsa_online_application, 0)) as tfsa_online_application,
            sum(coalesce(ga.ra_online_application, 0)) as ra_online_application
        from            all_platform_stats aps
            left join   int_date_dim idp2 
                on          aps.date_id = idp2.date_id
            left join   ga4_web_analytics_summary ga 
                on          aps.camp_ref = ga.utm_camp_ref 
                and         aps.date_id = ga.date_id
        group by    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15

    )

select 
    * 
from    campaign_performance_monthly
