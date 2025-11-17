{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - Meta Ad actions Daily Performance: 
            * Materialized as table for data persistence and query performance  
            * Cleans and standardizes raw Meta ad actions performance data
            * Adds derived metrics and basic quality checks 
            * Inferred engagements           
        "
    ) 
}}

with 
    meta_ad_action_data_staging as (
        select
            {{ build_standardized_model_from_source_table(source('meta_ads', 'basic_ad_actions')) }} as standardized_data
        from    {{ source('meta_ads', 'basic_ad_actions') }}
    ),

        meta_ad_action_data as (
            standardized_data.date,
            standardized_data.ad_id,
            {{  aggregate_col_value_struct(
                    standardized_data.action_type, standardized_data.value, var('meta_action_metrics', [])
                ) 
            }} as action_metrics,
            action_metrics.onsite_conversions + action_metrics.offsite_conversions + action_metrics.lead as conversions,
            action_metrics.page_engagement + action_metrics.post_engagement + action_metrics.post_reaction + 
            action_metrics.post + action_metrics.comment + action_metrics.like as engagements
            from        meta_ad_action_data_staging
            group by    standardized_data.date,
                        standardized_data.ad_id
        )

select 
    date,
    ad_id,
    action_metrics.page_engagement as page_engagements,
    action_metrics.post_engagement as post_engagements,
    action_metrics.video_view as video_views,
    action_metrics.link_click as clicks,
    action_metrics.post_reaction as post_reactions,
    action_metrics.landing_page_view as landing_page_views,
    action_metrics.onsite_conversion as onsite_conversions,
    action_metrics.offsite_conversion as offsite_conversions,
    action_metrics.post as posts,
    action_metrics.comment as comments,
    action_metrics.like as likes,
    action_metrics.lead as leads,
    conversions,
    engagements
from    meta_ad_action_data


        




