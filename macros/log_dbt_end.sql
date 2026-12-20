{% macro log_dbt_end(results) %}

    {# STEP 1: failed models aur tests nikalo #}
    {% set failed = results
        | selectattr('status', 'in', ['error', 'fail', 'runtime error'])
        | list %}

    {# STEP 2: status decide karo #}
    {% if failed | length > 0 %}
        {% set final_status = 'FAILED' %}
    {% else %}
        {% set final_status = 'SUCCESS' %}
    {% endif %}

    {# STEP 3: audit table update karo #}
    {% set update_sql %}
        update apbb_bank.dbt_audit.dbt_audit_log
        set
            execution_status = '{{ final_status }}',
            end_time = current_timestamp(),
            execution_time_seconds = datediff(second, start_time, current_timestamp())
        where invocation_id = '{{ invocation_id }}'
          and unique_id = '__RUN__'
    {% endset %}

    {% do run_query(update_sql) %}

{% endmacro %}