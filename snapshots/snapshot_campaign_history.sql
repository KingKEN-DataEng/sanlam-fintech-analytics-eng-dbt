-- Description (Ad-hoc script not for materialization): 
-- * To have access to all previous versions of the records in a structured, queryable format for accurate historical analysis
--  (automated mechanism for implementing SCD Type 2 logic on a suitable model entity)

-- Usage:
-- * dbt snapshot --select snapshot_campaign_history

{% snapshot snapshot_campaign_history %}
{{
    config(
        target_schema='analytics',
        unique_key='campaign_id', 
        strategy='check',
        check_cols=['campaign_status', 'brand', 'business_unit'], -- Columns to monitor for changes
        invalidate_hard_deletes=True -- Invalidates the historical records in snapshot for which are missing in source data
    )
}}

select
    campaign_id,
    campaign_name,
    campaign_status,
    brand,
    business_unit,
    product
from    {{ ref('int_campaign_dim') }} -- source model you want to snapshot
{% endsnapshot %}