--AUDIT TABLE--

{{
config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key=['invocation_id','unique_id'],
    database='APBB_BANK',
    schema='AUDIT',
    full_refresh=false,
    on_schema_change='fail'
)
}}
select
cast(null as varchar(64)) as audit_id,
cast(null as varchar(64)) as invocation_id,
cast(null as varchar(255)) as project_name,
cast(null as varchar(100)) as environment_name,
cast(null as varchar(255)) as database_name,
cast(null as varchar(255)) as schema_name,
cast(null as varchar(255)) as model_name,
cast(null as varchar(500)) as unique_id,
cast(null as varchar(50)) as materialization,
cast(null as varchar(50)) as execution_status,
cast(null as timestamp_tz) as start_time,
cast(null as timestamp_tz) as end_time,
cast(null as number(18,3)) as execution_time_seconds,
cast(null as number(38,0)) as rows_affected,
cast(null as varchar(255)) as query_id,
cast(null as varchar) as error_message,
cast(null as varchar(255)) as executed_by,
cast(null as timestamp_tz) as created_at
where 1=0