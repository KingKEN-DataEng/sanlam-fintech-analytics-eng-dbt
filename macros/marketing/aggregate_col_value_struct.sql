{% macro aggregate_col_value_struct(action_col, value_col, event_metrics) %}
    {# 
        Purpose: 
            * Build a STRUCT of action metrics sums for events consisting of certain string values
            * Aggregation done using SUM(CASE WHEN ...)
            * Pulls metric names from dbt_project.yml (vars.meta_action_metrics)

        Arguments:
            * action_col (string|direct reference): the column containing event names (actions)
            * value_col (string|direct reference): the column containing values
            
        Features:
            * event_metrics (list): list of event names to aggregate
    #}

    {# 1. Setup }
    {%- if event_metrics | length == 0 -%}
        {{ exceptions.raise_compiler_error(
            "aggregate_col_value_struct: 'event_metrics' list is empty. Please define it in dbt_project.yml"
        ) }}
    {%- endif -%}

    {# 2. Setup }
    {% set action = none %}
    {% set value = none %}

    {# 3. Handle string vs direct reference #}
    {% if action_col is string %}
    {% set action = action_col %}
    {% else %}
    {% set action = action_col|string %}
    {% endif %}

    {% if value_col is string %}
    {% set value = value_col %}
    {% else %}
    {% set value = value_col|string %}
    {% endif %}

    struct(
        {%- for metric in metrics %}
            sum(
                case 
                    when lower({{ action }}) like lower('{{ metric }}%')
                    then cast({{ value }} as int)
                    else 0 
                end
            ) as {{ metric }}
            {%- if not loop.last %}, {% endif %}
        {%- endfor %}
    ) 
{% endmacro %}
