{% macro build_standardized_model_from_source_table(source_table) %}
  {#
    Purpose:
      Build a standardized STRUCT of cleaned and typed fields from a given source table.
      Intended for use inside SELECT statements.

    Features:
      * Automatically infers platform (e.g., 'tiktok_ads' -> 'tiktok')
      * Automatically infers source type by exact matches 
      * Loads typing, alias, and precision rules from dbt_project.yml
      * Returns a STRUCT with standardized and typed columns
      * Ideal for use in Silver-layer models (e.g., analytics-ready datasets)

    Arguments:
      * source_table: dbt source() or ref() reference

    Dependencies:
      * standardize_data_types() macro
      * dbt_project.yml vars:
          - platform_candidates
          - source_candidates
          - default_type_rules
          - <platform>_<source> (e.g., tiktok_ad)

    Example Usage:
      select
        {{ build_standardized_model_from_source_table(source('tiktok_ads', 'ad_report_daily')) }} as standardized_data
      from {{ source('tiktok_ads', 'ad_report_daily') }}
  #}

  {# 1. Setup }
  {% set platform_candidates = var('platform_candidates', []) %}
  {% set source_candidates = var('source_candidates', []) %}
  {% set platform = none %}
  {% set source_type = none %}
  {% set source_str = source_table|string|lower %}

  {# 2. Extract schema and table parts from source_str #}
  {% set parts = source_str | replace('"', '') | replace("'", '') | split('.') %}
  {% set schema_part = parts[-2] if parts|length >= 2 else none %}
  {% set table_part  = parts[-1] if parts|length >= 2 else none %}

  {# 3. Infer platform from schema_part by fuzzy match (example: 'tiktok_ads' -> 'tiktok') #}
  {% for candidate in platform_candidates %}
      {% if candidate in schema_part %}
          {% set platform = candidate %}
      {% endif %}
  {% endfor %}

  {# 4. Infer source_type from table_part by exact match #}
  {% for candidate in source_candidates %}
      {% if candidate == table_part %}
          {% set source_type = candidate %}
      {% endif %}
  {% endfor %}

  {# 5. Raise errors if inference failed#}
  {% if platform is none %}
      {{ exceptions.raise_compiler_error("Could not infer platform from source: " ~ source_str) }}
  {% endif %}

  {% if source_type is none %}
      {{ exceptions.raise_compiler_error("Could not infer source type from source: " ~ source_str) }}
  {% endif %}

  {# 6. Load the configuration (e.g., var('tiktok_ad')) #}
  {% set config_key = platform ~ '_' ~ source_type %}
  {% set types = var(config_key, {}) %}
  {% set selected_cols = types.get('columns_to_select', []) %}
  {% set aliases = types.get('column_aliases', {}) %}
  {% set global_defaults = var('default_type_rules', {}) %}

  {# 7. Build the STRUCT dynamically #}
  struct(
    {%- for col in selected_cols %}
      {%- set alias_name = aliases.get(col, col) %}
      {%- set col_type = (
          'date' if col in types.get('date', []) else
          'int' if col in types.get('int', []) else
          'float' if col in types.get('float', []) else
          'string' if col in types.get('string', []) else
          none
      ) %}

      {%- if col_type is not none -%}
        {{ standardize_data_types(col, col_type) }} as {{ alias_name }}
      {%- else -%}
        {{ col }} as {{ alias_name }}
      {%- endif %}

      {%- if not loop.last %}, {% endif %}
    {%- endfor %}
  )
{% endmacro %}





