{% macro log_dbt_end(results) %}

-- STEP 1 : FILTER FAILED MODELS AND TESTS

{% set failed = results
| selectattr('status','in',['error','fail','runtime error'])
| list %}

-- STEP 2 : UPDATE AUDIT TABLE

update apbb_bank.dbt_audit.dbt_audit_log

set

-- STEP 3 : CHECK EXECUTION STATUS

execution_status =
{% if failed | length > 0 %}
'FAILED'
{% else %}
'SUCCESS'
{% endif %},

-- STEP 4 : CAPTURE END TIME

end_time = current_timestamp(),

-- STEP 5 : CALCULATE EXECUTION DURATION

execution_time = datediff(second,start_time,current_timestamp())

-- STEP 6 : IDENTIFY CURRENT RUN

where invocation_id = '{{ invocation_id }}'
and unique_id = '__RUN__'

{% endmacro %}