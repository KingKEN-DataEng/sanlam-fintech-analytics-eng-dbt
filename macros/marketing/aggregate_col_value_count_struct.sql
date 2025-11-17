{% macro aggregate_col_value_count_struct(action_col, event_metrics) %}
    {# 
        Purpose: 
            * Build a STRUCT of action metrics counts for events consisting of certain string values
            * Aggregation done using SUM(CASE WHEN ...)
            * Pulls metric names from dbt_project.yml (vars.ga4_action_metrics)

        Arguments:
            * action_col (string|direct reference): the column containing event names (actions)

        Features:
            * event_metrics (list): list of event names to aggregate
    #}

    {# 1. Setup }
    {%- if event_metrics | length == 0 -%}
        {{ exceptions.raise_compiler_error(
            "aggregate_col_value_count_struct: 'event_metrics' list is empty. Please define it in dbt_project.yml"
        ) }}
    {%- endif -%}

    {# 2. Setup }
    {% set action = none %}

    {# 3. Handle string vs direct reference #}
    {% if action_col is string %}
    {% set action = action_col %}
    {% else %}
    {% set action = action_col|string %}
    {% endif %}

    struct(
        {%- for metric in metrics %}
            sum(
                case 
                    when lower({{ action }}) = lower('{{ metric }}%')
                    then 1
                    else 0 
                end
            ) as {{ metric }}
            {%- if not loop.last %}, {% endif %}
        {%- endfor %}
    ) 
{% endmacro %}
