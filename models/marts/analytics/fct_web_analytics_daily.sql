{{ config(
    materialized='table',
        description="
        GOLD LAYER - GA4 Web Analytics Facts (Events): 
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
    abs(to_bigint(hash(concat('fact_web_', cast(igwaf.analytics_id as varchar))))) as analytics_key,

    -- Dimension Foreign Keys
    abs(to_bigint(hash(concat('date_', cast(igwaf.date_id as varchar))))) as date_key,
    abs(to_bigint(hash(concat('campaign_', cast(icd.campaign_id  as varchar))))) as campaign_key,
    abs(to_bigint(hash(concat('account_', cast(icd.account_id as varchar))))) as account_key,
    abs(to_bigint(hash(concat('platform_', cast(iad.platform_id as varchar))))) as platform_key,

    -- Metrics
    igwaf.page_views,
    igwaf.engaged_page_views,
    igwaf.users,
    igwaf.mins_engaged,
    igwaf.call_me_back,
    igwaf.email_lead
    igwaf.coach_cellphone_submit,
    igwaf.coach_email,
    igwaf.coach_otp,
    igwaf.tfsa_online_application,
    igwaf.ra_online_application 
from            {{ ref('int_ga4_web_analytics_fact') }} igwaf
    left join   {{ ref('int_campaign_dim') }} icd
        on          igwaf.camp_ref = icd.camp_ref
    left join   {{ ref('int_account_dim') }} iad
        on          icd.account_id = iad.account_id