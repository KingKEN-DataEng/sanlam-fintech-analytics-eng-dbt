{{ 
    config(
    materialized='table',
    description="
      SILVER LAYER - GA4 Campaign Daily Performance: 
          * Materialized as table for data persistence and query performance  
          * Cleans and standardizes raw GA4 campaign performance data
          * Adds derived metrics and basic quality checks            
      "
    ) 
}}

with 
    ga4_campaign_data_staging as (
      select
          {{ build_standardized_model_from_source_table(source('ga4', 'events')) }} as standardized_data
      from  {{ source('ga4', 'events') }}
    ),

        ga4_campaign_data_pageviews as (
          select
              to_char(to_date(standardized_data.date), 'YYYYMMDD') as date_id,
              regexp_substr(standardized_data.page_location, 'utm_campaign=([^&]+)', 1, 1, '', 1) as utm_campaign,
              regexp_substr(standardized_data.page_location, 'camp=([^&]+)', 1, 1, '', 1) as utm_camp_ref,
              sum(case when standardized_data.event_name = 'page_view' then 1 else 0 end) as page_views,
              sum(case when standardized_data.engagement_time_msec > 10000 then 1 else 0 end) as engaged_page_views,
              count(distinct sha256(standardized_data.user_pseudo_id)) as users,
              sum(standardized_data.engagement_time_msec)/60000 as mins_engaged 
          from      ga4_campaign_data_staging
          where     standardized_data.event_name in ('page_view', 'session_start')
          group by  date_id, 
                    utm_campaign, 
                    utm_camp_ref
        ),

          ga4_campaign_data_leads as (
            select 
                to_char(to_date(standardized_data.date), 'YYYYMMDD') as date_id,
                regexp_substr(standardized_data.page_location, 'camp=([^&]+)', 1, 1, '', 1) as utm_camp_ref,
                {{  aggregate_col_value_count_struct(
                        standardized_data.action_type, var('ga4_action_metrics', [])
                    ) 
                }} as event_metrics
            from      ga4_campaign_data_staging
            where     standardized_data.event_name in (
              'call_me_back', 'email_submit', 'coach_cellphone_submit', 'coach_email', 'coach_otp', 
              'tfsa_online_application', 'ra_online_application'
            )
            group by  date_id, 
                      utm_camp_ref
          ),

            ga4_campaign_data as (
                select
                    coalesce(gcdp.date_id, gcdl.date_id) as date_id,
                    gcdp.utm_campaign as utm_campaign,
                    coalesce(gcdp.utm_camp_ref, gcdl.utm_camp_ref) as camp_ref,
                    gcdp.page_views,
                    gcdp.engaged_page_views,
                    gcdp.users,
                    gcdp.mins_engaged,
                    gcdl.call_me_back,
                    gcdl.email_submit as email_lead
                    gcdl.coach_cellphone_submit,
                    gcdl.coach_email,
                    gcdl.coach_otp,
                    gcdl.tfsa_online_application,
                    gcdl.ra_online_application
                from              ga4_campaign_data_pageviews gcdp
                  full outer join ga4_campaign_data_leads gcdl
                    on              gcdp.date_id = gcdl.date_id
                    and             gcdp.utm_camp_ref = gcdl.utm_camp_ref
            )

select
    distinct 
      *,
      abs(to_bigint(hash('ga4'))) as platform_id 
from    ga4_campaign_data 






