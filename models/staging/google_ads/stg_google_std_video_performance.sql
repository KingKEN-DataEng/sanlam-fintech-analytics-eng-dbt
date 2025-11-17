{{ 
    config(
    materialized='table',
    description="
        SILVER LAYER - Google Standard Video Daily Performance: 
            * Materialized as table for data persistence and query performance  
            * Cleans and standardizes raw Google standard video performance data
            * Adds derived metrics and basic quality checks            
        "
    ) 
}}

with 
    google_std_video_data as (
        select
            {{ build_standardized_model_from_source_table(source('google_ads', 'standard_all')) }} as standardized_data
        from {{ source('google_ads', 'standard_all') }}
    )

select      
    standardized_data.date,
    standardized_data.campaign_id,
    sum(standardized_data.video_quartile_p_25_rate * video_views) as video_views_p_25,
    sum(standardized_data.video_quartile_p_50_rate * video_views) as video_views_p_50,
    sum(standardized_data.video_quartile_p_75_rate * video_views) as video_views_p_75,
    sum(standardized_data.video_quartile_p_100_rate * video_views) as video_views_p_100,
    sum(video_views) as video_views,
    sum(engagements) as engagements
from        google_std_video_data
group by    standardized_data.date,
            standardized_data.campaign_id


