{% macro generate_date_spine(start_date=None, end_date=None) %}
    {# 
    Purpose:
        * Generate a continuous date dimension table (date spine) between a start and end date — inclusive.

    Args:
        * start_date (string, optional): Start date (defaults to var('date_spine_start_date'))
        * end_date (string, optional): End date (defaults to var('date_spine_end_date') - current_date())

    Feature:
        * lpad() function allows ordering of year_week (string literal)

    Usage Example:
        {{ generate_date_spine() }}
        {{ generate_date_spine('2023-01-01', '2024-12-31') }}
    #}

    {# 1. Resolve defaults from dbt_project.yml vars #}
    {% set start_date_exp = None %}
    {% set end_date_exp   = None %}

    {% if not start_date %}
        {% if var('date_spine_start_date', none) is none %}
            {{ exceptions.raise_compiler_error("Missing required var: 'date_spine_start_date' in dbt_project.yml") }}
        {% endif %}
        {% set start_date_exp = "'" ~ var('date_spine_start_date') ~ "'" %}
    {% else %}
        {% if not (start_date is match('^\\d{4}-\\d{2}-\\d{2}$')) %}
            {{ exceptions.raise_compiler_error("start_date must be in format YYYY-MM-DD, got: " ~ start_date) }}
        {% endif %}
        {% set start_date_exp = start_date %}
    {% endif %}

    {% if not end_date %}
        {% if var('date_spine_end_date', none) is none %}
            {{ exceptions.raise_compiler_error("Missing required var: 'date_spine_end_date' in dbt_project.yml") }}
        {% endif %}
        {% set end_date_exp = var('date_spine_end_date') %}
    {% else %}
        {% if not (end_date is match('^\\d{4}-\\d{2}-\\d{2}$')) %}
            {{ exceptions.raise_compiler_error("end_date must be in format YYYY-MM-DD, got: " ~ end_date) }}
        {# Validate: start_date <= end_date  (only if end_date is provided) #}
        {% elif not start_date_exp > end_date  %}
            {{ exceptions.raise_compiler_error(
                    "Invalid date range: start_date (" ~ start_date_exp ~ ") is after end_date (" ~ end_date ~ ")."
                ) 
            }}
        {% endif %}
        {% set end_date_exp = end_date %}
    {% endif %}

    {# 2. Generate date spine query #}
    with  
        date_spine as (
            select 
                dateadd(day, seq4(), {{ start_date_exp }}::date) as date_day
            from table(
                generator(
                    rowcount => datediff('day', {{ start_date_exp }}::date, {{ end_date_exp }}::date) + 1
                )
            )
        )

    select 
        to_char(date_day, 'YYYYMMDD') as date_id,
        date_day,
        left(to_char(date_day, 'YYYYMMDD'), 6) as year_month,
        date_part(week, date_day) as week_number,
        date_part(month, date_day) as month_number,
        date_part(year, date_day) as year_number,
        concat(left(to_char(date_day, 'YYYYMMDD'), 6), '-W', lpad(date_part(week, date_day)::text, 2, '0')) as year_week
    from    date_spine
{% endmacro %}
