{% macro create_audit_table() %}

{% set create_schema_sql %}

create schema if not exists apbb_bank.dbt_audit

{% endset %}

{% do run_query(create_schema_sql) %}

{% set create_table_sql %}

create table if not exists apbb_bank.dbt_audit.dbt_audit_log (

audit_id varchar(64) not null,
invocation_id varchar(64) not null,
project_name varchar(255),
environment_name varchar(100),
database_name varchar(255),
schema_name varchar(255),
model_name varchar(255),
unique_id varchar(500) not null,
materialization varchar(50),
execution_status varchar(50),
start_time timestamp_tz,
end_time timestamp_tz,
execution_time_seconds number(18,3),
rows_affected number(38,0),
query_id varchar(255),
error_message varchar,
executed_by varchar(255),
created_at timestamp_tz default current_timestamp(),

primary key (audit_id),
unique (invocation_id, unique_id)

)

{% endset %}

{% do run_query(create_table_sql) %}

{% endmacro %}