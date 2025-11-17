{% macro standardize_data_types(columns, datatype) %}
    {#
        Purpose:
            * Standardizes a column’s data type and formatting according to globally defined precision, scale, and cleansing rules
        Features:
            * Automatically casts, rounds, and cleans values
            * Uses default precision/scale strictly from dbt_project.yml → vars.default_type_rules
            * Ensures type consistency across all standardized models
            * Lightweight, reusable utility for Silver-layer transformations

        Arguments:
            * column (str): column name (example: 'spend', 'impressions')
            * datatype (str): one of ['int', 'float', 'string', 'date']

        Usage Example:
            * {{ standardize_data_types('impressions', 'int') }}

    #}

    {% set defaults = var('default_type_rules', {}) %}
    {% set default_rule = defaults.get(datatype, {}) %}

    {% set precision = default_rule.get('precision', 10) %}
    {% set scale = default_rule.get('scale', 4) %}
    {% set default_value = 0 %}

    {%- if datatype in ['int', 'numeric'] %}
        coalesce(try_to_number({{ column }}), {{ default_value }})

    {%- elif datatype == 'float' %}
        round(
            coalesce(try_to_decimal({{ column }}, {{ precision }}, {{ scale }}), {{ default_value }}),
            {{ scale }}
        )

    {%- elif datatype == 'string' %}
        trim(nullif(try_to_varchar({{ column }}), ''))

    {%- elif datatype == 'date' %}
        try_to_date({{ column }})

    {%- else %}
        {{ exceptions.raise_compiler_error("Unsupported datatype: " ~ datatype) }}
    {%- endif %}
{% endmacro %}
