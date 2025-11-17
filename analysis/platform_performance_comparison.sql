-- Description (Ad-hoc script not for materialization): 
-- * Compares average platform performance metrics across the defined date range (last 30 days)
-- * Uses the analytics-ready flattened insights table - mktg_campaign_insights_daily and platform dimension - dim_platform
-- Usage:
-- * dbt run-operation run_query --args '{sql: "analysis/platform_performance_comparison.sql"}'

select
    dim_p.platform_name,

    -- count of unique campaigns per platform
    count(distinct mcid.campaign_key) as total_campaigns,
    
    -- sums of core metrics
    sum(mcid.spend) as total_spend,
    sum(mcid.impressions) as total_impressions,
    sum(mcid.clicks) as total_clicks,
    sum(mcid.leads) as total_leads,

    -- average rates (calculated across all rows and averaged)
    avg(cm.click_through_rate) as avg_ctr,
    avg(cm.click_to_lead_conversion_rate) as avg_ctlcr,
    avg(cm.engagement_rate) as avg_er, 

    -- average cost metrics (calculated using total sums ratio)
    div0(sum(cm.spend), sum(cm.clicks)) as avg_cpc,
    div0(sum(cm.spend), sum(cm.leads)) as avg_cpl
from            {{ ref('mktg_campaign_insights_daily') }} as mcid   
    left join   {{ ref('dim_platform') }} as dp 
        on          mcid.platform_key = dim_p.platform_key
where           cm.date_key >= to_char(current_date() - interval '30 day', 'yyyymmdd')
group by        dim_p.platform_name
order by        otal_spend_usd desc;