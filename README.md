# Sanlam FinTech Analytics dbt Project

## Problem statement
- The company's campaign performance reporting is powered by a single monolithic SQL model that integrates multiple ad platforms and website analytics.
- The task is to reimagine and refactor this design into a maintainable, analytics-ready dbt project that demonstrates best practices in analytics engineering.

## Project Overview

**Unified Marketing & Analytics Warehouse (dbt + Snowflake)**
This repository contains the modular dbt project for Sanlam FinTech's marketing, web analytics, and multi-platform performance warehouse, transforming raw ad-platform exports (Meta, Google, TikTok, DV360, SA360, GA4) into clean Silver-layer dimensional models and Gold-layer analytics marts.

## DBT Project Structure
```
sanlam-fintech-analytics-eng-dbt
├─ .DS_Store
├─ README.md
├─ analysis
│  └─ platform_performance_comparison.sql
├─ dbt_project.yml
├─ docs
│  ├─ .DS_Store
│  ├─ images
│  │  ├─ .DS_Store
│  │  ├─ sanlam_3nf_silver_layer_erd.png
│  │  ├─ sanlam_end_to_end_data_pipeline_erd.png
│  │  └─ sanlam_star_schema_gold_layer_erd.png
│  ├─ sanlam_fintech_solutions.pdf
│  └─ setup.md
├─ macros
│  ├─ marketing
│  │  ├─ aggregate_col_value_count_struct.sql
│  │  ├─ aggregate_col_value_struct.sql
│  │  ├─ build_standardized_source_table.sql
│  │  └─ extract_campaign_metadata.sql
│  └─ utils
│     ├─ generate_date_spine.sql
│     └─ standardize_data_types.sql
├─ models
│  ├─ intermediate
│  │  ├─ int_account_dim.sql
│  │  ├─ int_ad_creative_dim.sql
│  │  ├─ int_ad_creative_performance_fact.sql
│  │  ├─ int_campaign_dim.sql
│  │  ├─ int_campaign_performance_fact.sql
│  │  ├─ int_date_dim.sql
│  │  ├─ int_ga4_web_analytics_fact.sql
│  │  └─ int_platform_dim.sql
│  ├─ marts
│  │  ├─ analytics
│  │  │  ├─ dim_account.sql
│  │  │  ├─ dim_ad.sql
│  │  │  ├─ dim_campaign.sql
│  │  │  ├─ dim_date.sql
│  │  │  ├─ dim_platform.sql
│  │  │  ├─ fct_ad_performance_daily.sql
│  │  │  ├─ fct_campaign_performance_daily.sql
│  │  │  └─ fct_web_analytics_daily.sql
│  │  └─ marketing
│  │     ├─ mktg_campaign_insights_daily.sql
│  │     └─ mktg_campaign_performance_monthly.sql
│  ├─ sources.yml
│  └─ staging
│     ├─ dv360
│     │  └─ stg_dv360_creative_performance.sql
│     ├─ ga4
│     │  └─ stg_ga4_campaign_performance.sql
│     ├─ google_ads
│     │  ├─ stg_google_ad_performance.sql
│     │  ├─ stg_google_advertiser_metadata.sql
│     │  ├─ stg_google_campaign_metadata.sql
│     │  ├─ stg_google_campaign_performance.sql
│     │  └─ stg_google_std_video_performance.sql
│     ├─ meta
│     │  ├─ stg_meta_ad_action_performance.sql
│     │  ├─ stg_meta_ad_performance.sql
│     │  ├─ stg_meta_advertiser_metadata.sql
│     │  └─ stg_meta_campaign_metadata.sql
│     ├─ sa360
│     │  ├─ stg_google_advertiser_metadata.sql
│     │  ├─ stg_sa360_ad_performance.sql
│     │  └─ stg_sa360_campaign_metadata.sql
│     └─ tiktok
│        ├─ stg_tiktok_ad_performance.sql
│        ├─ stg_tiktok_advertiser_metadata.sql
│        └─ stg_tiktok_campaign_metadata.sql
├─ packages.yml
├─ seeds
│  └─ utm_campaign_mapping.csv
├─ snapshots
│  └─ snapshot_campaign_history.sql
└─ tests
   ├─ data_quality
   │  ├─ tst_model_col_non_neg_metric_check.sql
   │  └─ tst_model_sct2_active_record_check.sql
   └─ schema.yml

```

## Configuration Files
Consider the initial DBT setup provided in: [DBT Initial Setup Guide](./docs/setup.md) 
### dbt_project.yml
The main project configuration file that defines:
- Project name and version
- Model paths and materialization strategies
- Variable definitions used across models
- Tags for model categorization
- Schema configurations for different environments
For more details, check [DBT Project Config ](./dbt_project.yml)

### profiles.yml
Contains database connection details and credentials:
- Snowflake account and authentication
- Warehouse, database, and schema settings
- Environment-specific configurations (dev/prod)
- Connection threads and timeouts
For more details, check [DBT Initial Setup Guide](./docs/setup.md)


## Data Architecture
The project adheres to a **medallion architecture**:
- **Staging (Bronze)**: Standardized, source-aligned tables
- **Intermediate (Silver)**: Clean conformed dimensions + facts  
- **Marts (Gold)**: Analytics-ready models for performance reporting & insights

### 1. Staging (Bronze)
Each platform has its own `stg_*` models in platform-specific directories and defined in [Sources](/models/sources.yml):
- `staging/tiktok/`
- `staging/meta/` 
- `staging/google_ads/`
- `staging/dv360/`
- `staging/sa360/`
- `staging/ga4/`

These apply:
- Column renaming
- Type standardization
- Array/struct flattening  
- Platform-specific logic
- PII handling (hashing user identifiers)
The goal is to make all sources structurally consistent before unifying them.

### 2. Intermediate (Silver Layer)
This is the single authoritative layer feeding the marts.
It provides:
- `int_platform_dim` — platform reference table
- `int_account_dim` — advertiser/account metadata  
- `int_campaign_dim` — campaign-level classification + UTM parsing (added for illustration)
- `int_ad_creative_dim` — ad/creative mappings (added ad_name for completion)
- `int_date_dim` — canonicalized date dimension
- `int_ad_creative_performance_fact` — unified ad-level fact
- `int_campaign_performance_fact` — daily campaign-level fact
- `int_ga4_web_analytics_fact` — GA4 engagement + conversion metrics

**Note**: Only intermediate models are used to build Gold-layer marts.

**3NF Data Model Architecture** designed for the Intermediate environment. Check [Intermediate ERD](./docs/images/sanlam_3nf_silver_layer_erd.png) for the ERD diagram.  

### 3. Marts (Gold Layer)
The business-facing layer optimized for BI tools and downstream modeling:

#### Analytics Marts (`marts/analytics/`)
- `dim_campaign` — Slowly Changing Dimension Type 2 (SCD2)
- `dim_ad` — Slowly Changing Dimension Type 1 (SCD1)
- `dim_account` — Conformed Dimension
- `dim_date` — Conformed Dimension
- `dim_platform` — Conformed Dimension
- `fct_ad_performance_daily` — Fact (Ad performance metrics)
- `fct_campaign_performance_daily` — Fact (Campaign performance metrics)
- `fct_web_analytics_daily` — Fact (Web Traffic tracking)

**Multi-Fact Star Schema Design (Data Warehouse Bus Architecture)** designed for the Marts environment. Check [Mart ERD](./docs/images/sanlam_star_schema_gold_layer_erd.png)  

#### Marketing Marts (`marts/marketing/`)
Consists of the following:
- Fully unified cross-platform campaign performance
- Insights-ready models for dashboards and experimentation
- Star schema design for optimal query performance
- All fact tables consist of various metrics (measures) and joinable only via keys

**Insights-ready models**:
- `mktg_campaign_performance_monthly` — Refactored design for monolithic model as described in the problem statement. Check details on [Daily marketing performance](./models/marts/marketing/mktg_campaign_performance_monthly.sql)
- `mktg_campaign_insights_daily` — Design for features enabling insight development and ML. Check details on [Daily marketing insights](./models/marts/marketing/mktg_campaign_insights_daily.sql)

## Key Macros

### Marketing Macros
| Macro | Description |
|-------|-------------|
| `extract_campaign_metadata` | Extracts campaign metadata such as brand, business_unit, product,sub-campaigns, and phase |
| `build_standardized_source_table` | Build a standardized STRUCT of cleaned and typed fields from a given source table |
| `aggregate_col_value_struct` | Build a STRUCT of action metrics sums for events consisting of certain string values|
| `aggregate_col_value_count_struct` | Build a STRUCT of action metrics counts for events consisting of certain string values |

### Utility Macros
| Macro | Description |
|-------|-------------|
| `generate_date_spine` | Generate a continuous date dimension table (date spine) between a start and end date |
| `standardize_data_types` | Standardizes a column’s data type and formatting according to globally defined precision, scale, and cleansing rules |

## Seeds
A centralized mapping of UTM attributes -> campaign metadata, avoiding the need for complex string matching. For illustration purposes, check file details: [UTM Mapping](./seeds/utm_campaign_mapping.csv). 
Usage example:
.......
from        {{ ref(`int_ga4_web_analytics_fact`) }} igwa
left join   {{ ref(`utm_campaign_mapping`) }} ucm -- Reference the seed file here
   on          igwa.camp_ref = mapping.utm_source_value 

## Snapshots
Automating tracking of Slowly Changing Campaign attributes (SCD2), enabling:
- Historical correctness
- Facilitates mid-campaign changes to reflect accurately in reporting
Check [Snapshot Campaign metadata](./snapshots/snapshot_campaign_history.sql).

## Tests
The full coverage of UNIT and INTEGRATION tests is provided in: [DBT Test Coverage](./tests/schema.yml).
The coverage also includes customized SQL-based tests:
- `tst_model_col_non_neg_metric_check.sql` — ensures metrics are non-negative
- `tst_model_sct2_active_record_check.sql`— ensures only one active SCD2 record per natural key (Campaign ID).
Check [DBT SQL-based Custom Tests](./tests/data_quality/). 

## Dependencies (`packages.yml`)
Check [Packages](./packages.yml) for illustration purposes.
Typical dependencies include dbt-native macros such as:
- `dbt_utils` — for transformations
- `dbt_expectations` — for data quality validation

## How to Run the Project
Run the following bash commands:

### 1. Install dependencies
`dbt deps`

### 2. Build the entire warehouse
`dbt build` — Combines `dbt run`, `dbt test` and `dbt snapshot`. 
Examples:
- For development: `dbt build --target dev`
- For production: `dbt build --target prod`

**Examples of executing runs on specific models**:
- `dbt run` — run default environment (dev in this case).
- `dbt run --target prod` — run prod environment.  
- `dbt run --models staging.*` — run staging models only.
- `dbt test --models fct_ad_performance_daily` — test run on fct_ad_performance_daily model. 

### 3. Generate documentation
Execute `dbt docs generate` and then `dbt docs serve`

## Solutions to Problem Statement
In conjunction to the material provided above, check [Solutions](./docs/sanlam_fintech_solutions.pdf) for the solutions to the problem statement, and bonus material: **End-to-End Data Pipeline** — Check [Data Pipeline ERD](./docs/images/sanlam_end_to_end_data_pipeline_erd.png).

## Submission Checklist
✅ 1. Conceptual + Logical ERD: Silver and Gold layer ERDs with details
✅ 2. Domain Breakdown: Explains entities, facts, relationships, performance understanding
✅ 3. dbt Refactored Structure: Full project with Source -> Staging -> Intermediate -> Marts
✅ 4. Analytics-ready flat table: Provided via marts/marketing/ models providing features for insights and ML
✅ 5. (Optional) Tests & Docs: Custom SQL tests, Schema tests, and README.md (complete and professional)
✅ 6. Bonus Material: End-to-End Data Pipeline
✅ 7. Feedback on the exercise: Representative of a production analytics engineering workflow
