{{ 
    config(
    materialized='table',
    unique_key='analytics_id',
    description="
        SILVER LAYER - GA4 Web Analytics Fact: 
            * Materialized as table for data persistence and query performance  
            * Data integration and aggregation across models in STAGING environment according to business logic 
            * 3NF normalized model for data integrity with granularity resolution - introduction of integer surrogate keys where necessary
            * unique_key to ensure data is updated in a consistent, maintainable manner         
        "
    ) 
}}

with 
    ga4 as (
        select
            concat(
                abs(
                    to_bigint(
                        hash(
                            case 
                                when camp_ref is not null 
                                    then concat(cast(platform_id as varchar), camp_ref)
                                when g.utm_campaign is not null 
                                    then concat(cast(platform_id as varchar), utm_campaign)
                                else concat(cast(platform_id as varchar), '_org_', mins_engaged)
                            end
                        )
                    )
                ),
                '_',
                date_id
            ) as analytics_id,
            date_id,
            platform_id,
            utm_campaign,
            camp_ref,
            page_views,
            engaged_page_views,
            users,
            mins_engaged,
            call_me_back,
            email_lead
            coach_cellphone_submit,
            coach_email,
            coach_otp,
            tfsa_online_application,
            ra_online_application           
        from    {{ ref('stg_ga4_campaign_performance') }}
    )
