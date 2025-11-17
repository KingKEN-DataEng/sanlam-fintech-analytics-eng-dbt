{% test tst_model_col_non_neg_metric_check(model, column_name) %}
select
    {{ column_name }}
from    {{ model }}
where   {{ column_name }} < 0
{% endtest %}