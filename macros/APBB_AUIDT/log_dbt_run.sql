{% macro log_dbt_start() %}

-- STEP 1 : TARGET AUDIT TABLE

merge into apbb_bank.dbt_audit.dbt_audit_log as target_audit

using (

-- STEP 2 : CAPTURE RUN START DETAILS

select
sha2('{{ invocation_id }}|__RUN__',256) as audit_id,
'{{ invocation_id }}' as invocation_id,
'{{ project_name }}' as project_name,
'{{ target.name }}' as environment_name,
'__RUN__' as unique_id,
'RUNNING' as execution_status,
current_timestamp() as start_time,
current_user() as executed_by

) as source_audit

-- STEP 3 : CHECK EXISTING RUN

on target_audit.invocation_id = source_audit.invocation_id
and target_audit.unique_id = source_audit.unique_id

-- STEP 4 : INSERT NEW RUN

when not matched then insert (
audit_id,
invocation_id,
project_name,
environment_name,
unique_id,
execution_status,
start_time,
executed_by
)

values (
source_audit.audit_id,
source_audit.invocation_id,
source_audit.project_name,
source_audit.environment_name,
source_audit.unique_id,
source_audit.execution_status,
source_audit.start_time,
source_audit.executed_by
)

{% endmacro %}