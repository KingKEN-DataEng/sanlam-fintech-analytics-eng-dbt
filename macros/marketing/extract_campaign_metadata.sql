{% macro extract_campaign_metadata(campaign_name, platform) %}
  {#
    Purpose:
        * Extracts structured metadata from a campaign name string across different ad platforms
        * Returns a STRUCT(brand, business_unit, product, sub_campaign, phase, camp_ref) with standardized metadata fields

    Features:
        * campaign_name can be string literal or a direct reference

    Dependencies:
        * dbt_project.yml vars:
            - platform_patterns

    Arguments:
        * campaign_name (str): (arbitrary string example: 'sanlam_camp_12caty')
        * platform (str): (example: 'tiktok')

    Example Usage:
        select
            {{ extract_campaign_metadata('sanlam_camp_12caty', source('tiktok_ads', 'campaign_history')) }} as campaign_metadata
  #}

  {# 1. Setup }
  {% set platform_candidates = var('platform_candidates', []) %}
  {% set platform = none %}
  {% set campaign_expr = none %}
  {% set source_str = source_table|string|lower %}

  {# 2. Extract schema and table parts from source_str #}
  {% set parts = source_str | replace('"', '') | replace("'", '') | split('.') %}
  {% set schema_part = parts[-2] if parts|length >= 2 else none %}

  {# 3. Infer platform from schema_part (example: 'tiktok_ads' -> 'tiktok') #}
  {% for candidate in platform_candidates %}
      {% if candidate in schema_part %}
          {% set platform = candidate %}
      {% endif %}
  {% endfor %}

  {# 4. Handle string vs direct reference #}
  {% if campaign_name is string %}
    {% set campaign_expr = campaign_name %}
  {% else %}
    {% set campaign_expr = campaign_name|string %}
  {% endif %}

  {% set platform_patterns = var('platform_patterns', {}) %}
  {% set patterns = platform_patterns.get(platform | lower, []) %}
  {% set campaign_parts = "split(" ~ campaign_expr ~ ", '_')" %}

  {# 5. Compute the position of the platform indicator (example: 'tiktok') #} 
  {% set platform_position %}
    case
      {% for pattern in patterns %}
        when upper(replace({{ campaign_parts }}[3], '"', '')) like '{{ pattern }}' then 3
        when upper(replace({{ campaign_parts }}[4], '"', '')) like '{{ pattern }}' then 4
      {% endfor %}
      else null
    end
  {% endset %}

  struct(
    {{ campaign_parts }} as campaign_parts,
     
    {{ platform_position }} as platform_position,

    replace({{ campaign_parts }}[0], '"', '') as brand,
    replace({{ campaign_parts }}[1], '"', '') as business_unit,
    replace({{ campaign_parts }}[2], '"', '') as product,

    case 
      when {{ platform_position }} is not null 
        and array_length({{ campaign_parts }}) > {{ platform_position }} + 1 
      then replace({{ campaign_parts }}[{{ platform_position }} + 1], '"', '')
      else null
    end as sub_campaign,

    case 
      when {{ platform_position }} is not null 
        and array_length({{ campaign_parts }}) > {{ platform_position }} + 2 
      then replace({{ campaign_parts }}[{{ platform_position }} + 2], '"', '')
      else null
    end as phase,

    case 
      when regexp_like(
        lower(replace({{ campaign_parts }}[array_length({{ campaign_parts }}) - 1], '"', '')),
        '^camp[0-9]{6}$'
      )
      then lower(replace({{ campaign_parts }}[array_length({{ campaign_parts }}) - 1], '"', ''))
      else null
    end as camp_ref
  ) 
{% endmacro %}
