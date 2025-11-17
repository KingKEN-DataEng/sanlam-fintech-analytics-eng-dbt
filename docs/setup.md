# Setup Instructions for dbt Project
This document will guide you through initializing your dbt project and configuring the connection to Snowflake.

## 1. Clone the Repository
git clone <your-repo-url>
cd <your-repo-name>

## 2. Install dbt (Recommended: Use a Virtual Environment)

## 3. Create and Edit Your `profiles.yml`
Your dbt connection credentials are stored in a `profiles.yml` file located in your local `~/.dbt/` directory for local installations. This file is stored externally from the actual dbt project for security reasons since it contains passwords and therefore should not be committed to version control. 
The template below should be used and customized based on your environment.

**Sample `profiles.yml` skeleton:**
sanlam_fintech:
  target: dev # Specifies which environment dbt should use by default
  outputs:
    dev:
      type: snowflake
      account: sanlam_fintech.snowflakedbt.com
      user: dbt_service_account
      password: "{{ env_var('DBT_SNOWFLAKE_PASSWORD') }}"
      role: transformer # Limited privileges of read/write dbt schemas
      database: sanlam_raw
      warehouse: transforming_wh # Snowflake's compute resource isolation for dbt transformations
      schema: dbt_${DBT_ENV} # Usually static - dbt_dev, ${DBT_ENV} for complex mamagement
      threads: 4
      client_session_keep_alive: false
      
    prod:
      type: snowflake
      account: sanlam_fintech.snowflakedbt.com
      user: dbt_service_account
      password: "{{ env_var('DBT_SNOWFLAKE_PASSWORD') }}"
      role: transformer
      database: sanlam_raw
      warehouse: transforming_wh
      schema: dbt_prod
      threads: 8
      client_session_keep_alive: false

## 4. Initialize dbt & Test Connection
- Initialize your project if not done already:
`dbt init` <your_project_name> # For this project: `dbt init sanlam-fintech-analytics-eng-dbt` to create `dbt_project.yml`.

- Test your profile and Snowflake connection to ensure no errors are returned:
`dbt debug`.


