{{ config(
    materialized='table',
    unique_key=['date_key', 'campaign_key', 'account_key', 'platform_key'],
    description="
        REPORTING LAYER - A flattened, analytics-friendly model
            * Materialized as table for data persistence and query performance  
            * Data integration across FACT models in MARTS environment according to business logic 
            * Combining Ad, Campaign, and Web data for Campaign insights and ML feature engineering (Categorical Features) 
            * New defined measures included in result (CTR, CPC, CTLCR, CPL, ER, CR)
            * Denormalized model and optimized for analytics and BI tools
            * Semantic definitions maintained from GOLD layer      
        "  
    ) 
}}

with 
    campaigns_with_ad_data AS (
        select distinct
            campaign_key
        from    {{ ref('fct_ad_performance_daily') }}
        where   campaign_key is not null
    ),

    ad_performance as (
        select 
            date_key,
            campaign_key,
            account_key,
            platform_key,
            sum(spend) as spend,
            sum(impressions) as impressions,
            sum(clicks) as clicks,
            sum(conversions) as conversions
        from        {{ ref('fct_ad_performance_daily') }}
        group by    1, 2, 3, 4
    ),

    campaign_performance_with_no_ads as (
        select 
            fcpd.date_key,
            fcpd.campaign_key,
            fcpd.account_key,
            fcpd.platform_key,
            sum(fcpd.spend) as spend,
            sum(fcpd.impressions) as impressions,
            sum(fcpd.clicks) as clicks,
            sum(fcpd.conversions) as conversions
        from    {{ ref('fct_campaign_performance_daily') }} fcpd
        where not exists (
            select  1
            from    campaigns_with_ad_data cwad
            where   cwad.campaign_key = fcpd.campaign_key
        )
        group by    1, 2, 3, 4
    ),

    web_analytics as (
        select
            date_key,
            campaign_key,
            account_key,
            platform_key,
            sum(users) as users,
            sum(page_views) as page_views,
            sum(email_lead + call_me_back + tfsa_online_application + ra_online_application) as leads
        from        {{ ref('fct_web_analytics_daily') }}
        group by    1, 2, 3, 4
    ),

    combined_metrics as (
        select
            coalesce(adp.date_key, camp.date_key, web.date_key) as date_key,
            coalesce(adp.campaign_key, camp.campaign_key, web.campaign_key) as campaign_key,
            coalesce(adp.account_key, camp.account_key, web.account_key) as account_key,
            coalesce(adp.platform_key, camp.platform_key, web.platform_key) as platform_key,

            coalesce(adp.spend, camp.spend, 0) as spend,
            coalesce(adp.impressions, camp.impressions, 0) as impressions,
            coalesce(adp.clicks, camp.clicks, 0) as clicks,
            coalesce(adp.engagements, camp.engagements, 0) as engagements,
            coalesce(adp.conversions, camp.conversions, 0) as conversions,

            coalesce(web.users, 0) as users,
            coalesce(web.page_views, 0) as page_views,
            coalesce(web.leads, 0) as leads,
            case 
                when adp.campaign_key is not null and wa.web_page_views > 0 
                    then 'paid_campaign_with_ads_and_webtraffic'
                when adp.campaign_key is not null and (wa.web_page_views is null or wa.web_page_views = 0)
                    then 'paid_campaign_with_ads_no_webtraffic'
                when cp.campaign_key is not null and wa.web_page_views > 0
                    then 'paid_campaign_no_ads_with_webtraffic'
                when cp.campaign_key is not null and (wa.web_page_views is null or wa.web_page_views = 0)
                    then 'paid_campaign_no_ads_no_webtraffic'
                when adp.campaign_key is null and cp.campaign_key is null and wa.web_page_views > 0
                    then 'organic_campaign_with_web_traffic' 
                else 'unknown_campaign_type'
            end as campaign_traffic_type
        from                ad_performance adp
            full outer join campaign_performance cp
                on              adp.date_key = cp.date_key
                and             adp.campaign_key = cp.campaign_key
            full outer join web_analytics wa
                on              coalesce(adp.date_key, cp.date_key) = wa.date_key
                and             coalesce(adp.campaign_key, cp.campaign_key) = wa.campaign_key
    )

select
    -- Unique Key Combination
    cm.date_key, 
    cm.campaign_key, 
    cm.account_key, 
    cm.platform_key,
    -- Categorical Features
    campaign_traffic_type,
    dc.campaign_name,
    dc.campaign_type,
    dc.campaign_status,
    dc.brand,
    dc.business_unit,
    dc.business_unit,
    dc.product,
    dc.sub_campaign,
    dc.phase,
    dim_p.platform_name,
    
    -- Metrics (original)
    cm.spend,
    cm.impressions,
    cm.clicks,
    cm.engagements,
    cm.conversions,
    cm.users,
    cm.leads,

    -- Metrics (derived for additional ML features)
    div0(cm.clicks, cm.impressions) as click_through_rate,
    div0(cm.spend, cm.clicks) as cost_per_click,
    div0(cm.leads, cm.clicks) as click_to_lead_conversion_rate,
    div0(cm.spend, cm.leads) as cost_per_lead,
    div0(cm.engagements, cm.impressions) as engagement_rate,
    div0(cm.conversions, cm.clicks) as conversion_rate
from            combined_metrics cm
    left join {{ ref('dim_campaign') }} dc 
        on      cm.campaign_key = dc.campaign_key
    left join {{ ref('dim_account') }} da 
        on      cm.account_key = da.account_key
    left join {{ ref('dim_platform') }} dp 
        on      cm.platform_key = dp.platform_key
