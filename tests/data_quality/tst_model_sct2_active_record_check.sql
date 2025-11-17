{% test model_sct2_active_record_check(model) %}
select
    campaign_natural_id,
    count(*) as active_record_count
from        {{ model }} 
where       is_active = TRUE 
group by    campaign_natural_id
having      count(*) > 1
{% endtest %}